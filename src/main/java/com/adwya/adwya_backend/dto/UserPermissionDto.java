package com.adwya.adwya_backend.dto;

/**
 * niveauEffectif = résultat final pour CET utilisateur (override si présent,
 * sinon défaut du rôle).
 * isOverride = true si cette valeur est personnalisée pour cet utilisateur,
 * false si elle est simplement héritée du rôle.
 */
public record UserPermissionDto(
        Long permissionId,
        String code,
        String libelle,
        String niveauEffectif,
        boolean isOverride
) {}
