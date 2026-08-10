"""Index sémantique local persistant basé sur JSON et NumPy."""

import json
import os
import tempfile
from collections.abc import Callable, Sequence
from datetime import UTC, datetime
from pathlib import Path
from threading import RLock
from typing import Any

import numpy as np

from ai_pipeline.search.chunker import chunk_text
from ai_pipeline.search.embedding_service import (
    embed_passages,
    embed_query,
    resolve_model_source,
)


PROJECT_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_INDEX_DIRECTORY = PROJECT_ROOT / "storage" / "search_index"
INDEX_FORMAT_VERSION = 1


class SearchIndexError(RuntimeError):
    """Signale un index local incomplet ou corrompu."""


class LocalSearchEngine:
    """Gère l'upsert, la suppression et la recherche dans l'index local."""

    def __init__(
        self,
        index_directory: str | Path | None = None,
        *,
        query_embedder: Callable[[str], np.ndarray] = embed_query,
        passage_embedder: Callable[[Sequence[str]], np.ndarray] = embed_passages,
        chunk_size: int | None = None,
        overlap: int | None = None,
    ) -> None:
        configured_directory = os.getenv("SEARCH_INDEX_DIRECTORY")
        self.index_directory = Path(
            index_directory
            or configured_directory
            or DEFAULT_INDEX_DIRECTORY
        )
        self.chunks_path = self.index_directory / "chunks.json"
        self.embeddings_path = self.index_directory / "embeddings.npy"
        self.chunk_size = chunk_size or int(
            os.getenv("SEARCH_CHUNK_SIZE", "1000")
        )
        self.overlap = overlap if overlap is not None else int(
            os.getenv("SEARCH_CHUNK_OVERLAP", "150")
        )
        self._query_embedder = query_embedder
        self._passage_embedder = passage_embedder
        self._lock = RLock()
        self.index_directory.mkdir(parents=True, exist_ok=True)
        self._chunks, self._embeddings = self._load_index()

    def _load_index(self) -> tuple[list[dict[str, Any]], np.ndarray]:
        if (
            not self.chunks_path.exists()
            or self.chunks_path.stat().st_size == 0
        ):
            chunks: list[dict[str, Any]] = []
        else:
            try:
                payload = json.loads(
                    self.chunks_path.read_text(encoding="utf-8")
                )
                chunks = payload.get("chunks", [])
                if payload.get("version") != INDEX_FORMAT_VERSION:
                    raise SearchIndexError(
                        "Version de l'index local non prise en charge."
                    )
                if not isinstance(chunks, list):
                    raise SearchIndexError(
                        "Le fichier chunks.json est invalide."
                    )
            except (OSError, json.JSONDecodeError) as error:
                raise SearchIndexError(
                    f"Impossible de charger chunks.json : {error}"
                ) from error

        if (
            not self.embeddings_path.exists()
            or self.embeddings_path.stat().st_size == 0
        ):
            embeddings = np.empty((0, 0), dtype=np.float32)
        else:
            try:
                embeddings = np.asarray(
                    np.load(self.embeddings_path, allow_pickle=False),
                    dtype=np.float32,
                )
            except (OSError, ValueError) as error:
                raise SearchIndexError(
                    f"Impossible de charger embeddings.npy : {error}"
                ) from error

        if embeddings.ndim != 2:
            raise SearchIndexError(
                "embeddings.npy doit contenir une matrice à deux dimensions."
            )
        if len(chunks) != embeddings.shape[0]:
            raise SearchIndexError(
                "L'index local est incohérent : le nombre de passages "
                "ne correspond pas au nombre d'embeddings."
            )
        return chunks, embeddings

    def _persist(self) -> None:
        payload = {
            "version": INDEX_FORMAT_VERSION,
            "model_source": resolve_model_source(),
            "updated_at": datetime.now(UTC).isoformat(),
            "chunks": self._chunks,
        }

        json_descriptor, json_temp_name = tempfile.mkstemp(
            prefix="chunks-",
            suffix=".json.tmp",
            dir=self.index_directory,
        )
        embeddings_descriptor, embeddings_temp_name = tempfile.mkstemp(
            prefix="embeddings-",
            suffix=".npy.tmp",
            dir=self.index_directory,
        )
        try:
            with os.fdopen(json_descriptor, "w", encoding="utf-8") as stream:
                json.dump(payload, stream, ensure_ascii=False, indent=2)
                stream.flush()
                os.fsync(stream.fileno())
            with os.fdopen(embeddings_descriptor, "wb") as stream:
                np.save(stream, self._embeddings, allow_pickle=False)
                stream.flush()
                os.fsync(stream.fileno())

            os.replace(embeddings_temp_name, self.embeddings_path)
            os.replace(json_temp_name, self.chunks_path)
        finally:
            for temporary_name in (json_temp_name, embeddings_temp_name):
                temporary_path = Path(temporary_name)
                if temporary_path.exists():
                    temporary_path.unlink()

    @staticmethod
    def _normalize_matrix(embeddings: np.ndarray) -> np.ndarray:
        matrix = np.asarray(embeddings, dtype=np.float32)
        if matrix.ndim == 1:
            matrix = matrix.reshape(1, -1)
        if matrix.ndim != 2 or matrix.shape[1] == 0:
            raise SearchIndexError(
                "Le modèle a retourné des embeddings invalides."
            )
        norms = np.linalg.norm(matrix, axis=1, keepdims=True)
        if np.any(norms == 0):
            raise SearchIndexError(
                "Le modèle a retourné au moins un embedding nul."
            )
        return matrix / norms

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
        """Ajoute ou remplace tous les passages d'un document."""
        normalized_document_id = str(document_id).strip()
        if not normalized_document_id:
            raise ValueError("document_id est obligatoire.")

        text_chunks = chunk_text(
            full_text,
            chunk_size=self.chunk_size,
            overlap=self.overlap,
        )
        if not text_chunks:
            raise ValueError(
                "Le texte complet du document ne contient aucun passage."
            )

        new_embeddings = self._normalize_matrix(
            self._passage_embedder([chunk["text"] for chunk in text_chunks])
        )
        if new_embeddings.shape[0] != len(text_chunks):
            raise SearchIndexError(
                "Le modèle n'a pas retourné un embedding par passage."
            )

        indexed_at = datetime.now(UTC).isoformat()
        new_chunks = [
            {
                "chunk_id": f"{normalized_document_id}:{chunk['chunk_index']}",
                "document_id": normalized_document_id,
                "file_name": file_name,
                "dossier_id": (
                    str(dossier_id) if dossier_id is not None else None
                ),
                "employee_id": (
                    str(employee_id) if employee_id is not None else None
                ),
                "employee_name": employee_name,
                "document_type": document_type,
                "document_version": document_version,
                "metadata": metadata or {},
                "indexed_at": indexed_at,
                **chunk,
            }
            for chunk in text_chunks
        ]

        with self._lock:
            kept_indexes = [
                index
                for index, chunk in enumerate(self._chunks)
                if chunk["document_id"] != normalized_document_id
            ]
            kept_chunks = [self._chunks[index] for index in kept_indexes]
            kept_embeddings = (
                self._embeddings[kept_indexes]
                if kept_indexes
                else np.empty((0, new_embeddings.shape[1]), dtype=np.float32)
            )
            if (
                kept_embeddings.shape[0] > 0
                and kept_embeddings.shape[1] != new_embeddings.shape[1]
            ):
                raise SearchIndexError(
                    "La dimension du modèle a changé. Supprimez l'ancien "
                    "index avant de réindexer les documents."
                )

            self._chunks = kept_chunks + new_chunks
            self._embeddings = np.vstack(
                (kept_embeddings, new_embeddings)
            ).astype(np.float32)
            self._persist()
            stats = self.status()

        return {
            "document_id": normalized_document_id,
            "indexed_chunks": len(new_chunks),
            "total_documents": stats["total_documents"],
            "total_chunks": stats["total_chunks"],
        }

    def delete_document(self, document_id: str) -> dict[str, int | str | bool]:
        """Supprime tous les passages d'un document de l'index."""
        normalized_document_id = str(document_id).strip()
        with self._lock:
            kept_indexes = [
                index
                for index, chunk in enumerate(self._chunks)
                if chunk["document_id"] != normalized_document_id
            ]
            deleted_chunks = len(self._chunks) - len(kept_indexes)
            if deleted_chunks:
                self._chunks = [
                    self._chunks[index] for index in kept_indexes
                ]
                self._embeddings = (
                    self._embeddings[kept_indexes]
                    if kept_indexes
                    else np.empty(
                        (0, self._embeddings.shape[1]),
                        dtype=np.float32,
                    )
                )
                self._persist()
            stats = self.status()

        return {
            "document_id": normalized_document_id,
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
        """Recherche les passages les plus proches, avec filtres facultatifs."""
        if not query.strip():
            raise ValueError("La requête de recherche est vide.")

        with self._lock:
            if not self._chunks:
                return []
            candidate_indexes = [
                index
                for index, chunk in enumerate(self._chunks)
                if (
                    document_type is None
                    or (chunk.get("document_type") or "").casefold()
                    == document_type.casefold()
                )
                and (
                    employee_id is None
                    or chunk.get("employee_id") == str(employee_id)
                )
            ]
            if not candidate_indexes:
                return []

            query_embedding = self._normalize_matrix(
                self._query_embedder(query)
            )[0]
            if query_embedding.shape[0] != self._embeddings.shape[1]:
                raise SearchIndexError(
                    "La dimension de la requête ne correspond pas à l'index."
                )

            scores = self._embeddings[candidate_indexes] @ query_embedding
            ranked_positions = np.argsort(scores)[::-1]
            results: list[dict[str, Any]] = []
            for position in ranked_positions:
                score = float(scores[position])
                if score < min_score:
                    continue
                chunk = self._chunks[candidate_indexes[int(position)]]
                results.append(
                    {
                        "rank": len(results) + 1,
                        "score": score,
                        **{
                            key: value
                            for key, value in chunk.items()
                            if key != "indexed_at"
                        },
                    }
                )
                if len(results) >= top_k:
                    break
            return results

    def status(self) -> dict[str, Any]:
        """Retourne les statistiques sans charger le modèle en mémoire."""
        with self._lock:
            return {
                "ready": True,
                "model_source": resolve_model_source(),
                "index_directory": str(self.index_directory),
                "total_documents": len(
                    {chunk["document_id"] for chunk in self._chunks}
                ),
                "total_chunks": len(self._chunks),
                "embedding_dimension": (
                    int(self._embeddings.shape[1])
                    if self._embeddings.shape[1] > 0
                    else None
                ),
            }
