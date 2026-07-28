"""Extraction des champs d'un questionnaire disciplinaire."""

import re

from ai_pipeline.extraction.extractors.common import (
    build_field,
    extract_common_fields,
    extract_label_value,
    extract_recipient_name,
    search_pattern,
)


def extract_questionnaire_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(extract_recipient_name(text))

    fields["direction"] = build_field(
        extract_label_value(
            text,
            r"direction",
            [
                r"les circonstances",
                r"date",
                r"heure",
                r"lieu",
            ],
        )
    )

    fields["date_incident"] = build_field(
        search_pattern(
            r"Date\s*[:：]?\s*"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["heure_incident"] = build_field(
        search_pattern(
            r"Heure\s*[:：]?\s*"
            r"([0-9]{1,2}\s*[:hH]\s*[0-9]{0,2})",
            text,
        )
    )

    fields["lieu"] = build_field(
        extract_label_value(
            text,
            r"lieu",
            [
                r"personnes pr[ée]sentes",
                r"supports justificatifs",
                r"faits reproch[ée]s",
            ],
        )
    )

    fields["personnes_presentes"] = build_field(
        extract_label_value(
            text,
            r"personnes pr[ée]sentes lors de l['’]incident",
            [
                r"supports justificatifs",
                r"faits reproch[ée]s",
            ],
        )
    )

    fields["supports_justificatifs"] = build_field(
        extract_label_value(
            text,
            r"supports justificatifs de l['’]incident(?:\s*\([^)]*\))?",
            [
                r"faits reproch[ée]s",
                r"nous vous prions",
            ],
        )
    )

    fields["faits_reproches"] = build_field(
        search_pattern(
            r"Faits reproch[ée]s\s*[:：]?\s*"
            r"(.+?)(?=\s+Nous vous prions)",
            text,
            flags=re.IGNORECASE | re.DOTALL,
        )
    )

    fields["reponse_employe"] = build_field(
        search_pattern(
            r"R[ée]ponse de l['’]employ[ée]\(e\)\s*[:：]?\s*"
            r"(.+?)(?=\s+(?:Signature de l['’]employ[ée]|"
            r"Proposition du chef))",
            text,
            flags=re.IGNORECASE | re.DOTALL,
        )
    )

    fields["proposition_sanction"] = build_field(
        search_pattern(
            r"Proposition du chef hi[ée]rarchique\s*[:：]?\s*"
            r"(.+?)(?=\s+(?:Pr[ée]nom & nom|"
            r"D[ée]cision de la Direction))",
            text,
            flags=re.IGNORECASE | re.DOTALL,
        )
    )

    fields["decision_direction"] = build_field(
        search_pattern(
            r"D[ée]cision de la Direction\s*[:：]?\s*(.+)$",
            text,
            flags=re.IGNORECASE | re.DOTALL,
        )
    )

    return fields
