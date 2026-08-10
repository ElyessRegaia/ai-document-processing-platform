"""Configuration de la connexion Neo4j."""

from __future__ import annotations

import os
from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class Neo4jSettings:
    uri: str
    username: str
    password: str
    database: str = "neo4j"

    @classmethod
    def from_environment(cls) -> "Neo4jSettings":
        password = os.getenv("NEO4J_PASSWORD", "").strip()
        if not password or password == "CHANGE_ME_BEFORE_START":
            raise RuntimeError(
                "NEO4J_PASSWORD doit être configuré dans neo4j/.env."
            )
        if len(password) < 8:
            raise RuntimeError(
                "NEO4J_PASSWORD doit contenir au moins huit caractères."
            )

        return cls(
            uri=os.getenv("NEO4J_URI", "bolt://localhost:7687").strip(),
            username=os.getenv("NEO4J_USERNAME", "neo4j").strip(),
            password=password,
            database=os.getenv("NEO4J_DATABASE", "neo4j").strip(),
        )
