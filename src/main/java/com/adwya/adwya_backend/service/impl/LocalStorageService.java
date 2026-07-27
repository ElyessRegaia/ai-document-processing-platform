package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.exception.DocumentStorageException;
import com.adwya.adwya_backend.service.StorageService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardOpenOption;
import java.util.UUID;

@Service
public class LocalStorageService implements StorageService {

    private final Path storageRoot;

    public LocalStorageService(
            @Value("${adwya.storage.root:storage}") String storageRoot) {
        this.storageRoot = Path.of(storageRoot)
                .toAbsolutePath()
                .normalize();
    }

    @Override
    public String store(
            Long dossierId,
            Long documentId,
            String extension,
            byte[] content) {
        String technicalName = UUID.randomUUID() + "." + extension;
        Path relativePath = Path.of(
                "dossiers",
                dossierId.toString(),
                "documents",
                documentId.toString(),
                "version_1",
                technicalName
        );
        Path target = resolveSafely(relativePath.toString());

        try {
            Files.createDirectories(target.getParent());
            Files.write(
                    target,
                    content,
                    StandardOpenOption.CREATE_NEW,
                    StandardOpenOption.WRITE
            );
            return relativePath.toString().replace('\\', '/');
        } catch (IOException error) {
            throw new DocumentStorageException(
                    "Impossible de stocker le document",
                    error
            );
        }
    }

    @Override
    public Resource load(String relativePath) {
        try {
            Resource resource = new UrlResource(
                    resolveSafely(relativePath).toUri()
            );
            if (!resource.exists() || !resource.isReadable()) {
                throw new DocumentStorageException(
                        "Le fichier physique du document est introuvable",
                        null
                );
            }
            return resource;
        } catch (IOException error) {
            throw new DocumentStorageException(
                    "Impossible de lire le document",
                    error
            );
        }
    }

    @Override
    public void delete(String relativePath) {
        try {
            Files.deleteIfExists(resolveSafely(relativePath));
        } catch (IOException error) {
            throw new DocumentStorageException(
                    "Impossible de supprimer le fichier physique",
                    error
            );
        }
    }

    private Path resolveSafely(String relativePath) {
        Path candidate = storageRoot.resolve(relativePath).normalize();
        if (!candidate.startsWith(storageRoot)) {
            throw new DocumentStorageException(
                    "Chemin de stockage invalide",
                    null
            );
        }
        return candidate;
    }
}
