"""Synchronisation automatique et non bloquante de PostgreSQL vers Neo4j."""

from __future__ import annotations

import asyncio
import logging
import os
from dataclasses import asdict, dataclass
from datetime import datetime, timezone
from typing import Callable

from .config import Neo4jSettings
from .graph_schema import apply_graph_schema
from .graph_sync_service import GraphSyncService
from .neo4j_client import Neo4jClient
from .postgres_graph_reader import PostgresGraphReader
from .schemas import GraphSyncReport


LOGGER = logging.getLogger(__name__)


def _read_boolean(name: str, default: bool) -> bool:
    value = os.getenv(name)
    if value is None:
        return default
    normalized = value.strip().lower()
    if normalized in {"1", "true", "yes", "on", "oui"}:
        return True
    if normalized in {"0", "false", "no", "off", "non"}:
        return False
    raise ValueError(
        f"{name} doit valoir true/false, yes/no, on/off ou 1/0."
    )


@dataclass(frozen=True, slots=True)
class GraphAutoSyncSettings:
    """Paramètres du planificateur de synchronisation du graphe."""

    enabled: bool = False
    sync_on_startup: bool = True
    interval_seconds: float = 300.0

    @classmethod
    def from_environment(cls) -> "GraphAutoSyncSettings":
        interval = float(os.getenv("GRAPH_SYNC_INTERVAL_SECONDS", "300"))
        if interval <= 0:
            raise ValueError(
                "GRAPH_SYNC_INTERVAL_SECONDS doit être supérieur à zéro."
            )
        return cls(
            enabled=_read_boolean("GRAPH_AUTO_SYNC_ENABLED", False),
            sync_on_startup=_read_boolean("GRAPH_SYNC_ON_STARTUP", True),
            interval_seconds=interval,
        )


def synchronize_graph_once() -> GraphSyncReport:
    """Exécute une projection complète, idempotente, vers Neo4j."""
    settings = Neo4jSettings.from_environment()
    snapshot = PostgresGraphReader().read_snapshot()

    with Neo4jClient(settings) as client:
        client.verify_connectivity()
        apply_graph_schema(client)
        return GraphSyncService(client).synchronize(snapshot)


class GraphAutoSync:
    """Planifie la projection sans bloquer le démarrage de FastAPI."""

    def __init__(
        self,
        settings: GraphAutoSyncSettings | None = None,
        synchronize: Callable[[], GraphSyncReport] = synchronize_graph_once,
    ) -> None:
        self.settings = settings or GraphAutoSyncSettings.from_environment()
        self._synchronize = synchronize
        self._task: asyncio.Task[None] | None = None
        self._stop_event = asyncio.Event()
        self._sync_lock = asyncio.Lock()
        self._running = False
        self._last_started_at: datetime | None = None
        self._last_succeeded_at: datetime | None = None
        self._last_error: str | None = None
        self._last_report: GraphSyncReport | None = None
        self._successful_runs = 0

    def start(self) -> None:
        if not self.settings.enabled or self._task is not None:
            return
        self._stop_event.clear()
        self._task = asyncio.create_task(
            self._run_scheduler(),
            name="adwya-neo4j-auto-sync",
        )
        LOGGER.info(
            "Synchronisation automatique Neo4j activée (intervalle %.0fs).",
            self.settings.interval_seconds,
        )

    async def stop(self) -> None:
        self._stop_event.set()
        if self._task is None:
            return
        self._task.cancel()
        try:
            await self._task
        except asyncio.CancelledError:
            pass
        finally:
            self._task = None

    async def run_once(self) -> GraphSyncReport | None:
        """Synchronise une fois; ignore un déclenchement déjà en cours."""
        if self._sync_lock.locked():
            LOGGER.info("Synchronisation Neo4j ignorée : une exécution est en cours.")
            return None

        async with self._sync_lock:
            self._running = True
            self._last_started_at = datetime.now(timezone.utc)
            try:
                report = await asyncio.to_thread(self._synchronize)
                self._last_report = report
                self._last_succeeded_at = datetime.now(timezone.utc)
                self._last_error = None
                self._successful_runs += 1
                LOGGER.info(
                    "Graphe Neo4j synchronisé : %s nœuds traités.",
                    report.total_nodes,
                )
                return report
            except Exception as error:  # Le serveur IA doit rester disponible.
                self._last_error = str(error)
                LOGGER.exception(
                    "Échec de la synchronisation Neo4j; une nouvelle tentative "
                    "sera effectuée automatiquement."
                )
                return None
            finally:
                self._running = False

    def status(self) -> dict[str, object]:
        return {
            "enabled": self.settings.enabled,
            "sync_on_startup": self.settings.sync_on_startup,
            "interval_seconds": self.settings.interval_seconds,
            "running": self._running,
            "successful_runs": self._successful_runs,
            "last_started_at": self._format_datetime(self._last_started_at),
            "last_succeeded_at": self._format_datetime(
                self._last_succeeded_at
            ),
            "last_error": self._last_error,
            "last_report": (
                asdict(self._last_report) if self._last_report else None
            ),
        }

    async def _run_scheduler(self) -> None:
        if self.settings.sync_on_startup:
            await self.run_once()

        while not self._stop_event.is_set():
            try:
                await asyncio.wait_for(
                    self._stop_event.wait(),
                    timeout=self.settings.interval_seconds,
                )
            except asyncio.TimeoutError:
                await self.run_once()

    @staticmethod
    def _format_datetime(value: datetime | None) -> str | None:
        return value.isoformat() if value else None
