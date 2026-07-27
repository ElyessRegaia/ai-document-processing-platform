package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.JournalAudit;
import org.springframework.data.jpa.repository.JpaRepository;

public interface JournalAuditRepository
        extends JpaRepository<JournalAudit, Long> {
}
