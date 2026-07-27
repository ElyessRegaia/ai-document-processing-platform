package com.adwya.adwya_backend.dto;

import java.time.LocalDate;
import java.time.LocalDateTime;

public record DossierResponseDto(
        Long id,
        String matricule,
        String nomEmploye,
        String prenomEmploye,
        String departement,
        String poste,
        LocalDate dateEmbauche,
        String statut,
        LocalDateTime dateCreation,
        long nombreDocuments
) {
}
