package com.adwya.adwya_backend.exception;

public class DossierNotFoundException extends RuntimeException {

    public DossierNotFoundException(Long id) {
        super("Dossier employé introuvable : " + id);
    }
}
