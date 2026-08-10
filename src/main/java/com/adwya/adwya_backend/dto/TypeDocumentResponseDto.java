package com.adwya.adwya_backend.dto;

public record TypeDocumentResponseDto(
        Long id,
        String code,
        String libelle,
        String description,
        boolean obligatoireDossier
) {
}
