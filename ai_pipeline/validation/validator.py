"""Préparation de la validation humaine des propositions de l'IA."""

PENDING_VALIDATION_STATUS = "pending_validation"


def prepare_human_validation(classification, extracted_fields, matching):
    """
    Détermine les points qui nécessitent l'attention d'un utilisateur RH.

    Cette fonction ne valide jamais automatiquement un document : l'IA produit
    uniquement une proposition qui reste en attente de décision humaine.
    """
    reasons = []

    if classification.get("document_type") == "unknown":
        reasons.append("classification_unknown")

    if extracted_fields.get("missing_fields"):
        reasons.append("missing_fields")

    if not matching.get("matched"):
        reasons.append("employee_not_matched")

    return {
        "status": PENDING_VALIDATION_STATUS,
        "requires_human_validation": True,
        "reasons": reasons,
    }
