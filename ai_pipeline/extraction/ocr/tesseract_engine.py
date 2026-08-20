"""Adaptateur Tesseract avec calcul d'un score de confiance exploitable."""

import cv2
import numpy as np
import pytesseract
from pytesseract import Output

from ai_pipeline.extraction.ocr.config import (
    DEFAULT_LANGUAGES,
    resolve_tesseract_command,
)
from ai_pipeline.extraction.ocr.image_preprocessor import preprocess_for_ocr


def read_image(path) -> np.ndarray:
    data = np.fromfile(str(path), dtype=np.uint8)
    image = cv2.imdecode(data, cv2.IMREAD_COLOR)
    if image is None:
        raise ValueError("L'image ne peut pas être décodée")
    return image


def recognize_image(image: np.ndarray) -> tuple[str, float]:
    resolve_tesseract_command()
    prepared = preprocess_for_ocr(image)
    result = pytesseract.image_to_data(
        prepared,
        lang=DEFAULT_LANGUAGES,
        config="--oem 3 --psm 6",
        output_type=Output.DICT,
    )

    words: list[str] = []
    confidences: list[float] = []
    for word, raw_confidence in zip(result["text"], result["conf"]):
        normalized_word = str(word).strip()
        try:
            confidence = float(raw_confidence)
        except (TypeError, ValueError):
            confidence = -1
        if normalized_word:
            words.append(normalized_word)
        if normalized_word and confidence >= 0:
            confidences.append(confidence / 100)

    text = " ".join(words)
    average_confidence = (
        sum(confidences) / len(confidences)
        if confidences
        else 0.0
    )
    return text, round(average_confidence, 4)
