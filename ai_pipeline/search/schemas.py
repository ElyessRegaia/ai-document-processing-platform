"""Schémas Pydantic de l'API locale de recherche sémantique."""

from typing import Any

from pydantic import BaseModel, ConfigDict, Field, field_validator


class StrictSchema(BaseModel):
    model_config = ConfigDict(extra="forbid", str_strip_whitespace=True)


class IndexDocumentRequest(StrictSchema):
    document_id: str = Field(min_length=1, max_length=100)
    full_text: str = Field(min_length=1)
    file_name: str = Field(min_length=1, max_length=255)
    dossier_id: str | None = Field(default=None, max_length=100)
    employee_id: str | None = Field(default=None, max_length=100)
    employee_name: str | None = Field(default=None, max_length=255)
    document_type: str | None = Field(default=None, max_length=100)
    document_version: int = Field(default=1, ge=1)
    metadata: dict[str, Any] = Field(default_factory=dict)

    @field_validator("document_id", "dossier_id", "employee_id", mode="before")
    @classmethod
    def stringify_identifiers(cls, value: Any) -> Any:
        if value is None:
            return None
        return str(value)


class IndexDocumentResponse(StrictSchema):
    document_id: str
    indexed_chunks: int
    total_documents: int
    total_chunks: int


class SearchRequest(StrictSchema):
    query: str = Field(min_length=2, max_length=1000)
    top_k: int = Field(default=10, ge=1, le=100)
    min_score: float = Field(default=0.0, ge=-1.0, le=1.0)
    document_type: str | None = Field(default=None, max_length=100)
    employee_id: str | None = Field(default=None, max_length=100)

    @field_validator("employee_id", mode="before")
    @classmethod
    def stringify_employee_id(cls, value: Any) -> Any:
        if value is None:
            return None
        return str(value)


class SearchResult(StrictSchema):
    rank: int
    score: float
    chunk_id: str
    document_id: str
    file_name: str
    text: str
    chunk_index: int
    start_position: int
    end_position: int
    dossier_id: str | None = None
    employee_id: str | None = None
    employee_name: str | None = None
    document_type: str | None = None
    document_version: int = 1
    metadata: dict[str, Any] = Field(default_factory=dict)


class SearchResponse(StrictSchema):
    query: str
    total_indexed_documents: int
    total_indexed_chunks: int
    result_count: int
    results: list[SearchResult]


class DeleteDocumentResponse(StrictSchema):
    document_id: str
    deleted: bool
    deleted_chunks: int
    total_documents: int
    total_chunks: int


class SearchIndexStatus(StrictSchema):
    ready: bool
    model_source: str
    index_directory: str
    storage_backend: str = "pgvector"
    pgvector_version: str | None = None
    total_documents: int
    total_chunks: int
    embedding_dimension: int | None
