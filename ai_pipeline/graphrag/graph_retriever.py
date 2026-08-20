"""Requêtes Cypher contrôlées utilisées par l'assistant GraphRAG."""

from __future__ import annotations

import re
from dataclasses import dataclass, field
from typing import Any

from rapidfuzz import fuzz

from ai_pipeline.graph import Neo4jClient, Neo4jSettings

from .intent_router import normalize_question
from .schemas import GraphRagSource


EMPLOYEES_QUERY = """
MATCH (employee:Employee)-[:HAS_DOSSIER]->(dossier:Dossier)
WHERE $allowed IS NULL OR dossier.postgresId IN $allowed
RETURN employee.postgresId AS employee_id,
       employee.matricule AS matricule,
       employee.fullName AS employee_name,
       employee.service AS service,
       employee.jobTitle AS job_title,
       employee.site AS site,
       employee.company AS company,
       dossier.postgresId AS dossier_id
"""

MISSING_DOCUMENTS_QUERY = """
MATCH (dossier:Dossier {postgresId: $dossier_id})
MATCH (required:DocumentType {requiredInFolder: true})
OPTIONAL MATCH (dossier)-[:CONTAINS]->(document:Document)
               -[:CLASSIFIED_AS]->(required)
WITH required, [item IN collect(document) WHERE item IS NOT NULL] AS documents
RETURN required.postgresId AS type_id,
       required.code AS code,
       required.label AS label,
       size(documents) AS approved_count,
       [item IN documents | {
           document_id: item.postgresId,
           file_name: item.fileName
       }] AS documents
ORDER BY required.label
"""

EMPLOYEE_DOCUMENTS_QUERY = """
MATCH (dossier:Dossier {postgresId: $dossier_id})-[:CONTAINS]->
      (document:Document)-[:CLASSIFIED_AS]->(type:DocumentType)
RETURN document.postgresId AS document_id,
       document.fileName AS file_name,
       document.version AS version,
       document.validatedAt AS validated_at,
       type.code AS type_code,
       type.label AS type_label
ORDER BY document.validatedAt DESC, document.fileName
LIMIT 50
"""

TYPE_SERVICE_QUERY = """
MATCH (employee:Employee)-[:HAS_DOSSIER]->(dossier:Dossier)
      -[:CONTAINS]->(document:Document)-[:CLASSIFIED_AS]->(type:DocumentType)
WHERE ($allowed IS NULL OR dossier.postgresId IN $allowed)
  AND (
      toLower($question) CONTAINS toLower(coalesce(employee.service, '__none__'))
      OR toLower($question) CONTAINS toLower(type.label)
      OR toLower($question) CONTAINS toLower(type.code)
  )
RETURN employee.fullName AS employee_name,
       employee.matricule AS matricule,
       employee.service AS service,
       dossier.postgresId AS dossier_id,
       document.postgresId AS document_id,
       document.fileName AS file_name,
       type.code AS type_code,
       type.label AS type_label
ORDER BY employee.fullName, type.label
LIMIT 50
"""

EMPLOYEE_COUNT_QUERY = """
MATCH (employee:Employee)-[:HAS_DOSSIER]->(dossier:Dossier)
WHERE $allowed IS NULL OR dossier.postgresId IN $allowed
RETURN employee.postgresId AS employee_id,
       employee.matricule AS matricule,
       employee.fullName AS employee_name,
       employee.service AS service,
       employee.company AS company,
       dossier.postgresId AS dossier_id
"""

DOCUMENT_STATS_QUERY = """
MATCH (employee:Employee)-[:HAS_DOSSIER]->(dossier:Dossier)
WHERE $allowed IS NULL OR dossier.postgresId IN $allowed
OPTIONAL MATCH (dossier)-[:CONTAINS]->(document:Document)
RETURN employee.postgresId AS employee_id,
       employee.matricule AS matricule,
       employee.fullName AS employee_name,
       employee.service AS service,
       dossier.postgresId AS dossier_id,
       count(DISTINCT document) AS document_count
ORDER BY document_count DESC, employee.fullName
"""

DOCUMENT_COUNT_QUERY = """
MATCH (employee:Employee)-[:HAS_DOSSIER]->(dossier:Dossier)
WHERE $allowed IS NULL OR dossier.postgresId IN $allowed
OPTIONAL MATCH (dossier)-[:CONTAINS]->(document:Document)
RETURN count(DISTINCT document) AS document_count,
       count(DISTINCT dossier) AS dossier_count,
       count(DISTINCT employee) AS employee_count
"""


@dataclass(slots=True)
class RetrievedContext:
    facts: dict[str, Any] = field(default_factory=dict)
    sources: list[GraphRagSource] = field(default_factory=list)


class GraphRetriever:
    def __init__(self, settings: Neo4jSettings | None = None) -> None:
        self._settings = settings

    def _client(self) -> Neo4jClient:
        settings = self._settings or Neo4jSettings.from_environment()
        return Neo4jClient(settings)

    def available(self) -> bool:
        try:
            with self._client() as client:
                client.verify_connectivity()
            return True
        except Exception:
            return False

    def resolve_employee(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> dict[str, Any] | None:
        """Expose la résolution contrôlée pour filtrer une recherche sémantique."""
        return self._resolve_employee(question, allowed_dossier_ids)

    def missing_documents(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        employee = self._resolve_employee(question, allowed_dossier_ids)
        if employee is None:
            return RetrievedContext(facts={"employee_found": False})
        with self._client() as client:
            requirements = client.read(
                MISSING_DOCUMENTS_QUERY,
                {"dossier_id": employee["dossier_id"]},
            )
        missing = [item for item in requirements if item["approved_count"] == 0]
        present = [item for item in requirements if item["approved_count"] > 0]
        sources = [self._dossier_source(employee)]
        sources.extend(
            GraphRagSource(
                source_id=f"P{index}",
                source_type="POLICY",
                label=f"Type obligatoire : {item['label']}",
                dossier_id=employee["dossier_id"],
                employee_name=employee["employee_name"],
                matricule=employee["matricule"],
            )
            for index, item in enumerate(requirements, start=1)
        )
        return RetrievedContext(
            facts={
                "employee_found": True,
                "employee": employee,
                "missing": missing,
                "present": present,
                "required_count": len(requirements),
            },
            sources=sources,
        )

    def employee_documents(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        employee = self._resolve_employee(question, allowed_dossier_ids)
        if employee is None:
            return RetrievedContext(facts={"employee_found": False})
        with self._client() as client:
            documents = client.read(
                EMPLOYEE_DOCUMENTS_QUERY,
                {"dossier_id": employee["dossier_id"]},
            )
        sources = [self._dossier_source(employee)] + [
            self._document_source(document, employee)
            for document in documents
        ]
        return RetrievedContext(
            facts={
                "employee_found": True,
                "employee": employee,
                "documents": documents,
            },
            sources=sources,
        )

    def by_type_or_service(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        with self._client() as client:
            rows = client.read(
                TYPE_SERVICE_QUERY,
                {"question": question, "allowed": allowed_dossier_ids},
            )
        sources = [
            GraphRagSource(
                source_id=f"S{index}",
                source_type="DOCUMENT",
                label=row["file_name"],
                document_id=row["document_id"],
                dossier_id=row["dossier_id"],
                employee_name=row["employee_name"],
                matricule=row["matricule"],
            )
            for index, row in enumerate(rows, start=1)
        ]
        return RetrievedContext(facts={"matches": rows}, sources=sources)

    def employee_count(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        with self._client() as client:
            employees = client.read(
                EMPLOYEE_COUNT_QUERY,
                {"allowed": allowed_dossier_ids},
            )
        normalized = normalize_question(question)
        services = sorted(
            {
                str(employee.get("service") or "").strip()
                for employee in employees
                if employee.get("service")
            },
            key=len,
            reverse=True,
        )
        selected_service = next(
            (
                service
                for service in services
                if self._contains_token(
                    normalized,
                    normalize_question(service),
                )
            ),
            None,
        )
        filtered = employees
        if selected_service:
            filtered = [
                employee
                for employee in employees
                if employee.get("service") == selected_service
            ]
        scope = (
            f"service {selected_service}"
            if selected_service
            else "périmètre autorisé"
        )
        return RetrievedContext(
            facts={
                "employee_count": len(filtered),
                "scope": scope,
                "service": selected_service,
            },
            sources=[
                GraphRagSource(
                    source_id="G1",
                    source_type="GRAPH",
                    label=f"Employés du {scope}",
                    excerpt=(
                        f"Neo4j contient {len(filtered)} employé(s) distinct(s) "
                        f"dans le {scope}."
                    ),
                )
            ],
        )

    def document_count(
        self,
        _question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        with self._client() as client:
            rows = client.read(
                DOCUMENT_COUNT_QUERY,
                {"allowed": allowed_dossier_ids},
            )
        counts = rows[0] if rows else {
            "document_count": 0,
            "dossier_count": 0,
            "employee_count": 0,
        }
        document_count = int(counts.get("document_count") or 0)
        dossier_count = int(counts.get("dossier_count") or 0)
        return RetrievedContext(
            facts={
                "document_count": document_count,
                "dossier_count": dossier_count,
                "employee_count": int(counts.get("employee_count") or 0),
            },
            sources=[
                GraphRagSource(
                    source_id="G1",
                    source_type="GRAPH",
                    label="Documents du périmètre autorisé",
                    excerpt=(
                        f"Neo4j contient {document_count} document(s) approuvé(s) "
                        f"dans {dossier_count} dossier(s) autorisé(s)."
                    ),
                )
            ],
        )

    def employee_document_ranking(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        with self._client() as client:
            rows = client.read(
                DOCUMENT_STATS_QUERY,
                {"allowed": allowed_dossier_ids},
            )
        normalized = normalize_question(question)
        top_match = re.search(r"\btop\s+(\d{1,2})\b", normalized)
        if "sans document" in normalized or "aucun document" in normalized:
            mode = "ZERO"
            selected = [row for row in rows if int(row["document_count"]) == 0]
        elif top_match:
            mode = "TOP"
            limit = min(max(int(top_match.group(1)), 1), 20)
            selected = rows[:limit]
        elif "moins" in normalized:
            mode = "LEAST"
            minimum = min((int(row["document_count"]) for row in rows), default=0)
            selected = [row for row in rows if int(row["document_count"]) == minimum]
        else:
            mode = "MOST"
            maximum = max((int(row["document_count"]) for row in rows), default=0)
            selected = [row for row in rows if int(row["document_count"]) == maximum]
        sources = [
            GraphRagSource(
                source_id=f"G{index}",
                source_type="GRAPH",
                label=row["employee_name"],
                dossier_id=row["dossier_id"],
                employee_name=row["employee_name"],
                matricule=row["matricule"],
                excerpt=(
                    f"Après comparaison de {len(rows)} employé(s) autorisé(s), "
                    f"{row['employee_name']} ({row['matricule']}) possède "
                    f"{int(row['document_count'])} document(s) approuvé(s) "
                    f"pour le critère {mode}."
                ),
            )
            for index, row in enumerate(selected[:12], start=1)
        ]
        return RetrievedContext(
            facts={
                "ranking_mode": mode,
                "employees": selected,
                "total_employees": len(rows),
                "ranking_computed_on_full_scope": True,
            },
            sources=sources,
        )

    def employee_profile(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> RetrievedContext:
        employee = self._resolve_employee(question, allowed_dossier_ids)
        if employee is None:
            return RetrievedContext(facts={"employee_found": False})
        normalized = normalize_question(question)
        field_keywords = {
            "job_title": ("poste", "fonction", "metier"),
            "service": ("service", "departement", "affectation"),
            "site": ("site", "lieu", "ou travaille"),
            "company": ("societe", "entreprise", "filiale"),
        }
        requested_fields = [
            field
            for field, keywords in field_keywords.items()
            if any(keyword in normalized for keyword in keywords)
        ]
        return RetrievedContext(
            facts={
                "employee_found": True,
                "employee": employee,
                "requested_fields": requested_fields,
            },
            sources=[self._dossier_source(employee)],
        )

    def _resolve_employee(
        self,
        question: str,
        allowed_dossier_ids: list[int] | None,
    ) -> dict[str, Any] | None:
        with self._client() as client:
            employees = client.read(
                EMPLOYEES_QUERY,
                {"allowed": allowed_dossier_ids},
            )
        normalized_question = normalize_question(question)
        candidates: list[tuple[int, dict[str, Any]]] = []
        for employee in employees:
            matricule = normalize_question(employee.get("matricule") or "")
            name = normalize_question(employee.get("employee_name") or "")
            name_parts = name.split()
            reversed_name = " ".join(reversed(name_parts))
            score = 0
            if matricule and self._contains_token(normalized_question, matricule):
                score = 1000
            elif name and name in normalized_question:
                score = 800 + len(name)
            elif reversed_name and reversed_name in normalized_question:
                score = 800 + len(reversed_name)
            elif name:
                fuzzy_score = int(fuzz.partial_ratio(name, normalized_question))
                recognizable_parts = [part for part in name_parts if len(part) >= 4]
                if fuzzy_score >= 88 and any(
                    fuzz.partial_ratio(part, normalized_question) >= 90
                    for part in recognizable_parts
                ):
                    score = 500 + fuzzy_score
            if score:
                candidates.append((score, employee))
        if not candidates:
            return None
        candidates.sort(key=lambda item: item[0], reverse=True)
        return candidates[0][1]

    @staticmethod
    def _contains_token(text: str, token: str) -> bool:
        return f" {token} " in f" {text} "

    @staticmethod
    def _dossier_source(employee: dict[str, Any]) -> GraphRagSource:
        return GraphRagSource(
            source_id="S1",
            source_type="DOSSIER",
            label=f"Dossier {employee['matricule']}",
            dossier_id=employee["dossier_id"],
            employee_name=employee["employee_name"],
            matricule=employee["matricule"],
        )

    @staticmethod
    def _document_source(
        document: dict[str, Any],
        employee: dict[str, Any],
    ) -> GraphRagSource:
        return GraphRagSource(
            source_id=f"D{document['document_id']}",
            source_type="DOCUMENT",
            label=document["file_name"],
            document_id=document["document_id"],
            dossier_id=employee["dossier_id"],
            employee_name=employee["employee_name"],
            matricule=employee["matricule"],
        )
