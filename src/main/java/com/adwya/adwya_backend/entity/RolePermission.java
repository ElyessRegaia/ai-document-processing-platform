package com.adwya.adwya_backend.entity;

import jakarta.persistence.*;
import lombok.*;

/**
 * Valeur PAR DEFAUT d'une permission pour un rôle donné.
 * Ces valeurs sont héritées par tout utilisateur de ce rôle, sauf s'il a
 * un override personnel dans Utilisateur.permissionsOverride.
 */
@Entity
@Table(
        name = "role_permissions",
        uniqueConstraints = @UniqueConstraint(columnNames = {"role_id", "permission_id"})
)
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class RolePermission {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne
    @JoinColumn(name = "role_id", nullable = false)
    private Role role;

    @ManyToOne
    @JoinColumn(name = "permission_id", nullable = false)
    private Permission permission;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    private NiveauAcces niveau = NiveauAcces.AUCUN;
}
