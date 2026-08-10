"""Vérifie Neo4j et applique les migrations Cypher du projet."""

from __future__ import annotations

import sys
from pathlib import Path

from dotenv import load_dotenv


PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from ai_pipeline.graph import Neo4jClient, Neo4jSettings  # noqa: E402
from ai_pipeline.graph.graph_schema import apply_graph_schema  # noqa: E402


def main() -> None:
    load_dotenv(PROJECT_ROOT / "neo4j" / ".env", override=False)
    settings = Neo4jSettings.from_environment()

    with Neo4jClient(settings) as client:
        client.verify_connectivity()
        applied = apply_graph_schema(client)
        constraints = client.read(
            "SHOW CONSTRAINTS YIELD name RETURN name ORDER BY name"
        )
        indexes = client.read(
            "SHOW INDEXES YIELD name RETURN name ORDER BY name"
        )

    print("Connexion Neo4j : OK")
    print(f"Instructions Cypher appliquées : {applied}")
    print(f"Contraintes présentes : {len(constraints)}")
    print(f"Index présents : {len(indexes)}")


if __name__ == "__main__":
    main()
