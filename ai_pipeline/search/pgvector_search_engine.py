"""Moteur de recherche sémantique persistant dans PostgreSQL/pgvector."""

import hashlib
import os
import re
import unicodedata
from collections.abc import Callable, Sequence
from typing import Any

import numpy as np
from sqlalchemy import Engine, text
from sqlalchemy.exc import SQLAlchemyError

from ai_pipeline.search.chunker import chunk_text
from ai_pipeline.search.database import get_database_engine
from ai_pipeline.search.embedding_service import (
    DEFAULT_MODEL_NAME,
    embed_passages,
    embed_query,
    resolve_model_source,
)


EMBEDDING_DIMENSION = 384
DEFAULT_MIN_RELEVANCE = 0.82
DEFAULT_RELATIVE_SCORE_MARGIN = 0.03

FRENCH_STOP_WORDS = {
    "a", "au", "aux", "avec", "ce", "ces", "dans", "de", "des",
    "du", "elle", "en", "et", "est", "il", "la", "le", "les",
    "leur", "leurs", "ou", "par", "pour", "que", "qui", "sa",
    "se", "ses", "son", "sur", "un", "une", "trouver", "cherche",
    "recherche", "document", "documents", "dossier", "dossiers",
}


class SearchIndexError(RuntimeError):
    """Signale une erreur de schéma, d'indexation ou de recherche pgvector."""


class PgVectorSearchEngine:
    """Indexe et recherche les passages dans public.document_chunks."""

    def __init__(
        self,
        engine: Engine | None = None,
        *,
        query_embedder: Callable[[str], np.ndarray] = embed_query,
        passage_embedder: Callable[[Sequence[str]], np.ndarray] = embed_passages,
        chunk_size: int | None = None,
        overlap: int | None = None,
        verify_schema: bool = True,
    ) -> None:
        self._engine = engine or get_database_engine()
        self._query_embedder = query_embedder
        self._passage_embedder = passage_embedder
        self.chunk_size = chunk_size or int(
            os.getenv("SEARCH_CHUNK_SIZE", "1000")
        )
        self.overlap = overlap if overlap is not None else int(
            os.getenv("SEARCH_CHUNK_OVERLAP", "150")
        )
        self.model_name = os.getenv(
            "EMBEDDING_MODEL_NAME",
            DEFAULT_MODEL_NAME,
        )
        self._pgvector_version: str | None = None
        if verify_schema:
            self._verify_schema()

    def _verify_schema(self) -> None:
        statement = text(
            """
            SELECT
                (SELECT extversion FROM pg_extension WHERE extname = 'vector')
                    AS pgvector_version,
                (
                    SELECT format_type(attribute.atttypid, attribute.atttypmod)
                    FROM pg_attribute attribute
                    JOIN pg_class table_definition
                      ON table_definition.oid = attribute.attrelid
                    JOIN pg_namespace schema_definition
                      ON schema_definition.oid = table_definition.relnamespace
                    WHERE schema_definition.nspname = 'public'
                      AND table_definition.relname = 'document_chunks'
                      AND attribute.attname = 'embedding'
                      AND NOT attribute.attisdropped
                ) AS embedding_type
            """
        )
        try:
            with self._engine.connect() as connection:
                row = connection.execute(statement).mappings().one()
        except SQLAlchemyError as error:
            raise SearchIndexError(
                f"Connexion PostgreSQL/pgvector impossible : {error}"
            ) from error

        if not row["pgvector_version"]:
            raise SearchIndexError("L'extension pgvector n'est pas activée.")
        if row["embedding_type"] != f"vector({EMBEDDING_DIMENSION})":
            raise SearchIndexError(
                "La colonne document_chunks.embedding doit être de type "
                f"vector({EMBEDDING_DIMENSION})."
            )
        self._pgvector_version = str(row["pgvector_version"])

    @staticmethod
    def _normalize_matrix(embeddings: np.ndarray) -> np.ndarray:
        matrix = np.asarray(embeddings, dtype=np.float32)
        if matrix.ndim == 1:
            matrix = matrix.reshape(1, -1)
        if matrix.ndim != 2 or matrix.shape[1] != EMBEDDING_DIMENSION:
            raise SearchIndexError(
                "Le modèle doit produire des embeddings de dimension "
                f"{EMBEDDING_DIMENSION}."
            )
        norms = np.linalg.norm(matrix, axis=1, keepdims=True)
        if np.any(norms == 0):
            raise SearchIndexError(
                "Le modèle a retourné au moins un embedding nul."
            )
        return matrix / norms

    @staticmethod
    def _serialize_vector(vector: np.ndarray) -> str:
        return "[" + ",".join(f"{float(value):.9g}" for value in vector) + "]"

    @staticmethod
    def _tokens(value: str) -> set[str]:
        normalized = unicodedata.normalize("NFKD", value.casefold())
        ascii_value = "".join(
            character
            for character in normalized
            if not unicodedata.combining(character)
        )
        tokens: set[str] = set()
        for token in re.findall(r"[a-z0-9]+", ascii_value):
            if len(token) < 3 or token in FRENCH_STOP_WORDS:
                continue
            if len(token) > 4 and token.endswith(("s", "x")):
                token = token[:-1]
            tokens.add(token)
        return tokens

    def _filter_relevant_rows(
        self,
        rows: Sequence[dict[str, Any]],
        query: str,
        *,
        top_k: int,
        requested_min_score: float,
    ) -> list[dict[str, Any]]:
        """Retire les doublons et les faux positifs dus au score brut E5."""
        unique_rows: list[dict[str, Any]] = []
        seen_documents: set[tuple[Any, Any]] = set()
        for row in rows:
            duplicate_key = (
                row["dossier_id"],
                row.get("contenu_hash") or row["document_id"],
            )
            if duplicate_key in seen_documents:
                continue
            seen_documents.add(duplicate_key)
            unique_rows.append(row)

        if not unique_rows:
            return []

        minimum_relevance = float(
            os.getenv("SEARCH_MIN_RELEVANCE", str(DEFAULT_MIN_RELEVANCE))
        )
        relative_margin = float(
            os.getenv(
                "SEARCH_RELATIVE_SCORE_MARGIN",
                str(DEFAULT_RELATIVE_SCORE_MARGIN),
            )
        )
        best_score = float(unique_rows[0]["score"])
        if best_score < max(requested_min_score, minimum_relevance):
            return []

        query_tokens = self._tokens(query)
        lexical_coverages: list[float] = []
        for row in unique_rows:
            searchable_text = " ".join(
                str(value or "")
                for value in (
                    row["contenu"],
                    row["nom_fichier"],
                    row["employee_name"],
                    row["matricule"],
                    row["document_type"],
                )
            )
            candidate_tokens = self._tokens(searchable_text)
            lexical_coverages.append(
                len(query_tokens & candidate_tokens) / len(query_tokens)
                if query_tokens
                else 0.0
            )

        best_lexical_coverage = max(lexical_coverages, default=0.0)
        minimum_lexical_coverage = (
            max(
                1 / len(query_tokens),
                best_lexical_coverage * 0.6,
            )
            if query_tokens and best_lexical_coverage > 0
            else 0.0
        )
        effective_score_floor = max(
            requested_min_score,
            minimum_relevance,
            best_score - relative_margin,
        )

        relevant_rows = [
            row
            for row, lexical_coverage in zip(
                unique_rows,
                lexical_coverages,
                strict=True,
            )
            if float(row["score"]) >= effective_score_floor
            and (
                minimum_lexical_coverage == 0
                or lexical_coverage >= minimum_lexical_coverage
            )
        ]
        return relevant_rows[:top_k]

    def index_document(
        self,
        *,
        document_id: str,
        full_text: str,
        file_name: str,
        dossier_id: str | None = None,
        employee_id: str | None = None,
        employee_name: str | None = None,
        document_type: str | None = None,
        document_version: int = 1,
        metadata: dict[str, Any] | None = None,
    ) -> dict[str, int | str]:
        """Remplace atomiquement les chunks d'un document par sa version active."""
        del file_name, dossier_id, employee_id, employee_name, document_type, metadata
        try:
            numeric_document_id = int(document_id)
        except (TypeError, ValueError) as error:
            raise ValueError("document_id doit être un identifiant numérique.") from error

        chunks = chunk_text(
            full_text,
            chunk_size=self.chunk_size,
            overlap=self.overlap,
        )
        if not chunks:
            raise ValueError(
                "Le texte complet du document ne contient aucun passage."
            )

        embeddings = self._normalize_matrix(
            self._passage_embedder([chunk["text"] for chunk in chunks])
        )
        if embeddings.shape[0] != len(chunks):
            raise SearchIndexError(
                "Le modèle n'a pas retourné un embedding par passage."
            )

        delete_statement = text(
            "DELETE FROM document_chunks WHERE document_id = :document_id"
        )
        insert_statement = text(
            """
            INSERT INTO document_chunks (
                document_id,
                document_version,
                chunk_index,
                contenu,
                start_position,
                end_position,
                embedding,
                modele_embedding,
                contenu_hash,
                date_creation,
                date_maj
            ) VALUES (
                :document_id,
                :document_version,
                :chunk_index,
                :contenu,
                :start_position,
                :end_position,
                CAST(:embedding AS vector),
                :modele_embedding,
                :contenu_hash,
                CURRENT_TIMESTAMP,
                CURRENT_TIMESTAMP
            )
            """
        )
        records = [
            {
                "document_id": numeric_document_id,
                "document_version": document_version,
                "chunk_index": chunk["chunk_index"],
                "contenu": chunk["text"],
                "start_position": chunk["start_position"],
                "end_position": chunk["end_position"],
                "embedding": self._serialize_vector(embeddings[index]),
                "modele_embedding": self.model_name,
                "contenu_hash": hashlib.sha256(
                    chunk["text"].encode("utf-8")
                ).hexdigest(),
            }
            for index, chunk in enumerate(chunks)
        ]

        try:
            with self._engine.begin() as connection:
                connection.execute(delete_statement, {"document_id": numeric_document_id})
                connection.execute(insert_statement, records)
        except SQLAlchemyError as error:
            raise SearchIndexError(
                f"Impossible d'indexer le document {numeric_document_id} : {error}"
            ) from error

        stats = self.status()
        return {
            "document_id": str(numeric_document_id),
            "indexed_chunks": len(chunks),
            "total_documents": stats["total_documents"],
            "total_chunks": stats["total_chunks"],
        }

    def delete_document(self, document_id: str) -> dict[str, int | str | bool]:
        """Supprime tous les vecteurs associés à un document."""
        try:
            numeric_document_id = int(document_id)
        except (TypeError, ValueError) as error:
            raise ValueError("document_id doit être un identifiant numérique.") from error

        try:
            with self._engine.begin() as connection:
                result = connection.execute(
                    text(
                        "DELETE FROM document_chunks "
                        "WHERE document_id = :document_id"
                    ),
                    {"document_id": numeric_document_id},
                )
                deleted_chunks = int(result.rowcount or 0)
        except SQLAlchemyError as error:
            raise SearchIndexError(
                f"Impossible de supprimer les chunks : {error}"
            ) from error

        stats = self.status()
        return {
            "document_id": str(numeric_document_id),
            "deleted": deleted_chunks > 0,
            "deleted_chunks": deleted_chunks,
            "total_documents": stats["total_documents"],
            "total_chunks": stats["total_chunks"],
        }

    def search(
        self,
        query: str,
        *,
        top_k: int = 10,
        min_score: float = 0.0,
        document_type: str | None = None,
        employee_id: str | None = None,
    ) -> list[dict[str, Any]]:
        """Classe les chunks approuvés avec la distance cosinus pgvector."""
        cleaned_query = query.strip()
        if not cleaned_query:
            raise ValueError("La requête de recherche est vide.")

        query_embedding = self._normalize_matrix(
            self._query_embedder(cleaned_query)
        )[0]
        parameters: dict[str, Any] = {
            "query_embedding": self._serialize_vector(query_embedding),
            "model_name": self.model_name,
            "min_score": min_score,
            "candidate_limit": min(max(top_k * 8, 40), 400),
        }
        filters = [
            "document.statut_validation = 'APPROUVE'",
            "chunk.modele_embedding = :model_name",
            "(1 - (chunk.embedding <=> CAST(:query_embedding AS vector))) "
            ">= :min_score",
        ]
        if document_type:
            filters.append("UPPER(type_document.code) = UPPER(:document_type)")
            parameters["document_type"] = document_type.strip()
        if employee_id:
            filters.append("dossier.matricule = :employee_id")
            parameters["employee_id"] = str(employee_id).strip()

        statement = text(
            f"""
            SELECT
                chunk.id,
                chunk.document_id,
                chunk.document_version,
                chunk.chunk_index,
                chunk.contenu,
                chunk.start_position,
                chunk.end_position,
                chunk.contenu_hash,
                document.nom_fichier,
                document.dossier_id,
                dossier.matricule,
                TRIM(CONCAT(dossier.prenom_employe, ' ', dossier.nom_employe))
                    AS employee_name,
                type_document.code AS document_type,
                document.date_validation,
                1 - (chunk.embedding <=> CAST(:query_embedding AS vector))
                    AS score
            FROM document_chunks chunk
            JOIN documents document ON document.id = chunk.document_id
            JOIN dossiers dossier ON dossier.id = document.dossier_id
            JOIN types_document type_document
              ON type_document.id = document.type_document_id
            WHERE {' AND '.join(filters)}
            ORDER BY chunk.embedding <=> CAST(:query_embedding AS vector)
            LIMIT :candidate_limit
            """
        )
        try:
            with self._engine.connect() as connection:
                rows = connection.execute(
                    statement,
                    parameters,
                ).mappings().all()
        except SQLAlchemyError as error:
            raise SearchIndexError(
                f"La recherche pgvector a échoué : {error}"
            ) from error

        relevant_rows = self._filter_relevant_rows(
            rows,
            cleaned_query,
            top_k=top_k,
            requested_min_score=min_score,
        )

        return [
            {
                "rank": rank,
                "score": float(row["score"]),
                "chunk_id": str(row["id"]),
                "document_id": str(row["document_id"]),
                "file_name": row["nom_fichier"],
                "text": row["contenu"],
                "chunk_index": row["chunk_index"],
                "start_position": row["start_position"] or 0,
                "end_position": row["end_position"] or 0,
                "dossier_id": str(row["dossier_id"]),
                "employee_id": row["matricule"],
                "employee_name": row["employee_name"],
                "document_type": row["document_type"],
                "document_version": row["document_version"],
                "metadata": {
                    "document_version": row["document_version"],
                    "matricule": row["matricule"],
                    "date_validation": (
                        row["date_validation"].isoformat()
                        if row["date_validation"]
                        else None
                    ),
                },
            }
            for rank, row in enumerate(relevant_rows, start=1)
        ]

    def status(self) -> dict[str, Any]:
        """Retourne l'état de PostgreSQL et les volumes du modèle actif."""
        statement = text(
            """
            SELECT
                COUNT(DISTINCT document_id) AS total_documents,
                COUNT(*) AS total_chunks
            FROM document_chunks chunk
            JOIN documents document ON document.id = chunk.document_id
            WHERE chunk.modele_embedding = :model_name
              AND document.statut_validation = 'APPROUVE'
            """
        )
        try:
            with self._engine.connect() as connection:
                row = connection.execute(
                    statement,
                    {"model_name": self.model_name},
                ).mappings().one()
        except SQLAlchemyError as error:
            raise SearchIndexError(
                f"Impossible de lire l'état de l'index pgvector : {error}"
            ) from error

        return {
            "ready": True,
            "model_source": resolve_model_source(),
            "index_directory": "PostgreSQL/public.document_chunks",
            "storage_backend": "pgvector",
            "pgvector_version": self._pgvector_version,
            "total_documents": int(row["total_documents"] or 0),
            "total_chunks": int(row["total_chunks"] or 0),
            "embedding_dimension": EMBEDDING_DIMENSION,
        }
