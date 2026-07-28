import pytest

from ai_pipeline.classification.classifier import classify_document


@pytest.mark.parametrize(
    ("expected_type", "text"),
    [
        (
            "attestation_travail",
            "Attestation de travail. Fait partie du personnel. "
            "Carte d'identité nationale. "
            "Pour servir et valoir ce que de droit.",
        ),
        (
            "mise_en_demeure",
            "Mise en demeure par lettre recommandée pour abandon de poste. "
            "Absent depuis le 01/01/2026 sans aucune justification.",
        ),
        (
            "avertissement",
            "Article unique : un avertissement pour absence enregistrée. "
            "Aucun justificatif sous 48 h. Inscription au dossier.",
        ),
        (
            "blame",
            "Article unique : un blâme constitue une sanction de blâme "
            "avec inscription au dossier.",
        ),
        (
            "questionnaire_disciplinaire",
            "Questionnaire : circonstances de l'incident, faits reprochés, "
            "réponse de l'employé, proposition du chef hiérarchique "
            "et décision de la direction.",
        ),
        (
            "mise_a_pied",
            "Décision de mise à pied privative de toute rémunération. "
            "Article premier. Questionnaire qui vous a été adressé. "
            "Prend effet à partir du 01/02/2026.",
        ),
        (
            "suspension",
            "Décision de suspension pour vous suspendre de votre fonction. "
            "Comparution devant le conseil de discipline. "
            "Questionnaire qui vous a été adressé.",
        ),
        (
            "contrat_cdi",
            "Contrat de travail à durée indéterminée. Article 1er. "
            "Engagement avec rémunération mensuelle brute.",
        ),
    ],
)
def test_classify_document_recognizes_supported_types(expected_type, text):
    result = classify_document(text)

    assert result["document_type"] == expected_type
    assert result["confidence"] > 0
    assert result["matched_keywords"]


def test_classify_document_returns_unknown_without_matching_keyword():
    result = classify_document("Compte rendu de réunion sans contenu RH.")

    assert result["document_type"] == "unknown"
    assert result["confidence"] == 0.0
    assert result["matched_keywords"] == []
