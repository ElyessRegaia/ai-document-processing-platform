"""Outils et champs communs aux extracteurs de documents RH."""

import re

from ai_pipeline.matching.employee_matcher import normalize_matricule


def clean_value(value):
    if not isinstance(value, str):
        return value

    value = re.sub(r"\s+", " ", value)
    value = value.strip(" \t\r\n:;,.|-")

    return value or None


def normalize_person_name(value):
    value = clean_value(value)

    if not value:
        return None

    tokens = value.split()

    # Supprimer un caractère isolé provenant parfois de la mise en page Word.
    while tokens and len(tokens[-1]) == 1:
        tokens.pop()

    return " ".join(tokens) or None


def build_field(value, confidence=1.0):
    value = clean_value(value)

    return {
        "value": value,
        "confidence": confidence if value not in [None, ""] else 0.0,
        "needs_manual_input": value in [None, ""],
    }


def search_pattern(pattern, text, flags=re.IGNORECASE):
    match = re.search(pattern, text, flags)
    return clean_value(match.group(1)) if match else None


def extract_label_value(text, label_pattern, stop_labels, colon_required=True):
    """
    Extrait une valeur située après un libellé et l'arrête au libellé suivant.
    colon_required=True évite les faux positifs dans les longs contrats.
    """
    stops = "|".join(stop_labels)
    colon = r"\s*[:：]\s*" if colon_required else r"\s*[:：]?\s*"
    pattern = (
        rf"(?:{label_pattern}){colon}"
        rf"(.+?)(?=\s+(?:{stops})\s*[:：]?|$)"
    )

    return search_pattern(
        pattern,
        text,
        flags=re.IGNORECASE | re.DOTALL,
    )


def extract_common_fields(text):
    fields = {}

    matricule = search_pattern(
        r"matricule\s*[:：]?\s*\.?\s*([0-9]{1,8})",
        text,
    )
    fields["matricule"] = build_field(normalize_matricule(matricule))

    fields["qualification"] = build_field(
        extract_label_value(
            text,
            r"qualification",
            [
                r"affectation",
                r"service(?:\s+d['’]affectation)?",
                r"direction",
                r"objet",
                r"suite",
                r"vu",
                r"date",
                r"heure",
            ],
        )
    )

    fields["affectation"] = build_field(
        extract_label_value(
            text,
            r"affectation",
            [
                r"adresse",
                r"objet",
                r"qualification",
                r"service",
                r"direction",
                r"vu",
                r"suite",
            ],
        )
    )

    fields["service"] = build_field(
        extract_label_value(
            text,
            r"service(?:\s+d['’]affectation|\s+d['’]affectaion)?",
            [
                r"direction",
                r"objet",
                r"date",
                r"heure",
                r"lieu",
                r"suite",
                r"vu",
            ],
        )
    )

    fields["cin_number"] = build_field(
        search_pattern(
            r"(?:cin|carte\s+d['’]identit[ée]\s+nationale|titulaire\s+de\s+la\s+cin)"
            r"\s*(?:n[°o]\s*)?[:：]?\s*([0-9]{8})",
            text,
        )
    )

    return fields


def extract_recipient_name(text):
    value = extract_label_value(
        text,
        r"(?:a\s+l['’]attention\s+de(?:\s+(?:mr|mme|monsieur|madame)\.?)?|"
        r"adress[ée]\s+[aà]|destinataire)",
        [
            r"matricule",
            r"qualification",
            r"affectation",
            r"service",
            r"direction",
            r"objet",
            r"suite",
            r"vu",
        ],
        colon_required=False,
    )

    return normalize_person_name(value)
