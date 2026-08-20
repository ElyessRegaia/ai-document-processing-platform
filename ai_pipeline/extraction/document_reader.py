"""Lecture des documents numériques et scannés pris en charge."""

import subprocess
from pathlib import Path

from docx import Document

from ai_pipeline.extraction.ocr import (
    extract_text_from_image_with_ocr,
    extract_text_from_pdf_with_ocr,
)


def extract_text_from_docx(file_path):
    """Extrait le texte des paragraphes et des tableaux d'un DOCX numérique."""
    doc = Document(file_path)
    texts = []

    for paragraph in doc.paragraphs:
        txt = paragraph.text.strip()
        if txt:
            texts.append(txt)

    for table in doc.tables:
        for row in table.rows:
            row_values = [
                cell.text.strip()
                for cell in row.cells
                if cell.text.strip()
            ]
            if row_values:
                texts.append(" | ".join(row_values))

    return "\n".join(texts)


def extract_text_from_pdf(file_path):
    """Extrait un PDF natif et OCRise uniquement ses pages scannées."""
    return extract_text_from_pdf_with_ocr(file_path)["text"]


def extract_text_from_doc(file_path):
    """Extrait le texte d'un ancien fichier DOC avec antiword, sans OCR."""
    try:
        result = subprocess.run(
            ["antiword", file_path],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            check=False,
        )
        return result.stdout
    except Exception:
        return ""


def extract_text(file_path):
    """Sélectionne le lecteur approprié selon l'extension du fichier."""
    extension = Path(file_path).suffix.lower()

    if extension == ".docx":
        text = extract_text_from_docx(file_path)
        result = {
            "text": text,
            "method": "docx_parser",
            "confidence": 1.0 if text.strip() else 0.0,
            "page_count": 1,
            "ocr_page_count": 0,
            "requires_review": False,
            "pages": [],
            "warnings": [],
        }

    elif extension == ".pdf":
        result = extract_text_from_pdf_with_ocr(file_path)

    elif extension == ".doc":
        text = extract_text_from_doc(file_path)
        result = {
            "text": text,
            "method": "doc_parser_antiword",
            "confidence": 1.0 if text.strip() else 0.0,
            "page_count": 1,
            "ocr_page_count": 0,
            "requires_review": False,
            "pages": [],
            "warnings": [],
        }

    elif extension in {".png", ".jpg", ".jpeg", ".tif", ".tiff"}:
        result = extract_text_from_image_with_ocr(file_path)

    else:
        return {
            "text": "",
            "method": "unsupported",
            "confidence": 0.0,
            "page_count": 0,
            "ocr_page_count": 0,
            "requires_review": True,
            "pages": [],
            "warnings": [f"Extension non prise en charge : {extension}"],
        }

    return result
