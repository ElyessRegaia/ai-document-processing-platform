package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.ChangeStatutDto;
import com.adwya.adwya_backend.dto.UtilisateurRequestDto;
import com.adwya.adwya_backend.dto.UtilisateurResponseDto;
import com.adwya.adwya_backend.dto.UtilisateurUpdateDto;
import com.adwya.adwya_backend.service.UtilisateurService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/utilisateurs")
@RequiredArgsConstructor
public class UtilisateurController {

    private final UtilisateurService utilisateurService;

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_GESTION_UTILISATEURS_LECTURE','PERM_GESTION_UTILISATEURS_COMPLET')")
    @GetMapping
    public ResponseEntity<Page<UtilisateurResponseDto>> getAll(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) String site,
            @RequestParam(required = false) String service,
            @RequestParam(required = false) String statut,
            @PageableDefault(size = 10, sort = "nom") Pageable pageable) {
        return ResponseEntity.ok(utilisateurService.getAll(search, site, service, statut, pageable));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_GESTION_UTILISATEURS_LECTURE','PERM_GESTION_UTILISATEURS_COMPLET')")
    @GetMapping("/{id}")
    public ResponseEntity<UtilisateurResponseDto> getById(@PathVariable Long id) {
        return ResponseEntity.ok(utilisateurService.getById(id));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_CREER_UTILISATEUR_COMPLET')")
    @PostMapping
    public ResponseEntity<UtilisateurResponseDto> create(
            @Valid @RequestBody UtilisateurRequestDto dto,
            Authentication authentication,
            HttpServletRequest request) {
        UtilisateurResponseDto created = utilisateurService.create(
                dto, authentication.getName(), request.getRemoteAddr());
        return ResponseEntity.status(HttpStatus.CREATED).body(created);
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_MODIFIER_UTILISATEUR_COMPLET')")
    @PutMapping("/{id}")
    public ResponseEntity<UtilisateurResponseDto> update(
            @PathVariable Long id,
            @Valid @RequestBody UtilisateurUpdateDto dto,
            Authentication authentication,
            HttpServletRequest request) {
        return ResponseEntity.ok(utilisateurService.update(
                id, dto, authentication.getName(), request.getRemoteAddr()));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_MODIFIER_UTILISATEUR_COMPLET')")
    @PatchMapping("/{id}/statut")
    public ResponseEntity<UtilisateurResponseDto> changeStatut(
            @PathVariable Long id,
            @Valid @RequestBody ChangeStatutDto dto,
            Authentication authentication,
            HttpServletRequest request) {
        return ResponseEntity.ok(utilisateurService.changeStatut(
                id, dto.getStatut(), authentication.getName(), request.getRemoteAddr()));
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_SUPPRIMER_UTILISATEUR_COMPLET')")
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> delete(
            @PathVariable Long id,
            Authentication authentication,
            HttpServletRequest request) {
        utilisateurService.delete(id, authentication.getName(), request.getRemoteAddr());
        return ResponseEntity.noContent().build();
    }
}
