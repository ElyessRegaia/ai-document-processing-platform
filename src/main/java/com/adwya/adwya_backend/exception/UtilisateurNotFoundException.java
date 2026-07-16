package com.adwya.adwya_backend.exception;

public class UtilisateurNotFoundException extends RuntimeException {
    public UtilisateurNotFoundException(Long id) {
        super("Utilisateur introuvable (id=" + id + ")");
    }
}
