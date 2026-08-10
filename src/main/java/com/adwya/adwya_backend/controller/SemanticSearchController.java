package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.SemanticSearchRequestDto;
import com.adwya.adwya_backend.dto.MissingDocumentsRequestDto;
import com.adwya.adwya_backend.dto.FolderCompletenessResponseDto;
import com.adwya.adwya_backend.service.FolderCompletenessService;
import com.adwya.adwya_backend.service.SemanticSearchService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import tools.jackson.databind.JsonNode;

@RestController
@RequestMapping("/api/search")
@RequiredArgsConstructor
public class SemanticSearchController {

    private final SemanticSearchService semanticSearchService;
    private final FolderCompletenessService folderCompletenessService;

    @GetMapping("/status")
    @PreAuthorize(
            "hasAnyRole('SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER')"
    )
    public ResponseEntity<JsonNode> status() {
        return ResponseEntity.ok(semanticSearchService.status());
    }

    @PostMapping
    @PreAuthorize(
            "hasAnyRole('SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER')"
    )
    public ResponseEntity<JsonNode> search(
            @Valid @RequestBody SemanticSearchRequestDto request) {
        return ResponseEntity.ok(semanticSearchService.search(request));
    }

    @PostMapping("/missing-documents")
    @PreAuthorize(
            "hasAnyRole('SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER')"
    )
    public ResponseEntity<FolderCompletenessResponseDto> missingDocuments(
            @Valid @RequestBody MissingDocumentsRequestDto request) {
        return ResponseEntity.ok(
                folderCompletenessService.findMissingDocuments(
                        request.employeeQuery()
                )
        );
    }

    @PostMapping("/reindex")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH')")
    public ResponseEntity<JsonNode> reindexApprovedDocuments() {
        return ResponseEntity.ok(
                semanticSearchService.reindexApprovedDocuments()
        );
    }
}
