package com.adwya.adwya_backend.exception;

public class EmployeNotFoundException extends RuntimeException {

    public EmployeNotFoundException(Long id) {
        super("Employé introuvable (id=" + id + ")");
    }
}
