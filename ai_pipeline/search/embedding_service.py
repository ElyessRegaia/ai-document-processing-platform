"""Création d'embeddings E5 pour les requêtes et passages documentaires."""

import os
from collections.abc import Sequence
from functools import lru_cache
from pathlib import Path
from typing import TYPE_CHECKING

import numpy as np

if TYPE_CHECKING:
    from sentence_transformers import SentenceTransformer


DEFAULT_MODEL_NAME = "intfloat/multilingual-e5-small"
PROJECT_ROOT = Path(__file__).resolve().parents[2]
DEFAULT_LOCAL_MODEL_PATH = PROJECT_ROOT / "models" / "multilingual-e5-small"


def resolve_model_source() -> str:
    """Privilégie le modèle sauvegardé dans le projet, sinon Hugging Face."""
    configured_source = os.getenv("EMBEDDING_MODEL_PATH")
    if configured_source:
        return configured_source
    if DEFAULT_LOCAL_MODEL_PATH.is_dir():
        return str(DEFAULT_LOCAL_MODEL_PATH)
    return os.getenv("EMBEDDING_MODEL_NAME", DEFAULT_MODEL_NAME)


@lru_cache(maxsize=1)
def get_embedding_model() -> "SentenceTransformer":
    """Charge paresseusement le modèle une seule fois, sur CPU par défaut."""
    from sentence_transformers import SentenceTransformer

    return SentenceTransformer(
        resolve_model_source(),
        device=os.getenv("EMBEDDING_DEVICE", "cpu"),
        local_files_only=os.getenv(
            "EMBEDDING_LOCAL_FILES_ONLY",
            "false",
        ).lower()
        in {"1", "true", "yes"},
    )


def embed_query(query: str) -> np.ndarray:
    """Transforme une requête en embedding E5 normalisé."""
    cleaned_query = query.strip()
    if not cleaned_query:
        raise ValueError("La requête de recherche est vide.")

    embedding = get_embedding_model().encode(
        f"query: {cleaned_query}",
        normalize_embeddings=True,
        convert_to_numpy=True,
        show_progress_bar=False,
    )
    return np.asarray(embedding, dtype=np.float32)


def embed_passages(passages: Sequence[str]) -> np.ndarray:
    """Transforme des passages en embeddings E5 normalisés."""
    cleaned_passages = [
        passage.strip()
        for passage in passages
        if passage and passage.strip()
    ]
    if not cleaned_passages:
        return np.empty((0, 0), dtype=np.float32)

    embeddings = get_embedding_model().encode(
        [f"passage: {passage}" for passage in cleaned_passages],
        normalize_embeddings=True,
        convert_to_numpy=True,
        show_progress_bar=False,
        batch_size=int(os.getenv("EMBEDDING_BATCH_SIZE", "32")),
    )
    return np.asarray(embeddings, dtype=np.float32)


def rank_passages(
    query: str,
    passages: Sequence[str],
) -> list[dict]:
    """Classe des passages en mémoire selon leur similarité cosinus."""
    cleaned_passages = [
        passage.strip()
        for passage in passages
        if passage and passage.strip()
    ]
    if not cleaned_passages:
        return []

    query_embedding = embed_query(query)
    passage_embeddings = embed_passages(cleaned_passages)
    scores = passage_embeddings @ query_embedding
    ranked_indexes = np.argsort(scores)[::-1]

    return [
        {
            "rank": rank,
            "passage_index": int(passage_index),
            "text": cleaned_passages[passage_index],
            "score": float(scores[passage_index]),
        }
        for rank, passage_index in enumerate(ranked_indexes, start=1)
    ]
