"""Synchronise la projection PostgreSQL dans le graphe Neo4j."""

from __future__ import annotations

import sys
from pathlib import Path

from dotenv import load_dotenv


PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from ai_pipeline.graph import (  # noqa: E402
    GraphSyncService,
    Neo4jClient,
    Neo4jSettings,
    PostgresGraphReader,
)
from ai_pipeline.graph.graph_schema import apply_graph_schema  # noqa: E402


def main() -> None:
    load_dotenv(PROJECT_ROOT / "neo4j" / ".env", override=False)
    settings = Neo4jSettings.from_environment()
    snapshot = PostgresGraphReader().read_snapshot()

    with Neo4jClient(settings) as client:
        client.verify_connectivity()
        apply_graph_schema(client)
        report = GraphSyncService(client).synchronize(snapshot)

        counts = client.read(
            """
            MATCH (node:AdwyaGraph)
            UNWIND labels(node) AS label
            WITH label, count(DISTINCT node) AS total
            WHERE label <> 'AdwyaGraph'
            RETURN label, total
            ORDER BY label
            """
        )

    print("Synchronisation Neo4j terminée")
    print(f"Employés : {report.employees}")
    print(f"Dossiers : {report.dossiers}")
    print(f"Types de document : {report.document_types}")
    print(f"Documents approuvés : {report.documents}")
    print(f"Chunks : {report.chunks}")
    print(f"Nœuds traités : {report.total_nodes}")
    print("Comptage réel Neo4j :")
    for count in counts:
        print(f"- {count['label']} : {count['total']}")


if __name__ == "__main__":
    main()
