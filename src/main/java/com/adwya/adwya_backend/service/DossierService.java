package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.dto.DocumentResponseDto;
import com.adwya.adwya_backend.dto.DossierResponseDto;
import com.adwya.adwya_backend.dto.TypeDocumentResponseDto;
import org.springframework.core.io.Resource;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.web.multipart.MultipartFile;
import tools.jackson.databind.JsonNode;

import java.util.List;

public interface DossierService {

    Page<DossierResponseDto> getAll(String search, Pageable pageable);

    DossierResponseDto getById(Long id);

    List<DocumentResponseDto> getDocuments(Long dossierId);

    Page<DocumentResponseDto> getAllDocuments(
            String search,
            Pageable pageable
    );

    DocumentResponseDto importDocument(
            Long dossierId,
            MultipartFile file,
            Long typeDocumentId,
            String importMode,
            String manualFields,
            String authenticatedEmail,
            String ipAddress
    );

    DocumentResponseDto getDocument(Long documentId);

    // NOUVEAU — consultation auditée (journalise CONSULTATION_DOCUMENT)
    DocumentResponseDto consultDocument(
            Long documentId,
            String authenticatedEmail,
            String ipAddress
    );

    DocumentResponseDto analyzeDocument(
            Long documentId,
            String authenticatedEmail,
            String ipAddress
    );

    DocumentResponseDto validateDocument(
            Long documentId,
            String decision,
            String authenticatedEmail,
            String ipAddress
    );

    DocumentResponseDto correctOcrText(
            Long documentId,
            String correctedText,
            String authenticatedEmail,
            String ipAddress
    );

    JsonNode smartImport(
            List<MultipartFile> documents,
            String authenticatedEmail,
            String ipAddress
    );

    // MODIFIÉ — signature enrichie pour journaliser TELECHARGEMENT_DOCUMENT
    Resource getDocumentContent(
            Long documentId,
            String authenticatedEmail,
            String ipAddress
    );

    void deleteDocument(
            Long documentId,
            String authenticatedEmail,
            String ipAddress
    );

    List<TypeDocumentResponseDto> getDocumentTypes();
}
