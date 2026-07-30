package com.adwya.adwya_backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;
import java.math.BigDecimal;

@Entity
@Table(name = "documents")
@Getter
@Setter
@NoArgsConstructor
public class DocumentEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "dossier_id", nullable = false)
    private Dossier dossier;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "type_document_id", nullable = false)
    private TypeDocument typeDocument;

    @Column(name = "nom_fichier", nullable = false, length = 255)
    private String nomFichier;

    @Column(name = "chemin_stockage", nullable = false, length = 500)
    private String cheminStockage;

    @Column(length = 10)
    private String format;

    @Column(name = "taille_octets")
    private Long tailleOctets;

    @Column(name = "texte_ocr", columnDefinition = "TEXT")
    private String texteOcr;

    @Column(name = "type_document_propose", length = 50)
    private String typeDocumentPropose;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "dossier_propose_id")
    private Dossier dossierPropose;

    @Column(name = "statut_traitement", nullable = false, length = 30)
    private String statutTraitement = "A_ANALYSER";

    @Column(name = "statut_validation", nullable = false, length = 30)
    private String statutValidation = "EN_ATTENTE";

    @Column(name = "score_classification", precision = 6, scale = 5)
    private BigDecimal scoreClassification;

    @Column(name = "score_completude", precision = 6, scale = 5)
    private BigDecimal scoreCompletude;

    @Column(name = "score_matching", precision = 6, scale = 5)
    private BigDecimal scoreMatching;

    @Column(name = "resultat_analyse", columnDefinition = "TEXT")
    private String resultatAnalyse;

    @Enumerated(EnumType.STRING)
    @Column(name = "mode_import", nullable = false, length = 20)
    private DocumentImportMode modeImport = DocumentImportMode.SMART;

    @Column(name = "champs_manuels", columnDefinition = "TEXT")
    private String champsManuels;

    @Column(name = "erreur_traitement", columnDefinition = "TEXT")
    private String erreurTraitement;

    @Column(name = "date_traitement")
    private LocalDateTime dateTraitement;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "valide_par")
    private Utilisateur validePar;

    @Column(name = "date_validation")
    private LocalDateTime dateValidation;

    @Column(nullable = false)
    private Integer version = 1;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "numerise_par")
    private Utilisateur numerisePar;

    @Column(name = "date_numerisation", nullable = false)
    private LocalDateTime dateNumerisation;

    @Column(name = "date_maj", nullable = false)
    private LocalDateTime dateMaj;
}
