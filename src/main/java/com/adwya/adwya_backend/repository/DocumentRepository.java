package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.DocumentEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.time.LocalDateTime;

public interface DocumentRepository
        extends JpaRepository<DocumentEntity, Long> {

    List<DocumentEntity> findByDossierIdOrderByDateNumerisationDesc(
            Long dossierId
    );

    long countByDossierId(Long dossierId);

    long countByStatutTraitementIgnoreCase(String statutTraitement);

    long countByStatutValidationIgnoreCase(String statutValidation);

    long countByDateTraitementBetween(LocalDateTime start, LocalDateTime end);

    List<DocumentEntity> findByStatutValidationIgnoreCaseAndTexteOcrIsNotNull(
            String statutValidation
    );

    @Query("""
            SELECT document
            FROM DocumentEntity document
            JOIN document.dossier dossier
            WHERE LOWER(document.nomFichier) LIKE LOWER(CONCAT('%', :search, '%'))
               OR LOWER(dossier.matricule) LIKE LOWER(CONCAT('%', :search, '%'))
               OR LOWER(CONCAT(dossier.prenomEmploye, ' ', dossier.nomEmploye))
                    LIKE LOWER(CONCAT('%', :search, '%'))
               OR LOWER(COALESCE(document.typeDocumentPropose, ''))
                    LIKE LOWER(CONCAT('%', :search, '%'))
            """)
    Page<DocumentEntity> search(
            @Param("search") String search,
            Pageable pageable
    );
}
