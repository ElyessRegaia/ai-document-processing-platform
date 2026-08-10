"""Structures échangées pendant la synchronisation du graphe."""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any


GraphRow = dict[str, Any]


@dataclass(slots=True)
class GraphSnapshot:
    employees: list[GraphRow] = field(default_factory=list)
    dossiers: list[GraphRow] = field(default_factory=list)
    document_types: list[GraphRow] = field(default_factory=list)
    documents: list[GraphRow] = field(default_factory=list)
    chunks: list[GraphRow] = field(default_factory=list)


@dataclass(frozen=True, slots=True)
class GraphSyncReport:
    employees: int
    dossiers: int
    document_types: int
    documents: int
    chunks: int

    @property
    def total_nodes(self) -> int:
        return (
            self.employees
            + self.dossiers
            + self.document_types
            + self.documents
            + self.chunks
        )
