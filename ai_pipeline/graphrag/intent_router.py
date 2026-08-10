"""Routeur déterministe : le LLM ne choisit jamais une requête Cypher libre."""

from __future__ import annotations

import re
import unicodedata

from .schemas import GraphIntent


def normalize_question(value: str) -> str:
    normalized = unicodedata.normalize("NFD", value.lower())
    normalized = "".join(
        character
        for character in normalized
        if unicodedata.category(character) != "Mn"
    )
    return re.sub(r"[^a-z0-9]+", " ", normalized).strip()


def route_intent(question: str) -> GraphIntent:
    normalized = normalize_question(question)
    if normalized in {
        "salut",
        "bonjour",
        "bonsoir",
        "hello",
        "coucou",
        "merci",
        "merci beaucoup",
        "comment vas tu",
        "ca va",
    }:
        return "CONVERSATION"
    if any(word in normalized for word in ("combien", "nombre", "total")) and any(
        word in normalized for word in ("employe", "salarie", "personnel")
    ):
        return "EMPLOYEE_COUNT"
    if "document" in normalized and any(
        word in normalized for word in ("manqu", "absent", "incomplet")
    ):
        return "MISSING_DOCUMENTS"
    if "document" in normalized and any(
        word in normalized
        for word in ("dossier", "employe", "possede", "rattache", "associe")
    ):
        return "EMPLOYEE_DOCUMENTS"
    if any(
        expression in normalized
        for expression in (
            "reprendre son poste",
            "rejoindre son poste",
            "retourner a son poste",
            "retour au poste",
        )
    ):
        return "RETURN_TO_WORK"
    if any(
        keyword in normalized
        for keyword in (
            "adwya",
            "kilani",
            "kgs",
            "ged",
            "gestion electronique",
            "ressources humaines",
            "archivage",
            "numerisation",
        )
    ) or re.search(r"(^| )rh( |$)", normalized):
        return "GENERAL_KNOWLEDGE"
    if any(
        expression in normalized
        for expression in (
            "c est quoi",
            "qu est ce que",
            "c quoi",
            "que signifie",
            "a quoi sert",
            "quel est le role",
            "quelles sont les missions",
            "explique moi",
            "definition",
        )
    ) and any(
        word in normalized
        for word in (
            "ged",
            "gestion electronique",
            "ressources humaines",
            "rh",
            "archivage",
            "numerisation",
            "classification",
        )
    ):
        return "GENERAL_KNOWLEDGE"
    if any(
        expression in normalized
        for expression in (
            "que peux tu faire",
            "comment peux tu m aider",
            "aide moi",
            "tes fonctionnalites",
        )
    ):
        return "CONVERSATION"
    if any(form in normalized for form in ("peux tu", "peu tu")) and any(
        word in normalized for word in ("aider", "faire", "proposer")
    ):
        return "CONVERSATION"
    if any(
        word in normalized
        for word in ("service", "departement", "type de document", "combien")
    ):
        return "TYPE_OR_SERVICE"
    return "SEMANTIC_CONTENT"
