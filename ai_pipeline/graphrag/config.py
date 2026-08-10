"""Configuration du LLM local utilisé par GraphRAG."""

from __future__ import annotations

import os
from dataclasses import dataclass


@dataclass(frozen=True, slots=True)
class OllamaSettings:
    base_url: str = "http://127.0.0.1:11434"
    model: str = "qwen3:4b-instruct"
    timeout_seconds: float = 90.0
    enabled: bool = True

    @classmethod
    def from_environment(cls) -> "OllamaSettings":
        return cls(
            base_url=os.getenv(
                "OLLAMA_BASE_URL", "http://127.0.0.1:11434"
            ).rstrip("/"),
            model=os.getenv("OLLAMA_MODEL", "qwen3:4b-instruct").strip(),
            timeout_seconds=float(os.getenv("OLLAMA_TIMEOUT_SECONDS", "90")),
            enabled=os.getenv("OLLAMA_ENABLED", "true").lower()
            in {"1", "true", "yes", "on"},
        )
