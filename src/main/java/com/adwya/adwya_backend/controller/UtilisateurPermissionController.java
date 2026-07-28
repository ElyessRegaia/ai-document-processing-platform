package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.UpdatePermissionDto;
import com.adwya.adwya_backend.dto.UpdateUserPermissionsRequest;
import com.adwya.adwya_backend.dto.UserPermissionDto;
import com.adwya.adwya_backend.entity.NiveauAcces;
import com.adwya.adwya_backend.entity.Permission;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.exception.PermissionNotFoundException;
import com.adwya.adwya_backend.exception.UtilisateurNotFoundException;
import com.adwya.adwya_backend.repository.PermissionRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.service.PermissionResolutionService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * Endpoints pour gérer les OVERRIDES individuels d'un utilisateur précis
 * (surcharge des défauts de son rôle). A placer à côté de ton
 * UtilisateurController existant — pas de conflit de route.
 *
 * Deux comptes du même rôle (ex: 2 x RH) peuvent donc finir avec des accès
 * différents : par défaut ils héritent des mêmes valeurs (role_permissions),
 * et seule une modification explicite ici crée une divergence pour l'un
 * d'eux, stockée dans utilisateurs.permissions_override.
 */
@RestController
@RequestMapping("/api/utilisateurs/{id}/permissions")
@RequiredArgsConstructor
public class UtilisateurPermissionController {

    private final UtilisateurRepository utilisateurRepository;
    private final PermissionRepository permissionRepository;
    private final PermissionResolutionService permissionResolutionService;

    // ------------------------------------------------------------------
    // Voir les permissions effectives d'un utilisateur, avec indication
    // pour chaque permission si elle est héritée du rôle ou personnalisée
    // ------------------------------------------------------------------
    @GetMapping
    @PreAuthorize("hasAnyAuthority('PERM_GESTION_UTILISATEURS_COMPLET')")
    public ResponseEntity<List<UserPermissionDto>> getUserPermissions(@PathVariable Long id) {
        Utilisateur utilisateur = utilisateurRepository.findById(id)
                .orElseThrow(() -> new UtilisateurNotFoundException(id));

        List<Permission> allPermissions = permissionRepository.findAllByOrderByOrdreAsc();
        Map<String, NiveauAcces> effective = permissionResolutionService.resolveForUser(utilisateur);

        List<UserPermissionDto> result = allPermissions.stream().map(p -> new UserPermissionDto(
                p.getId(),
                p.getCode(),
                p.getLibelle(),
                effective.getOrDefault(p.getCode(), NiveauAcces.AUCUN).name(),
                permissionResolutionService.isOverridden(utilisateur, p.getCode())
        )).toList();

        return ResponseEntity.ok(result);
    }

    // ------------------------------------------------------------------
    // Modifier les permissions d'UN utilisateur précis (override personnel)
    // ------------------------------------------------------------------
    @PutMapping
    @PreAuthorize("hasAnyAuthority('PERM_GESTION_UTILISATEURS_COMPLET')")
    @Transactional
    public ResponseEntity<Void> updateUserPermissions(
            @PathVariable Long id,
            @RequestBody UpdateUserPermissionsRequest request) {

        Utilisateur utilisateur = utilisateurRepository.findById(id)
                .orElseThrow(() -> new UtilisateurNotFoundException(id));

        Map<String, String> overrides = new HashMap<>(
                utilisateur.getPermissionsOverride() != null
                        ? utilisateur.getPermissionsOverride()
                        : Map.of());

        for (UpdatePermissionDto item : request.permissions()) {
            Permission permission = permissionRepository.findById(item.permissionId())
                    .orElseThrow(() -> new PermissionNotFoundException(item.permissionId()));
            overrides.put(permission.getCode(), item.niveau());
        }

        utilisateur.setPermissionsOverride(overrides);
        utilisateurRepository.save(utilisateur);
        return ResponseEntity.ok().build();
    }

    // ------------------------------------------------------------------
    // Réinitialiser UNE permission pour qu'elle re-suive le défaut du rôle
    // ------------------------------------------------------------------
    @DeleteMapping("/{permissionCode}")
    @PreAuthorize("hasAnyAuthority('PERM_GESTION_UTILISATEURS_COMPLET')")
    @Transactional
    public ResponseEntity<Void> resetPermission(
            @PathVariable Long id,
            @PathVariable String permissionCode) {

        Utilisateur utilisateur = utilisateurRepository.findById(id)
                .orElseThrow(() -> new UtilisateurNotFoundException(id));

        Map<String, String> overrides = utilisateur.getPermissionsOverride();
        if (overrides != null) {
            overrides.remove(permissionCode);
            utilisateur.setPermissionsOverride(overrides);
            utilisateurRepository.save(utilisateur);
        }

        return ResponseEntity.ok().build();
    }
}
