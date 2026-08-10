"""Complète le texte des anciens imports manuels sans les reclassifier."""

import os
from pathlib import Path

from sqlalchemy import text

from ai_pipeline.extraction.document_reader import extract_text
from ai_pipeline.extraction.text_cleaner import clean_text
from ai_pipeline.search.database import get_database_engine


PROJECT_ROOT = Path(__file__).resolve().parents[1]
SUPPORTED_EXTENSIONS = {".docx", ".pdf", ".doc"}


def resolve_storage_path(stored_path: str) -> Path:
    normalized = Path(stored_path.replace("\\", "/"))
    if normalized.is_absolute():
        return normalized
    storage_root = Path(os.getenv("ADWYA_STORAGE_ROOT", "storage"))
    if not storage_root.is_absolute():
        storage_root = PROJECT_ROOT / storage_root
    return storage_root / normalized


def main() -> None:
    engine = get_database_engine()
    with engine.begin() as connection:
        documents = connection.execute(text(
            """
            SELECT id, nom_fichier, chemin_stockage
            FROM documents
            WHERE mode_import = 'MANUAL'
              AND COALESCE(BTRIM(texte_ocr), '') = ''
            ORDER BY id
            """
        )).mappings().all()

        updated = 0
        skipped = 0
        for document in documents:
            file_path = resolve_storage_path(document["chemin_stockage"])
            if (
                file_path.suffix.lower() not in SUPPORTED_EXTENSIONS
                or not file_path.is_file()
            ):
                skipped += 1
                continue

            extraction = extract_text(file_path)
            full_text = clean_text(extraction.get("text", ""))
            if not full_text:
                skipped += 1
                continue

            connection.execute(
                text(
                    """
                    UPDATE documents
                    SET texte_ocr = :full_text,
                        date_maj = CURRENT_TIMESTAMP
                    WHERE id = :document_id
                    """
                ),
                {
                    "document_id": document["id"],
                    "full_text": full_text,
                },
            )
            updated += 1

    print(
        f"Imports manuels inspectés : {len(documents)} | "
        f"textes ajoutés : {updated} | ignorés : {skipped}"
    )


if __name__ == "__main__":
    main()
