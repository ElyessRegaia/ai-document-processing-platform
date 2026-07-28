package com.adwya.adwya_backend.entity;

import jakarta.persistence.*;
import lombok.*;
import java.util.HashMap;
import java.util.Map;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "utilisateurs")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class Utilisateur {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(nullable = false, length = 100)
    private String nom;

    @Column(nullable = false, length = 100)
    private String prenom;

    @Column(nullable = false, unique = true, length = 150)
    private String email;

    @Column(name = "mot_de_passe", nullable = false)
    private String motDePasse;

    @ManyToOne
    @JoinColumn(name = "role_id", nullable = false)
    private Role role;

    private String fonction;
    private String site;
    private String service;

    @Column(unique = true, length = 20)
    private String matricule;

    @Column(name = "date_recrutement")
    private LocalDate dateRecrutement;

    @Column(name = "solde_conge", nullable = false)
    private BigDecimal soldeConge = BigDecimal.ZERO;

    @Column(name = "dernier_maj_solde_conge")
    private LocalDateTime dernierMajSoldeConge;

    @Column(nullable = false, length = 10)
    private String statut = "Actif";

    @Column(name = "permissions_override", columnDefinition = "jsonb", nullable = false)
    @JdbcTypeCode(SqlTypes.JSON)
    private Map<String, String> permissionsOverride = new HashMap<>();
}
