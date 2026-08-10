package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.JournalAudit;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface JournalAuditRepository
        extends JpaRepository<JournalAudit, Long>,
        JpaSpecificationExecutor<JournalAudit> {

    @EntityGraph(attributePaths = {"utilisateur"})
    Page<JournalAudit> findAll(Specification<JournalAudit> spec, Pageable pageable);

    @Query("SELECT j FROM JournalAudit j LEFT JOIN FETCH j.utilisateur ORDER BY j.dateAction DESC")
    List<JournalAudit> findRecent(Pageable pageable);

    void deleteByUtilisateurId(Long utilisateurId);
}
