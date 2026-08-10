package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.RoleMatrixRowDto;
import com.adwya.adwya_backend.dto.RolePermissionDto;
import com.adwya.adwya_backend.dto.RoleResponseDto;
import com.adwya.adwya_backend.dto.UpdatePermissionDto;
import com.adwya.adwya_backend.dto.UpdateRolePermissionsRequest;
import com.adwya.adwya_backend.entity.NiveauAcces;
import com.adwya.adwya_backend.entity.Permission;
import com.adwya.adwya_backend.entity.Role;
import com.adwya.adwya_backend.entity.RolePermission;
import com.adwya.adwya_backend.exception.PermissionNotFoundException;
import com.adwya.adwya_backend.exception.RoleNotFoundException;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.PermissionRepository;
import com.adwya.adwya_backend.repository.RolePermissionRepository;
import com.adwya.adwya_backend.repository.RoleRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.service.AuditService;
import com.adwya.adwya_backend.service.PermissionResolutionService;
import jakarta.servlet.http.HttpServletRequest;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/roles")
@RequiredArgsConstructor
public class RoleController {

    private final RoleRepository roleRepository;
    private final PermissionRepository permissionRepository;
    private final RolePermissionRepository rolePermissionRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final PermissionResolutionService permissionResolutionService;
    private final AuditService auditService;

    @GetMapping
    public ResponseEntity<List<RoleResponseDto>> getAll() {
        List<RoleResponseDto> roles = roleRepository.findAll().stream()
                .map(r -> new RoleResponseDto(r.getId(), r.getCode(), r.getLibelle()))
                .toList();
        return ResponseEntity.ok(roles);
    }

    @GetMapping("/matrix")
    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_ROLES_COMPLET')")
    public ResponseEntity<List<RoleMatrixRowDto>> getMatrix() {
        List<Permission> allPermissions = permissionRepository.findAllByOrderByOrdreAsc();
        List<Role> allRoles = roleRepository.findAll();

        List<RoleMatrixRowDto> matrix = allRoles.stream().map(role -> {
            List<RolePermission> existing = rolePermissionRepository.findByRoleId(role.getId());
            Map<Long, RolePermission> byPermissionId = existing.stream()
                    .collect(Collectors.toMap(rp -> rp.getPermission().getId(), rp -> rp));

            List<RolePermissionDto> perms = allPermissions.stream().map(p -> {
                RolePermission rp = byPermissionId.get(p.getId());
                String niveau = rp != null ? rp.getNiveau().name() : NiveauAcces.AUCUN.name();
                return new RolePermissionDto(p.getId(), p.getCode(), p.getLibelle(), niveau);
            }).toList();

            return new RoleMatrixRowDto(role.getId(), role.getCode(), role.getLibelle(), perms);
        }).toList();

        return ResponseEntity.ok(matrix);
    }

    @PutMapping("/{roleId}/permissions")
    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAuthority('PERM_GESTION_ROLES_COMPLET')")
    @Transactional
    public ResponseEntity<Void> updateRolePermissions(
            @PathVariable Integer roleId,
            @RequestBody UpdateRolePermissionsRequest request,
            Authentication authentication,
            HttpServletRequest httpRequest) {

        Role role = roleRepository.findById(roleId)
                .orElseThrow(() -> new RoleNotFoundException(roleId));

        for (UpdatePermissionDto item : request.permissions()) {
            Permission permission = permissionRepository.findById(item.permissionId())
                    .orElseThrow(() -> new PermissionNotFoundException(item.permissionId()));

            RolePermission rp = rolePermissionRepository
                    .findByRoleIdAndPermissionId(roleId, permission.getId())
                    .orElse(new RolePermission(null, role, permission, NiveauAcces.AUCUN));

            rp.setNiveau(NiveauAcces.valueOf(item.niveau()));
            rolePermissionRepository.save(rp);
        }

        auditService.log(
                authentication.getName(),
                "CHANGEMENT_PERMISSION",
                "ROLE",
                roleId.longValue(),
                "Mise à jour des permissions par défaut du rôle " + role.getLibelle(),
                httpRequest.getRemoteAddr()
        );

        return ResponseEntity.ok().build();
    }

    @GetMapping("/me/permissions")
    public ResponseEntity<List<RolePermissionDto>> getMyPermissions(Authentication authentication) {
        String email = authentication.getName();
        Utilisateur utilisateur = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalStateException("Utilisateur introuvable: " + email));

        Map<String, NiveauAcces> effective = permissionResolutionService.resolveForUser(utilisateur);
        List<Permission> allPermissions = permissionRepository.findAllByOrderByOrdreAsc();

        List<RolePermissionDto> dto = allPermissions.stream()
                .map(p -> new RolePermissionDto(
                        p.getId(),
                        p.getCode(),
                        p.getLibelle(),
                        effective.getOrDefault(p.getCode(), NiveauAcces.AUCUN).name()))
                .toList();

        return ResponseEntity.ok(dto);
    }
}
