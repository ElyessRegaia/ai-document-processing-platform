from collections.abc import Sequence
from contextlib import nullcontext
from datetime import datetime

import numpy as np

from ai_pipeline.search.pgvector_search_engine import PgVectorSearchEngine


def _vector(_: str) -> np.ndarray:
    vector = np.ones(384, dtype=np.float32)
    return vector / np.linalg.norm(vector)


def _vectors(passages: Sequence[str]) -> np.ndarray:
    return np.vstack([_vector(passage) for passage in passages])


class FakeResult:
    def __init__(self, rows=None, rowcount=0):
        self.rows = rows or []
        self.rowcount = rowcount

    def mappings(self):
        return self

    def one(self):
        return self.rows[0]

    def all(self):
        return self.rows


class FakeConnection:
    def __init__(self):
        self.inserted_records = []

    def execute(self, statement, parameters=None):
        sql = str(statement)
        if "pg_extension" in sql:
            return FakeResult([{
                "pgvector_version": "0.8.2",
                "embedding_type": "vector(384)",
            }])
        if "INSERT INTO document_chunks" in sql:
            self.inserted_records.extend(parameters)
            return FakeResult(rowcount=len(parameters))
        if "DELETE FROM document_chunks" in sql:
            return FakeResult(rowcount=2)
        if "COUNT(DISTINCT document_id)" in sql:
            return FakeResult([{
                "total_documents": 1,
                "total_chunks": max(1, len(self.inserted_records)),
            }])
        if "ORDER BY chunk.embedding" in sql:
            return FakeResult([
                {
                    "id": 91,
                    "document_id": 12,
                    "document_version": 1,
                    "chunk_index": 0,
                    "contenu": "Contrat CDI pour un analyste data.",
                    "contenu_hash": "same-contract",
                    "start_position": 0,
                    "end_position": 36,
                    "nom_fichier": "contrat.docx",
                    "dossier_id": 8,
                    "matricule": "0009",
                    "employee_name": "RAMZI SAIDANI",
                    "document_type": "CONTRAT",
                    "date_validation": datetime(2026, 8, 4, 10, 0),
                    "score": 0.91,
                },
                {
                    "id": 92,
                    "document_id": 13,
                    "document_version": 1,
                    "chunk_index": 0,
                    "contenu": "Contrat CDI pour un analyste data.",
                    "contenu_hash": "same-contract",
                    "start_position": 0,
                    "end_position": 36,
                    "nom_fichier": "contrat-copie.docx",
                    "dossier_id": 8,
                    "matricule": "0009",
                    "employee_name": "RAMZI SAIDANI",
                    "document_type": "CONTRAT",
                    "date_validation": datetime(2026, 8, 4, 10, 0),
                    "score": 0.90,
                },
                {
                    "id": 93,
                    "document_id": 14,
                    "document_version": 1,
                    "chunk_index": 0,
                    "contenu": "Attestation administrative sans rapport.",
                    "contenu_hash": "attestation",
                    "start_position": 0,
                    "end_position": 39,
                    "nom_fichier": "attestation.docx",
                    "dossier_id": 9,
                    "matricule": "0010",
                    "employee_name": "AUTRE PERSONNE",
                    "document_type": "PIECE_ADMIN",
                    "date_validation": datetime(2026, 8, 4, 10, 0),
                    "score": 0.88,
                },
            ])
        raise AssertionError(f"SQL inattendu : {sql}")


class FakeEngine:
    def __init__(self):
        self.connection = FakeConnection()

    def connect(self):
        return nullcontext(self.connection)

    def begin(self):
        return nullcontext(self.connection)


def test_pgvector_engine_indexes_and_searches_with_cosine_distance():
    engine = PgVectorSearchEngine(
        FakeEngine(),
        query_embedder=_vector,
        passage_embedder=_vectors,
    )

    indexed = engine.index_document(
        document_id="12",
        document_version=1,
        full_text="Contrat CDI pour un analyste data.",
        file_name="contrat.docx",
    )
    results = engine.search(
        "contrat analyste",
        document_type="CONTRAT",
        employee_id="0009",
    )

    assert indexed["indexed_chunks"] == 1
    assert results[0]["document_id"] == "12"
    assert results[0]["score"] == 0.91
    assert results[0]["employee_id"] == "0009"
    assert len(results) == 1
    assert engine.status()["storage_backend"] == "pgvector"


def test_pgvector_engine_returns_no_result_for_an_unrelated_query():
    engine = PgVectorSearchEngine(
        FakeEngine(),
        query_embedder=_vector,
        passage_embedder=_vectors,
    )
    rows = [{
        "document_id": 12,
        "dossier_id": 8,
        "contenu_hash": "hash",
        "contenu": "Contrat CDI",
        "nom_fichier": "contrat.docx",
        "employee_name": "RAMZI SAIDANI",
        "matricule": "0009",
        "document_type": "CONTRAT",
        "score": 0.80,
    }]

    assert engine._filter_relevant_rows(
        rows,
        "recette cuisine chocolat",
        top_k=5,
        requested_min_score=0.0,
    ) == []
