package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.Employe;
import jakarta.persistence.criteria.Predicate;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;

public final class EmployeSpecifications {

    private EmployeSpecifications() {
    }

    public static Specification<Employe> search(
            String search,
            String site,
            String service,
            String statut) {
        return (root, query, builder) -> {
            List<Predicate> predicates = new ArrayList<>();

            if (StringUtils.hasText(search)) {
                String term = "%" + search.trim().toLowerCase(Locale.ROOT) + "%";
                predicates.add(builder.or(
                        builder.like(builder.lower(root.get("nom")), term),
                        builder.like(builder.lower(root.get("prenom")), term),
                        builder.like(builder.lower(root.get("matricule")), term),
                        builder.like(builder.lower(root.get("email")), term),
                        builder.like(builder.lower(root.get("fonction")), term)
                ));
            }

            if (StringUtils.hasText(site)) {
                predicates.add(builder.equal(
                        builder.lower(root.get("site")),
                        site.trim().toLowerCase(Locale.ROOT)
                ));
            }

            if (StringUtils.hasText(service)) {
                predicates.add(builder.equal(
                        builder.lower(root.get("service")),
                        service.trim().toLowerCase(Locale.ROOT)
                ));
            }

            if (StringUtils.hasText(statut)) {
                predicates.add(builder.equal(
                        builder.lower(root.get("statut")),
                        statut.trim().toLowerCase(Locale.ROOT)
                ));
            }

            return builder.and(predicates.toArray(Predicate[]::new));
        };
    }
}
