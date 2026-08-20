package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.service.DossierService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestPart;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.security.core.Authentication;
import org.springframework.web.server.ResponseStatusException;
import tools.jackson.databind.JsonNode;

import java.util.List;
import java.util.Locale;
import java.util.Set;

import static org.springframework.http.HttpStatus.BAD_REQUEST;

@RestController
@RequestMapping("/api/documents")
@RequiredArgsConstructor
public class DocumentAnalysisController {

    private static final Set<String> ANALYZABLE_EXTENSIONS = Set.of(
            ".docx", ".pdf", ".png", ".jpg", ".jpeg"
    );

    private final DossierService dossierService;

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_UPLOAD_DOCUMENTS_COMPLET')")
    @PostMapping(
            value = "/analyze",
            consumes = MediaType.MULTIPART_FORM_DATA_VALUE
    )
    public ResponseEntity<JsonNode> analyze(
            @RequestPart("documents") List<MultipartFile> documents,
            Authentication authentication,
            HttpServletRequest request) {
        validateDocuments(documents);
        return ResponseEntity.ok(dossierService.smartImport(
                documents,
                authentication.getName(),
                request.getRemoteAddr()
        ));
    }

    private void validateDocuments(List<MultipartFile> documents) {
        if (documents == null || documents.isEmpty()) {
            throw new ResponseStatusException(
                    BAD_REQUEST,
                    "Aucun document n'a été envoyé"
            );
        }

        boolean invalidDocument = documents.stream().anyMatch(document -> {
            String filename = document.getOriginalFilename();
            return document.isEmpty()
                    || filename == null
                    || ANALYZABLE_EXTENSIONS.stream().noneMatch(
                            filename.toLowerCase(Locale.ROOT)::endsWith
                    );
        });

        if (invalidDocument) {
            throw new ResponseStatusException(
                    BAD_REQUEST,
                    "Formats acceptés : DOCX, PDF, PNG, JPG et JPEG non vides"
            );
        }
    }
}
