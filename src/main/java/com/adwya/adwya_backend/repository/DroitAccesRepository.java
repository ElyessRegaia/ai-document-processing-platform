package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.DroitAcces;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface DroitAccesRepository extends JpaRepository<DroitAcces, Long> {

    boolean existsByUtilisateurIdAndDossierIdAndPeutLireTrueAndActifTrue(
            Long utilisateurId, Long dossierId);

    boolean existsByUtilisateurIdAndDossierIdAndPeutEcrireTrueAndActifTrue(
            Long utilisateurId, Long dossierId);

    boolean existsByUtilisateurIdAndDossierIdAndPeutSupprimerTrueAndActifTrue(
            Long utilisateurId, Long dossierId);

    List<DroitAcces> findByUtilisateurIdAndActifTrue(Long utilisateurId);

    void deleteByUtilisateurId(Long utilisateurId);
}
