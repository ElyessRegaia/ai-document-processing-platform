package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.Utilisateur;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.util.StringUtils;

/**
 * Builds the WHERE clause for GET /api/utilisateurs based on the search box
 * and the filter chips (site/service/statut) shown in the frontend table.
 */
public class UtilisateurSpecifications {

    private UtilisateurSpecifications() {}

    public static Specification<Utilisateur> search(String search, String site, String service, String statut) {
        return (root, query, cb) -> {
            var predicates = cb.conjunction();

            if (StringUtils.hasText(search)) {
                String like = "%" + search.toLowerCase() + "%";
                var searchPredicate = cb.or(
                        cb.like(cb.lower(root.get("nom")), like),
                        cb.like(cb.lower(root.get("prenom")), like),
                        cb.like(cb.lower(root.get("email")), like),
                        cb.like(cb.lower(root.get("matricule")), like)
                );
                predicates = cb.and(predicates, searchPredicate);
            }
            if (StringUtils.hasText(site)) {
                predicates = cb.and(predicates, cb.equal(root.get("site"), site));
            }
            if (StringUtils.hasText(service)) {
                predicates = cb.and(predicates, cb.equal(root.get("service"), service));
            }
            if (StringUtils.hasText(statut)) {
                predicates = cb.and(predicates, cb.equal(root.get("statut"), statut));
            }
            return predicates;
        };
    }
}
