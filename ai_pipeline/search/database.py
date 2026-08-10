"""Configuration SQLAlchemy partagée par la recherche pgvector."""

import os
from functools import lru_cache
from urllib.parse import urlparse

from sqlalchemy import Engine, URL, create_engine


def build_database_url() -> URL | str:
    """Construit une URL SQLAlchemy sans exposer le mot de passe."""
    explicit_url = os.getenv("PYTHON_DATABASE_URL")
    if explicit_url:
        return explicit_url

    jdbc_url = os.getenv(
        "DB_URL",
        "jdbc:postgresql://localhost:5432/Adwya",
    )
    parsed = urlparse(jdbc_url.removeprefix("jdbc:"))
    password = os.getenv("DB_PASSWORD")
    if not password:
        raise RuntimeError(
            "DB_PASSWORD est obligatoire pour utiliser la recherche pgvector."
        )

    return URL.create(
        drivername="postgresql+psycopg2",
        username=os.getenv("DB_USERNAME", "postgres"),
        password=password,
        host=parsed.hostname or "localhost",
        port=parsed.port or 5432,
        database=parsed.path.lstrip("/") or "Adwya",
    )


@lru_cache(maxsize=1)
def get_database_engine() -> Engine:
    """Crée un pool de connexions PostgreSQL vérifiées avant utilisation."""
    return create_engine(
        build_database_url(),
        pool_pre_ping=True,
        pool_size=int(os.getenv("SEARCH_DB_POOL_SIZE", "5")),
        max_overflow=int(os.getenv("SEARCH_DB_MAX_OVERFLOW", "5")),
        pool_recycle=1800,
    )
