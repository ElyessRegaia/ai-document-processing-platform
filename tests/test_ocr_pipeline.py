from pathlib import Path

import fitz
import pytest
from PIL import Image, ImageDraw, ImageFont

from ai_pipeline.extraction.document_reader import extract_text
from ai_pipeline.extraction.ocr import get_ocr_status
from ai_pipeline.pipeline import process_document_with_matching


OCR_TEXT = """ATTESTATION DE TRAVAIL
Matricule : 0001
Nous attestons que ALI BEN SALEM fait partie du personnel.
Fonction : Technicien
Date d'embauche : 01/01/2020
Pour servir et valoir ce que de droit.
"""


def _font(size: int = 36):
    candidates = [
        Path(r"C:\Windows\Fonts\arial.ttf"),
        Path("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"),
    ]
    for candidate in candidates:
        if candidate.exists():
            return ImageFont.truetype(str(candidate), size=size)
    return ImageFont.load_default()


def _create_scan(path: Path) -> Path:
    image = Image.new("RGB", (1800, 1200), "white")
    draw = ImageDraw.Draw(image)
    draw.multiline_text(
        (100, 100),
        OCR_TEXT,
        fill="black",
        font=_font(),
        spacing=24,
    )
    image.save(path, format="PNG", dpi=(300, 300))
    return path


def _create_scanned_pdf(path: Path) -> Path:
    scan = _create_scan(path.with_suffix(".png"))
    image_bytes = scan.read_bytes()
    document = fitz.open()
    page = document.new_page(width=595, height=842)
    page.insert_image(page.rect, stream=image_bytes)
    document.save(path)
    document.close()
    return path


@pytest.fixture(autouse=True)
def require_tesseract():
    if not get_ocr_status()["available"]:
        pytest.skip("Tesseract n'est pas installé")


def test_image_ocr_extracts_text_and_confidence(tmp_path):
    image_path = _create_scan(tmp_path / "attestation.png")

    result = extract_text(image_path)

    assert result["method"] == "tesseract_ocr"
    assert result["ocr_page_count"] == 1
    assert result["confidence"] > 0.70
    assert "ATTESTATION DE TRAVAIL" in result["text"].upper()
    assert "0001" in result["text"]


def test_scanned_pdf_uses_ocr_and_pipeline_matches_employee(
    tmp_path,
    employees_df,
):
    pdf_path = _create_scanned_pdf(tmp_path / "scan_sans_texte.pdf")

    native_pdf = fitz.open(pdf_path)
    assert native_pdf[0].get_text().strip() == ""
    native_pdf.close()

    result = process_document_with_matching(str(pdf_path), employees_df)

    assert result["text_extraction"]["method"] == "tesseract_ocr"
    assert result["text_extraction"]["ocr_page_count"] == 1
    assert result["classification"]["document_type"] == "attestation_travail"
    assert result["matching"]["matched"] is True
    assert result["matching"]["employee_matricule"] == "0001"


def test_digital_pdf_does_not_run_ocr(tmp_path):
    pdf_path = tmp_path / "pdf_numerique.pdf"
    document = fitz.open()
    page = document.new_page()
    page.insert_text(
        (72, 72),
        "ATTESTATION DE TRAVAIL - document numerique avec suffisamment de texte",
    )
    document.save(pdf_path)
    document.close()

    result = extract_text(pdf_path)

    assert result["method"] == "pdf_text_parser"
    assert result["ocr_page_count"] == 0
    assert result["confidence"] == 1.0


def test_ocr_status_reports_required_languages():
    status = get_ocr_status()

    assert status["available"] is True
    assert "fra" in status["languages"]
    assert "eng" in status["languages"]
