"""Nettoyage et normalisation du texte extrait des documents RH."""

import re
import unicodedata


def remove_accents(text):
    """Supprime les accents sans modifier les autres caractères."""
    normalized = unicodedata.normalize("NFD", text)
    return "".join(
        character
        for character in normalized
        if unicodedata.category(character) != "Mn"
    )


def clean_text(text):
    """Uniformise les espaces et les suites de points du texte extrait."""
    if not text:
        return ""

    text = text.replace("\xa0", " ")
    text = text.replace("\t", " ")
    text = re.sub(r"[.…]{3,}", " ", text)
    text = re.sub(r"\s+", " ", text)

    return text.strip()


def normalize_for_rules(text):
    """Prépare un texte pour les règles de classification."""
    text = clean_text(text).lower()
    text = text.replace("’", "'").replace("‘", "'").replace("œ", "oe")
    text = remove_accents(text)
    text = re.sub(r"[^\w\s']", " ", text)
    text = re.sub(r"\s+", " ", text)
    return text.strip()
