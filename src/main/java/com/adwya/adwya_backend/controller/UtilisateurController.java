package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.ChangeStatutDto;
import com.adwya.adwya_backend.dto.UtilisateurRequestDto;
import com.adwya.adwya_backend.dto.UtilisateurResponseDto;
import com.adwya.adwya_backend.dto.UtilisateurUpdateDto;
import com.adwya.adwya_backend.service.UtilisateurService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/utilisateurs")
@RequiredArgsConstructor
public class UtilisateurController {

    private final UtilisateurService utilisateurService;

    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH')")
    @GetMapping
    public ResponseEntity<Page<UtilisateurResponseDto>> getAll(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String site,
            @RequestParam(required = false) String service,
            @RequestParam(required = false) String statut,
            @PageableDefault(size = 10, sort = "nom") Pageable pageable) {
        return ResponseEntity.ok(utilisateurService.getAll(search, site, service, statut, pageable));
    }

    @PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH')")
    @GetMapping("/{id}")
    public ResponseEntity<UtilisateurResponseDto> getById(@PathVariable Long id) {
        return ResponseEntity.ok(utilisateurService.getById(id));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN')")
    @PostMapping
    public ResponseEntity<UtilisateurResponseDto> create(@Valid @RequestBody UtilisateurRequestDto dto) {
        UtilisateurResponseDto created = utilisateurService.create(dto);
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @PreAuthorize("hasRole('SUPER_ADMIN')")
    @PutMapping("/{id}")
    public ResponseEntity<UtilisateurResponseDto> update(@PathVariable Long id,
                                                         @Valid @RequestBody UtilisateurUpdateDto dto) {
        return ResponseEntity.ok(utilisateurService.update(id, dto));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN')")
    @PatchMapping("/{id}/statut")
    public ResponseEntity<UtilisateurResponseDto> changeStatut(@PathVariable Long id,
                                                               @Valid @RequestBody ChangeStatutDto dto) {
        return ResponseEntity.ok(utilisateurService.changeStatut(id, dto.getStatut()));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN')")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(@PathVariable Long id) {
        utilisateurService.delete(id);
        return ResponseEntity.noContent().build();
    }
}