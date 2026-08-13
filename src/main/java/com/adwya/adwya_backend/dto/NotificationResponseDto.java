package com.adwya.adwya_backend.dto;

import java.time.LocalDateTime;

public record NotificationResponseDto(
        Long id,
        String type,
        String titre,
        String message,
        String entite,
        Long entiteId,
        String lien,
        String declenchePar,
        boolean lu,
        LocalDateTime dateCreation,
        LocalDateTime dateLecture
) {
}
