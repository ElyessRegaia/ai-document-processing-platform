package com.adwya.adwya_backend.exception;

public class MatriculeAlreadyExistsException extends RuntimeException {
    public MatriculeAlreadyExistsException(String matricule) {
        super("Un utilisateur avec le matricule '" + matricule + "' existe déjà");
    }
}
