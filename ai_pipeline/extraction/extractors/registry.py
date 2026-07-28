"""Registre des extracteurs et calcul de complétude des champs."""

from ai_pipeline.extraction.extractors.attestation_travail import (
    extract_attestation_travail_fields,
)
from ai_pipeline.extraction.extractors.avertissement import (
    extract_avertissement_fields,
)
from ai_pipeline.extraction.extractors.common import extract_common_fields
from ai_pipeline.extraction.extractors.contrat_cdi import (
    extract_contract_cdi_fields,
)
from ai_pipeline.extraction.extractors.mise_a_pied import (
    extract_mise_a_pied_fields,
)
from ai_pipeline.extraction.extractors.mise_en_demeure import (
    extract_mise_en_demeure_fields,
)
from ai_pipeline.extraction.extractors.questionnaire_disciplinaire import (
    extract_questionnaire_fields,
)
from ai_pipeline.extraction.extractors.suspension import (
    extract_suspension_fields,
)


EXPECTED_FIELDS = {
    "attestation_travail": [
        "nom_prenom",
        "cin_number",
        "fonction",
        "date_recrutement",
    ],
    "mise_en_demeure": [
        "nom_prenom",
        "matricule",
        "affectation",
        "adresse",
        "date_absence",
        "date_limite_reprise",
        "motif",
    ],
    "avertissement": [
        "nom_prenom",
        "matricule",
        "qualification",
        "affectation",
        "date_absence",
        "type_sanction",
        "inscription_dossier",
    ],
    "blame": [
        "nom_prenom",
        "matricule",
        "qualification",
        "affectation",
        "type_sanction",
        "inscription_dossier",
    ],
    "questionnaire_disciplinaire": [
        "nom_prenom",
        "matricule",
        "qualification",
        "service",
        "direction",
        "date_incident",
        "heure_incident",
        "lieu",
        "faits_reproches",
    ],
    "mise_a_pied": [
        "nom_prenom",
        "matricule",
        "qualification",
        "service",
        "date_questionnaire",
        "date_effet",
        "duree_jours",
        "type_sanction",
    ],
    "suspension": [
        "nom_prenom",
        "matricule",
        "qualification",
        "date_questionnaire",
        "date_effet",
        "type_sanction",
    ],
    "contrat_cdi": [
        "nom_prenom",
        "cin_number",
        "date_naissance",
        "adresse",
        "poste",
        "date_effet",
        "periode_essai",
        "salaire_brut",
        "type_contrat",
    ],
}


EXTRACTORS = {
    "contrat_cdi": extract_contract_cdi_fields,
    "attestation_travail": extract_attestation_travail_fields,
    "mise_en_demeure": extract_mise_en_demeure_fields,
    "questionnaire_disciplinaire": extract_questionnaire_fields,
    "mise_a_pied": extract_mise_a_pied_fields,
    "suspension": extract_suspension_fields,
    "avertissement": extract_avertissement_fields,
    "blame": lambda text: extract_avertissement_fields(text, sanction="blâme"),
}


def extract_fields(document_type, text):
    extractor = EXTRACTORS.get(document_type, extract_common_fields)
    fields = extractor(text)

    expected_fields = EXPECTED_FIELDS.get(
        document_type,
        list(fields.keys()),
    )

    missing_fields = [
        field_name
        for field_name in expected_fields
        if not fields.get(field_name, {}).get("value")
    ]

    completeness_score = (
        round(
            (len(expected_fields) - len(missing_fields)) / len(expected_fields),
            2,
        )
        if expected_fields
        else 0.0
    )

    return {
        "fields": fields,
        "completeness_score": completeness_score,
        # Conservé provisoirement pour ne pas casser les anciens consommateurs.
        "confidence": completeness_score,
        "expected_fields": expected_fields,
        "missing_fields": missing_fields,
    }
