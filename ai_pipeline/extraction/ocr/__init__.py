"""Services OCR locaux utilisés par le lecteur de documents."""

from ai_pipeline.extraction.ocr.ocr_service import (
    extract_text_from_image_with_ocr,
    extract_text_from_pdf_with_ocr,
    get_ocr_status,
)

__all__ = [
    "extract_text_from_image_with_ocr",
    "extract_text_from_pdf_with_ocr",
    "get_ocr_status",
]
