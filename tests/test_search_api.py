from collections.abc import Sequence
from io import BytesIO

import numpy as np
import pandas as pd
from docx import Document
from fastapi.testclient import TestClient

import backend.main as backend_main
from ai_pipeline.search.local_search_engine import LocalSearchEngine


def _vector(text: str) -> np.ndarray:
    lowered = text.casefold()
    vector = np.array(
        [
            lowered.count("contrat"),
            lowered.count("disciplinaire"),
        ],
        dtype=np.float32,
    )
    if not vector.any():
        vector[0] = 0.1
    return vector / np.linalg.norm(vector)


def test_search_api_indexes_searches_and_deletes(
    tmp_path,
    monkeypatch,
):
    personnel_file = tmp_path / "personnel.xlsx"
    personnel_file.touch()
    engine = LocalSearchEngine(
        tmp_path / "index",
        query_embedder=_vector,
        passage_embedder=lambda passages: np.vstack(
            [_vector(passage) for passage in passages]
        ),
    )
    monkeypatch.setattr(
        backend_main,
        "PERSONNEL_FILE_PATH",
        personnel_file,
    )
    monkeypatch.setattr(
        backend_main,
        "load_employees",
        lambda _: pd.DataFrame(),
    )
    monkeypatch.setattr(
        backend_main,
        "PgVectorSearchEngine",
        lambda: engine,
    )

    with TestClient(backend_main.app) as client:
        document_buffer = BytesIO()
        document = Document()
        document.add_paragraph("Texte extrait sans classification ni matching.")
        document.save(document_buffer)
        extracted = client.post(
            "/api/extract-text",
            files={
                "document": (
                    "manuel.docx",
                    document_buffer.getvalue(),
                    "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                )
            },
        )
        assert extracted.status_code == 200
        assert "Texte extrait" in extracted.json()["full_text"]

        indexed = client.post(
            "/api/search/index",
            json={
                "document_id": 17,
                "full_text": "Contrat de travail à durée indéterminée.",
                "file_name": "contrat.docx",
                "employee_id": 8,
                "document_type": "CONTRAT",
            },
        )
        assert indexed.status_code == 200
        assert indexed.json()["indexed_chunks"] == 1

        searched = client.post(
            "/api/search",
            json={"query": "contrat", "top_k": 5},
        )
        assert searched.status_code == 200
        assert searched.json()["result_count"] == 1
        assert searched.json()["results"][0]["document_id"] == "17"

        deleted = client.delete("/api/search/index/17")
        assert deleted.status_code == 200
        assert deleted.json()["deleted"] is True
