package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.Utilisateur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.List;
import java.util.Optional;

public interface UtilisateurRepository
        extends JpaRepository<Utilisateur, Long>, JpaSpecificationExecutor<Utilisateur> {

    boolean existsByEmail(String email);

    boolean existsByMatricule(String matricule);

    Optional<Utilisateur> findByEmail(String email);

    long countByStatutIgnoreCase(String statut);

    List<Utilisateur> findByRole_CodeInAndStatut(List<String> roleCodes, String statut);

}
