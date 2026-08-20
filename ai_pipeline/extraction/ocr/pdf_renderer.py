"""Rendu des pages PDF vers des images OpenCV sans dépendre de Poppler."""

import cv2
import fitz
import numpy as np


def render_pdf_page(page: fitz.Page, dpi: int = 300) -> np.ndarray:
    scale = dpi / 72
    pixmap = page.get_pixmap(
        matrix=fitz.Matrix(scale, scale),
        alpha=False,
        colorspace=fitz.csRGB,
    )
    rgb = np.frombuffer(pixmap.samples, dtype=np.uint8).reshape(
        pixmap.height,
        pixmap.width,
        3,
    )
    return cv2.cvtColor(rgb, cv2.COLOR_RGB2BGR)
