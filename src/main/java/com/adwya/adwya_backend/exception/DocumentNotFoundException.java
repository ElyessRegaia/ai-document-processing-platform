package com.adwya.adwya_backend.exception;

public class DocumentNotFoundException extends RuntimeException {

    public DocumentNotFoundException(Long id) {
        super("Document introuvable : " + id);
    }
}
