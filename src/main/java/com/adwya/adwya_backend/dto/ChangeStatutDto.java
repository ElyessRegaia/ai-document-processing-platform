package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Pattern;
import lombok.Data;

/**
 * Used by the "..." menu action in the table: Activate / Deactivate / Congé.
 * PATCH /api/utilisateurs/{id}/statut
 */
@Data
public class ChangeStatutDto {

    @NotBlank
    @Pattern(regexp = "Actif|Inactif|Conge", message = "Statut invalide")
    private String statut;
}
