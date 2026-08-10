package com.adwya.adwya_backend.dto;

import java.time.LocalDateTime;

public record JournalAuditResponseDto(
        Long id,
        Long utilisateurId,
        String utilisateurNomComplet,
        String action,
        String entite,
        Long entiteId,
        String details,
        String adresseIp,
        LocalDateTime dateAction
) {
}
