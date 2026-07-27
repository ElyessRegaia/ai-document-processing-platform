package com.adwya.adwya_backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.AllArgsConstructor;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "employes")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
public class Employe {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 20)
    private String matricule;

    @Column(nullable = false, length = 100)
    private String nom;

    @Column(length = 100)
    private String prenom;

    @Column(length = 150)
    private String fonction;

    @Column(length = 100)
    private String site;

    @Column(length = 150)
    private String service;

    @Column(name = "date_recrutement")
    private LocalDate dateRecrutement;

    @Column(length = 20)
    private String signataire;

    @Column(length = 150)
    private String email;

    @Column(name = "solde_conge", precision = 10, scale = 2)
    private BigDecimal soldeConge;

    @Column(name = "dernier_maj_solde_conge")
    private LocalDateTime dernierMajSoldeConge;

    @Column(length = 30)
    private String etat;

    @Column(length = 30)
    private String statut;

    @Column(length = 100)
    private String societe;

    @Column(nullable = false, length = 30)
    private String source = "EXCEL";

    @Column(name = "date_synchronisation", nullable = false)
    private LocalDateTime dateSynchronisation;
}
