"""Client HTTP minimal pour le serveur Ollama local."""

from __future__ import annotations

import json
from urllib.error import URLError
from urllib.request import Request, urlopen

from .config import OllamaSettings
from .schemas import ConversationMessage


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
                        "Si le contexte est insuffisant, dis-le clairement."
                    ),
                },
                *conversation,
                {
                    "role": "user",
                    "content": f"QUESTION:\n{question}\n\nCONTEXTE:\n{context}",
                },
            ],
            "options": {"temperature": 0.1, "num_predict": 450},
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
