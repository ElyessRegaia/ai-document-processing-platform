from ai_pipeline.extraction.extractors import extract_fields


def field_value(result, field_name):
    return result["fields"][field_name]["value"]


def test_extract_attestation_travail_fields_and_completeness():
    text = (
        "Nous atteste par la présente que ALI BEN SALEM, détenteur de la "
        "carte d'identité nationale n° 12345678, en qualité de Technicien "
        "et ce depuis le 01/01/2020."
    )

    result = extract_fields("attestation_travail", text)

    assert field_value(result, "nom_prenom") == "ALI BEN SALEM"
    assert field_value(result, "cin_number") == "12345678"
    assert field_value(result, "fonction") == "Technicien"
    assert field_value(result, "date_recrutement") == "01/01/2020"
    assert result["completeness_score"] == 1.0
    assert result["missing_fields"] == []


def test_extract_mise_a_pied_fields():
    text = (
        "A l'attention de Monsieur AMINE TRABELSI "
        "Matricule : 80 Qualification : Technicien "
        "Service d'affectation : Production Objet : Mise à pied. "
        "Questionnaire qui vous a été adressé en date du 10/01/2026. "
        "Mise à pied de deux jours, qui prend effet à partir du 15/01/2026."
    )

    result = extract_fields("mise_a_pied", text)

    assert field_value(result, "nom_prenom") == "AMINE TRABELSI"
    assert field_value(result, "matricule") == "0080"
    assert field_value(result, "qualification") == "Technicien"
    assert field_value(result, "service") == "Production"
    assert field_value(result, "date_questionnaire") == "10/01/2026"
    assert field_value(result, "date_effet") == "15/01/2026"
    assert field_value(result, "duree_jours") == "2"
    assert field_value(result, "type_sanction") == "mise à pied"
    assert result["completeness_score"] == 1.0


def test_extract_fields_reports_missing_expected_fields():
    result = extract_fields(
        "attestation_travail",
        "Attestation de travail sans informations sur l'employé.",
    )

    assert result["completeness_score"] == 0.0
    assert set(result["missing_fields"]) == {
        "nom_prenom",
        "cin_number",
        "fonction",
        "date_recrutement",
    }
