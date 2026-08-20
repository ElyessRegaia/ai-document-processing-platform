"""Contrats HTTP de l'assistant GraphRAG."""

from __future__ import annotations

from typing import Literal

from pydantic import BaseModel, ConfigDict, Field


GraphIntent = Literal[
    "CONVERSATION",
    "EMPLOYEE_COUNT",
    "DOCUMENT_COUNT",
    "EMPLOYEE_DOCUMENT_RANKING",
    "EMPLOYEE_PROFILE",
    "MISSING_DOCUMENTS",
    "EMPLOYEE_DOCUMENTS",
    "TYPE_OR_SERVICE",
    "GENERAL_KNOWLEDGE",
    "RETURN_TO_WORK",
    "SEMANTIC_CONTENT",
]


class StrictSchema(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)


class GraphRagRequest(StrictSchema):
    question: str = Field(min_length=3, max_length=1000)
    allowed_dossier_ids: list[int] | None = None
    history: list["ConversationMessage"] = Field(default_factory=list, max_length=20)


class ConversationMessage(StrictSchema):
    role: Literal["user", "assistant"]
    content: str = Field(min_length=1, max_length=2000)


class GraphRagSource(StrictSchema):
    source_id: str
    source_type: Literal[
        "DOCUMENT",
        "DOSSIER",
        "POLICY",
        "GRAPH",
        "KNOWLEDGE",
    ]
    label: str
    document_id: int | None = None
    dossier_id: int | None = None
    employee_name: str | None = None
    matricule: str | None = None
    excerpt: str | None = None
    url: str | None = None


class GraphRagResponse(StrictSchema):
    question: str
    answer: str
    intent: GraphIntent
    retrieval_mode: Literal["GRAPH", "SEMANTIC", "HYBRID", "KNOWLEDGE"]
    generation_mode: Literal["OLLAMA", "TEMPLATE"]
    confidence: Literal["HIGH", "MEDIUM", "LOW"]
    sources: list[GraphRagSource]
    suggestions: list[str]
    needs_clarification: bool = False
    clarification_question: str | None = None
    warning: str | None = None


class GraphRagStatus(StrictSchema):
    ready: bool
    neo4j_available: bool
    ollama_available: bool
    ollama_model: str
    semantic_search_available: bool
