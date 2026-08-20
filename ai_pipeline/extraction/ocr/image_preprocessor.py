"""Prétraitements OpenCV légers avant reconnaissance OCR."""

import cv2
import numpy as np


def _deskew(binary_image: np.ndarray) -> np.ndarray:
    coordinates = np.column_stack(np.where(binary_image < 250))
    if coordinates.shape[0] < 100:
        return binary_image

    angle = cv2.minAreaRect(coordinates[:, ::-1].astype(np.float32))[-1]
    angle = -(90 + angle) if angle < -45 else -angle
    if abs(angle) < 0.15 or abs(angle) > 12:
        return binary_image

    height, width = binary_image.shape[:2]
    center = (width / 2, height / 2)
    matrix = cv2.getRotationMatrix2D(center, angle, 1.0)
    return cv2.warpAffine(
        binary_image,
        matrix,
        (width, height),
        flags=cv2.INTER_CUBIC,
        borderMode=cv2.BORDER_REPLICATE,
    )


def preprocess_for_ocr(image: np.ndarray) -> np.ndarray:
    """Normalise contraste, bruit et inclinaison d'une page."""
    if image.ndim == 3:
        gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
    else:
        gray = image.copy()

    if max(gray.shape[:2]) < 1600:
        gray = cv2.resize(
            gray,
            None,
            fx=1.5,
            fy=1.5,
            interpolation=cv2.INTER_CUBIC,
        )

    denoised = cv2.fastNlMeansDenoising(gray, None, 10, 7, 21)
    thresholded = cv2.threshold(
        denoised,
        0,
        255,
        cv2.THRESH_BINARY + cv2.THRESH_OTSU,
    )[1]
    return _deskew(thresholded)
