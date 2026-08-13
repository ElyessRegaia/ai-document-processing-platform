package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.UpdatePermissionDto;
import com.adwya.adwya_backend.dto.UpdateUserPermissionsRequest;
import com.adwya.adwya_backend.dto.UserPermissionDto;
import com.adwya.adwya_backend.entity.NiveauAcces;
import com.adwya.adwya_backend.entity.Permission;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.exception.PermissionNotEligibleForRoleException;
import com.adwya.adwya_backend.exception.PermissionNotFoundException;
import com.adwya.adwya_backend.exception.UtilisateurNotFoundException;
import com.adwya.adwya_backend.repository.PermissionRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.service.AuditService;
import com.adwya.adwya_backend.service.PermissionResolutionService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;

@RestController
@RequestMapping("/api/utilisateurs/{id}/permissions")
@RequiredArgsConstructor
public class UtilisateurPermissionController {

    private final UtilisateurRepository utilisateurRepository;
    private final PermissionRepository permissionRepository;
    private final PermissionResolutionService permissionResolutionService;
    private final AuditService auditService;

    @GetMapping
    @PreAuthorize(
        "hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_DROITS_ACCES_COMPLET')"
    )
    public ResponseEntity<List<UserPermissionDto>> getUserPermissions(
            @PathVariable Long id
    ) {
        Utilisateur utilisateur = utilisateurRepository.findById(id)
                .orElseThrow(() -> new UtilisateurNotFoundException(id));

        Set<String> eligibleCodes =
                permissionResolutionService.getEligiblePermissionCodes(utilisateur.getRole());

        List<Permission> allPermissions = permissionRepository.findAllByOrderByOrdreAsc();

        Map<String, NiveauAcces> effective =
                permissionResolutionService.resolveForUser(utilisateur);

        List<UserPermissionDto> result = allPermissions.stream()
                .filter(p -> eligibleCodes.contains(p.getCode()))
                .map(p -> new UserPermissionDto(
                        p.getId(),
                        p.getCode(),
                        p.getLibelle(),
                        effective.getOrDefault(p.getCode(), NiveauAcces.AUCUN).name(),
                        permissionResolutionService.isOverridden(utilisateur, p.getCode())
                ))
                .toList();

        return ResponseEntity.ok(result);
    }

    @PutMapping
    @PreAuthorize(
        "hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_DROITS_ACCES_COMPLET')"
    )
    @Transactional
    public ResponseEntity<Void> updateUserPermissions(
            @PathVariable Long id,
            @RequestBody UpdateUserPermissionsRequest request,
            Authentication authentication,
            HttpServletRequest httpRequest
    ) {
        Utilisateur utilisateur = utilisateurRepository.findById(id)
                .orElseThrow(() -> new UtilisateurNotFoundException(id));

        Set<String> eligibleCodes =
                permissionResolutionService.getEligiblePermissionCodes(utilisateur.getRole());

        Map<String, String> overrides = new HashMap<>(
                utilisateur.getPermissionsOverride() != null
                        ? utilisateur.getPermissionsOverride()
                        : Map.of()
        );

        for (UpdatePermissionDto item : request.permissions()) {
            Permission permission = permissionRepository.findById(item.permissionId())
                    .orElseThrow(() -> new PermissionNotFoundException(item.permissionId()));

            if (!eligibleCodes.contains(permission.getCode())) {
                throw new PermissionNotEligibleForRoleException(
                        permission.getCode(),
                        utilisateur.getRole().getCode()
                );
            }

            overrides.put(permission.getCode(), item.niveau());
        }

        utilisateur.setPermissionsOverride(overrides);
        utilisateurRepository.save(utilisateur);

        auditService.log(
                authentication.getName(),
                "CHANGEMENT_PERMISSION",
                "UTILISATEUR",
                id,
                "Modification des permissions individuelles de "
                        + utilisateur.getPrenom() + " " + utilisateur.getNom(),
                httpRequest.getRemoteAddr()
        );

        return ResponseEntity.ok().build();
    }

    @DeleteMapping("/{permissionCode}")
    @PreAuthorize(
        "hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_DROITS_ACCES_COMPLET')"
    )
    @Transactional
    public ResponseEntity<Void> resetPermission(
            @PathVariable Long id,
            @PathVariable String permissionCode,
            Authentication authentication,
            HttpServletRequest httpRequest
    ) {
        Utilisateur utilisateur = utilisateurRepository.findById(id)
                .orElseThrow(() -> new UtilisateurNotFoundException(id));

        Map<String, String> overrides = utilisateur.getPermissionsOverride();

        if (overrides != null) {
            overrides.remove(permissionCode);
            utilisateur.setPermissionsOverride(overrides);
            utilisateurRepository.save(utilisateur);

            auditService.log(
                    authentication.getName(),
                    "CHANGEMENT_PERMISSION",
                    "UTILISATEUR",
                    id,
                    "Réinitialisation de la permission " + permissionCode
                            + " pour " + utilisateur.getPrenom() + " " + utilisateur.getNom(),
                    httpRequest.getRemoteAddr()
            );
        }

        return ResponseEntity.ok().build();
    }
}
