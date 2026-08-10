package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record SemanticSearchRequestDto(
        @NotBlank
        @Size(max = 1000)
        String query,

        @Min(1)
        @Max(100)
        Integer topK,

        @DecimalMin("-1.0")
        @DecimalMax("1.0")
        Double minScore,

        @Size(max = 100)
        String documentType,

        @Size(max = 100)
        String employeeId
) {
}
