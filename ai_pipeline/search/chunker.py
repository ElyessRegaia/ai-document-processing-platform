import re
from typing import TypedDict


class TextChunk(TypedDict):
    chunk_index: int
    text: str
    start_position: int
    end_position: int


def normalize_search_text(text: str | None) -> str:
    """
    Nettoie légèrement le texte avant son découpage.

    Le nettoyage reste volontairement léger afin de ne pas supprimer
    d'informations importantes pour la recherche sémantique.
    """
    if not text:
        return ""

    return re.sub(r"\s+", " ", text).strip()


def chunk_text(
    text: str | None,
    chunk_size: int = 1000,
    overlap: int = 150,
) -> list[TextChunk]:
    """
    Découpe un texte en morceaux qui se chevauchent.

    Exemple :
    - chunk_size = 1000 caractères
    - overlap = 150 caractères
    - le deuxième morceau commence 150 caractères avant la fin du premier
    """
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
    step = chunk_size - overlap
    chunk_index = 0

    for start_position in range(0, len(normalized_text), step):
        end_position = min(
            start_position + chunk_size,
            len(normalized_text),
        )

        chunk_content = normalized_text[
            start_position:end_position
        ].strip()

        if chunk_content:
            chunks.append(
                {
                    "chunk_index": chunk_index,
                    "text": chunk_content,
                    "start_position": start_position,
                    "end_position": end_position,
                }
            )

            chunk_index += 1

        if end_position >= len(normalized_text):
            break

    return chunks