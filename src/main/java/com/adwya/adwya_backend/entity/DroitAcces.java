package com.adwya.adwya_backend.entity;

import jakarta.persistence.*;
import lombok.*;

import java.time.LocalDateTime;

/**
 * Mapping de ta table existante `droits_acces` (déjà en base, aucune
 * migration nécessaire pour cette entité). Contrôle l'accès fin par
 * dossier/type de document, en complément des permissions globales.
 */
@Entity
@Table(name = "droits_acces")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class DroitAcces {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "utilisateur_id", nullable = false)
    private Long utilisateurId;

    @Column(name = "type_document_id")
    private Long typeDocumentId;

    @Column(name = "dossier_id")
    private Long dossierId;

    @Column(name = "peut_lire", nullable = false)
    private Boolean peutLire = true;

    @Column(name = "peut_ecrire", nullable = false)
    private Boolean peutEcrire = false;

    @Column(name = "peut_supprimer", nullable = false)
    private Boolean peutSupprimer = false;

    @Column(name = "accorde_par", nullable = false)
    private Long accordePar;

    @Column(name = "date_octroi", nullable = false)
    private LocalDateTime dateOctroi = LocalDateTime.now();

    @Column(name = "date_expiration")
    private LocalDateTime dateExpiration;

    @Column(nullable = false)
    private Boolean actif = true;
}
