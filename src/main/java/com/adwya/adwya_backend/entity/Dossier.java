package com.adwya.adwya_backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "dossiers")
@Getter
@Setter
@NoArgsConstructor
public class Dossier {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, unique = true, length = 20)
    private String matricule;

    @Column(name = "nom_employe", nullable = false, length = 100)
    private String nomEmploye;

    @Column(name = "prenom_employe", nullable = false, length = 100)
    private String prenomEmploye;

    @Column(length = 100)
    private String departement;

    @Column(length = 100)
    private String poste;

    @Column(name = "date_embauche")
    private LocalDate dateEmbauche;

    @Column(nullable = false, length = 20)
    private String statut = "ACTIF";

    @Column(name = "date_creation", nullable = false)
    private LocalDateTime dateCreation;
}
