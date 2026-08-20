"""Modèles internes du jeu d'évaluation RAG."""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any


@dataclass(slots=True)
class EvaluationCase:
    case_id: str
    category: str
    question: str
    expected_intent: str | None = None
    expected_retrieval_mode: str | None = None
    expected_document_ids_any: list[int] = field(default_factory=list)
    expected_dossier_ids_any: list[int] = field(default_factory=list)
    forbidden_document_ids: list[int] = field(default_factory=list)
    required_answer_terms: list[list[str]] = field(default_factory=list)
    allowed_dossier_ids: list[int] | None = None
    require_sources: bool | None = None
    expected_needs_clarification: bool | None = None
    history: list[dict[str, str]] = field(default_factory=list)
    notes: str | None = None

    @classmethod
    def from_dict(cls, raw: dict[str, Any]) -> "EvaluationCase":
        required_terms = raw.get("required_answer_terms", [])
        normalized_terms = [
            [term] if isinstance(term, str) else list(term)
            for term in required_terms
        ]
        return cls(
            case_id=str(raw["id"]),
            category=str(raw.get("category", "general")),
            question=str(raw["question"]),
            expected_intent=raw.get("expected_intent"),
            expected_retrieval_mode=raw.get("expected_retrieval_mode"),
            expected_document_ids_any=[
                int(value) for value in raw.get("expected_document_ids_any", [])
            ],
            expected_dossier_ids_any=[
                int(value) for value in raw.get("expected_dossier_ids_any", [])
            ],
            forbidden_document_ids=[
                int(value) for value in raw.get("forbidden_document_ids", [])
            ],
            required_answer_terms=normalized_terms,
            allowed_dossier_ids=raw.get("allowed_dossier_ids"),
            require_sources=raw.get("require_sources"),
            expected_needs_clarification=raw.get("expected_needs_clarification"),
            history=list(raw.get("history", [])),
            notes=raw.get("notes"),
        )


@dataclass(slots=True)
class CaseResult:
    case_id: str
    category: str
    question: str
    passed: bool
    score: float
    latency_ms: float
    metrics: dict[str, float | None]
    failures: list[str]
    actual: dict[str, Any]
    notes: str | None = None

    def to_dict(self) -> dict[str, Any]:
        return {
            "id": self.case_id,
            "category": self.category,
            "question": self.question,
            "passed": self.passed,
            "score": self.score,
            "latency_ms": self.latency_ms,
            "metrics": self.metrics,
            "failures": self.failures,
            "actual": self.actual,
            "notes": self.notes,
        }
