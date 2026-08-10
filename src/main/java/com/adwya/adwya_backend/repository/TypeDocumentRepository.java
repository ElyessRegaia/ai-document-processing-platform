package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.TypeDocument;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface TypeDocumentRepository
        extends JpaRepository<TypeDocument, Long> {

    Optional<TypeDocument> findByCode(String code);

    List<TypeDocument> findByActifTrueOrderByLibelleAsc();

    List<TypeDocument> findByActifTrueAndObligatoireDossierTrueOrderByLibelleAsc();
}
