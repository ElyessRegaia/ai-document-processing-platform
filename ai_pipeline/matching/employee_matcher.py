"""Chargement du référentiel et rapprochement d'un document avec un employé."""

import re

import pandas as pd
from rapidfuzz import fuzz, process

from ai_pipeline.extraction.text_cleaner import remove_accents

FUZZY_NAME_THRESHOLD = 80


def normalize_matricule(value):
    """Normalise toujours un matricule RH sur quatre chiffres."""
    if value is None or pd.isna(value):
        return None

    value = str(value).strip()
    if value.endswith(".0"):
        value = value[:-2]

    value = re.sub(r"\D", "", value)
    return value.zfill(4) if value else None


def load_employees(file_path):
    """Charge et prépare le référentiel du personnel."""
    employees_df = pd.read_excel(file_path)
    employees_df.columns = [
        re.sub(
            r"[^a-z0-9]+",
            "_",
            remove_accents(str(column)).strip().lower(),
        ).strip("_")
        for column in employees_df.columns
    ]

    required_columns = {"matricule", "nom", "prenom"}
    missing_columns = required_columns - set(employees_df.columns)
    if missing_columns:
        raise ValueError(
            "Colonnes obligatoires absentes du fichier personnel : "
            + ", ".join(sorted(missing_columns))
        )

    employees_df["matricule"] = employees_df["matricule"].apply(
        normalize_matricule
    )
    employees_df["matricule_norm"] = employees_df["matricule"]
    employees_df["nom"] = (
        employees_df["nom"].fillna("").astype(str).str.strip()
    )
    employees_df["prenom"] = (
        employees_df["prenom"].fillna("").astype(str).str.strip()
    )
    employees_df["full_name"] = (
        employees_df["prenom"] + " " + employees_df["nom"]
    ).str.upper().str.strip()

    return employees_df


def get_field_value(extracted_fields, field_name):
    field = extracted_fields.get("fields", {}).get(field_name)
    return field.get("value") if field else None


def normalize_person_name_for_matching(value):
    """Normalise un nom pour un rapprochement indépendant de sa présentation."""
    if value is None or pd.isna(value):
        return ""

    normalized = remove_accents(str(value)).upper()
    normalized = re.sub(
        r"\b(?:M|MR|MME|MLLE|MONSIEUR|MADAME)\b\.?",
        " ",
        normalized,
    )
    normalized = re.sub(r"[^A-Z0-9]+", " ", normalized)
    return re.sub(r"\s+", " ", normalized).strip()


def match_employee(extracted_fields, employees_df):
    """Privilégie le matricule, puis utilise le nom si celui-ci est absent."""
    matricule = get_field_value(extracted_fields, "matricule")
    nom_prenom = get_field_value(extracted_fields, "nom_prenom")

    if not nom_prenom:
        nom = get_field_value(extracted_fields, "nom")
        prenom = get_field_value(extracted_fields, "prenom")
        nom_prenom = " ".join(
            part.strip()
            for part in [prenom, nom]
            if isinstance(part, str) and part.strip()
        ) or None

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
                "employee_name": employee.get("full_name"),
            }

    if nom_prenom and not matricule:
        return _match_by_name(nom_prenom, employees_df)

    return {
        "matched": False,
        "method": None,
        "confidence": 0.0,
        "document_matricule": matricule,
        "document_matricule_norm": (
            normalize_matricule(matricule) if matricule else None
        ),
        "employee_matricule": None,
        "employee_name": None,
        "message": "Aucun matricule ou nom/prénom exploitable trouvé",
    }


def _match_by_name(nom_prenom, employees_df):
    query = normalize_person_name_for_matching(nom_prenom)
    candidates = []

    for employee_index, employee in employees_df.iterrows():
        full_name = employee.get("full_name")
        if not isinstance(full_name, str) or not full_name.strip():
            full_name = " ".join(
                str(part).strip()
                for part in [employee.get("prenom"), employee.get("nom")]
                if part is not None
                and not pd.isna(part)
                and str(part).strip()
            )

        normalized_name = normalize_person_name_for_matching(full_name)
        if normalized_name:
            candidates.append({
                "index": employee_index,
                "normalized_name": normalized_name,
            })

    best_match = (
        process.extractOne(
            query,
            [candidate["normalized_name"] for candidate in candidates],
            scorer=fuzz.token_sort_ratio,
        )
        if query and candidates
        else None
    )

    if not best_match:
        return {
            "matched": False,
            "method": None,
            "confidence": 0.0,
            "document_matricule": None,
            "document_matricule_norm": None,
            "employee_matricule": None,
            "employee_name": None,
            "message": "Aucun nom/prénom exploitable dans le référentiel",
        }

    _, score, candidate_position = best_match
    candidate = candidates[candidate_position]
    employee = employees_df.loc[candidate["index"]].to_dict()
    is_confident = score >= FUZZY_NAME_THRESHOLD

    return {
        "matched": is_confident,
        "method": "fuzzy_name",
        "confidence": round(score / 100, 2),
        "document_matricule": None,
        "document_matricule_norm": None,
        "document_name": nom_prenom,
        "employee_matricule": (
            employee.get("matricule") if is_confident else None
        ),
        "employee_name": (
            employee.get("full_name") if is_confident else None
        ),
        "matched_name": (
            employee.get("full_name") if is_confident else None
        ),
        "candidate_matricule": employee.get("matricule"),
        "candidate_name": employee.get("full_name"),
        "message": (
            None
            if is_confident
            else "Nom et prénom insuffisamment proches du référentiel"
        ),
    }
