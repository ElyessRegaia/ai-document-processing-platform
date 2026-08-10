"""Adaptateur minimal autour du pilote Neo4j officiel."""

from __future__ import annotations

from collections.abc import Mapping
from typing import Any

from neo4j import GraphDatabase, RoutingControl
from neo4j import Driver

from .config import Neo4jSettings


class Neo4jClient:
    def __init__(self, settings: Neo4jSettings) -> None:
        self._settings = settings
        self._driver: Driver = GraphDatabase.driver(
            settings.uri,
            auth=(settings.username, settings.password),
        )

    def verify_connectivity(self) -> None:
        self._driver.verify_connectivity()

    def write(
        self,
        query: str,
        parameters: Mapping[str, Any] | None = None,
    ) -> list[dict[str, Any]]:
        result = self._driver.execute_query(
            query,
            parameters_=dict(parameters or {}),
            database_=self._settings.database,
            routing_=RoutingControl.WRITE,
        )
        return [record.data() for record in result.records]

    def read(
        self,
        query: str,
        parameters: Mapping[str, Any] | None = None,
    ) -> list[dict[str, Any]]:
        result = self._driver.execute_query(
            query,
            parameters_=dict(parameters or {}),
            database_=self._settings.database,
            routing_=RoutingControl.READ,
        )
        return [record.data() for record in result.records]

    def close(self) -> None:
        self._driver.close()

    def __enter__(self) -> "Neo4jClient":
        return self

    def __exit__(self, *_: object) -> None:
        self.close()
