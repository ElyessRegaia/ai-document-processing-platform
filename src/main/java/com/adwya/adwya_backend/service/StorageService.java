package com.adwya.adwya_backend.service;

import org.springframework.core.io.Resource;

public interface StorageService {

    String store(
            Long dossierId,
            Long documentId,
            String extension,
            byte[] content
    );

    Resource load(String relativePath);

    void delete(String relativePath);
}
