"""Extraction des champs d'un contrat CDI."""

import re

from ai_pipeline.extraction.extractors.common import (
    build_field,
    extract_common_fields,
    normalize_person_name,
    search_pattern,
)


def extract_contract_cdi_fields(text):
    fields = extract_common_fields(text)

    nom_prenom = search_pattern(
        r"(?:madame|monsieur)\s*:\s*"
        r"([A-Za-zÀ-ÿ][A-Za-zÀ-ÿ\s\-]+?)"
        r"(?=\s+(?:n[ée]e?\s+le|titulaire|demeurant|ci-apr[eè]s))",
        text,
    )

    if not nom_prenom:
        nom_prenom = search_pattern(
            r"engage\s+(?:madame|monsieur)\s+"
            r"([A-Za-zÀ-ÿ][A-Za-zÀ-ÿ\s\-]+?)\s+en\s+qualit[ée]",
            text,
        )

    fields["nom_prenom"] = build_field(normalize_person_name(nom_prenom))

    fields["date_naissance"] = build_field(
        search_pattern(
            r"N[ée]e?\s+le\s*[:：]?\s*"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["adresse"] = build_field(
        search_pattern(
            r"Demeurant\s*[:：]?\s*(.+?)"
            r"(?=\s+Ci-apr[eè]s|\s+D['’]autre part|\s+Il a [ée]t[ée] convenu)",
            text,
            flags=re.IGNORECASE | re.DOTALL,
        )
    )

    fields["poste"] = build_field(
        search_pattern(
            r"engage\s+(?:Madame|Monsieur)\s+.+?\s+"
            r"en\s+qualit[ée]\s+de\s+[«\"]?\s*([^»\".]+)",
            text,
            flags=re.IGNORECASE | re.DOTALL,
        )
    )

    fields["date_effet"] = build_field(
        search_pattern(
            r"prenant effet le\s*"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text,
        )
    )

    fields["periode_essai"] = build_field(
        search_pattern(
            r"p[ée]riode d['’]essai de\s+([0-9]{1,2})\s+mois",
            text,
        )
    )

    fields["salaire_brut"] = build_field(
        search_pattern(
            r"r[ée]mun[ée]ration mensuelle brute de\s*"
            r"\(?\s*([0-9.,]+)\s*\)?",
            text,
        )
    )

    fields["type_contrat"] = build_field("CDI")

    return fields
