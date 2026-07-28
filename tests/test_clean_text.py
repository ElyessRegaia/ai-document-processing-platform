import pytest

from ai_pipeline.extraction.text_cleaner import clean_text


@pytest.mark.parametrize("value", [None, ""])
def test_clean_text_returns_empty_string_for_empty_value(value):
    assert clean_text(value) == ""


def test_clean_text_normalizes_whitespace():
    text = "  Attestation\tde\xa0travail\n\nADWYA  "

    assert clean_text(text) == "Attestation de travail ADWYA"


def test_clean_text_removes_long_ellipsis_sequences():
    assert clean_text("Nom........ Prénom") == "Nom Prénom"
