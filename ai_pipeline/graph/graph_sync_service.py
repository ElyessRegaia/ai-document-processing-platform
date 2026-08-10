"""Projection idempotente d'un instantané PostgreSQL vers Neo4j."""

from __future__ import annotations

from collections.abc import Iterator, Sequence

from .neo4j_client import Neo4jClient
from .schemas import GraphRow, GraphSnapshot, GraphSyncReport


EMPLOYEES_QUERY = """
UNWIND $rows AS row
MERGE (employee:AdwyaGraph:Employee {postgresId: row.postgres_id})
SET employee.matricule = row.matricule,
    employee.lastName = row.nom,
    employee.firstName = row.prenom,
    employee.fullName = trim(coalesce(row.prenom, '') + ' ' + row.nom),
    employee.jobTitle = row.fonction,
    employee.site = row.site,
    employee.service = row.service,
    employee.status = row.statut,
    employee.state = row.etat,
    employee.company = row.societe,
    employee.recruitmentDate = CASE
        WHEN row.date_recrutement IS NULL THEN null
        ELSE date(row.date_recrutement)
    END,
    employee.syncedAt = datetime()
"""

DOSSIERS_QUERY = """
UNWIND $rows AS row
MERGE (dossier:AdwyaGraph:Dossier {postgresId: row.postgres_id})
SET dossier.matricule = row.matricule,
    dossier.employeeLastName = row.nom_employe,
    dossier.employeeFirstName = row.prenom_employe,
    dossier.department = row.departement,
    dossier.position = row.poste,
    dossier.hireDate = CASE
        WHEN row.date_embauche IS NULL THEN null
        ELSE date(row.date_embauche)
    END,
    dossier.status = row.statut,
    dossier.syncedAt = datetime()
WITH dossier, row
OPTIONAL MATCH (:Employee)-[oldRelationship:HAS_DOSSIER]->(dossier)
DELETE oldRelationship
WITH dossier, row
MATCH (employee:Employee {matricule: row.matricule})
MERGE (employee)-[:HAS_DOSSIER]->(dossier)
"""

DOCUMENT_TYPES_QUERY = """
UNWIND $rows AS row
MERGE (documentType:AdwyaGraph:DocumentType {postgresId: row.postgres_id})
SET documentType.code = row.code,
    documentType.label = row.libelle,
    documentType.description = row.description,
    documentType.retentionMonths = row.duree_archivage_mois,
    documentType.active = row.actif,
    documentType.requiredInFolder = row.obligatoire_dossier,
    documentType.syncedAt = datetime()
"""

DOCUMENTS_QUERY = """
UNWIND $rows AS row
MERGE (document:AdwyaGraph:Document {postgresId: row.postgres_id})
SET document.fileName = row.nom_fichier,
    document.format = row.format,
    document.sizeBytes = row.taille_octets,
    document.processingStatus = row.statut_traitement,
    document.validationStatus = row.statut_validation,
    document.importMode = row.mode_import,
    document.version = row.version,
    document.processedAt = CASE
        WHEN row.date_traitement IS NULL THEN null
        ELSE localdatetime(row.date_traitement)
    END,
    document.validatedAt = CASE
        WHEN row.date_validation IS NULL THEN null
        ELSE localdatetime(row.date_validation)
    END,
    document.digitizedAt = CASE
        WHEN row.date_numerisation IS NULL THEN null
        ELSE localdatetime(row.date_numerisation)
    END,
    document.updatedAt = CASE
        WHEN row.date_maj IS NULL THEN null
        ELSE localdatetime(row.date_maj)
    END,
    document.syncedAt = datetime()
WITH document, row
OPTIONAL MATCH (:Dossier)-[oldContainer:CONTAINS]->(document)
DELETE oldContainer
WITH document, row
OPTIONAL MATCH (document)-[oldClassification:CLASSIFIED_AS]->(:DocumentType)
DELETE oldClassification
WITH document, row
MATCH (dossier:Dossier {postgresId: row.dossier_id})
MATCH (documentType:DocumentType {postgresId: row.type_document_id})
MERGE (dossier)-[:CONTAINS]->(document)
MERGE (document)-[:CLASSIFIED_AS]->(documentType)
"""

CHUNKS_QUERY = """
UNWIND $rows AS row
MERGE (chunk:AdwyaGraph:Chunk {postgresId: row.postgres_id})
SET chunk.documentVersion = row.document_version,
    chunk.chunkIndex = row.chunk_index,
    chunk.startPosition = row.start_position,
    chunk.endPosition = row.end_position,
    chunk.embeddingModel = row.modele_embedding,
    chunk.contentHash = row.contenu_hash,
    chunk.createdAt = CASE
        WHEN row.date_creation IS NULL THEN null
        ELSE localdatetime(row.date_creation)
    END,
    chunk.updatedAt = CASE
        WHEN row.date_maj IS NULL THEN null
        ELSE localdatetime(row.date_maj)
    END,
    chunk.syncedAt = datetime()
WITH chunk, row
OPTIONAL MATCH (:Document)-[oldRelationship:HAS_CHUNK]->(chunk)
DELETE oldRelationship
WITH chunk, row
MATCH (document:Document {postgresId: row.document_id})
MERGE (document)-[:HAS_CHUNK]->(chunk)
"""

STALE_CHUNKS_QUERY = """
MATCH (node:AdwyaGraph:Chunk)
WHERE NOT node.postgresId IN $ids
DETACH DELETE node
"""

STALE_DOCUMENTS_QUERY = """
MATCH (node:AdwyaGraph:Document)
WHERE NOT node.postgresId IN $ids
DETACH DELETE node
"""

STALE_DOCUMENT_TYPES_QUERY = """
MATCH (node:AdwyaGraph:DocumentType)
WHERE NOT node.postgresId IN $ids
DETACH DELETE node
"""

STALE_DOSSIERS_QUERY = """
MATCH (node:AdwyaGraph:Dossier)
WHERE NOT node.postgresId IN $ids
DETACH DELETE node
"""

STALE_EMPLOYEES_QUERY = """
MATCH (node:AdwyaGraph:Employee)
WHERE NOT node.postgresId IN $ids
DETACH DELETE node
"""


def _batches(
    rows: Sequence[GraphRow],
    batch_size: int,
) -> Iterator[list[GraphRow]]:
    for start in range(0, len(rows), batch_size):
        yield list(rows[start : start + batch_size])


class GraphSyncService:
    def __init__(
        self,
        client: Neo4jClient,
        batch_size: int = 250,
    ) -> None:
        if batch_size < 1:
            raise ValueError("batch_size doit être supérieur à zéro.")
        self._client = client
        self._batch_size = batch_size

    def synchronize(self, snapshot: GraphSnapshot) -> GraphSyncReport:
        self._write_batches(EMPLOYEES_QUERY, snapshot.employees)
        self._write_batches(DOSSIERS_QUERY, snapshot.dossiers)
        self._write_batches(
            DOCUMENT_TYPES_QUERY,
            snapshot.document_types,
        )
        self._write_batches(DOCUMENTS_QUERY, snapshot.documents)
        self._write_batches(CHUNKS_QUERY, snapshot.chunks)
        self._delete_stale_nodes(snapshot)

        return GraphSyncReport(
            employees=len(snapshot.employees),
            dossiers=len(snapshot.dossiers),
            document_types=len(snapshot.document_types),
            documents=len(snapshot.documents),
            chunks=len(snapshot.chunks),
        )

    def _write_batches(
        self,
        query: str,
        rows: Sequence[GraphRow],
    ) -> None:
        for batch in _batches(rows, self._batch_size):
            self._client.write(query, {"rows": batch})

    def _delete_stale_nodes(self, snapshot: GraphSnapshot) -> None:
        cleanup_steps = (
            (STALE_CHUNKS_QUERY, snapshot.chunks),
            (STALE_DOCUMENTS_QUERY, snapshot.documents),
            (STALE_DOCUMENT_TYPES_QUERY, snapshot.document_types),
            (STALE_DOSSIERS_QUERY, snapshot.dossiers),
            (STALE_EMPLOYEES_QUERY, snapshot.employees),
        )
        for query, rows in cleanup_steps:
            self._client.write(
                query,
                {"ids": [row["postgres_id"] for row in rows]},
            )
