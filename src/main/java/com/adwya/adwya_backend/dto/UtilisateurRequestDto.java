package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Payload used by Super Admin to CREATE a new utilisateur.
 * POST /api/utilisateurs
 */
@Data
public class UtilisateurRequestDto {

    @NotBlank(message = "Le nom est obligatoire")
    private String nom;

    @NotBlank(message = "Le prénom est obligatoire")
    private String prenom;

    @NotBlank(message = "L'email est obligatoire")
    @Email(message = "Email invalide")
    private String email;

    @NotBlank(message = "Le mot de passe est obligatoire")
    @Size(min = 8, message = "Le mot de passe doit contenir au moins 8 caractères")
    private String motDePasse;

    @NotNull(message = "Le rôle est obligatoire")
    private Integer roleId;

    private String fonction;
    private String matricule;
    private String site;
    private String service;
    private LocalDate dateRecrutement;
    private BigDecimal soldeConge;

    // -------------------------------------------------------------------
    // NOUVEAU — true quand ce compte est créé depuis le bouton "Créer un
    // compte" sur la fiche d'un employé (page /personnel). Permet de
    // déclencher une notification dédiée pour RH + Super Admin.
    // -------------------------------------------------------------------
    private boolean promuDepuisEmploye = false;
}
