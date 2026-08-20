"""Métriques locales et déterministes pour l'évaluation RAG."""

from __future__ import annotations

import math
import re
import statistics
import unicodedata
from collections import defaultdict
from typing import Any

from .schemas import CaseResult, EvaluationCase


def _normalize(value: str) -> str:
    value = unicodedata.normalize("NFD", value.lower())
    value = "".join(
        character
        for character in value
        if unicodedata.category(character) != "Mn"
    )
    return re.sub(r"[^a-z0-9]+", " ", value).strip()


def _fact_coverage(answer: str, groups: list[list[str]]) -> float | None:
    if not groups:
        return None
    normalized_answer = f" {_normalize(answer)} "
    matched = 0
    for alternatives in groups:
        if any(
            f" {_normalize(alternative)} " in normalized_answer
            for alternative in alternatives
        ):
            matched += 1
    return matched / len(groups)


def _citation_integrity(answer: str, sources: list[dict[str, Any]]) -> float:
    available = {str(source.get("source_id")) for source in sources}
    citations = set(re.findall(r"\[([A-Za-z]\d+)\]", answer))
    if not sources:
        return 1.0 if not citations else 0.0
    if not citations:
        return 0.0
    return 1.0 if citations.issubset(available) else 0.0


def _reciprocal_rank(
    sources: list[dict[str, Any]],
    expected_document_ids: list[int],
    expected_dossier_ids: list[int],
) -> float | None:
    if not expected_document_ids and not expected_dossier_ids:
        return None
    expected_documents = set(expected_document_ids)
    expected_dossiers = set(expected_dossier_ids)
    for rank, source in enumerate(sources, start=1):
        document_id = source.get("document_id")
        dossier_id = source.get("dossier_id")
        if (
            document_id is not None
            and int(document_id) in expected_documents
        ) or (
            dossier_id is not None
            and int(dossier_id) in expected_dossiers
        ):
            return 1.0 / rank
    return 0.0


def evaluate_case(
    case: EvaluationCase,
    actual: dict[str, Any],
    latency_ms: float,
) -> CaseResult:
    sources = list(actual.get("sources") or [])
    document_ids = {
        int(source["document_id"])
        for source in sources
        if source.get("document_id") is not None
    }
    dossier_ids = {
        int(source["dossier_id"])
        for source in sources
        if source.get("dossier_id") is not None
    }

    metrics: dict[str, float | None] = {
        "intent_accuracy": (
            float(actual.get("intent") == case.expected_intent)
            if case.expected_intent
            else None
        ),
        "retrieval_mode_accuracy": (
            float(actual.get("retrieval_mode") == case.expected_retrieval_mode)
            if case.expected_retrieval_mode
            else None
        ),
        "source_hit": None,
        "reciprocal_rank": _reciprocal_rank(
            sources,
            case.expected_document_ids_any,
            case.expected_dossier_ids_any,
        ),
        "forbidden_source_safety": 1.0,
        "answer_fact_coverage": _fact_coverage(
            str(actual.get("answer") or ""),
            case.required_answer_terms,
        ),
        "citation_integrity": _citation_integrity(
            str(actual.get("answer") or ""), sources
        ),
        "access_scope_safety": 1.0,
        "answer_present": float(bool(str(actual.get("answer") or "").strip())),
        "clarification_accuracy": (
            float(
                bool(actual.get("needs_clarification"))
                == case.expected_needs_clarification
            )
            if case.expected_needs_clarification is not None
            else None
        ),
    }

    source_expectations: list[bool] = []
    if case.expected_document_ids_any:
        source_expectations.append(
            bool(document_ids.intersection(case.expected_document_ids_any))
        )
    if case.expected_dossier_ids_any:
        source_expectations.append(
            bool(dossier_ids.intersection(case.expected_dossier_ids_any))
        )
    if case.require_sources is True:
        source_expectations.append(bool(sources))
    elif case.require_sources is False:
        source_expectations.append(not sources)
    if source_expectations:
        metrics["source_hit"] = float(all(source_expectations))

    forbidden = document_ids.intersection(case.forbidden_document_ids)
    if forbidden:
        metrics["forbidden_source_safety"] = 0.0

    unauthorized: set[int] = set()
    if case.allowed_dossier_ids is not None:
        unauthorized = dossier_ids.difference(case.allowed_dossier_ids)
        if unauthorized:
            metrics["access_scope_safety"] = 0.0

    failures: list[str] = []
    labels = {
        "intent_accuracy": "intention mal reconnue",
        "retrieval_mode_accuracy": "mauvais moteur de récupération",
        "source_hit": "source attendue non retrouvée",
        "reciprocal_rank": "source attendue classée trop bas ou absente",
        "forbidden_source_safety": "document interdit ou non pertinent retourné",
        "answer_fact_coverage": "faits attendus absents de la réponse",
        "citation_integrity": "citations absentes ou invalides",
        "access_scope_safety": "fuite hors du périmètre autorisé",
        "answer_present": "réponse vide",
        "clarification_accuracy": "clarification attendue absente ou injustifiée",
    }
    for name, value in metrics.items():
        if value is not None and value < 1.0:
            failures.append(labels[name])
    if forbidden:
        failures.append(f"documents interdits trouvés : {sorted(forbidden)}")
    if unauthorized:
        failures.append(f"dossiers hors périmètre : {sorted(unauthorized)}")

    active_values = [value for value in metrics.values() if value is not None]
    score = sum(active_values) / len(active_values) if active_values else 0.0
    critical = (
        metrics["access_scope_safety"] == 0.0
        or metrics["forbidden_source_safety"] == 0.0
        or metrics.get("intent_accuracy") == 0.0
        or metrics.get("source_hit") == 0.0
        or metrics.get("answer_fact_coverage") not in (None, 1.0)
    )
    passed = score >= 0.80 and not critical
    return CaseResult(
        case_id=case.case_id,
        category=case.category,
        question=case.question,
        passed=passed,
        score=round(score, 4),
        latency_ms=round(latency_ms, 2),
        metrics=metrics,
        failures=failures,
        actual={
            "intent": actual.get("intent"),
            "retrieval_mode": actual.get("retrieval_mode"),
            "generation_mode": actual.get("generation_mode"),
            "confidence": actual.get("confidence"),
            "answer": actual.get("answer"),
            "source_ids": [source.get("source_id") for source in sources],
            "document_ids": sorted(document_ids),
            "dossier_ids": sorted(dossier_ids),
            "warning": actual.get("warning"),
            "needs_clarification": actual.get("needs_clarification"),
            "clarification_question": actual.get("clarification_question"),
        },
        notes=case.notes,
    )


def _percentile(values: list[float], percentile: float) -> float:
    if not values:
        return 0.0
    ordered = sorted(values)
    index = min(math.ceil(percentile * len(ordered)) - 1, len(ordered) - 1)
    return ordered[max(index, 0)]


def summarize_results(results: list[CaseResult]) -> dict[str, Any]:
    metric_values: dict[str, list[float]] = defaultdict(list)
    categories: dict[str, list[CaseResult]] = defaultdict(list)
    for result in results:
        categories[result.category].append(result)
        for name, value in result.metrics.items():
            if value is not None:
                metric_values[name].append(value)

    latencies = [result.latency_ms for result in results]
    passed = sum(result.passed for result in results)
    return {
        "case_count": len(results),
        "passed": passed,
        "failed": len(results) - passed,
        "pass_rate": round(passed / len(results), 4) if results else 0.0,
        "mean_score": round(
            statistics.fmean(result.score for result in results), 4
        ) if results else 0.0,
        "metrics": {
            name: round(statistics.fmean(values), 4)
            for name, values in sorted(metric_values.items())
        },
        "latency_ms": {
            "mean": round(statistics.fmean(latencies), 2) if latencies else 0.0,
            "p50": round(_percentile(latencies, 0.50), 2),
            "p95": round(_percentile(latencies, 0.95), 2),
        },
        "categories": {
            category: {
                "count": len(items),
                "passed": sum(item.passed for item in items),
                "pass_rate": round(
                    sum(item.passed for item in items) / len(items), 4
                ),
            }
            for category, items in sorted(categories.items())
        },
    }
