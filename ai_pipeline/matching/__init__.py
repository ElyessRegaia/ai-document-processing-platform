"""Rapprochement des documents avec le référentiel des employés."""

from ai_pipeline.matching.employee_matcher import (
    load_employees,
    match_employee,
    normalize_matricule,
)

__all__ = ["load_employees", "match_employee", "normalize_matricule"]
