package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.TypeDocumentResponseDto;
import com.adwya.adwya_backend.service.DossierService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/types-document")
@RequiredArgsConstructor
public class TypeDocumentController {

    private final DossierService dossierService;

    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER')")
    @GetMapping
    public List<TypeDocumentResponseDto> getAll() {
        return dossierService.getDocumentTypes();
    }
}
