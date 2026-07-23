"""Lecture du texte des documents numériques pris en charge."""

import subprocess
from pathlib import Path

import fitz
from docx import Document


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
    """Extrait le texte d'un PDF numérique, sans OCR."""
    parts = []

    with fitz.open(file_path) as pdf:
        for page in pdf:
            parts.append(page.get_text())

    return "\n".join(parts)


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
        method = "docx_parser"

    elif extension == ".pdf":
        text = extract_text_from_pdf(file_path)
        method = "pdf_text_parser"

    elif extension == ".doc":
        text = extract_text_from_doc(file_path)
        method = "doc_parser_antiword"

    else:
        return {
            "text": "",
            "method": "unsupported",
            "confidence": 0.0,
        }

    return {
        "text": text,
        "method": method,
        "confidence": 1.0 if text.strip() else 0.0,
    }
