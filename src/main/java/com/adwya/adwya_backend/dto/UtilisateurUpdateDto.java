package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.*;
import lombok.Data;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * Payload used by Super Admin to UPDATE an existing utilisateur.
 * PUT /api/utilisateurs/{id}
 * No password field here — password change is handled separately if you need it.
 */
@Data
public class UtilisateurUpdateDto {

    @NotBlank(message = "Le nom est obligatoire")
    private String nom;

    @NotBlank(message = "Le prénom est obligatoire")
    private String prenom;

    @NotBlank(message = "L'email est obligatoire")
    @Email(message = "Email invalide")
    private String email;

    @NotNull(message = "Le rôle est obligatoire")
    private Integer  roleId;

    private String fonction;
    private String matricule;
    private String site;
    private String service;
    private LocalDate dateRecrutement;
    private BigDecimal soldeConge;

    @Pattern(regexp = "Actif|Inactif|Conge", message = "Statut invalide")
    private String statut;
}
