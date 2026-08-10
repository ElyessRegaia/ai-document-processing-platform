package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record MissingDocumentsRequestDto(
        @NotBlank(message = "Indiquez le nom ou le matricule de l'employé")
        @Size(max = 250, message = "La question est trop longue")
        String employeeQuery
) {
}
