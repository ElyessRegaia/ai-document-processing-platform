"""Extraction des champs d'une suspension."""

from ai_pipeline.extraction.extractors.common import (
    build_field,
    extract_common_fields,
    extract_recipient_name,
    search_pattern,
)
from ai_pipeline.extraction.text_cleaner import normalize_for_rules


def extract_suspension_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(extract_recipient_name(text))

    fields["date_questionnaire"] = build_field(
        search_pattern(
            r"questionnaire qui vous a [ée]t[ée] adress[ée] "
            r"en date du\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["date_effet"] = build_field(
        search_pattern(
            r"[aà] partir du\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["type_sanction"] = build_field("suspension")

    fields["motif"] = build_field(
        (
            "comparution devant le conseil de discipline"
            if "conseil de discipline" in normalize_for_rules(text)
            else None
        ),
        0.8,
    )

    return fields
