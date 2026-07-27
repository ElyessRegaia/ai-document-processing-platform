package com.adwya.adwya_backend.dto;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
public class EmployeSourceDto {

    private String matricule;
    private String nom;
    private String prenom;
    private String fonction;
    private String site;
    private String service;
    private LocalDate dateRecrutement;
    private String signataire;
    private String email;
    private BigDecimal soldeConge;
    private LocalDateTime dernierMajSoldeConge;
    private String etat;
    private String statut;
    private String societe;
}
