"""Application des migrations Cypher versionnées."""

from __future__ import annotations

from pathlib import Path

from .neo4j_client import Neo4jClient


PROJECT_ROOT = Path(__file__).resolve().parents[2]
MIGRATIONS_DIRECTORY = PROJECT_ROOT / "neo4j" / "migrations"


def load_migration_statements(
    migrations_directory: Path = MIGRATIONS_DIRECTORY,
) -> list[str]:
    statements: list[str] = []
    for migration in sorted(migrations_directory.glob("V*.cypher")):
        content = migration.read_text(encoding="utf-8")
        statements.extend(
            statement.strip()
            for statement in content.split(";")
            if statement.strip()
        )
    return statements


def apply_graph_schema(client: Neo4jClient) -> int:
    statements = load_migration_statements()
    for statement in statements:
        client.write(statement)
    return len(statements)
