"""Recherche sémantique pgvector des documents RH."""

from ai_pipeline.search.pgvector_search_engine import (
    PgVectorSearchEngine,
    SearchIndexError,
)

__all__ = ["PgVectorSearchEngine", "SearchIndexError"]
