"""Extraction des champs d'une mise à pied."""

from ai_pipeline.extraction.extractors.common import (
    build_field,
    extract_common_fields,
    extract_recipient_name,
    search_pattern,
)


WORDS_TO_DAYS = {
    "un": "1",
    "une": "1",
    "deux": "2",
    "trois": "3",
}


def extract_mise_a_pied_fields(text):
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
            r"prend effet [aà] partir du\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    duree = search_pattern(
        r"mise [aà] pied (?:d['’]?|de\s+)?\s*"
        r"([0-9]{1,2}|un|une|deux|trois)\s+jour",
        text,
    )

    if not duree:
        duree = search_pattern(
            r"mise [aà] pied de\s+([0-9]{1,2})\s+jour",
            text,
        )

    if duree:
        duree = WORDS_TO_DAYS.get(duree.lower(), duree)

    fields["duree_jours"] = build_field(duree)
    fields["type_sanction"] = build_field("mise à pied")

    return fields
