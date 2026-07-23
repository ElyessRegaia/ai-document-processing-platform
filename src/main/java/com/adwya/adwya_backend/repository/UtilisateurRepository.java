package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.Utilisateur;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;

import java.util.Optional;

/**
 * NOTE: This repository probably already exists in your project (per your file tree:
 * repository/UtilisateurRepository). Just ADD the "extends JpaSpecificationExecutor"
 * part and the two exists/find methods below if they're missing — don't duplicate
 * the file, merge into your existing one.
 */
public interface UtilisateurRepository
        extends JpaRepository<Utilisateur, Long>, JpaSpecificationExecutor<Utilisateur> {

    boolean existsByEmail(String email);

    boolean existsByMatricule(String matricule);

    Optional<Utilisateur> findByEmail(String email);
}
