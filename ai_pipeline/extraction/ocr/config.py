"""Configuration locale et diagnostic de Tesseract."""

import os
import shutil
import subprocess
from pathlib import Path

import pytesseract


DEFAULT_LANGUAGES = os.getenv("OCR_LANGUAGES", "fra+eng")
COMMON_WINDOWS_PATHS = (
    Path(r"C:\Program Files\Tesseract-OCR\tesseract.exe"),
    Path(r"C:\Program Files (x86)\Tesseract-OCR\tesseract.exe"),
)


class OcrEngineUnavailableError(RuntimeError):
    """Tesseract n'est pas installé ou n'est pas accessible."""


def resolve_tesseract_command() -> str:
    """Retourne un exécutable Tesseract utilisable sur Windows ou Unix."""
    configured = os.getenv("TESSERACT_CMD", "").strip()
    candidates = [configured, shutil.which("tesseract")]
    candidates.extend(str(path) for path in COMMON_WINDOWS_PATHS if path.exists())

    for candidate in candidates:
        if candidate and Path(candidate).exists():
            pytesseract.pytesseract.tesseract_cmd = candidate
            return candidate

    raise OcrEngineUnavailableError(
        "Tesseract est introuvable. Définissez TESSERACT_CMD ou ajoutez "
        "le dossier Tesseract-OCR à la variable PATH."
    )


def get_tesseract_status() -> dict:
    """Expose un diagnostic sans faire échouer le démarrage de FastAPI."""
    try:
        command = resolve_tesseract_command()
        version_process = subprocess.run(
            [command, "--version"],
            capture_output=True,
            text=True,
            check=False,
        )
        languages_process = subprocess.run(
            [command, "--list-langs"],
            capture_output=True,
            text=True,
            check=False,
        )
        version_lines = version_process.stdout.splitlines()
        language_lines = languages_process.stdout.splitlines()
        languages = [
            line.strip()
            for line in language_lines
            if line.strip() and "available languages" not in line.lower()
        ]
        requested = DEFAULT_LANGUAGES.split("+")
        return {
            "available": version_process.returncode == 0,
            "command": command,
            "version": version_lines[0] if version_lines else "inconnue",
            "languages": languages,
            "configured_languages": DEFAULT_LANGUAGES,
            "configured_languages_available": all(
                language in languages for language in requested
            ),
        }
    except OcrEngineUnavailableError as error:
        return {
            "available": False,
            "command": None,
            "version": None,
            "languages": [],
            "configured_languages": DEFAULT_LANGUAGES,
            "configured_languages_available": False,
            "error": str(error),
        }
