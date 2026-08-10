"""Lecture en lecture seule des données destinées au graphe Neo4j."""

from __future__ import annotations

from datetime import date, datetime
from decimal import Decimal
from typing import Any

from sqlalchemy import Engine, text

from ai_pipeline.search.database import get_database_engine

from .schemas import GraphRow, GraphSnapshot


EMPLOYEES_SQL = """
    SELECT
        id AS postgres_id,
        matricule,
        nom,
        prenom,
        fonction,
        site,
        service,
        statut,
        etat,
        societe,
        date_recrutement
    FROM employes
    ORDER BY id
"""

DOSSIERS_SQL = """
    SELECT
        id AS postgres_id,
        matricule,
        nom_employe,
        prenom_employe,
        departement,
        poste,
        date_embauche,
        statut
    FROM dossiers
    ORDER BY id
"""

DOCUMENT_TYPES_SQL = """
    SELECT
        id AS postgres_id,
        code,
        libelle,
        description,
        duree_archivage_mois,
        actif,
        obligatoire_dossier
    FROM types_document
    ORDER BY id
"""

APPROVED_DOCUMENTS_SQL = """
    SELECT
        id AS postgres_id,
        dossier_id,
        type_document_id,
        nom_fichier,
        format,
        taille_octets,
        statut_traitement,
        statut_validation,
        mode_import,
        version,
        date_traitement,
        date_validation,
        date_numerisation,
        date_maj
    FROM documents
    WHERE statut_validation = 'APPROUVE'
    ORDER BY id
"""

APPROVED_CHUNKS_SQL = """
    SELECT
        chunk.id AS postgres_id,
        chunk.document_id,
        chunk.document_version,
        chunk.chunk_index,
        chunk.start_position,
        chunk.end_position,
        chunk.modele_embedding,
        chunk.contenu_hash,
        chunk.date_creation,
        chunk.date_maj
    FROM document_chunks chunk
    JOIN documents document ON document.id = chunk.document_id
    WHERE document.statut_validation = 'APPROUVE'
    ORDER BY chunk.document_id, chunk.chunk_index
"""


def normalize_matricule(value: Any) -> str:
    normalized = str(value or "").strip().upper()
    if normalized.isdigit():
        return normalized.zfill(4)
    return normalized


def _serialize_value(value: Any) -> Any:
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    if isinstance(value, Decimal):
        return float(value)
    return value


def _serialize_row(row: Any) -> GraphRow:
    serialized = {
        key: _serialize_value(value)
        for key, value in row._mapping.items()
    }
    if "matricule" in serialized:
        serialized["matricule"] = normalize_matricule(
            serialized["matricule"]
        )
    return serialized


class PostgresGraphReader:
    def __init__(self, engine: Engine | None = None) -> None:
        self._engine = engine or get_database_engine()

    def read_snapshot(self) -> GraphSnapshot:
        with self._engine.connect() as connection:
            return GraphSnapshot(
                employees=self._read(connection, EMPLOYEES_SQL),
                dossiers=self._read(connection, DOSSIERS_SQL),
                document_types=self._read(
                    connection,
                    DOCUMENT_TYPES_SQL,
                ),
                documents=self._read(
                    connection,
                    APPROVED_DOCUMENTS_SQL,
                ),
                chunks=self._read(connection, APPROVED_CHUNKS_SQL),
            )

    @staticmethod
    def _read(connection: Any, query: str) -> list[GraphRow]:
        return [
            _serialize_row(row)
            for row in connection.execute(text(query))
        ]
