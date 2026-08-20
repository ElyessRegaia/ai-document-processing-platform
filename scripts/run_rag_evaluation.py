"""Lance l'évaluation end-to-end du GraphRAG et écrit un rapport."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

import requests


PROJECT_ROOT = Path(__file__).resolve().parents[1]
if str(PROJECT_ROOT) not in sys.path:
    sys.path.insert(0, str(PROJECT_ROOT))

from ai_pipeline.evaluation.report import build_report, write_reports
from ai_pipeline.evaluation.runner import EvaluationRunner


def parse_arguments() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Évalue le RAG ADWYA via l'API FastAPI réelle.",
    )
    parser.add_argument(
        "--dataset",
        type=Path,
        default=PROJECT_ROOT / "evaluation" / "datasets" / "graphrag_baseline.json",
    )
    parser.add_argument(
        "--api-url",
        default="http://127.0.0.1:8000/api/graphrag/chat",
    )
    parser.add_argument("--timeout", type=float, default=120.0)
    parser.add_argument(
        "--output",
        type=Path,
        default=PROJECT_ROOT / "evaluation" / "reports",
    )
    parser.add_argument(
        "--fail-under",
        type=float,
        default=0.70,
        help="Code de sortie 1 si le taux de réussite est sous ce seuil.",
    )
    parser.add_argument(
        "--allow-degraded",
        action="store_true",
        help="Lance même si Neo4j ou pgvector n'est pas prêt.",
    )
    parser.add_argument(
        "--no-warmup",
        action="store_true",
        help="Ne préchauffe pas Qwen avant de mesurer les latences.",
    )
    return parser.parse_args()


def main() -> int:
    arguments = parse_arguments()
    status_url = arguments.api_url.rsplit("/", 1)[0] + "/status"
    try:
        status_response = requests.get(status_url, timeout=10)
        status_response.raise_for_status()
        status = status_response.json()
    except requests.RequestException as error:
        print(f"FastAPI n'est pas joignable : {error}")
        print("Démarrez-le avec scripts\\start-ai.cmd, puis relancez l'évaluation.")
        return 2
    print(
        "État : "
        f"Neo4j={'OK' if status.get('neo4j_available') else 'INDISPONIBLE'}, "
        f"pgvector={'OK' if status.get('semantic_search_available') else 'INDISPONIBLE'}, "
        f"Qwen={'OK' if status.get('ollama_available') else 'INACTIF'}"
    )
    if not status.get("ready") and not arguments.allow_degraded:
        print(
            "Évaluation arrêtée : Neo4j et pgvector doivent être prêts. "
            "Utilisez --allow-degraded uniquement pour diagnostiquer une panne."
        )
        return 2
    if status.get("ollama_available") and not arguments.no_warmup:
        print("Préchauffage de Qwen (non compté dans les mesures)...")
        try:
            requests.post(
                arguments.api_url,
                json={"question": "À quoi sert une GED ?", "history": []},
                timeout=arguments.timeout,
            ).raise_for_status()
        except requests.RequestException as error:
            print(f"Avertissement : préchauffage Qwen impossible ({error}).")
    runner = EvaluationRunner(arguments.api_url, arguments.timeout)
    metadata, cases = runner.load_dataset(arguments.dataset)
    print(f"Évaluation de {len(cases)} questions sur {arguments.api_url}")
    results, summary = runner.run(cases)
    for result in results:
        marker = "OK" if result.passed else "ECHEC"
        print(
            f"[{marker:5}] {result.case_id:<32} "
            f"score={result.score * 100:5.1f}%  {result.latency_ms:7.0f} ms"
        )
        if result.failures:
            print("        " + "; ".join(result.failures))
    report = build_report(metadata, summary, results)
    json_path, markdown_path = write_reports(report, arguments.output)
    print()
    print(
        f"Résultat : {summary['passed']}/{summary['case_count']} "
        f"({summary['pass_rate'] * 100:.1f} %)"
    )
    print(f"Rapport JSON : {json_path}")
    print(f"Rapport lisible : {markdown_path}")
    return 0 if summary["pass_rate"] >= arguments.fail_under else 1


if __name__ == "__main__":
    raise SystemExit(main())
