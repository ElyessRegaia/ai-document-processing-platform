package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.DocumentResponseDto;
import com.adwya.adwya_backend.dto.DossierResponseDto;
import com.adwya.adwya_backend.service.DossierService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;

@RestController
@RequestMapping("/api/dossiers")
@RequiredArgsConstructor
public class DossierController {

    private final DossierService dossierService;

    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER')")
    @GetMapping
    public Page<DossierResponseDto> getAll(
            @RequestParam(required = false) String search,
            @PageableDefault(size = 20, sort = "nomEmploye") Pageable pageable) {
        return dossierService.getAll(search, pageable);
    }

    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER')")
    @GetMapping("/{dossierId}")
    public DossierResponseDto getById(@PathVariable Long dossierId) {
        return dossierService.getById(dossierId);
    }

    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER')")
    @GetMapping("/{dossierId}/documents")
    public List<DocumentResponseDto> getDocuments(
            @PathVariable Long dossierId) {
        return dossierService.getDocuments(dossierId);
    }

    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH')")
    @PostMapping(
            value = "/{dossierId}/documents",
            consumes = MediaType.MULTIPART_FORM_DATA_VALUE
    )
    public ResponseEntity<DocumentResponseDto> importDocument(
            @PathVariable Long dossierId,
            @RequestParam("file") MultipartFile file,
            @RequestParam(value = "typeDocumentId", required = false)
            Long typeDocumentId,
            @RequestParam(value = "importMode", required = false)
            String importMode,
            @RequestParam(value = "manualFields", required = false)
            String manualFields,
            Authentication authentication,
            HttpServletRequest request) {
        DocumentResponseDto response = dossierService.importDocument(
                dossierId,
                file,
                typeDocumentId,
                importMode,
                manualFields,
                authentication.getName(),
                request.getRemoteAddr()
        );
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(response);
    }
}
