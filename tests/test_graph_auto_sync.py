import asyncio

import pytest

from ai_pipeline.graph.auto_sync import (
    GraphAutoSync,
    GraphAutoSyncSettings,
)
from ai_pipeline.graph.schemas import GraphSyncReport


def _report() -> GraphSyncReport:
    return GraphSyncReport(2, 2, 1, 3, 3)


def test_graph_auto_sync_settings_read_environment(monkeypatch):
    monkeypatch.setenv("GRAPH_AUTO_SYNC_ENABLED", "true")
    monkeypatch.setenv("GRAPH_SYNC_ON_STARTUP", "false")
    monkeypatch.setenv("GRAPH_SYNC_INTERVAL_SECONDS", "42")

    settings = GraphAutoSyncSettings.from_environment()

    assert settings.enabled is True
    assert settings.sync_on_startup is False
    assert settings.interval_seconds == 42


def test_graph_auto_sync_rejects_invalid_interval(monkeypatch):
    monkeypatch.setenv("GRAPH_SYNC_INTERVAL_SECONDS", "0")

    with pytest.raises(ValueError, match="supérieur à zéro"):
        GraphAutoSyncSettings.from_environment()


def test_run_once_records_success():
    runner = GraphAutoSync(
        GraphAutoSyncSettings(enabled=True),
        synchronize=_report,
    )

    result = asyncio.run(runner.run_once())
    status = runner.status()

    assert result == _report()
    assert status["successful_runs"] == 1
    assert status["last_error"] is None
    assert status["last_report"]["documents"] == 3


def test_run_once_keeps_service_alive_after_failure():
    def fail():
        raise ConnectionError("Neo4j indisponible")

    runner = GraphAutoSync(
        GraphAutoSyncSettings(enabled=True),
        synchronize=fail,
    )

    result = asyncio.run(runner.run_once())
    status = runner.status()

    assert result is None
    assert status["successful_runs"] == 0
    assert status["last_error"] == "Neo4j indisponible"


def test_disabled_scheduler_does_not_start():
    async def scenario():
        runner = GraphAutoSync(
            GraphAutoSyncSettings(enabled=False),
            synchronize=_report,
        )
        runner.start()
        await asyncio.sleep(0)
        assert runner.status()["successful_runs"] == 0
        await runner.stop()

    asyncio.run(scenario())
