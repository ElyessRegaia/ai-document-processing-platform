from ai_pipeline.pipeline import match_employee


def extracted_fields(matricule=None, nom_prenom=None):
    return {
        "fields": {
            "matricule": {"value": matricule, "confidence": 1.0},
            "nom_prenom": {"value": nom_prenom, "confidence": 1.0},
        }
    }


def test_match_employee_prioritizes_exact_matricule(employees_df):
    result = match_employee(
        extracted_fields(matricule="1", nom_prenom="Nom incorrect"),
        employees_df,
    )

    assert result["matched"] is True
    assert result["method"] == "matricule"
    assert result["confidence"] == 1.0
    assert result["document_matricule_norm"] == "0001"
    assert result["employee_matricule"] == "0001"


def test_match_employee_returns_false_for_unknown_matricule(employees_df):
    result = match_employee(
        extracted_fields(
            matricule="9999",
            nom_prenom="AMINE TRABELSI",
        ),
        employees_df,
    )

    assert result["matched"] is False
    assert result["method"] is None
    assert result["document_matricule_norm"] == "9999"
    assert result["employee_matricule"] is None


def test_match_employee_uses_fuzzy_name_without_matricule(employees_df):
    result = match_employee(
        extracted_fields(nom_prenom="BEN SALEM ALI"),
        employees_df,
    )

    assert result["matched"] is True
    assert result["method"] == "fuzzy_name"
    assert result["confidence"] >= 0.8
    assert result["employee_matricule"] == "0001"


def test_match_employee_rejects_low_confidence_fuzzy_name(employees_df):
    result = match_employee(
        extracted_fields(nom_prenom="PERSONNE INCONNUE"),
        employees_df,
    )

    assert result["matched"] is False
    assert result["method"] == "fuzzy_name"
    assert result["confidence"] < 0.8
