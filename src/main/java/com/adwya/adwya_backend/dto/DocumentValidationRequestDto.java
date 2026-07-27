package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.NotBlank;

public record DocumentValidationRequestDto(
        @NotBlank String decision
) {
}
