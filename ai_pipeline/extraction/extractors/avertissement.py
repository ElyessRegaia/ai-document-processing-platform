"""Extraction des champs des avertissements et blâmes."""

from ai_pipeline.extraction.extractors.common import (
    build_field,
    extract_common_fields,
    extract_recipient_name,
    search_pattern,
)
from ai_pipeline.extraction.text_cleaner import normalize_for_rules


def extract_avertissement_fields(text, sanction="avertissement"):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(extract_recipient_name(text))

    fields["date_absence"] = build_field(
        search_pattern(
            r"absence enregistr[ée]e le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["date_fait"] = build_field(
        search_pattern(
            r"(?:manquement professionnel|faits?)\s+"
            r"(?:constat[ée]s?|enregistr[ée]s?)\s+le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["type_sanction"] = build_field(sanction)

    fields["inscription_dossier"] = build_field(
        "oui" if "inscription au dossier" in normalize_for_rules(text) else None,
        0.9,
    )

    return fields
