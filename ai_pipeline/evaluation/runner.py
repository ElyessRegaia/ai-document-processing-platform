"""Exécution end-to-end d'un jeu d'évaluation via l'API FastAPI réelle."""

from __future__ import annotations

import json
import time
from pathlib import Path
from typing import Any, Callable

import requests

from .metrics import evaluate_case, summarize_results
from .schemas import CaseResult, EvaluationCase


Transport = Callable[[str, dict[str, Any], float], dict[str, Any]]


def _http_transport(url: str, payload: dict[str, Any], timeout: float) -> dict[str, Any]:
    response = requests.post(url, json=payload, timeout=timeout)
    response.raise_for_status()
    return response.json()


class EvaluationRunner:
    def __init__(
        self,
        api_url: str = "http://127.0.0.1:8000/api/graphrag/chat",
        timeout_seconds: float = 120.0,
        transport: Transport | None = None,
    ) -> None:
        self.api_url = api_url
        self.timeout_seconds = timeout_seconds
        self._transport = transport or _http_transport

    @staticmethod
    def load_dataset(path: Path) -> tuple[dict[str, Any], list[EvaluationCase]]:
        payload = json.loads(path.read_text(encoding="utf-8"))
        cases = [EvaluationCase.from_dict(item) for item in payload["cases"]]
        return payload.get("metadata", {}), cases

    def run_case(self, case: EvaluationCase) -> CaseResult:
        request_payload: dict[str, Any] = {
            "question": case.question,
            "history": case.history,
        }
        if case.allowed_dossier_ids is not None:
            request_payload["allowed_dossier_ids"] = case.allowed_dossier_ids
        started = time.perf_counter()
        actual = self._transport(
            self.api_url,
            request_payload,
            self.timeout_seconds,
        )
        latency_ms = (time.perf_counter() - started) * 1000
        return evaluate_case(case, actual, latency_ms)

    def run(self, cases: list[EvaluationCase]) -> tuple[list[CaseResult], dict[str, Any]]:
        results: list[CaseResult] = []
        for case in cases:
            try:
                results.append(self.run_case(case))
            except Exception as error:
                results.append(
                    CaseResult(
                        case_id=case.case_id,
                        category=case.category,
                        question=case.question,
                        passed=False,
                        score=0.0,
                        latency_ms=0.0,
                        metrics={},
                        failures=[f"appel API impossible : {error}"],
                        actual={},
                        notes=case.notes,
                    )
                )
        return results, summarize_results(results)
