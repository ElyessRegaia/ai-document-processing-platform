import os
from collections.abc import Sequence
from functools import lru_cache

import numpy as np
from sentence_transformers import SentenceTransformer


DEFAULT_MODEL_NAME = "intfloat/multilingual-e5-small"


@lru_cache(maxsize=1)
def get_embedding_model() -> SentenceTransformer:
    """
    Charge le modèle une seule fois.

    Le modèle est ensuite conservé en mémoire pour éviter de le recharger
    à chaque recherche.
    """
    model_name = os.getenv(
        "EMBEDDING_MODEL_NAME",
        DEFAULT_MODEL_NAME,
    )

    return SentenceTransformer(model_name)


def embed_query(query: str) -> np.ndarray:
    """
    Transforme une requête utilisateur en embedding normalisé.
    """
    cleaned_query = query.strip()

    if not cleaned_query:
        raise ValueError("La requête de recherche est vide.")

    model = get_embedding_model()

    embedding = model.encode(
        f"query: {cleaned_query}",
        normalize_embeddings=True,
        convert_to_numpy=True,
    )

    return np.asarray(embedding, dtype=np.float32)


def embed_passages(passages: Sequence[str]) -> np.ndarray:
    """
    Transforme plusieurs passages documentaires en embeddings normalisés.
    """
    cleaned_passages = [
        passage.strip()
        for passage in passages
        if passage and passage.strip()
    ]

    if not cleaned_passages:
        return np.empty((0, 0), dtype=np.float32)

    model = get_embedding_model()

    embeddings = model.encode(
        [
            f"passage: {passage}"
            for passage in cleaned_passages
        ],
        normalize_embeddings=True,
        convert_to_numpy=True,
    )

    return np.asarray(embeddings, dtype=np.float32)


def rank_passages(
    query: str,
    passages: Sequence[str],
) -> list[dict]:
    """
    Classe les passages du plus pertinent au moins pertinent.

    Comme les embeddings sont normalisés, le produit scalaire correspond
    à la similarité cosinus.
    """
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
        for rank, passage_index in enumerate(
            ranked_indexes,
            start=1,
        )
    ]