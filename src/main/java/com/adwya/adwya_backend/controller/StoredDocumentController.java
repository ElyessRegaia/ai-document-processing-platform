package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.DocumentResponseDto;
import com.adwya.adwya_backend.dto.DocumentValidationRequestDto;
import com.adwya.adwya_backend.dto.OcrCorrectionRequestDto;
import com.adwya.adwya_backend.service.DossierService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.core.io.Resource;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.nio.charset.StandardCharsets;

@RestController
@RequestMapping("/api/documents")
@RequiredArgsConstructor
public class StoredDocumentController {

    private final DossierService dossierService;

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DOCUMENTS_LECTURE','PERM_VOIR_DOCUMENTS_COMPLET')")
    @GetMapping
    public Page<DocumentResponseDto> getAll(
            @RequestParam(required = false) String search,
            @PageableDefault(size = 20, sort = "dateNumerisation")
            Pageable pageable) {
        return dossierService.getAllDocuments(search, pageable);
    }

    // MODIFIÉ — journalise la consultation (CONSULTATION_DOCUMENT)
    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DOCUMENTS_LECTURE','PERM_VOIR_DOCUMENTS_COMPLET')")
    @GetMapping("/{documentId}")
    public DocumentResponseDto getById(
            @PathVariable Long documentId,
            Authentication authentication,
            HttpServletRequest request) {
        return dossierService.consultDocument(
                documentId,
                authentication.getName(),
                request.getRemoteAddr()
        );
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_UPLOAD_DOCUMENTS_COMPLET')")
    @PostMapping("/{documentId}/analyze")
    public DocumentResponseDto analyze(
            @PathVariable Long documentId,
            Authentication authentication,
            HttpServletRequest request) {
        return dossierService.analyzeDocument(
                documentId,
                authentication.getName(),
                request.getRemoteAddr()
        );
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_VALIDER_DOCUMENTS_COMPLET')")
    @PostMapping("/{documentId}/validate")
    public DocumentResponseDto validate(
            @PathVariable Long documentId,
            @Valid @RequestBody DocumentValidationRequestDto body,
            Authentication authentication,
            HttpServletRequest request) {
        return dossierService.validateDocument(
                documentId,
                body.decision(),
                authentication.getName(),
                request.getRemoteAddr()
        );
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_VALIDER_DOCUMENTS_COMPLET')")
    @PostMapping("/{documentId}/ocr-text")
    public DocumentResponseDto correctOcrText(
            @PathVariable Long documentId,
            @Valid @RequestBody OcrCorrectionRequestDto body,
            Authentication authentication,
            HttpServletRequest request) {
        return dossierService.correctOcrText(
                documentId,
                body.texteCorrige(),
                authentication.getName(),
                request.getRemoteAddr()
        );
    }

    // MODIFIÉ — journalise le téléchargement (TELECHARGEMENT_DOCUMENT)
    // NOTE : dossierService.getDocument(documentId) reste utilisé ici uniquement
    // pour lire les métadonnées (format, taille, nom) nécessaires aux headers HTTP.
    // Il ne journalise rien lui-même — seul getDocumentContent(...) journalise,
    // pour éviter un double log CONSULTATION + TELECHARGEMENT sur un seul appel.
    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DOCUMENTS_LECTURE','PERM_VOIR_DOCUMENTS_COMPLET')")
    @GetMapping("/{documentId}/content")
    public ResponseEntity<Resource> content(
            @PathVariable Long documentId,
            Authentication authentication,
            HttpServletRequest request) {
        DocumentResponseDto document = dossierService.getDocument(documentId);
        Resource resource = dossierService.getDocumentContent(
                documentId,
                authentication.getName(),
                request.getRemoteAddr()
        );
        MediaType mediaType = switch (document.format().toLowerCase()) {
            case "pdf" -> MediaType.APPLICATION_PDF;
            case "png" -> MediaType.IMAGE_PNG;
            case "jpg", "jpeg" -> MediaType.IMAGE_JPEG;
            default -> MediaType.APPLICATION_OCTET_STREAM;
        };

        return ResponseEntity.ok()
                .contentType(mediaType)
                .contentLength(document.tailleOctets())
                .header(
                        HttpHeaders.CONTENT_DISPOSITION,
                        ContentDisposition.inline()
                                .filename(
                                        document.nomFichier(),
                                        StandardCharsets.UTF_8
                                )
                                .build()
                                .toString()
                )
                .body(resource);
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_SUPPRIMER_DOCUMENTS_COMPLET')")
    @DeleteMapping("/{documentId}")
    public ResponseEntity<Void> delete(
            @PathVariable Long documentId,
            Authentication authentication,
            HttpServletRequest request) {
        dossierService.deleteDocument(
                documentId,
                authentication.getName(),
                request.getRemoteAddr()
        );
        return ResponseEntity.noContent().build();
    }
}
