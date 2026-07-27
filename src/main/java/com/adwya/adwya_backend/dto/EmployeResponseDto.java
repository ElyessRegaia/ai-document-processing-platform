package com.adwya.adwya_backend.dto;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

public record EmployeResponseDto(
        Long id,
        String matricule,
        String nom,
        String prenom,
        String fonction,
        String site,
        String service,
        LocalDate dateRecrutement,
        String signataire,
        String email,
        BigDecimal soldeConge,
        LocalDateTime dernierMajSoldeConge,
        String etat,
        String statut,
        String societe,
        LocalDateTime dateSynchronisation
) {
}
