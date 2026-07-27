package com.adwya.adwya_backend.exception;

public class EmployeMatriculeExistsException extends RuntimeException {

    public EmployeMatriculeExistsException(String matricule) {
        super("Un employé avec le matricule '" + matricule + "' existe déjà");
    }
}
