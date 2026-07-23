package com.adwya.adwya_backend.dto;

import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * What the frontend table/detail view receives.
 * NEVER includes motDePasse.
 */
@Data
@NoArgsConstructor
@AllArgsConstructor
public class UtilisateurResponseDto {

    private Long id;
    private String nom;
    private String prenom;
    private String email;

    private Integer  roleId;
    private String roleCode;
    private String roleLibelle;

    private String fonction;
    private String matricule;
    private String site;
    private String service;
    private LocalDate dateRecrutement;
    private BigDecimal soldeConge;
    private LocalDateTime dernierMajSoldeConge;
    private String statut;
}
