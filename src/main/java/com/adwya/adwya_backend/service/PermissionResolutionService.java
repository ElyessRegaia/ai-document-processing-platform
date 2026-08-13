package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.entity.NiveauAcces;
import com.adwya.adwya_backend.entity.Role;
import com.adwya.adwya_backend.entity.RolePermission;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.RolePermissionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;
import java.util.stream.Collectors;

/**
 * Calcule les permissions EFFECTIVES d'un utilisateur :
 *   1. Part des défauts de son rôle (role_permissions)
 *   2. Applique par-dessus les overrides personnels (utilisateurs.permissions_override)
 *
 * C'est le SEUL endroit où cette fusion doit être faite, pour éviter toute
 * incohérence entre CustomUserDetailsService (authorities du token) et les
 * endpoints qui affichent les permissions à l'admin.
 *
 * ELIGIBILITE (plafond par rôle) :
 * Un override ne peut jamais accorder à un utilisateur une permission que
 * son RÔLE n'a pas du tout par défaut (niveau AUCUN dans role_permissions).
 * Exemple : un MANAGER a "Upload documents" = AUCUN par défaut -> aucun
 * override ne doit pouvoir le faire passer à LECTURE ou COMPLET pour un
 * utilisateur MANAGER précis. Cela évite qu'un admin (ou un appel API
 * direct) n'accorde à un rôle des capacités qui n'ont jamais de sens pour
 * lui, et permet au frontend de masquer complètement ces lignes plutôt
 * que de les afficher désactivées.
 */
@Service
@RequiredArgsConstructor
public class PermissionResolutionService {

    private final RolePermissionRepository rolePermissionRepository;

    /** Retourne le niveau effectif pour chaque code de permission connu du rôle. */
    public Map<String, NiveauAcces> resolveForUser(Utilisateur utilisateur) {
        Map<String, NiveauAcces> effective = new HashMap<>(getRoleDefaults(utilisateur.getRole()));

        Map<String, String> overrides = utilisateur.getPermissionsOverride();
        if (overrides != null) {
            overrides.forEach((code, niveau) -> effective.put(code, NiveauAcces.valueOf(niveau)));
        }

        return effective;
    }

    /** Défauts BRUTS du rôle, sans override — utilisé pour calculer l'éligibilité. */
    public Map<String, NiveauAcces> getRoleDefaults(Role role) {
        return rolePermissionRepository
                .findByRoleId(role.getId()).stream()
                .collect(Collectors.toMap(
                        rp -> rp.getPermission().getCode(),
                        RolePermission::getNiveau,
                        (a, b) -> b,
                        HashMap::new));
    }

    /**
     * Codes de permission qu'un override est autorisé à toucher pour ce
     * rôle : uniquement ceux dont le défaut du rôle n'est PAS AUCUN.
     */
    public Set<String> getEligiblePermissionCodes(Role role) {
        Set<String> eligible = new HashSet<>();
        getRoleDefaults(role).forEach((code, niveau) -> {
            if (niveau != NiveauAcces.AUCUN) {
                eligible.add(code);
            }
        });
        return eligible;
    }

    /** Vrai si ce code de permission est dans le plafond du rôle de cet utilisateur. */
    public boolean isEligibleForUser(Utilisateur utilisateur, String permissionCode) {
        return getEligiblePermissionCodes(utilisateur.getRole()).contains(permissionCode);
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
