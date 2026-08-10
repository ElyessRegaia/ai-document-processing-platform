package com.adwya.adwya_backend.dto;

import java.util.List;

public record FolderCompletenessResponseDto(
        Long dossierId,
        String matricule,
        String employeeName,
        int requiredCount,
        int presentCount,
        int missingCount,
        int completionPercentage,
        List<DocumentRequirementDto> requirements
) {
}
