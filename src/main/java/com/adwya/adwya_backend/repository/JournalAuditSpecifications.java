package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.JournalAudit;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public final class JournalAuditSpecifications {

    private JournalAuditSpecifications() {
    }

    public static Specification<JournalAudit> search(
            String action,
            String entite,
            Long utilisateurId,
            LocalDateTime dateDebut,
            LocalDateTime dateFin) {
        return (root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (StringUtils.hasText(action)) {
                predicates.add(cb.equal(root.get("action"), action));
            }
            if (StringUtils.hasText(entite)) {
                predicates.add(cb.equal(root.get("entite"), entite));
            }
            if (utilisateurId != null) {
                predicates.add(cb.equal(
                        root.get("utilisateur").get("id"), utilisateurId));
            }
            if (dateDebut != null) {
                predicates.add(cb.greaterThanOrEqualTo(
                        root.get("dateAction"), dateDebut));
            }
            if (dateFin != null) {
                predicates.add(cb.lessThanOrEqualTo(
                        root.get("dateAction"), dateFin));
            }

            return cb.and(predicates.toArray(new Predicate[0]));
        };
    }
}
