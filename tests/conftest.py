from pathlib import Path

import pandas as pd
import pytest
from docx import Document


@pytest.fixture
def employees_df():
    return pd.DataFrame(
        [
            {
                "matricule": "0001",
                "matricule_norm": "0001",
                "nom": "BEN SALEM",
                "prenom": "ALI",
                "full_name": "ALI BEN SALEM",
            },
            {
                "matricule": "0080",
                "matricule_norm": "0080",
                "nom": "TRABELSI",
                "prenom": "AMINE",
                "full_name": "AMINE TRABELSI",
            },
        ]
    )


@pytest.fixture
def docx_factory(tmp_path):
    def create_document(filename: str, text: str) -> Path:
        document = Document()

        for paragraph in text.splitlines():
            document.add_paragraph(paragraph)

        file_path = tmp_path / filename
        document.save(file_path)
        return file_path

    return create_document
