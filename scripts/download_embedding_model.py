"""Télécharge multilingual-e5-small et le sauvegarde dans le projet."""

from pathlib import Path

from sentence_transformers import SentenceTransformer


MODEL_NAME = "intfloat/multilingual-e5-small"
PROJECT_ROOT = Path(__file__).resolve().parents[1]
MODEL_DIRECTORY = PROJECT_ROOT / "models" / "multilingual-e5-small"


def main() -> None:
    print(f"Téléchargement du modèle {MODEL_NAME}...")
    model = SentenceTransformer(MODEL_NAME, device="cpu")
    MODEL_DIRECTORY.mkdir(parents=True, exist_ok=True)
    model.save_pretrained(
        str(MODEL_DIRECTORY),
        safe_serialization=True,
    )
    print(f"Modèle enregistré dans : {MODEL_DIRECTORY}")


if __name__ == "__main__":
    main()
