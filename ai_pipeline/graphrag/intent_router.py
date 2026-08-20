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
    conversational = {
        "salut",
        "bonjour",
        "bonsoir",
        "hello",
        "coucou",
        "merci",
        "merci beaucoup",
        "comment vas tu",
        "ca va",
    }
    if normalized in conversational:
        return "CONVERSATION"

    if normalized in {
        "ok",
        "d accord",
        "compris",
        "tres bien",
        "parfait",
        "oui",
        "non",
    }:
        return "CONVERSATION"

    has_employee = any(
        word in normalized
        for word in ("employe", "employee", "salarie", "personnel")
    )
    has_document = any(
        word in normalized
        for word in ("document", "documents", "piece", "pieces", "fichier")
    )
    explicit_content_search = any(
        expression in normalized
        for expression in (
            "retrouve",
            "trouve",
            "recherche",
            "cherche",
            "montre moi",
            "affiche",
        )
    ) and any(
        expression in normalized
        for expression in (
            "contrat",
            "cdi",
            "cdd",
            "attestation",
            "avertissement",
            "blame",
            "mise a pied",
            "suspension",
            "questionnaire disciplinaire",
            "decision",
            "bulletin de paie",
            "fiche de paie",
        )
    )
    if explicit_content_search:
        return "SEMANTIC_CONTENT"
    ranking_markers = (
        "le plus de",
        "la plus de",
        "plus grand nombre",
        "plus grande quantite",
        "maximum de",
        "le moins de",
        "moins de documents",
        "aucun document",
        "sans document",
        "classement des employes",
        "classe les employes",
        "trie les employes",
        "top employe",
        "top des employes",
    )
    if has_document and any(marker in normalized for marker in ranking_markers):
        return "EMPLOYEE_DOCUMENT_RANKING"

    if any(word in normalized for word in ("combien", "nombre", "total")) and any(
        word in normalized for word in ("employe", "employee", "salarie", "personnel")
    ):
        return "EMPLOYEE_COUNT"
    if has_document and any(
        word in normalized for word in ("combien", "nombre", "total")
    ):
        return "DOCUMENT_COUNT"
    if "document" in normalized and any(
        word in normalized for word in ("manqu", "absent", "incomplet")
    ):
        return "MISSING_DOCUMENTS"
    if "document" in normalized and any(
        word in normalized
        for word in ("dossier", "employe", "possede", "rattache", "associe")
    ):
        return "EMPLOYEE_DOCUMENTS"
    if (has_employee and any(
        expression in normalized
        for expression in (
            "quel poste",
            "quelle fonction",
            "quel service",
            "quel departement",
            "quel site",
            "quelle societe",
            "travaille ou",
            "travaille dans",
            "profil de",
            "informations sur",
            "info sur",
        )
    )) or any(
        expression in normalized
        for expression in (
            "poste de",
            "fonction de",
            "service de",
            "departement de",
            "site de",
            "profil de",
            "dans quel service",
            "dans quel departement",
            "ou travaille",
            "quel poste occupe",
            "quelle fonction occupe",
        )
    ):
        return "EMPLOYEE_PROFILE"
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
