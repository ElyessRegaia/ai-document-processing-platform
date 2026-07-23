"""Pipeline locale de Document Intelligence RH.

Cette version provient du notebook Colab, sans cellules de test,
sans TEST_EXPECTATIONS et sans dépendance à Google Colab.
"""

import os
import re
import json
import subprocess
import unicodedata

import pandas as pd
import fitz  # PyMuPDF
from docx import Document
from rapidfuzz import fuzz, process


def extract_text_from_docx(file_path):
    """Extrait le texte des paragraphes et des tableaux d'un DOCX numérique."""
    doc = Document(file_path)
    texts = []

    for paragraph in doc.paragraphs:
        txt = paragraph.text.strip()
        if txt:
            texts.append(txt)

    for table in doc.tables:
        for row in table.rows:
            row_values = [
                cell.text.strip()
                for cell in row.cells
                if cell.text.strip()
            ]
            if row_values:
                texts.append(" | ".join(row_values))

    return "\n".join(texts)


def extract_text_from_pdf(file_path):
    """Prévu pour les PDF numériques, sans OCR."""
    parts = []

    with fitz.open(file_path) as pdf:
        for page in pdf:
            parts.append(page.get_text())

    return "\n".join(parts)


def extract_text_from_doc(file_path):
    """Prévu pour les anciens fichiers .doc avec antiword, sans OCR."""
    try:
        result = subprocess.run(
            ["antiword", file_path],
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
            text=True,
            check=False
        )
        return result.stdout
    except Exception:
        return ""


def extract_text(file_path):
    ext = os.path.splitext(file_path)[1].lower()

    if ext == ".docx":
        text = extract_text_from_docx(file_path)
        method = "docx_parser"

    elif ext == ".pdf":
        text = extract_text_from_pdf(file_path)
        method = "pdf_text_parser"

    elif ext == ".doc":
        text = extract_text_from_doc(file_path)
        method = "doc_parser_antiword"

    else:
        return {
            "text": "",
            "method": "unsupported",
            "confidence": 0.0
        }

    return {
        "text": text,
        "method": method,
        "confidence": 1.0 if text.strip() else 0.0
    }


def remove_accents(text):
    normalized = unicodedata.normalize("NFD", text)
    return "".join(
        c for c in normalized
        if unicodedata.category(c) != "Mn"
    )


def clean_text(text):
    if not text:
        return ""

    text = text.replace("\xa0", " ")
    text = text.replace("\t", " ")
    text = re.sub(r"[.…]{3,}", " ", text)
    text = re.sub(r"\s+", " ", text)

    return text.strip()


def normalize_for_rules(text):
    """Normalisation utilisée uniquement pour les règles de classification."""
    text = clean_text(text).lower()
    text = text.replace("’", "'").replace("‘", "'").replace("œ", "oe")
    text = remove_accents(text)
    text = re.sub(r"[^\w\s']", " ", text)
    text = re.sub(r"\s+", " ", text)
    return text.strip()


def normalize_matricule(value):
    """Normalise toujours un matricule RH sur 4 chiffres."""
    if value is None or pd.isna(value):
        return None

    value = str(value).strip()

    if value.endswith(".0"):
        value = value[:-2]

    value = re.sub(r"\D", "", value)

    if not value:
        return None

    return value.zfill(4)


# Les poids élevés sont attribués aux titres et formulations très discriminantes.
# La classification se base uniquement sur le contenu du document.

DOCUMENT_RULES = {
    "contrat_cdi": {
        "family": "contrat",
        "keywords": {
            "contrat de travail a duree indeterminee": 4,
            "duree indeterminee": 3,
            "article 1er": 1,
            "engagement": 1,
            "remuneration mensuelle brute": 1
        }
    },

    "attestation_travail": {
        "family": "attestation",
        "keywords": {
            "attestation de travail": 4,
            "fait partie du personnel": 2,
            "carte d'identite nationale": 1,
            "pour servir et valoir ce que de droit": 2
        }
    },

    "mise_en_demeure": {
        "family": "disciplinaire",
        "keywords": {
            "mise en demeure": 4,
            "abandon de poste": 3,
            "lettre recommandee": 1,
            "absente depuis": 1,
            "absent depuis": 1,
            "sans aucune justification": 1
        }
    },

    "mise_a_pied": {
        "family": "disciplinaire",
        "keywords": {
            "mise a pied": 4,
            "privative de toute remuneration": 3,
            "article premier": 1,
            "questionnaire qui vous a ete adresse": 1,
            "prend effet a partir": 2
        }
    },

    "suspension": {
        "family": "disciplinaire",
        "keywords": {
            "decision de suspension": 4,
            "suspendre de votre fonction": 3,
            "comparution devant le conseil de discipline": 2,
            "questionnaire qui vous a ete adresse": 1
        }
    },

    "blame": {
        "family": "disciplinaire",
        "keywords": {
            "blame": 4,
            "un blame": 3,
            "sanction de blame": 2,
            "inscription au dossier": 1,
            "article unique": 1
        }
    },

    "avertissement": {
        "family": "disciplinaire",
        "keywords": {
            "avertissement": 4,
            "un avertissement": 3,
            "inscription au dossier": 2,
            "absence enregistree": 1,
            "aucun justificatif": 1,
            "48 h": 1
        }
    },

    "questionnaire_disciplinaire": {
        "family": "disciplinaire",
        "keywords": {
            "questionnaire": 4,
            "circonstances de l'incident": 3,
            "faits reproches": 2,
            "reponse de l'employe": 1,
            "proposition du chef hierarchique": 1,
            "decision de la direction": 1
        }
    }
}


def classify_document(text):
    normalized_text = normalize_for_rules(text)
    scores = {}

    for document_type, rule in DOCUMENT_RULES.items():
        matched_keywords = []
        matched_weight = 0
        total_weight = sum(rule["keywords"].values())

        for keyword, weight in rule["keywords"].items():
            if normalize_for_rules(keyword) in normalized_text:
                matched_keywords.append(keyword)
                matched_weight += weight

        score = matched_weight / total_weight if total_weight else 0.0

        scores[document_type] = {
            "score": round(score, 3),
            "matched_weight": matched_weight,
            "matched_keywords": matched_keywords,
            "family": rule["family"]
        }

    best_type = max(
        scores,
        key=lambda document_type: (
            scores[document_type]["matched_weight"],
            scores[document_type]["score"]
        )
    )

    if scores[best_type]["matched_weight"] == 0:
        return {
            "document_type": "unknown",
            "family": "unknown",
            "confidence": 0.0,
            "matched_keywords": [],
            "scores": scores
        }

    return {
        "document_type": best_type,
        "family": scores[best_type]["family"],
        "confidence": round(scores[best_type]["score"], 2),
        "matched_keywords": scores[best_type]["matched_keywords"],
        "scores": scores
    }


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
        "needs_manual_input": value in [None, ""]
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
        flags=re.IGNORECASE | re.DOTALL
    )


def extract_common_fields(text):
    fields = {}

    matricule = search_pattern(
        r"matricule\s*[:：]?\s*\.?\s*([0-9]{1,8})",
        text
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
                r"heure"
            ]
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
                r"suite"
            ]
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
                r"vu"
            ]
        )
    )

    fields["cin_number"] = build_field(
        search_pattern(
            r"(?:cin|carte\s+d['’]identit[ée]\s+nationale|titulaire\s+de\s+la\s+cin)"
            r"\s*(?:n[°o]\s*)?[:：]?\s*([0-9]{8})",
            text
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
            r"vu"
        ],
        colon_required=False
    )

    return normalize_person_name(value)


def extract_contract_cdi_fields(text):
    fields = extract_common_fields(text)

    nom_prenom = search_pattern(
        r"(?:madame|monsieur)\s*:\s*"
        r"([A-Za-zÀ-ÿ][A-Za-zÀ-ÿ\s\-]+?)"
        r"(?=\s+(?:n[ée]e?\s+le|titulaire|demeurant|ci-apr[eè]s))",
        text
    )

    if not nom_prenom:
        nom_prenom = search_pattern(
            r"engage\s+(?:madame|monsieur)\s+"
            r"([A-Za-zÀ-ÿ][A-Za-zÀ-ÿ\s\-]+?)\s+en\s+qualit[ée]",
            text
        )

    fields["nom_prenom"] = build_field(normalize_person_name(nom_prenom))

    fields["date_naissance"] = build_field(
        search_pattern(
            r"N[ée]e?\s+le\s*[:：]?\s*"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["adresse"] = build_field(
        search_pattern(
            r"Demeurant\s*[:：]?\s*(.+?)"
            r"(?=\s+Ci-apr[eè]s|\s+D['’]autre part|\s+Il a [ée]t[ée] convenu)",
            text,
            flags=re.IGNORECASE | re.DOTALL
        )
    )

    fields["poste"] = build_field(
        search_pattern(
            r"engage\s+(?:Madame|Monsieur)\s+.+?\s+"
            r"en\s+qualit[ée]\s+de\s+[«\"]?\s*([^»\".]+)",
            text,
            flags=re.IGNORECASE | re.DOTALL
        )
    )

    fields["date_effet"] = build_field(
        search_pattern(
            r"prenant effet le\s*"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["periode_essai"] = build_field(
        search_pattern(
            r"p[ée]riode d['’]essai de\s+([0-9]{1,2})\s+mois",
            text
        )
    )

    fields["salaire_brut"] = build_field(
        search_pattern(
            r"r[ée]mun[ée]ration mensuelle brute de\s*"
            r"\(?\s*([0-9.,]+)\s*\)?",
            text
        )
    )

    fields["type_contrat"] = build_field("CDI")

    return fields


def extract_attestation_travail_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(
        normalize_person_name(
            search_pattern(
                r"atteste\s+par\s+la\s+pr[ée]sente\s*que\s+"
                r"(.+?),\s*d[ée]tenteur",
                text,
                flags=re.IGNORECASE | re.DOTALL
            )
        )
    )

    fields["fonction"] = build_field(
        search_pattern(
            r"en qualit[ée] de\s+(.+?)\s+et ce depuis",
            text,
            flags=re.IGNORECASE | re.DOTALL
        )
    )

    fields["date_recrutement"] = build_field(
        search_pattern(
            r"et ce depuis le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    return fields


def extract_mise_en_demeure_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(
        normalize_person_name(
            search_pattern(
                r"(?:Mme|Mr|M\.|Monsieur|Madame)\s+"
                r"([A-Za-zÀ-ÿ\s\-]+?)\s+Matricule",
                text,
                flags=re.IGNORECASE | re.DOTALL
            )
        )
    )

    fields["adresse"] = build_field(
        search_pattern(
            r"Adresse\s*[:：]?\s*(.+?)(?=\s+OBJET)",
            text,
            flags=re.IGNORECASE | re.DOTALL
        )
    )

    fields["date_absence"] = build_field(
        search_pattern(
            r"absent(?:e)?\s+depuis\s+le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["date_limite_reprise"] = build_field(
        search_pattern(
            r"au plus tard le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["motif"] = build_field(
        "absence sans justification",
        0.8
    )

    return fields


def extract_avertissement_fields(text, sanction="avertissement"):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(
        extract_recipient_name(text)
    )

    fields["date_absence"] = build_field(
        search_pattern(
            r"absence enregistr[ée]e le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["date_fait"] = build_field(
        search_pattern(
            r"(?:manquement professionnel|faits?)\s+"
            r"(?:constat[ée]s?|enregistr[ée]s?)\s+le\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["type_sanction"] = build_field(sanction)

    fields["inscription_dossier"] = build_field(
        "oui"
        if "inscription au dossier" in normalize_for_rules(text)
        else None,
        0.9
    )

    return fields


def extract_questionnaire_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(
        extract_recipient_name(text)
    )

    fields["direction"] = build_field(
        extract_label_value(
            text,
            r"direction",
            [
                r"les circonstances",
                r"date",
                r"heure",
                r"lieu"
            ]
        )
    )

    fields["date_incident"] = build_field(
        search_pattern(
            r"Date\s*[:：]?\s*"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["heure_incident"] = build_field(
        search_pattern(
            r"Heure\s*[:：]?\s*"
            r"([0-9]{1,2}\s*[:hH]\s*[0-9]{0,2})",
            text
        )
    )

    fields["lieu"] = build_field(
        extract_label_value(
            text,
            r"lieu",
            [
                r"personnes pr[ée]sentes",
                r"supports justificatifs",
                r"faits reproch[ée]s"
            ]
        )
    )

    fields["personnes_presentes"] = build_field(
        extract_label_value(
            text,
            r"personnes pr[ée]sentes lors de l['’]incident",
            [
                r"supports justificatifs",
                r"faits reproch[ée]s"
            ]
        )
    )

    fields["supports_justificatifs"] = build_field(
        extract_label_value(
            text,
            r"supports justificatifs de l['’]incident(?:\s*\([^)]*\))?",
            [
                r"faits reproch[ée]s",
                r"nous vous prions"
            ]
        )
    )

    fields["faits_reproches"] = build_field(
        search_pattern(
            r"Faits reproch[ée]s\s*[:：]?\s*"
            r"(.+?)(?=\s+Nous vous prions)",
            text,
            flags=re.IGNORECASE | re.DOTALL
        )
    )

    fields["reponse_employe"] = build_field(
        search_pattern(
            r"R[ée]ponse de l['’]employ[ée]\(e\)\s*[:：]?\s*"
            r"(.+?)(?=\s+(?:Signature de l['’]employ[ée]|"
            r"Proposition du chef))",
            text,
            flags=re.IGNORECASE | re.DOTALL
        )
    )

    fields["proposition_sanction"] = build_field(
        search_pattern(
            r"Proposition du chef hi[ée]rarchique\s*[:：]?\s*"
            r"(.+?)(?=\s+(?:Pr[ée]nom & nom|"
            r"D[ée]cision de la Direction))",
            text,
            flags=re.IGNORECASE | re.DOTALL
        )
    )

    fields["decision_direction"] = build_field(
        search_pattern(
            r"D[ée]cision de la Direction\s*[:：]?\s*(.+)$",
            text,
            flags=re.IGNORECASE | re.DOTALL
        )
    )

    return fields


WORDS_TO_DAYS = {
    "un": "1",
    "une": "1",
    "deux": "2",
    "trois": "3"
}


def extract_mise_a_pied_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(
        extract_recipient_name(text)
    )

    fields["date_questionnaire"] = build_field(
        search_pattern(
            r"questionnaire qui vous a [ée]t[ée] adress[ée] "
            r"en date du\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["date_effet"] = build_field(
        search_pattern(
            r"prend effet [aà] partir du\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    duree = search_pattern(
        r"mise [aà] pied (?:d['’]?|de\s+)?\s*"
        r"([0-9]{1,2}|un|une|deux|trois)\s+jour",
        text
    )

    if not duree:
        duree = search_pattern(
            r"mise [aà] pied de\s+([0-9]{1,2})\s+jour",
            text
        )

    if duree:
        duree = WORDS_TO_DAYS.get(duree.lower(), duree)

    fields["duree_jours"] = build_field(duree)
    fields["type_sanction"] = build_field("mise à pied")

    return fields


def extract_suspension_fields(text):
    fields = extract_common_fields(text)

    fields["nom_prenom"] = build_field(
        extract_recipient_name(text)
    )

    fields["date_questionnaire"] = build_field(
        search_pattern(
            r"questionnaire qui vous a [ée]t[ée] adress[ée] "
            r"en date du\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["date_effet"] = build_field(
        search_pattern(
            r"[aà] partir du\s+"
            r"([0-9]{2}[-/][0-9]{2}[-/][0-9]{4})",
            text
        )
    )

    fields["type_sanction"] = build_field("suspension")

    fields["motif"] = build_field(
        "comparution devant le conseil de discipline"
        if "conseil de discipline" in normalize_for_rules(text)
        else None,
        0.8
    )

    return fields


EXPECTED_FIELDS = {
    "attestation_travail": [
        "nom_prenom",
        "cin_number",
        "fonction",
        "date_recrutement"
    ],

    "mise_en_demeure": [
        "nom_prenom",
        "matricule",
        "affectation",
        "adresse",
        "date_absence",
        "date_limite_reprise",
        "motif"
    ],

    "avertissement": [
        "nom_prenom",
        "matricule",
        "qualification",
        "affectation",
        "date_absence",
        "type_sanction",
        "inscription_dossier"
    ],

    "blame": [
        "nom_prenom",
        "matricule",
        "qualification",
        "affectation",
        "type_sanction",
        "inscription_dossier"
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
        "faits_reproches"
    ],

    "mise_a_pied": [
        "nom_prenom",
        "matricule",
        "qualification",
        "service",
        "date_questionnaire",
        "date_effet",
        "duree_jours",
        "type_sanction"
    ],

    "suspension": [
        "nom_prenom",
        "matricule",
        "qualification",
        "date_questionnaire",
        "date_effet",
        "type_sanction"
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
        "type_contrat"
    ]
}


def extract_fields(document_type, text):
    if document_type == "contrat_cdi":
        fields = extract_contract_cdi_fields(text)

    elif document_type == "attestation_travail":
        fields = extract_attestation_travail_fields(text)

    elif document_type == "mise_en_demeure":
        fields = extract_mise_en_demeure_fields(text)

    elif document_type == "questionnaire_disciplinaire":
        fields = extract_questionnaire_fields(text)

    elif document_type == "mise_a_pied":
        fields = extract_mise_a_pied_fields(text)

    elif document_type == "suspension":
        fields = extract_suspension_fields(text)

    elif document_type == "avertissement":
        fields = extract_avertissement_fields(
            text,
            sanction="avertissement"
        )

    elif document_type == "blame":
        fields = extract_avertissement_fields(
            text,
            sanction="blâme"
        )

    else:
        fields = extract_common_fields(text)

    expected_fields = EXPECTED_FIELDS.get(
        document_type,
        list(fields.keys())
    )

    missing_fields = [
        field_name
        for field_name in expected_fields
        if not fields.get(field_name, {}).get("value")
    ]

    completeness_score = (
        round(
            (len(expected_fields) - len(missing_fields))
            / len(expected_fields),
            2
        )
        if expected_fields
        else 0.0
    )

    return {
        "fields": fields,
        "completeness_score": completeness_score,

        # Conservé provisoirement pour ne pas casser les anciennes cellules.
        "confidence": completeness_score,

        "expected_fields": expected_fields,
        "missing_fields": missing_fields
    }


def load_employees(file_path):
    """Charge et prépare le référentiel du personnel."""

    employees_df = pd.read_excel(file_path)

    # Matricule, Prénom, prénom, PRÉNOM deviennent :
    # matricule, prenom, prenom, prenom
    employees_df.columns = [
        re.sub(
            r"[^a-z0-9]+",
            "_",
            remove_accents(str(column)).strip().lower()
        ).strip("_")
        for column in employees_df.columns
    ]

    required_columns = {
        "matricule",
        "nom",
        "prenom"
    }

    missing_columns = (
        required_columns
        - set(employees_df.columns)
    )

    if missing_columns:
        raise ValueError(
            "Colonnes obligatoires absentes du fichier personnel : "
            + ", ".join(sorted(missing_columns))
        )

    employees_df["matricule"] = (
        employees_df["matricule"]
        .apply(normalize_matricule)
    )

    employees_df["matricule_norm"] = (
        employees_df["matricule"]
    )

    employees_df["nom"] = (
        employees_df["nom"]
        .fillna("")
        .astype(str)
        .str.strip()
    )

    employees_df["prenom"] = (
        employees_df["prenom"]
        .fillna("")
        .astype(str)
        .str.strip()
    )

    employees_df["full_name"] = (
        employees_df["prenom"]
        + " "
        + employees_df["nom"]
    ).str.upper().str.strip()

    return employees_df


def get_field_value(extracted_fields, field_name):
    field = extracted_fields.get("fields", {}).get(field_name)

    if not field:
        return None

    return field.get("value")


def match_employee(extracted_fields, employees_df):
    matricule = get_field_value(
        extracted_fields,
        "matricule"
    )
    nom_prenom = get_field_value(
        extracted_fields,
        "nom_prenom"
    )

    # 1. Matching exact par matricule normalisé.
    if matricule:
        matricule_norm = normalize_matricule(matricule)

        matched = employees_df[
            employees_df["matricule_norm"] == matricule_norm
        ]

        if not matched.empty:
            employee = matched.iloc[0].to_dict()

            return {
                "matched": True,
                "method": "matricule",
                "confidence": 1.0,
                "document_matricule": matricule,
                "document_matricule_norm": matricule_norm,
                "employee_matricule": employee.get("matricule"),
                "employee_name": employee.get("full_name")
            }

    # 2. Matching fuzzy par nom/prénom.
    if nom_prenom and not matricule:
        query = str(nom_prenom).upper().strip()

        choices = (
            employees_df["full_name"]
            .dropna()
            .loc[lambda values: values != ""]
            .tolist()
        )

        best_match = process.extractOne(
            query,
            choices,
            scorer=fuzz.token_sort_ratio
        )

        if best_match:
            matched_name, score, _ = best_match

            employee = employees_df[
                employees_df["full_name"] == matched_name
            ].iloc[0].to_dict()

            return {
                "matched": score >= 80,
                "method": "fuzzy_name",
                "confidence": round(score / 100, 2),
                "document_matricule": matricule,
                "document_matricule_norm": (
                    normalize_matricule(matricule)
                    if matricule
                    else None
                ),
                "employee_matricule": employee.get("matricule"),
                "employee_name": employee.get("full_name"),
                "matched_name": matched_name
            }

    return {
        "matched": False,
        "method": None,
        "confidence": 0.0,
        "document_matricule": matricule,
        "document_matricule_norm": (
            normalize_matricule(matricule)
            if matricule
            else None
        ),
        "employee_matricule": None,
        "employee_name": None,
        "message": (
            "Aucun matricule ou nom/prénom exploitable trouvé"
        )
    }


def process_document_with_matching(file_path, employees_df):
    extraction = extract_text(file_path)
    raw_text = extraction["text"]
    cleaned = clean_text(raw_text)

    classification = classify_document(cleaned)
    document_type = classification["document_type"]

    extracted_fields = extract_fields(
        document_type,
        cleaned
    )

    matching = match_employee(
        extracted_fields,
        employees_df
    )

    requires_manual_validation = (
        document_type == "unknown"
        or classification["confidence"] < 0.5
        or extracted_fields["completeness_score"] < 0.8
        or not matching["matched"]
        or matching["confidence"] < 0.8
    )

    return {
        "file_path": file_path,

        "text_extraction": {
            "method": extraction["method"],
            "confidence": extraction["confidence"]
        },

        "classification": classification,
        "extracted_fields": extracted_fields,
        "matching": matching,
        "text_preview": cleaned[:500],

        "status": (
            "pending_validation"
            if requires_manual_validation
            else "auto_validated"
        )
    }
