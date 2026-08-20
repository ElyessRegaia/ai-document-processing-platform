package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record OcrCorrectionRequestDto(
        @NotBlank(message = "Le texte corrigé est obligatoire")
        @Size(max = 1_000_000, message = "Le texte corrigé est trop volumineux")
        String texteCorrige
) {
}
