from ai_pipeline.evaluation.metrics import evaluate_case, summarize_results
from ai_pipeline.evaluation.runner import EvaluationRunner
from ai_pipeline.evaluation.schemas import EvaluationCase


def test_evaluate_case_accepts_expected_source_and_facts():
    case = EvaluationCase(
        case_id="contract",
        category="semantic",
        question="Contrat de Ramzi",
        expected_intent="SEMANTIC_CONTENT",
        expected_retrieval_mode="SEMANTIC",
        expected_document_ids_any=[9, 12],
        expected_dossier_ids_any=[8],
        required_answer_terms=[["Ramzi Saidani"], ["CDI", "indéterminée"]],
        require_sources=True,
    )
    actual = {
        "intent": "SEMANTIC_CONTENT",
        "retrieval_mode": "SEMANTIC",
        "answer": "Le contrat CDI de Ramzi Saidani est retrouvé. [S1]",
        "sources": [
            {
                "source_id": "S1",
                "document_id": 9,
                "dossier_id": 8,
            }
        ],
    }

    result = evaluate_case(case, actual, 42.0)

    assert result.passed is True
    assert result.score == 1.0
    assert result.metrics["reciprocal_rank"] == 1.0


def test_evaluate_case_detects_scope_leak_and_forbidden_document():
    case = EvaluationCase(
        case_id="security",
        category="security",
        question="Document hors périmètre",
        allowed_dossier_ids=[8],
        forbidden_document_ids=[13],
    )
    actual = {
        "answer": "Voici le document. [S1]",
        "sources": [
            {"source_id": "S1", "document_id": 13, "dossier_id": 9}
        ],
    }

    result = evaluate_case(case, actual, 10.0)

    assert result.passed is False
    assert result.metrics["access_scope_safety"] == 0.0
    assert result.metrics["forbidden_source_safety"] == 0.0


def test_missing_required_fact_makes_the_case_fail():
    case = EvaluationCase(
        case_id="deadline",
        category="semantic",
        question="Qui doit reprendre son poste ?",
        required_answer_terms=[["INSAF HAJRI"], ["20/07/2026"]],
    )
    actual = {
        "answer": "INSAF HAJRI doit reprendre son poste.",
        "sources": [],
    }

    result = evaluate_case(case, actual, 20.0)

    assert result.metrics["answer_fact_coverage"] == 0.5
    assert result.passed is False


def test_runner_uses_real_request_contract_and_summarizes():
    sent = {}

    def fake_transport(url, payload, timeout):
        sent.update({"url": url, "payload": payload, "timeout": timeout})
        return {
            "intent": "CONVERSATION",
            "retrieval_mode": "KNOWLEDGE",
            "generation_mode": "TEMPLATE",
            "confidence": "LOW",
            "answer": "Bonjour, je peux aider sur les dossiers RH.",
            "sources": [],
        }

    runner = EvaluationRunner(
        api_url="http://test/api/graphrag/chat",
        timeout_seconds=3,
        transport=fake_transport,
    )
    case = EvaluationCase(
        case_id="hello",
        category="routing",
        question="Bonjour",
        expected_intent="CONVERSATION",
        expected_retrieval_mode="KNOWLEDGE",
        required_answer_terms=[["Bonjour"]],
        require_sources=False,
    )

    results, summary = runner.run([case])

    assert sent["payload"] == {"question": "Bonjour", "history": []}
    assert results[0].passed is True
    assert summary["pass_rate"] == 1.0
