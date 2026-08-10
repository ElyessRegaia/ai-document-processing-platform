"""Orchestrateur hybride Neo4j + pgvector + Qwen local."""

from __future__ import annotations

import json
import re
from typing import Any

from ai_pipeline.search.pgvector_search_engine import PgVectorSearchEngine

from .graph_retriever import GraphRetriever, RetrievedContext
from .intent_router import normalize_question, route_intent
from .knowledge_base import KnowledgeBase
from .ollama_client import OllamaClient
from .schemas import (
    GraphIntent,
    GraphRagRequest,
    GraphRagResponse,
    GraphRagSource,
    GraphRagStatus,
)


class GraphRagService:
    def __init__(
        self,
        search_engine: PgVectorSearchEngine,
        graph_retriever: GraphRetriever | None = None,
        ollama_client: OllamaClient | None = None,
        knowledge_base: KnowledgeBase | None = None,
    ) -> None:
        self._search_engine = search_engine
        self._graph = graph_retriever or GraphRetriever()
        self._ollama = ollama_client or OllamaClient()
        self._knowledge = knowledge_base or KnowledgeBase()

    def status(self) -> GraphRagStatus:
        graph_available = self._graph.available()
        ollama_available = self._ollama.is_available()
        try:
            search_status = self._search_engine.status()
            search_available = bool(search_status.get("ready"))
        except Exception:
            search_available = False
        return GraphRagStatus(
            ready=graph_available and search_available,
            neo4j_available=graph_available,
            ollama_available=ollama_available,
            ollama_model=self._ollama.settings.model,
            semantic_search_available=search_available,
        )

    def answer(self, request: GraphRagRequest) -> GraphRagResponse:
        intent = route_intent(request.question)
        retrieval_question = self._with_conversation_context(request)
        warning: str | None = None
        try:
            context, retrieval_mode = self._retrieve(
                intent,
                retrieval_question,
                request.allowed_dossier_ids,
            )
            context = self._renumber_sources(context)
        except Exception as error:
            context = RetrievedContext(
                facts={"retrieval_error": str(error)},
                sources=[],
            )
            retrieval_mode = "GRAPH" if intent != "SEMANTIC_CONTENT" else "SEMANTIC"
            warning = "Une source de données de l'assistant est indisponible."

        template_answer = self._template_answer(intent, context.facts)
        generation_mode = "TEMPLATE"
        answer = template_answer
        if (
            intent != "CONVERSATION"
            and context.sources
            and self._ollama.is_available()
        ):
            try:
                answer = self._ollama.answer(
                    request.question,
                    self._llm_context(context),
                    request.history,
                )
                generation_mode = "OLLAMA"
            except RuntimeError as error:
                warning = str(error)
        elif warning is None and intent != "CONVERSATION" and context.sources:
            warning = (
                "Qwen local n'est pas démarré : réponse factuelle générée "
                "sans reformulation LLM."
            )

        confidence = self._confidence(intent, context)
        return GraphRagResponse(
            question=request.question,
            answer=answer,
            intent=intent,
            retrieval_mode=retrieval_mode,
            generation_mode=generation_mode,
            confidence=confidence,
            sources=context.sources[:12],
            suggestions=self._suggestions(intent, context.facts),
            warning=warning,
        )

    def _retrieve(
        self,
        intent: GraphIntent,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> tuple[RetrievedContext, str]:
        if intent == "CONVERSATION":
            return RetrievedContext(facts={"conversation": True}), "KNOWLEDGE"
        if intent == "EMPLOYEE_COUNT":
            return (
                self._graph.employee_count(question, allowed_dossier_ids),
                "GRAPH",
            )
        if intent == "MISSING_DOCUMENTS":
            return (
                self._graph.missing_documents(question, allowed_dossier_ids),
                "GRAPH",
            )
        if intent == "EMPLOYEE_DOCUMENTS":
            return (
                self._graph.employee_documents(question, allowed_dossier_ids),
                "GRAPH",
            )
        if intent == "TYPE_OR_SERVICE":
            graph_context = self._graph.by_type_or_service(
                question,
                allowed_dossier_ids,
            )
            semantic_context = self._semantic_context(
                question,
                allowed_dossier_ids,
            )
            return self._merge(graph_context, semantic_context), "HYBRID"
        if intent == "GENERAL_KNOWLEDGE":
            return self._knowledge.retrieve(question), "KNOWLEDGE"
        if intent == "RETURN_TO_WORK":
            return self._return_to_work_context(
                question,
                allowed_dossier_ids,
            ), "SEMANTIC"
        return self._semantic_context(question, allowed_dossier_ids), "SEMANTIC"

    @staticmethod
    def _with_conversation_context(request: GraphRagRequest) -> str:
        normalized = f" {normalize_question(request.question)} "
        follow_up_markers = (
            " lui ",
            " cet employe ",
            " cette personne ",
            " ce dossier ",
            " son dossier ",
            " lesquels ",
            " lesquelles ",
            " et pour ",
        )
        if not any(marker in normalized for marker in follow_up_markers):
            return request.question
        previous_user_questions = [
            message.content
            for message in request.history
            if message.role == "user"
        ][-2:]
        if not previous_user_questions:
            return request.question
        return "\n".join([*previous_user_questions, request.question])

    def _return_to_work_context(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        semantic = self._semantic_context(question, allowed_dossier_ids)
        cases: list[dict[str, Any]] = []
        selected_sources: list[GraphRagSource] = []
        seen: set[tuple[str, str]] = set()
        person_pattern = re.compile(
            r"\b(?:Mme|Mlle|Mr|Monsieur|Madame)\s*[:.]?\s*"
            r"([A-ZÀ-ÖØ-Ý][A-ZÀ-ÖØ-Ý '\\-]{2,}?)\s+Matricule\s*:\s*([A-Z0-9-]+)",
            re.IGNORECASE,
        )
        deadline_pattern = re.compile(
            r"(?:au plus tard le|avant le)\s+(\d{1,2}/\d{1,2}/\d{4})",
            re.IGNORECASE,
        )
        for source in semantic.sources:
            text = source.excerpt or ""
            person = person_pattern.search(text)
            deadline = deadline_pattern.search(text)
            if not person or not deadline:
                continue
            name = " ".join(person.group(1).split()).upper()
            key = (name, deadline.group(1))
            if key in seen:
                continue
            seen.add(key)
            cases.append(
                {
                    "employee_name": name,
                    "matricule": person.group(2),
                    "deadline": deadline.group(1),
                    "document": source.label,
                }
            )
            selected_sources.append(source)
        if not cases:
            return semantic
        return RetrievedContext(
            facts={"return_to_work_cases": cases},
            sources=selected_sources,
        )

    def _semantic_context(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        raw_results = self._search_engine.search(
            question,
            top_k=50 if allowed_dossier_ids is not None else 8,
            min_score=0.0,
        )
        allowed = (
            {str(identifier) for identifier in allowed_dossier_ids}
            if allowed_dossier_ids is not None
            else None
        )
        results = [
            result
            for result in raw_results
            if allowed is None or str(result.get("dossier_id")) in allowed
        ][:8]
        sources = [
            GraphRagSource(
                source_id=f"S{index}",
                source_type="DOCUMENT",
                label=result["file_name"],
                document_id=int(result["document_id"]),
                dossier_id=(
                    int(result["dossier_id"])
                    if result.get("dossier_id")
                    else None
                ),
                employee_name=result.get("employee_name"),
                matricule=result.get("employee_id"),
                excerpt=result.get("text"),
            )
            for index, result in enumerate(results, start=1)
        ]
        return RetrievedContext(
            facts={"semantic_matches": results},
            sources=sources,
        )

    @staticmethod
    def _merge(
        graph_context: RetrievedContext,
        semantic_context: RetrievedContext,
    ) -> RetrievedContext:
        unique_sources: dict[tuple[str, int | None], GraphRagSource] = {}
        for source in graph_context.sources + semantic_context.sources:
            key = (source.source_type, source.document_id or source.dossier_id)
            unique_sources.setdefault(key, source)
        return RetrievedContext(
            facts={**graph_context.facts, **semantic_context.facts},
            sources=list(unique_sources.values()),
        )

    @staticmethod
    def _renumber_sources(context: RetrievedContext) -> RetrievedContext:
        """Expose des références S1, S2... stables au LLM et à l'interface."""
        sources = [
            source.model_copy(update={"source_id": f"S{index}"})
            for index, source in enumerate(context.sources, start=1)
        ]
        return RetrievedContext(facts=context.facts, sources=sources)

    @staticmethod
    def _template_answer(intent: GraphIntent, facts: dict[str, Any]) -> str:
        if facts.get("retrieval_error"):
            return "Je ne peux pas consulter les données nécessaires pour le moment."
        if intent == "CONVERSATION":
            return (
                "Bonjour ! Je peux vous aider à explorer les dossiers RH, vérifier "
                "les documents manquants, rechercher dans leur contenu, compter les "
                "effectifs et répondre aux questions sur la GED, ADWYA et Kilani Groupe."
            )
        if intent == "EMPLOYEE_COUNT":
            count = facts.get("employee_count", 0)
            scope = facts.get("scope", "périmètre autorisé")
            return f"Le {scope} contient {count} employé(s). [S1]"
        if intent == "GENERAL_KNOWLEDGE":
            articles = facts.get("knowledge_articles", [])
            if not articles:
                return "Je ne possède pas encore de source vérifiée pour répondre à cette question."
            return "\n\n".join(
                f"{article['content']} [S{index}]"
                for index, article in enumerate(articles, start=1)
            )
        if intent == "RETURN_TO_WORK":
            cases = facts.get("return_to_work_cases", [])
            if not cases:
                return "Je n'ai trouvé aucune échéance de reprise de poste vérifiable."
            details = "; ".join(
                f"{case['employee_name']} ({case['matricule']}) avant le "
                f"{case['deadline']} [S{index}]"
                for index, case in enumerate(cases, start=1)
            )
            return f"Les employés concernés sont : {details}."
        if intent in {"MISSING_DOCUMENTS", "EMPLOYEE_DOCUMENTS"}:
            if not facts.get("employee_found"):
                return (
                    "Je n'ai pas identifié l'employé. Indiquez son nom complet "
                    "ou son matricule."
                )
            employee = facts["employee"]
            name = employee["employee_name"]
            matricule = employee["matricule"]
            if intent == "MISSING_DOCUMENTS":
                missing = [item["label"] for item in facts.get("missing", [])]
                if not missing:
                    return (
                        f"Le dossier de {name} ({matricule}) contient tous les "
                        "types de documents obligatoires configurés. [S1]"
                    )
                return (
                    f"Il manque {len(missing)} type(s) de document dans le "
                    f"dossier de {name} ({matricule}) : "
                    + ", ".join(missing)
                    + ". [S1]"
                )
            documents = facts.get("documents", [])
            if not documents:
                return f"Aucun document approuvé n'est rattaché à {name} ({matricule})."
            names = ", ".join(item["file_name"] for item in documents[:8])
            return (
                f"Le dossier de {name} ({matricule}) contient "
                f"{len(documents)} document(s) approuvé(s) : {names}. [S1]"
            )
        matches = facts.get("matches") or facts.get("semantic_matches") or []
        if not matches:
            return "Je n'ai trouvé aucun document autorisé répondant à cette question."
        return (
            f"J'ai trouvé {len(matches)} résultat(s) pertinent(s). "
            "Consultez les sources affichées pour vérifier les documents. [S1]"
        )

    @staticmethod
    def _llm_context(context: RetrievedContext) -> str:
        payload = {
            "facts": context.facts,
            "sources": [source.model_dump() for source in context.sources[:12]],
        }
        return json.dumps(payload, ensure_ascii=False, default=str)[:24000]

    @staticmethod
    def _confidence(intent: GraphIntent, context: RetrievedContext) -> str:
        if not context.sources:
            return "LOW"
        if intent in {
            "EMPLOYEE_COUNT",
            "MISSING_DOCUMENTS",
            "EMPLOYEE_DOCUMENTS",
            "RETURN_TO_WORK",
        }:
            return "HIGH"
        return "MEDIUM"

    @staticmethod
    def _suggestions(intent: GraphIntent, facts: dict[str, Any]) -> list[str]:
        if intent == "EMPLOYEE_COUNT":
            return [
                "Combien d'employés travaillent dans le service PM ?",
                "Quels documents manquent à l'employé 0074 ?",
            ]
        if intent == "GENERAL_KNOWLEDGE":
            return [
                "Qu'est-ce qu'une GED ?",
                "Quel est le rôle de la validation humaine ?",
                "Présente ADWYA et Kilani Groupe",
            ]
        if intent == "MISSING_DOCUMENTS" and facts.get("employee_found"):
            employee = facts["employee"]
            return [
                f"Quels documents possède {employee['employee_name']} ?",
                f"Ouvre le dossier du matricule {employee['matricule']}",
            ]
        return [
            "Quels documents manquent à l'employé 0074 ?",
            "Quels documents sont associés à Mariem Abbassi ?",
            "Trouve les mises en demeure pour absence injustifiée",
        ]
