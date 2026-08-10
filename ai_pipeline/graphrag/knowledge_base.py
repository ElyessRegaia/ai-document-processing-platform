"""Socle vérifié pour les questions générales GED, RH et entreprise."""

from __future__ import annotations

from dataclasses import dataclass

from .graph_retriever import RetrievedContext
from .intent_router import normalize_question
from .schemas import GraphRagSource


@dataclass(frozen=True, slots=True)
class KnowledgeArticle:
    title: str
    keywords: tuple[str, ...]
    content: str
    url: str | None = None


ARTICLES = (
    KnowledgeArticle(
        title="Gestion électronique des documents (GED)",
        keywords=("ged", "gestion electronique", "documentaire", "archivage"),
        content=(
            "Une GED organise le cycle de vie des documents numériques : capture, "
            "classement, indexation, recherche, contrôle des accès, versioning, "
            "traçabilité, conservation et archivage. Dans ADWYA HR GED, elle sert "
            "à rattacher les documents RH validés aux dossiers des employés."
        ),
    ),
    KnowledgeArticle(
        title="Numérisation et validation RH",
        keywords=("rh", "ressources humaines", "numerisation", "validation", "classification"),
        content=(
            "Le traitement documentaire RH de l'application lit un fichier, propose "
            "une classification et des champs, rapproche un employé, puis attend une "
            "validation humaine avant son classement définitif. Les propositions de "
            "l'IA ne remplacent pas la décision du responsable RH."
        ),
    ),
    KnowledgeArticle(
        title="Laboratoires ADWYA",
        keywords=("adwya", "laboratoire", "pharmaceutique"),
        content=(
            "ADWYA, fondée en 1984, est un acteur de l'industrie pharmaceutique en "
            "Tunisie. Elle développe, fabrique et distribue des produits "
            "pharmaceutiques à usage humain. Le site officiel du Groupe Kilani "
            "indique son acquisition par le groupe en 2022."
        ),
        url="https://www.kilanigroupe.com/fr/activity/adwya",
    ),
    KnowledgeArticle(
        title="Kilani Groupe (KGS)",
        keywords=("kilani", "kgs", "groupe", "filiale", "activite"),
        content=(
            "Kilani Groupe est un groupe tunisien diversifié. Son site officiel "
            "présente notamment des activités dans l'industrie pharmaceutique avec "
            "TERIAK et ADWYA, la distribution, la dermo-cosmétique, l'agroalimentaire, "
            "les services, le retail, le BTP ainsi que l'art et la culture."
        ),
        url="https://www.kilanigroupe.com/fr/activity",
    ),
)


class KnowledgeBase:
    def retrieve(self, question: str) -> RetrievedContext:
        normalized = normalize_question(question)
        ranked: list[tuple[int, KnowledgeArticle]] = []
        for article in ARTICLES:
            score = sum(
                1 for keyword in article.keywords if keyword in normalized
            )
            if score:
                ranked.append((score, article))
        ranked.sort(key=lambda item: item[0], reverse=True)
        articles = [article for _, article in ranked[:4]]
        sources = [
            GraphRagSource(
                source_id=f"K{index}",
                source_type="KNOWLEDGE",
                label=article.title,
                excerpt=article.content,
                url=article.url,
            )
            for index, article in enumerate(articles, start=1)
        ]
        return RetrievedContext(
            facts={
                "knowledge_articles": [
                    {
                        "title": article.title,
                        "content": article.content,
                        "url": article.url,
                    }
                    for article in articles
                ]
            },
            sources=sources,
        )
