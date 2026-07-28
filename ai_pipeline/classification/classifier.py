"""Classifieur explicable fondé sur les règles métier RH."""

from ai_pipeline.classification.rules import DOCUMENT_RULES
from ai_pipeline.extraction.text_cleaner import normalize_for_rules


def classify_document(text):
    """Classe un document et expose les mots-clés ayant contribué au score."""
    normalized_text = normalize_for_rules(text)
    scores = {}

    for document_type, rule in DOCUMENT_RULES.items():
        matched_keywords = []
        matched_weight = 0
        total_weight = sum(rule["keywords"].values())

        for keyword, weight in rule["keywords"].items():
            if normalize_for_rules(keyword) in normalized_text:
                matched_keywords.append(keyword)
                matched_weight += weight

        score = matched_weight / total_weight if total_weight else 0.0
        scores[document_type] = {
            "score": round(score, 3),
            "matched_weight": matched_weight,
            "matched_keywords": matched_keywords,
            "family": rule["family"],
        }

    best_type = max(
        scores,
        key=lambda document_type: (
            scores[document_type]["matched_weight"],
            scores[document_type]["score"],
        ),
    )

    if scores[best_type]["matched_weight"] == 0:
        return {
            "document_type": "unknown",
            "family": "unknown",
            "confidence": 0.0,
            "matched_keywords": [],
            "scores": scores,
        }

    return {
        "document_type": best_type,
        "family": scores[best_type]["family"],
        "confidence": round(scores[best_type]["score"], 2),
        "matched_keywords": scores[best_type]["matched_keywords"],
        "scores": scores,
    }
