"""Orchestrateur du pipeline local de Document Intelligence RH."""

from ai_pipeline.classification.classifier import classify_document
from ai_pipeline.extraction.document_reader import extract_text
from ai_pipeline.extraction.extractors import extract_fields
from ai_pipeline.extraction.text_cleaner import (
    clean_text,
    normalize_for_rules,
    remove_accents,
)
from ai_pipeline.matching.employee_matcher import (
    load_employees,
    match_employee,
    normalize_matricule,
)
from ai_pipeline.validation.validator import prepare_human_validation

__all__ = [
    "classify_document",
    "clean_text",
    "extract_fields",
    "load_employees",
    "match_employee",
    "normalize_for_rules",
    "normalize_matricule",
    "process_document_with_matching",
    "remove_accents",
]


def process_document_with_matching(file_path, employees_df):
    """Orchestre la lecture, l'analyse et le rapprochement d'un document."""
    extraction = extract_text(file_path)
    cleaned = clean_text(extraction["text"])

    classification = classify_document(cleaned)
    extracted_fields = extract_fields(
        classification["document_type"],
        cleaned,
    )
    matching = match_employee(extracted_fields, employees_df)
    validation = prepare_human_validation(
        classification,
        extracted_fields,
        matching,
    )

    return {
        "file_path": file_path,
        "text_extraction": {
            "method": extraction["method"],
            "confidence": extraction["confidence"],
            "page_count": extraction.get("page_count", 1),
            "ocr_page_count": extraction.get("ocr_page_count", 0),
            "requires_review": extraction.get("requires_review", False),
            "pages": extraction.get("pages", []),
            "warnings": extraction.get("warnings", []),
        },
        "classification": classification,
        "extracted_fields": extracted_fields,
        "matching": matching,
        "full_text": cleaned,
        "text_preview": cleaned[:500],
        # La décision finale appartient toujours à un utilisateur RH.
        "status": validation["status"],
    }
