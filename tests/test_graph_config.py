import pytest

from ai_pipeline.graph.config import Neo4jSettings
from ai_pipeline.graph.postgres_graph_reader import normalize_matricule


def test_neo4j_settings_require_a_password(monkeypatch):
    monkeypatch.delenv("NEO4J_PASSWORD", raising=False)

    with pytest.raises(RuntimeError, match="NEO4J_PASSWORD"):
        Neo4jSettings.from_environment()


def test_neo4j_settings_read_environment(monkeypatch):
    monkeypatch.setenv("NEO4J_PASSWORD", "secret123")
    monkeypatch.setenv("NEO4J_URI", "bolt://graph:7687")

    settings = Neo4jSettings.from_environment()

    assert settings.uri == "bolt://graph:7687"
    assert settings.username == "neo4j"
    assert settings.password == "secret123"
    assert settings.database == "neo4j"


@pytest.mark.parametrize(
    ("source", "expected"),
    [
        ("9", "0009"),
        (" 0010 ", "0010"),
        ("emp-12", "EMP-12"),
        (None, ""),
    ],
)
def test_normalize_matricule(source, expected):
    assert normalize_matricule(source) == expected
