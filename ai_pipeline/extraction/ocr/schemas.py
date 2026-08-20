"""Types partagés par les composants OCR."""

from typing import TypedDict


class OcrPageResult(TypedDict):
    page_number: int
    text: str
    method: str
    confidence: float


class OcrDocumentResult(TypedDict):
    text: str
    method: str
    confidence: float
    page_count: int
    ocr_page_count: int
    requires_review: bool
    pages: list[OcrPageResult]
    warnings: list[str]
