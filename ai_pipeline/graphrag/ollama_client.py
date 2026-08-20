"""Client HTTP minimal pour le serveur Ollama local."""

from __future__ import annotations

import json
from urllib.error import URLError
from urllib.request import Request, urlopen

from .config import OllamaSettings
from .schemas import ConversationMessage, GraphIntent


ALLOWED_INTENTS: set[str] = {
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
}


class OllamaClient:
    def __init__(self, settings: OllamaSettings | None = None) -> None:
        self.settings = settings or OllamaSettings.from_environment()

    def is_available(self) -> bool:
        if not self.settings.enabled:
            return False
        try:
            with urlopen(
                f"{self.settings.base_url}/api/tags",
                timeout=2,
            ) as response:
                return response.status == 200
        except (OSError, URLError):
            return False

    def answer(
        self,
        question: str,
        context: str,
        history: list[ConversationMessage] | None = None,
    ) -> str:
        if not self.settings.enabled:
            raise RuntimeError("Ollama est désactivé.")
        conversation = [
            {
                "role": message.role,
                "content": message.content,
            }
            for message in (history or [])[-8:]
        ]
        payload = {
            "model": self.settings.model,
            "stream": False,
            "think": False,
            "messages": [
                {
                    "role": "system",
                    "content": (
                        "Tu es l'assistant RH documentaire ADWYA. Réponds en "
                        "français uniquement avec les faits du CONTEXTE. "
                        "N'invente rien. Cite les preuves avec [S1], [S2]. "
                        "Utilise l'historique uniquement pour comprendre les "
                        "questions de suivi. Quand un document demande à une "
                        "personne de rejoindre ou reprendre son poste, cela "
                        "signifie que cette personne doit retourner à son propre "
                        "travail, pas remplacer un collègue. "
                        "Les comptes, classements et maxima fournis dans facts par "
                        "Neo4j sont déjà calculés sur tout le périmètre autorisé : "
                        "considère-les comme complets et ne dis pas qu'une comparaison "
                        "est impossible. Reprends toujours le nom canonique de "
                        "l'employé présent dans facts ou sources, même si la question "
                        "contient une faute. Réponds directement, en deux à cinq "
                        "phrases maximum. Un contrat de travail à durée indéterminée "
                        "est un CDI : ne les présente jamais comme deux notions "
                        "opposées. "
                        "Si le contexte est insuffisant, dis-le clairement."
                    ),
                },
                *conversation,
                {
                    "role": "user",
                    "content": f"QUESTION:\n{question}\n\nCONTEXTE:\n{context}",
                },
            ],
            "options": {"temperature": 0.1, "num_predict": 220},
        }
        request = Request(
            f"{self.settings.base_url}/api/chat",
            data=json.dumps(payload).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        try:
            with urlopen(
                request,
                timeout=self.settings.timeout_seconds,
            ) as response:
                body = json.loads(response.read().decode("utf-8"))
        except (OSError, URLError, json.JSONDecodeError) as error:
            raise RuntimeError(f"Ollama indisponible : {error}") from error
        content = str(body.get("message", {}).get("content", "")).strip()
        if not content:
            raise RuntimeError("Ollama a retourné une réponse vide.")
        return content

    def classify_intent(self, question: str) -> GraphIntent:
        """Classe une demande ambiguë dans une capacité applicative autorisée."""
        payload = {
            "model": self.settings.model,
            "stream": False,
            "think": False,
            "format": "json",
            "messages": [
                {
                    "role": "system",
                    "content": (
                        "Classe la question RH/GED dans UNE intention. Réponds en JSON "
                        "strict {\"intent\": \"...\"}. Valeurs autorisées : "
                        "CONVERSATION (salutation/aide), EMPLOYEE_COUNT (nombre "
                        "d'employés), DOCUMENT_COUNT (nombre de documents), "
                        "EMPLOYEE_DOCUMENT_RANKING (employé ayant le plus/le moins "
                        "de documents ou aucun document), EMPLOYEE_PROFILE (poste, "
                        "service, site ou profil d'un employé), MISSING_DOCUMENTS, "
                        "EMPLOYEE_DOCUMENTS, TYPE_OR_SERVICE (liste ou filtre par "
                        "service/type), GENERAL_KNOWLEDGE (GED, ADWYA, KGS, RH), "
                        "RETURN_TO_WORK (reprise de poste), SEMANTIC_CONTENT "
                        "(recherche dans le texte des documents). Une demande "
                        "qui contient trouve/retrouve/recherche puis un type précis "
                        "comme contrat, avertissement, blâme, mise à pied, décision "
                        "ou attestation est toujours SEMANTIC_CONTENT, même si un "
                        "employé est nommé. MISSING_DOCUMENTS exige explicitement "
                        "les mots manque, manquant ou dossier incomplet. N'ajoute rien."
                    ),
                },
                {"role": "user", "content": question},
            ],
            "options": {"temperature": 0.0, "num_predict": 40},
        }
        body = self._post_chat(payload, timeout=min(self.settings.timeout_seconds, 20))
        content = str(body.get("message", {}).get("content", "")).strip()
        try:
            intent = str(json.loads(content).get("intent", "")).strip().upper()
        except json.JSONDecodeError as error:
            raise RuntimeError("Qwen a retourné une intention invalide.") from error
        if intent not in ALLOWED_INTENTS:
            raise RuntimeError("Qwen a retourné une intention non autorisée.")
        return intent  # type: ignore[return-value]

    def _post_chat(self, payload: dict, timeout: float) -> dict:
        request = Request(
            f"{self.settings.base_url}/api/chat",
            data=json.dumps(payload).encode("utf-8"),
            headers={"Content-Type": "application/json"},
            method="POST",
        )
        try:
            with urlopen(request, timeout=timeout) as response:
                return json.loads(response.read().decode("utf-8"))
        except (OSError, URLError, json.JSONDecodeError) as error:
            raise RuntimeError(f"Ollama indisponible : {error}") from error
