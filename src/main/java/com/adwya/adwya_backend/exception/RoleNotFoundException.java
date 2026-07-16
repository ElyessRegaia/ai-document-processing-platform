package com.adwya.adwya_backend.exception;

public class RoleNotFoundException extends RuntimeException {
    public RoleNotFoundException(Integer id) {
        super("Rôle introuvable (id=" + id + ")");
    }
}
