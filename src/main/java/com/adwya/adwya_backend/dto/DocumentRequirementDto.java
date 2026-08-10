package com.adwya.adwya_backend.dto;

public record DocumentRequirementDto(
        Long typeDocumentId,
        String code,
        String label,
        boolean present,
        long approvedDocumentCount
) {
}
