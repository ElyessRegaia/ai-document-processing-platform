from io import BytesIO
from pathlib import Path

import fitz
import pandas as pd
from fastapi.testclient import TestClient
from PIL import Image, ImageDraw, ImageFont

import backend.main as backend_main


class _DisabledGraphSync:
    def start(self):
        return None

    async def stop(self):
        return None

    def status(self):
        return {"enabled": False}


def _scanned_pdf_bytes() -> bytes:
    font_path = Path(r"C:\Windows\Fonts\arial.ttf")
    font = (
        ImageFont.truetype(str(font_path), 38)
        if font_path.exists()
        else ImageFont.load_default()
    )
    image = Image.new("RGB", (1800, 1200), "white")
    ImageDraw.Draw(image).multiline_text(
        (100, 100),
        "ATTESTATION DE TRAVAIL\nMatricule : 0001\nALI BEN SALEM\n"
        "Fonction : Technicien\nDate d'embauche : 01/01/2020\n"
        "Pour servir et valoir ce que de droit.",
        fill="black",
        font=font,
        spacing=24,
    )
    image_buffer = BytesIO()
    image.save(image_buffer, format="PNG", dpi=(300, 300))

    pdf = fitz.open()
    page = pdf.new_page(width=595, height=842)
    page.insert_image(page.rect, stream=image_buffer.getvalue())
    result = pdf.tobytes()
    pdf.close()
    return result


def test_ocr_endpoints_extract_and_analyze_scanned_pdf(
    tmp_path,
    monkeypatch,
):
    personnel_file = tmp_path / "personnel.xlsx"
    personnel_file.touch()
    employees = pd.DataFrame([
        {
            "matricule": "0001",
            "matricule_norm": "0001",
            "nom": "BEN SALEM",
            "prenom": "ALI",
            "full_name": "ALI BEN SALEM",
        }
    ])
    monkeypatch.setattr(backend_main, "PERSONNEL_FILE_PATH", personnel_file)
    monkeypatch.setattr(backend_main, "load_employees", lambda _: employees)
    monkeypatch.setattr(backend_main, "GraphAutoSync", _DisabledGraphSync)
    monkeypatch.setattr(backend_main, "PgVectorSearchEngine", lambda: object())
    scanned_pdf = _scanned_pdf_bytes()

    with TestClient(backend_main.app) as client:
        status = client.get("/api/ocr/status")
        assert status.status_code == 200
        assert status.json()["available"] is True

        extracted = client.post(
            "/api/extract-text",
            files={"document": ("scan.pdf", scanned_pdf, "application/pdf")},
        )
        assert extracted.status_code == 200
        assert extracted.json()["extraction_method"] == "tesseract_ocr"
        assert extracted.json()["ocr_page_count"] == 1
        assert "ATTESTATION" in extracted.json()["full_text"].upper()

        analyzed = client.post(
            "/api/analyze",
            files={"documents": ("scan.pdf", scanned_pdf, "application/pdf")},
        )
        assert analyzed.status_code == 200
        result = analyzed.json()["results"][0]
        assert result["classification"]["document_type"] == "attestation_travail"
        assert result["matching"]["employee_matricule"] == "0001"
        assert result["text_extraction"]["ocr_page_count"] == 1
