package com.adwya.adwya_backend.exception;

/**
 * Levée quand un override tente de définir un niveau non-AUCUN pour une
 * permission que le rôle de l'utilisateur n'a jamais par défaut. Empêche
 * un appel API direct de contourner le plafond de rôle même si le
 * frontend masque déjà l'option correspondante.
 */
public class PermissionNotEligibleForRoleException extends RuntimeException {
    public PermissionNotEligibleForRoleException(String permissionCode, String roleCode) {
        super(String.format(
                "La permission '%s' n'est pas disponible pour le rôle '%s' : "
                        + "son défaut de rôle est AUCUN, un override ne peut pas l'accorder.",
                permissionCode, roleCode
        ));
    }
}
