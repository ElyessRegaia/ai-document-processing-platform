"""Génération des rapports JSON et Markdown de l'évaluation."""

from __future__ import annotations

import json
from datetime import datetime
from pathlib import Path
from typing import Any

from .schemas import CaseResult


def build_report(
    metadata: dict[str, Any],
    summary: dict[str, Any],
    results: list[CaseResult],
) -> dict[str, Any]:
    return {
        "generated_at": datetime.now().astimezone().isoformat(timespec="seconds"),
        "dataset": metadata,
        "summary": summary,
        "results": [result.to_dict() for result in results],
    }


def render_markdown(report: dict[str, Any]) -> str:
    summary = report["summary"]
    lines = [
        "# Rapport d'évaluation RAG",
        "",
        f"Généré le : `{report['generated_at']}`  ",
        f"Jeu : `{report['dataset'].get('name', 'inconnu')}` — "
        f"version `{report['dataset'].get('version', 'inconnue')}`",
        "",
        "## Résultat global",
        "",
        f"- Réussite : **{summary['passed']}/{summary['case_count']} "
        f"({summary['pass_rate'] * 100:.1f} %)**",
        f"- Score moyen : **{summary['mean_score'] * 100:.1f} %**",
        f"- Latence : moyenne **{summary['latency_ms']['mean']:.0f} ms**, "
        f"p95 **{summary['latency_ms']['p95']:.0f} ms**",
        "",
        "## Métriques",
        "",
        "| Métrique | Score |",
        "|---|---:|",
    ]
    for name, value in summary["metrics"].items():
        lines.append(f"| {name} | {value * 100:.1f} % |")
    lines.extend([
        "",
        "## Résultats par catégorie",
        "",
        "| Catégorie | Réussis | Total | Taux |",
        "|---|---:|---:|---:|",
    ])
    for category, values in summary["categories"].items():
        lines.append(
            f"| {category} | {values['passed']} | {values['count']} | "
            f"{values['pass_rate'] * 100:.1f} % |"
        )
    lines.extend([
        "",
        "## Détail des échecs",
        "",
    ])
    failures = [item for item in report["results"] if not item["passed"]]
    if not failures:
        lines.append("Aucun échec sur ce jeu d'évaluation.")
    for item in failures:
        lines.extend([
            f"### {item['id']} — {item['question']}",
            "",
            f"Score : **{item['score'] * 100:.1f} %**  ",
            f"Problèmes : {'; '.join(item['failures']) or 'erreur non détaillée'}  ",
            f"Réponse : {item['actual'].get('answer', 'aucune réponse')}",
            "",
        ])
    return "\n".join(lines).rstrip() + "\n"


def write_reports(report: dict[str, Any], output_directory: Path) -> tuple[Path, Path]:
    output_directory.mkdir(parents=True, exist_ok=True)
    json_path = output_directory / "latest.json"
    markdown_path = output_directory / "latest.md"
    json_path.write_text(
        json.dumps(report, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    markdown_path.write_text(render_markdown(report), encoding="utf-8")
    return json_path, markdown_path
