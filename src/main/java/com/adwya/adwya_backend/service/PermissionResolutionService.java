package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.entity.NiveauAcces;
import com.adwya.adwya_backend.entity.RolePermission;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.RolePermissionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * Calcule les permissions EFFECTIVES d'un utilisateur :
 *   1. Part des défauts de son rôle (role_permissions)
 *   2. Applique par-dessus les overrides personnels (utilisateurs.permissions_override)
 *
 * C'est le SEUL endroit où cette fusion doit être faite, pour éviter toute
 * incohérence entre CustomUserDetailsService (authorities du token) et les
 * endpoints qui affichent les permissions à l'admin.
 */
@Service
@RequiredArgsConstructor
public class PermissionResolutionService {

    private final RolePermissionRepository rolePermissionRepository;

    /** Retourne le niveau effectif pour chaque code de permission connu du rôle. */
    public Map<String, NiveauAcces> resolveForUser(Utilisateur utilisateur) {
        Map<String, NiveauAcces> effective = rolePermissionRepository
                .findByRoleId(utilisateur.getRole().getId()).stream()
                .collect(Collectors.toMap(
                        rp -> rp.getPermission().getCode(),
                        RolePermission::getNiveau,
                        (a, b) -> b,
                        HashMap::new));

        Map<String, String> overrides = utilisateur.getPermissionsOverride();
        if (overrides != null) {
            overrides.forEach((code, niveau) -> effective.put(code, NiveauAcces.valueOf(niveau)));
        }

        return effective;
    }

    /** Vrai si l'utilisateur a une valeur personnalisée pour ce code (différente des défauts du rôle). */
    public boolean isOverridden(Utilisateur utilisateur, String permissionCode) {
        Map<String, String> overrides = utilisateur.getPermissionsOverride();
        return overrides != null && overrides.containsKey(permissionCode);
    }

    /** Niveau effectif pour une seule permission (pratique dans les @PreAuthorize custom ou services métier). */
    public NiveauAcces resolveOne(Utilisateur utilisateur, String permissionCode) {
        return resolveForUser(utilisateur).getOrDefault(permissionCode, NiveauAcces.AUCUN);
    }
}
