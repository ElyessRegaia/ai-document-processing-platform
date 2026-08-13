package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.EmployeFacetsDto;
import com.adwya.adwya_backend.dto.EmployeRequestDto;
import com.adwya.adwya_backend.dto.EmployeResponseDto;
import com.adwya.adwya_backend.dto.EmployeStatutDto;
import com.adwya.adwya_backend.service.EmployeService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PatchMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.PathVariable;

@RestController
@RequestMapping("/api/employes")
@RequiredArgsConstructor
public class EmployeController {

    private final EmployeService employeService;

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_GESTION_EMPLOYES_LECTURE','PERM_GESTION_EMPLOYES_COMPLET')")
    @GetMapping
    public ResponseEntity<Page<EmployeResponseDto>> getAll(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String site,
            @RequestParam(required = false) String service,
            @RequestParam(required = false) String statut,
            @PageableDefault(size = 25, sort = "nom") Pageable pageable) {
        return ResponseEntity.ok(
                employeService.getAll(
                        search,
                        site,
                        service,
                        statut,
                        pageable
                )
        );
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_GESTION_EMPLOYES_LECTURE','PERM_GESTION_EMPLOYES_COMPLET')")
    @GetMapping("/facets")
    public ResponseEntity<EmployeFacetsDto> getFacets() {
        return ResponseEntity.ok(employeService.getFacets());
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_EMPLOYES_COMPLET')")
    @PostMapping
    public ResponseEntity<EmployeResponseDto> create(
            @Valid @RequestBody EmployeRequestDto request) {
        return ResponseEntity.status(201).body(employeService.create(request));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_EMPLOYES_COMPLET')")
    @PutMapping("/{id}")
    public ResponseEntity<EmployeResponseDto> update(
            @PathVariable Long id,
            @Valid @RequestBody EmployeRequestDto request) {
        return ResponseEntity.ok(employeService.update(id, request));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_EMPLOYES_COMPLET')")
    @PatchMapping("/{id}/statut")
    public ResponseEntity<EmployeResponseDto> changeStatut(
            @PathVariable Long id,
            @Valid @RequestBody EmployeStatutDto request) {
        return ResponseEntity.ok(
                employeService.changeStatut(id, request.getStatut())
        );
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_EMPLOYES_COMPLET')")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        employeService.delete(id);
        return ResponseEntity.noContent().build();
    }
}
