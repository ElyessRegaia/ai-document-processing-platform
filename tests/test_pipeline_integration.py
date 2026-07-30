from ai_pipeline.pipeline import process_document_with_matching


ATTESTATION_TEXT = """\
ATTESTATION DE TRAVAIL
Matricule : 1
Nous atteste par la présente que ALI BEN SALEM, détenteur de la carte
d'identité nationale n° 12345678, fait partie du personnel en qualité de
Technicien et ce depuis le 01/01/2020.
Pour servir et valoir ce que de droit.
"""


MISE_A_PIED_TEXT = """\
Décision de MISE À PIED privative de toute rémunération
A l'attention de Monsieur AMINE TRABELSI
Matricule : 80
Qualification : Technicien
Service d'affectation : Production
Objet : Mise à pied
Article premier
Questionnaire qui vous a été adressé en date du 10/01/2026.
Mise à pied de deux jours.
La décision prend effet à partir du 15/01/2026.
"""


def test_pipeline_classifies_misnamed_attestation_by_content(
    docx_factory,
    employees_df,
):
    file_path = docx_factory("blame01.docx", ATTESTATION_TEXT)

    result = process_document_with_matching(str(file_path), employees_df)

    assert result["classification"]["document_type"] == "attestation_travail"
    assert result["matching"]["matched"] is True
    assert result["matching"]["method"] == "matricule"
    assert result["status"] == "pending_validation"


def test_pipeline_matches_attestation_by_name_without_matricule(
    docx_factory,
    employees_df,
):
    text = ATTESTATION_TEXT.replace("Matricule : 1\n", "")
    file_path = docx_factory("attestation_sans_matricule.docx", text)

    result = process_document_with_matching(str(file_path), employees_df)

    assert result["classification"]["document_type"] == "attestation_travail"
    assert result["extracted_fields"]["fields"]["matricule"]["value"] is None
    assert result["extracted_fields"]["fields"]["nom_prenom"]["value"] == (
        "ALI BEN SALEM"
    )
    assert result["matching"]["matched"] is True
    assert result["matching"]["method"] == "fuzzy_name"
    assert result["matching"]["employee_matricule"] == "0001"


def test_pipeline_returns_full_text_and_keeps_preview_limited(
    docx_factory,
    employees_df,
):
    text = ATTESTATION_TEXT + ("Information complémentaire. " * 80)
    file_path = docx_factory("attestation_longue.docx", text)

    result = process_document_with_matching(str(file_path), employees_df)

    assert len(result["full_text"]) > 500
    assert len(result["text_preview"]) == 500
    assert result["full_text"].startswith(result["text_preview"])


def test_pipeline_classifies_misnamed_mise_a_pied_by_content(
    docx_factory,
    employees_df,
):
    file_path = docx_factory("Contrat_CDI02.docx", MISE_A_PIED_TEXT)

    result = process_document_with_matching(str(file_path), employees_df)

    assert result["classification"]["document_type"] == "mise_a_pied"
    assert result["matching"]["matched"] is True
    assert result["matching"]["method"] == "matricule"
    assert result["status"] == "pending_validation"


def test_pipeline_marks_incomplete_document_pending_validation(
    docx_factory,
    employees_df,
):
    file_path = docx_factory(
        "attestation_incomplete.docx",
        "ATTESTATION DE TRAVAIL",
    )

    result = process_document_with_matching(str(file_path), employees_df)

    assert result["classification"]["document_type"] == "attestation_travail"
    assert result["extracted_fields"]["completeness_score"] < 0.8
    assert result["status"] == "pending_validation"


def test_pipeline_marks_unknown_document_pending_validation(
    docx_factory,
    employees_df,
):
    file_path = docx_factory(
        "document_inconnu.docx",
        "Compte rendu interne sans mots-clés documentaires.",
    )

    result = process_document_with_matching(str(file_path), employees_df)

    assert result["classification"]["document_type"] == "unknown"
    assert result["matching"]["matched"] is False
    assert result["status"] == "pending_validation"


def test_pipeline_marks_unknown_employee_pending_validation(
    docx_factory,
    employees_df,
):
    text = MISE_A_PIED_TEXT.replace("Matricule : 80", "Matricule : 9999")
    file_path = docx_factory("mise_a_pied_employe_inconnu.docx", text)

    result = process_document_with_matching(str(file_path), employees_df)

    assert result["matching"]["matched"] is False
    assert result["status"] == "pending_validation"
