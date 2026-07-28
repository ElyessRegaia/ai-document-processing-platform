import pytest

from ai_pipeline.matching.employee_matcher import normalize_matricule


@pytest.mark.parametrize(
    ("value", "expected"),
    [
        (1, "0001"),
        (80, "0080"),
    ],
)
def test_normalize_matricule_pads_to_four_digits(value, expected):
    assert normalize_matricule(value) == expected


@pytest.mark.parametrize(
    ("value", "expected"),
    [
        ("10", "0010"),
        ("80.0", "0080"),
        (" MAT-25 ", "0025"),
        (None, None),
        ("sans matricule", None),
    ],
)
def test_normalize_matricule_handles_common_input_formats(value, expected):
    assert normalize_matricule(value) == expected
