package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.DocumentEntity;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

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

    // "Expiré": durée d'archivage du type de document dépassée depuis la numérisation
    @Query(value = """
            SELECT COUNT(*) FROM documents d
            JOIN types_document t ON t.id = d.type_document_id
            WHERE t.duree_archivage_mois IS NOT NULL
            AND d.date_numerisation + (t.duree_archivage_mois || ' months')::interval < now()
            """, nativeQuery = true)
    long countExpiredDocuments();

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

    // ---- Dashboard: "Documents récents" ----
    @Query("SELECT d FROM DocumentEntity d JOIN FETCH d.dossier JOIN FETCH d.typeDocument ORDER BY d.dateMaj DESC")
    List<DocumentEntity> findRecentDocuments(Pageable pageable);

    // ---- Dashboard: "Documents par type" ----
    @Query(value = """
            SELECT t.code, t.libelle, COUNT(d.id)
            FROM types_document t
            LEFT JOIN documents d ON d.type_document_id = t.id
            GROUP BY t.id, t.code, t.libelle
            ORDER BY t.id
            """, nativeQuery = true)
    List<Object[]> countDocumentsByType();

    // ---- Dashboard: "Uploads & OCR" (semaine courante, Lun..Dim) ----
    @Query(value = """
            SELECT CAST(EXTRACT(ISODOW FROM d.date_numerisation) AS INT) AS dow,
                   COUNT(*) AS total,
                   COUNT(*) FILTER (WHERE d.statut_traitement = 'ANALYSE') AS ocr_count
            FROM documents d
            WHERE d.date_numerisation >= date_trunc('week', CURRENT_DATE)
              AND d.date_numerisation < date_trunc('week', CURRENT_DATE) + INTERVAL '7 days'
            GROUP BY dow
            """, nativeQuery = true)
    List<Object[]> countWeekSeries();

    // ---- Dashboard: "Uploads & OCR" (année courante, Jan..Déc) + "Documents traités (mensuel)" ----
    @Query(value = """
            SELECT CAST(EXTRACT(MONTH FROM d.date_numerisation) AS INT) AS mo,
                   COUNT(*) AS total,
                   COUNT(*) FILTER (WHERE d.statut_traitement = 'ANALYSE') AS ocr_count
            FROM documents d
            WHERE EXTRACT(YEAR FROM d.date_numerisation) = EXTRACT(YEAR FROM CURRENT_DATE)
            GROUP BY mo
            """, nativeQuery = true)
    List<Object[]> countMonthSeries();

    // ---- Dashboard: "Uploads & OCR" (5 dernières années) ----
    @Query(value = """
            SELECT CAST(EXTRACT(YEAR FROM d.date_numerisation) AS INT) AS yr,
                   COUNT(*) AS total,
                   COUNT(*) FILTER (WHERE d.statut_traitement = 'ANALYSE') AS ocr_count
            FROM documents d
            WHERE d.date_numerisation >= (date_trunc('year', CURRENT_DATE) - INTERVAL '4 years')
            GROUP BY yr
            """, nativeQuery = true)
    List<Object[]> countYearSeries();
}
