package com.adwya.adwya_backend.dto;

import java.time.LocalDateTime;

public record DocumentResponseDto(
        Long id,
        Long dossierId,
        String dossierMatricule,
        String dossierEmployeNom,
        Long typeDocumentId,
        String typeDocumentCode,
        String typeDocumentLibelle,
        String typeDocumentPropose,
        Long dossierProposeId,
        String dossierProposeMatricule,
        String dossierProposeEmployeNom,
        String statutTraitement,
        String statutValidation,
        String modeImport,
        String champsManuels,
        Double scoreClassification,
        Double scoreCompletude,
        Double scoreMatching,
        String texteExtrait,
        String methodeExtraction,
        Double scoreOcr,
        Integer nombrePages,
        Integer pagesOcr,
        Boolean revisionOcrRequise,
        String nomFichier,
        String format,
        Long tailleOctets,
        Integer version,
        Long numeriseParId,
        String numeriseParNom,
        Long valideParId,
        String valideParNom,
        LocalDateTime dateNumerisation,
        LocalDateTime dateMaj,
        LocalDateTime dateTraitement,
        LocalDateTime dateValidation
) {
}
