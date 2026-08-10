"""Découpage du texte complet en passages pour la recherche sémantique."""

import re
from typing import TypedDict


class TextChunk(TypedDict):
    chunk_index: int
    text: str
    start_position: int
    end_position: int


def normalize_search_text(text: str | None) -> str:
    """Normalise uniquement les espaces sans perdre le contenu documentaire."""
    if not text:
        return ""
    return re.sub(r"\s+", " ", text).strip()


def chunk_text(
    text: str | None,
    chunk_size: int = 1000,
    overlap: int = 150,
) -> list[TextChunk]:
    """Découpe un texte en passages chevauchants, de préférence entre deux mots."""
    if chunk_size <= 0:
        raise ValueError("chunk_size doit être supérieur à zéro.")
    if overlap < 0:
        raise ValueError("overlap ne peut pas être négatif.")
    if overlap >= chunk_size:
        raise ValueError("overlap doit être inférieur à chunk_size.")

    normalized_text = normalize_search_text(text)
    if not normalized_text:
        return []

    chunks: list[TextChunk] = []
    text_length = len(normalized_text)
    start_position = 0

    while start_position < text_length:
        proposed_end = min(start_position + chunk_size, text_length)
        end_position = proposed_end

        if proposed_end < text_length:
            last_space = normalized_text.rfind(
                " ",
                start_position + max(1, chunk_size // 2),
                proposed_end,
            )
            if last_space > start_position:
                end_position = last_space

        chunk_content = normalized_text[start_position:end_position].strip()
        if chunk_content:
            chunks.append(
                {
                    "chunk_index": len(chunks),
                    "text": chunk_content,
                    "start_position": start_position,
                    "end_position": end_position,
                }
            )

        if end_position >= text_length:
            break

        next_start = max(0, end_position - overlap)
        if next_start > 0:
            next_space = normalized_text.find(" ", next_start)
            if 0 <= next_space < end_position:
                next_start = next_space + 1
        start_position = max(start_position + 1, next_start)

    return chunks
