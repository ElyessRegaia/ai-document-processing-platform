"""Extraction des champs d'une mise en demeure."""

import re

from ai_pipeline.extraction.extractors.common import (
    build_field,
    extract_common_fields,
    normalize_person_name,
    search_pattern,
)


def extract_mise_en_demeure_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(
        normalize_person_name(
            search_pattern(
                r"(?:Mme|Mr|M\.|Monsieur|Madame)\s+"
                r"([A-Za-zÀ-ÿ\s\-]+?)\s+Matricule",
                text,
                flags=re.IGNORECASE | re.DOTALL,
            )
        )
    )

    fields["adresse"] = build_field(
        search_pattern(
            r"Adresse\s*[:：]?\s*(.+?)(?=\s+OBJET)",
            text,
            flags=re.IGNORECASE | re.DOTALL,
        )
    )

    fields["date_absence"] = build_field(
        search_pattern(
            r"absent(?:e)?\s+depuis\s+le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["date_limite_reprise"] = build_field(
        search_pattern(
            r"au plus tard le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["motif"] = build_field(
        "absence sans justification",
        0.8,
    )

    return fields
