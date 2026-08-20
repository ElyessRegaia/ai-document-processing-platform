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
    ConversationMessage,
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
        retrieval_question = self._with_conversation_context(request)
        intent = self._select_intent(request.question, retrieval_question)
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
        answer = (
            self._conversation_answer(request.question, request.history)
            if intent == "CONVERSATION"
            else template_answer
        )
        llm_synthesis = intent in {
            "GENERAL_KNOWLEDGE",
            "SEMANTIC_CONTENT",
            "TYPE_OR_SERVICE",
        }
        if llm_synthesis and context.sources and self._ollama.is_available():
            try:
                answer = self._ollama.answer(
                    request.question,
                    self._llm_context(context),
                    request.history,
                )
                generation_mode = "OLLAMA"
            except RuntimeError as error:
                warning = str(error)
        elif warning is None and llm_synthesis and context.sources:
            warning = (
                "Qwen local n'est pas démarré : réponse factuelle générée "
                "sans reformulation LLM."
            )

        confidence = self._confidence(intent, context)
        needs_clarification, clarification_question = self._clarification(
            intent,
            context.facts,
            context.sources,
        )
        if needs_clarification and clarification_question:
            answer = f"{answer}\n\n{clarification_question}"
        return GraphRagResponse(
            question=request.question,
            answer=answer,
            intent=intent,
            retrieval_mode=retrieval_mode,
            generation_mode=generation_mode,
            confidence=confidence,
            sources=context.sources[:12],
            suggestions=self._suggestions(intent, context.facts),
            needs_clarification=needs_clarification,
            clarification_question=clarification_question,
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
        if intent == "DOCUMENT_COUNT":
            return (
                self._graph.document_count(question, allowed_dossier_ids),
                "GRAPH",
            )
        if intent == "EMPLOYEE_DOCUMENT_RANKING":
            return (
                self._graph.employee_document_ranking(
                    question,
                    allowed_dossier_ids,
                ),
                "GRAPH",
            )
        if intent == "EMPLOYEE_PROFILE":
            return (
                self._graph.employee_profile(question, allowed_dossier_ids),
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

    def _select_intent(
        self,
        question: str,
        contextual_question: str | None = None,
    ) -> GraphIntent:
        """Combine les règles rapides et Qwen sans autoriser de Cypher libre."""
        intent = route_intent(question)
        contextual = contextual_question or question
        if contextual != question:
            contextual_intent = route_intent(contextual)
            if contextual_intent != "SEMANTIC_CONTENT":
                return contextual_intent
        normalized = normalize_question(contextual)
        explicit_document_search = any(
            verb in normalized
            for verb in (
                "retrouve",
                "trouve",
                "recherche",
                "cherche",
                "montre moi",
                "affiche",
            )
        ) and any(
            document_kind in normalized
            for document_kind in (
                "contrat",
                "cdi",
                "cdd",
                "attestation",
                "avertissement",
                "blame",
                "mise a pied",
                "suspension",
                "decision",
                "bulletin de paie",
            )
        )
        if explicit_document_search:
            return "SEMANTIC_CONTENT"
        ambiguous_follow_up = (
            contextual != question
            and intent in {"SEMANTIC_CONTENT", "TYPE_OR_SERVICE"}
        )
        if (
            intent != "SEMANTIC_CONTENT"
            and not ambiguous_follow_up
        ) or not self._ollama.is_available():
            return intent
        try:
            return self._ollama.classify_intent(contextual)
        except (AttributeError, RuntimeError):
            return intent

    @staticmethod
    def _with_conversation_context(request: GraphRagRequest) -> str:
        normalized = f" {normalize_question(request.question)} "
        follow_up_markers = (
            " lui ",
            " elle ",
            " cet employe ",
            " cette personne ",
            " ce dossier ",
            " son dossier ",
            " ses documents ",
            " son poste ",
            " sa fonction ",
            " son service ",
            " son site ",
            " lesquels ",
            " lesquelles ",
            " et pour ",
            " et lui ",
            " et elle ",
        )
        short_answer = len(normalize_question(request.question).split()) <= 6
        last_assistant = next(
            (
                message.content
                for message in reversed(request.history)
                if message.role == "assistant"
            ),
            "",
        )
        answering_clarification = short_answer and any(
            marker in normalize_question(last_assistant)
            for marker in (
                "nom complet",
                "matricule",
                "quel employe",
                "quelle personne",
                "quel type de document",
                "quelle periode",
            )
        )
        if not any(marker in normalized for marker in follow_up_markers) and not answering_clarification:
            return request.question
        previous_user_questions = [
            message.content
            for message in request.history
            if message.role == "user"
        ][-2:]
        if not previous_user_questions:
            return request.question
        return "\n".join([*previous_user_questions, last_assistant, request.question])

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
        employee = None
        resolver = getattr(self._graph, "resolve_employee", None)
        if callable(resolver):
            try:
                employee = resolver(question, allowed_dossier_ids)
            except Exception:
                employee = None
        document_type = self._document_type_filter(question)
        raw_results = self._search_engine.search(
            question,
            top_k=50 if allowed_dossier_ids is not None else 8,
            min_score=0.0,
            document_type=document_type,
            employee_id=(employee or {}).get("matricule"),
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
            facts={
                "semantic_matches": results,
                "resolved_employee": employee,
                "document_type_filter": document_type,
            },
            sources=sources,
        )

    @staticmethod
    def _document_type_filter(question: str) -> str | None:
        normalized = normalize_question(question)
        mappings = (
            (("contrat", " cdi ", " cdd "), "CONTRAT"),
            (("bulletin de paie", "fiche de paie"), "BULLETIN_PAIE"),
            ((
                "avertissement",
                "blame",
                "mise a pied",
                "suspension",
                "disciplinaire",
                "questionnaire disciplinaire",
            ), "DISCIPLINAIRE"),
            (("attestation", "piece administrative"), "PIECE_ADMIN"),
            (("evaluation annuelle",), "EVALUATION"),
        )
        padded = f" {normalized} "
        for keywords, code in mappings:
            if any(keyword in padded for keyword in keywords):
                return code
        return None

    @staticmethod
    def _clarification(
        intent: GraphIntent,
        facts: dict[str, Any],
        sources: list[GraphRagSource],
    ) -> tuple[bool, str | None]:
        employee_intents = {
            "EMPLOYEE_PROFILE",
            "MISSING_DOCUMENTS",
            "EMPLOYEE_DOCUMENTS",
        }
        if intent in employee_intents and not facts.get("employee_found"):
            return (
                True,
                "De quel employé parlez-vous ? Indiquez son nom complet ou son matricule.",
            )
        if intent in {"SEMANTIC_CONTENT", "RETURN_TO_WORK", "TYPE_OR_SERVICE"} and not sources:
            return (
                True,
                "Pouvez-vous préciser l’employé, le type de document ou la période recherchée ?",
            )
        return False, None

    @staticmethod
    def _conversation_answer(
        question: str,
        history: list[ConversationMessage],
    ) -> str:
        normalized = normalize_question(question)
        if "merci" in normalized:
            return (
                "Avec plaisir. Souhaitez-vous continuer sur ce dossier ou "
                "effectuer une nouvelle recherche ?"
            )
        if normalized in {"ok", "d accord", "compris", "tres bien", "parfait"}:
            return (
                "Très bien. Vous pouvez poursuivre avec une autre question, "
                "ou me demander d'examiner un employé, un dossier ou un document."
            )
        if normalized in {"oui", "non"} and history:
            return (
                "D'accord. Pour que je poursuive correctement, précisez en une "
                "phrase l'action ou l'information que vous souhaitez."
            )
        if any(
            expression in normalized
            for expression in (
                "que peux tu faire",
                "comment peux tu m aider",
                "aide moi",
                "tes fonctionnalites",
                "peu tu m aider",
            )
        ):
            return (
                "Je peux compter et explorer les employés, vérifier les pièces "
                "manquantes, retrouver un document par son sens, expliquer son "
                "contenu et répondre sur la GED, ADWYA ou Kilani Groupe. Dites-moi "
                "simplement votre objectif ; s'il manque une précision, je vous la demanderai."
            )
        return (
            "Bonjour ! Que souhaitez-vous faire : rechercher un document, "
            "explorer les dossiers RH ou poser une question sur la GED ?"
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
        if intent == "DOCUMENT_COUNT":
            count = facts.get("document_count", 0)
            dossiers = facts.get("dossier_count", 0)
            return (
                f"Le périmètre autorisé contient {count} document(s) approuvé(s) "
                f"réparti(s) dans {dossiers} dossier(s). [S1]"
            )
        if intent == "EMPLOYEE_DOCUMENT_RANKING":
            employees = facts.get("employees", [])
            mode = facts.get("ranking_mode", "MOST")
            if not employees:
                return "Aucun employé ne correspond à ce critère dans votre périmètre."
            details = ", ".join(
                f"{employee['employee_name']} ({employee['matricule']}) : "
                f"{int(employee['document_count'])} document(s)"
                for employee in employees[:10]
            )
            introductions = {
                "MOST": "Le plus grand nombre de documents est détenu par",
                "LEAST": "Le plus petit nombre de documents est détenu par",
                "ZERO": "Les employés sans document sont",
                "TOP": "Le classement des employés par nombre de documents est",
            }
            return f"{introductions.get(mode, introductions['MOST'])} {details}. [S1]"
        if intent == "EMPLOYEE_PROFILE":
            if not facts.get("employee_found"):
                return (
                    "Je n'ai pas identifié l'employé concerné."
                )
            employee = facts["employee"]
            requested_fields = facts.get("requested_fields") or []
            labels = {
                "job_title": ("occupe le poste", "fonction non renseignée"),
                "service": ("travaille dans le service", "service non renseigné"),
                "site": ("travaille sur le site", "site non renseigné"),
                "company": ("appartient à la société", "société non renseignée"),
            }
            if requested_fields:
                details = ", ".join(
                    f"{labels[field][0]} "
                    f"{employee.get(field) or labels[field][1]}"
                    for field in requested_fields
                )
                return (
                    f"{employee['employee_name']} ({employee['matricule']}) "
                    f"{details}. [S1]"
                )
            return (
                f"{employee['employee_name']} ({employee['matricule']}) travaille "
                f"comme {employee.get('job_title') or 'fonction non renseignée'}, "
                f"dans le service {employee.get('service') or 'non renseigné'}, "
                f"sur le site {employee.get('site') or 'non renseigné'}, pour "
                f"{employee.get('company') or 'une société non renseignée'}. [S1]"
            )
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
                    "Je n'ai pas identifié l'employé concerné."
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
            return (
                "Je n'ai pas trouvé de résultat suffisamment fiable dans les "
                "documents auxquels vous avez accès."
            )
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
            "DOCUMENT_COUNT",
            "EMPLOYEE_DOCUMENT_RANKING",
            "EMPLOYEE_PROFILE",
            "MISSING_DOCUMENTS",
            "EMPLOYEE_DOCUMENTS",
            "RETURN_TO_WORK",
        }:
            return "HIGH"
        return "MEDIUM"

    @staticmethod
    def _suggestions(intent: GraphIntent, facts: dict[str, Any]) -> list[str]:
        if intent == "CONVERSATION":
            return [
                "Quels documents manquent à l'employé 0074 ?",
                "Retrouve le contrat CDI de l'employé 0009",
                "À quoi sert une GED ?",
            ]
        if intent in {
            "EMPLOYEE_PROFILE",
            "MISSING_DOCUMENTS",
            "EMPLOYEE_DOCUMENTS",
        } and not facts.get("employee_found"):
            return [
                "Je parle de l'employé 0074",
                "Je parle de Mariem Abbassi",
            ]
        if intent in {"SEMANTIC_CONTENT", "RETURN_TO_WORK", "TYPE_OR_SERVICE"}:
            matches = (
                facts.get("semantic_matches")
                or facts.get("return_to_work_cases")
                or facts.get("matches")
                or []
            )
            if not matches:
                return [
                    "Retrouve le contrat CDI de l'employé 0009",
                    "Trouve les documents disciplinaires du service PM",
                ]
        if intent == "EMPLOYEE_COUNT":
            return [
                "Combien d'employés travaillent dans le service PM ?",
                "Quels documents manquent à l'employé 0074 ?",
            ]
        if intent == "DOCUMENT_COUNT":
            return [
                "Quel employé possède le plus de documents ?",
                "Quels employés n'ont encore aucun document ?",
            ]
        if intent == "EMPLOYEE_DOCUMENT_RANKING":
            return [
                "Combien de documents approuvés avons-nous ?",
                "Quels employés n'ont aucun document ?",
                "Quel employé possède le moins de documents ?",
            ]
        if intent == "EMPLOYEE_PROFILE":
            employee = facts.get("employee") or {}
            matricule = employee.get("matricule", "0074")
            return [
                f"Quels documents sont associés à l'employé {matricule} ?",
                f"Quels documents manquent à l'employé {matricule} ?",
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
