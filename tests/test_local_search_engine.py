from collections.abc import Sequence

import numpy as np

from ai_pipeline.search.local_search_engine import LocalSearchEngine
from ai_pipeline.search.schemas import IndexDocumentRequest, SearchRequest


def _embedding(text: str) -> np.ndarray:
    lowered = text.casefold()
    vector = np.array(
        [
            lowered.count("contrat") + lowered.count("cdi"),
            lowered.count("sanction") + lowered.count("avertissement"),
            lowered.count("salaire") + lowered.count("paie"),
        ],
        dtype=np.float32,
    )
    if not vector.any():
        vector[2] = 0.1
    return vector / np.linalg.norm(vector)


def _embed_query(query: str) -> np.ndarray:
    return _embedding(query)


def _embed_passages(passages: Sequence[str]) -> np.ndarray:
    return np.vstack([_embedding(passage) for passage in passages])


def _engine(tmp_path) -> LocalSearchEngine:
    return LocalSearchEngine(
        tmp_path / "search-index",
        query_embedder=_embed_query,
        passage_embedder=_embed_passages,
        chunk_size=1000,
        overlap=100,
    )


def test_index_search_filter_persist_upsert_and_delete(tmp_path):
    engine = _engine(tmp_path)
    first = engine.index_document(
        document_id="10",
        full_text="Contrat CDI pour Amira. Poste ingénieure.",
        file_name="contrat-amira.docx",
        dossier_id="5",
        employee_id="42",
        employee_name="Amira Test",
        document_type="CONTRAT",
    )
    engine.index_document(
        document_id="11",
        full_text="Avertissement et sanction disciplinaire.",
        file_name="avertissement.docx",
        employee_id="43",
        document_type="DISCIPLINAIRE",
    )

    assert first["indexed_chunks"] == 1
    assert engine.status()["total_documents"] == 2

    results = engine.search("contrat de travail", top_k=2)
    assert results[0]["document_id"] == "10"
    assert results[0]["employee_name"] == "Amira Test"

    filtered = engine.search(
        "sanction",
        employee_id="43",
        document_type="disciplinaire",
    )
    assert [result["document_id"] for result in filtered] == ["11"]

    reloaded = _engine(tmp_path)
    assert reloaded.status()["total_chunks"] == 2
    assert reloaded.search("contrat")[0]["document_id"] == "10"

    reloaded.index_document(
        document_id="10",
        full_text="Bulletin de paie et salaire mensuel.",
        file_name="paie-amira.docx",
        employee_id="42",
        document_type="BULLETIN_PAIE",
    )
    assert reloaded.status()["total_documents"] == 2
    assert reloaded.search("salaire")[0]["document_id"] == "10"

    deleted = reloaded.delete_document("11")
    assert deleted["deleted"] is True
    assert deleted["deleted_chunks"] == 1
    assert reloaded.status()["total_documents"] == 1


def test_delete_unknown_document_is_idempotent(tmp_path):
    deleted = _engine(tmp_path).delete_document("absent")

    assert deleted["deleted"] is False
    assert deleted["deleted_chunks"] == 0


def test_search_schemas_normalize_numeric_identifiers():
    index_request = IndexDocumentRequest(
        document_id=12,
        full_text="Texte complet",
        file_name="document.docx",
        dossier_id=7,
    )
    search_request = SearchRequest(
        query="contrat employé",
        employee_id=42,
    )

    assert index_request.document_id == "12"
    assert index_request.dossier_id == "7"
    assert search_request.employee_id == "42"
