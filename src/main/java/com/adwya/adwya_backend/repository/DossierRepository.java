package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.Dossier;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface DossierRepository extends JpaRepository<Dossier, Long> {

    Optional<Dossier> findByMatricule(String matricule);

    @Query("""
            SELECT dossier
            FROM Dossier dossier
            WHERE LOWER(dossier.matricule) LIKE LOWER(CONCAT('%', :search, '%'))
               OR LOWER(dossier.nomEmploye) LIKE LOWER(CONCAT('%', :search, '%'))
               OR LOWER(dossier.prenomEmploye) LIKE LOWER(CONCAT('%', :search, '%'))
               OR LOWER(COALESCE(dossier.departement, '')) LIKE LOWER(CONCAT('%', :search, '%'))
            """)
    Page<Dossier> search(
            @Param("search") String search,
            Pageable pageable
    );

    // "Documents manquants": dossiers actifs sans aucun document lié
    @Query("""
            SELECT COUNT(d)
            FROM Dossier d
            WHERE d.statut = 'ACTIF'
            AND NOT EXISTS (
                SELECT 1 FROM DocumentEntity doc WHERE doc.dossier = d
            )
            """)
    long countDossiersWithoutDocuments();
}