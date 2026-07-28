"""Extraction des champs d'une attestation de travail."""

import re

from ai_pipeline.extraction.extractors.common import (
    build_field,
    extract_common_fields,
    normalize_person_name,
    search_pattern,
)


def extract_attestation_travail_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(
        normalize_person_name(
            search_pattern(
                r"atteste\s+par\s+la\s+pr[ée]sente\s*que\s+"
                r"(.+?),\s*d[ée]tenteur",
                text,
                flags=re.IGNORECASE | re.DOTALL,
            )
        )
    )

    fields["fonction"] = build_field(
        search_pattern(
            r"en qualit[ée] de\s+(.+?)\s+et ce depuis",
            text,
            flags=re.IGNORECASE | re.DOTALL,
        )
    )

    fields["date_recrutement"] = build_field(
        search_pattern(
            r"et ce depuis le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    return fields
