package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor
public class EmployeStatutDto {

    @NotBlank
    @Pattern(
            regexp = "Actif|Inactif|Conge",
            message = "Statut invalide"
    )
    private String statut;
}
