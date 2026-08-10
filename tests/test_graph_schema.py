from pathlib import Path

from ai_pipeline.graph.graph_schema import load_migration_statements


def test_load_migration_statements_in_version_order(tmp_path: Path):
    (tmp_path / "V2__index.cypher").write_text(
        "CREATE INDEX second IF NOT EXISTS FOR (n:Node) ON (n.name);",
        encoding="utf-8",
    )
    (tmp_path / "V1__constraint.cypher").write_text(
        "CREATE CONSTRAINT first IF NOT EXISTS "
        "FOR (n:Node) REQUIRE n.id IS UNIQUE;",
        encoding="utf-8",
    )

    statements = load_migration_statements(tmp_path)

    assert len(statements) == 2
    assert "CONSTRAINT first" in statements[0]
    assert "INDEX second" in statements[1]
