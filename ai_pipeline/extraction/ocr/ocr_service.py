"""Orchestrateur OCR hybride pour images et PDF natifs/scannés."""

from pathlib import Path

import fitz

from ai_pipeline.extraction.ocr.config import get_tesseract_status
from ai_pipeline.extraction.ocr.pdf_renderer import render_pdf_page
from ai_pipeline.extraction.ocr.schemas import OcrDocumentResult, OcrPageResult
from ai_pipeline.extraction.ocr.tesseract_engine import read_image, recognize_image


DIGITAL_TEXT_THRESHOLD = 30
REVIEW_CONFIDENCE_THRESHOLD = 0.65


def _has_useful_native_text(text: str) -> bool:
    return sum(character.isalnum() for character in text) >= DIGITAL_TEXT_THRESHOLD


def _aggregate(
    pages: list[OcrPageResult],
    warnings: list[str] | None = None,
) -> OcrDocumentResult:
    warnings = warnings or []
    ocr_pages = [page for page in pages if page["method"] == "tesseract_ocr"]
    nonempty_pages = [page for page in pages if page["text"].strip()]
    confidence = (
        sum(page["confidence"] for page in nonempty_pages) / len(nonempty_pages)
        if nonempty_pages
        else 0.0
    )
    if not ocr_pages:
        method = "pdf_text_parser"
    elif len(ocr_pages) == len(pages):
        method = "tesseract_ocr"
    else:
        method = "pdf_hybrid_ocr"
    return {
        "text": "\n\n".join(page["text"].strip() for page in pages if page["text"].strip()),
        "method": method,
        "confidence": round(confidence, 4),
        "page_count": len(pages),
        "ocr_page_count": len(ocr_pages),
        "requires_review": bool(ocr_pages) and confidence < REVIEW_CONFIDENCE_THRESHOLD,
        "pages": pages,
        "warnings": warnings,
    }


def extract_text_from_image_with_ocr(file_path) -> OcrDocumentResult:
    text, confidence = recognize_image(read_image(file_path))
    page: OcrPageResult = {
        "page_number": 1,
        "text": text,
        "method": "tesseract_ocr",
        "confidence": confidence,
    }
    return _aggregate([page])


def extract_text_from_pdf_with_ocr(file_path, dpi: int = 300) -> OcrDocumentResult:
    pages: list[OcrPageResult] = []
    warnings: list[str] = []
    with fitz.open(file_path) as pdf:
        for page_index, pdf_page in enumerate(pdf):
            native_text = pdf_page.get_text("text").strip()
            if _has_useful_native_text(native_text):
                pages.append({
                    "page_number": page_index + 1,
                    "text": native_text,
                    "method": "pdf_text_parser",
                    "confidence": 1.0,
                })
                continue

            try:
                ocr_text, confidence = recognize_image(
                    render_pdf_page(pdf_page, dpi=dpi)
                )
                selected_text = ocr_text if len(ocr_text) >= len(native_text) else native_text
                pages.append({
                    "page_number": page_index + 1,
                    "text": selected_text,
                    "method": "tesseract_ocr",
                    "confidence": confidence if selected_text == ocr_text else 1.0,
                })
            except Exception as error:
                warnings.append(
                    f"Page {page_index + 1} non OCRisée : {error}"
                )
                pages.append({
                    "page_number": page_index + 1,
                    "text": native_text,
                    "method": "tesseract_ocr",
                    "confidence": 0.0,
                })
    return _aggregate(pages, warnings)


def get_ocr_status() -> dict:
    status = get_tesseract_status()
    status["supported_formats"] = ["pdf", "png", "jpg", "jpeg", "tif", "tiff"]
    status["review_confidence_threshold"] = REVIEW_CONFIDENCE_THRESHOLD
    status["project_model"] = "Tesseract local + prétraitement OpenCV"
    return status
