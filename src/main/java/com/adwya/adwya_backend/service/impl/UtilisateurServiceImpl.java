package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.dto.UtilisateurRequestDto;
import com.adwya.adwya_backend.dto.UtilisateurResponseDto;
import com.adwya.adwya_backend.dto.UtilisateurUpdateDto;
import com.adwya.adwya_backend.entity.Role;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.exception.EmailAlreadyExistsException;
import com.adwya.adwya_backend.exception.MatriculeAlreadyExistsException;
import com.adwya.adwya_backend.exception.RoleNotFoundException;
import com.adwya.adwya_backend.exception.UtilisateurNotFoundException;
import com.adwya.adwya_backend.mapper.UtilisateurMapper;
import com.adwya.adwya_backend.repository.DroitAccesRepository;
import com.adwya.adwya_backend.repository.JournalAuditRepository;
import com.adwya.adwya_backend.repository.NotificationRepository;
import com.adwya.adwya_backend.repository.RoleRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.repository.UtilisateurSpecifications;
import com.adwya.adwya_backend.service.AuditService;
import com.adwya.adwya_backend.service.NotificationService;
import com.adwya.adwya_backend.service.UtilisateurService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class UtilisateurServiceImpl implements UtilisateurService {

    private final UtilisateurRepository utilisateurRepository;
    private final RoleRepository roleRepository;
    private final UtilisateurMapper mapper;
    private final PasswordEncoder passwordEncoder;
    private final AuditService auditService;
    private final NotificationService notificationService;
    private final NotificationRepository notificationRepository;
    private final JournalAuditRepository journalAuditRepository;
    private final DroitAccesRepository droitAccesRepository;

    @Override
    public Page<UtilisateurResponseDto> getAll(String search, String site, String service, String statut, Pageable pageable) {
        var spec = UtilisateurSpecifications.search(search, site, service, statut);
        return utilisateurRepository.findAll(spec, pageable).map(mapper::toResponseDto);
    }

    @Override
    public UtilisateurResponseDto getById(Long id) {
        return mapper.toResponseDto(findOrThrow(id));
    }

    @Override
    @Transactional
    public UtilisateurResponseDto create(
            UtilisateurRequestDto dto,
            String authenticatedEmail,
            String ipAddress) {
        if (utilisateurRepository.existsByEmail(dto.getEmail())) {
            throw new EmailAlreadyExistsException(dto.getEmail());
        }
        if (StringUtils.hasText(dto.getMatricule()) && utilisateurRepository.existsByMatricule(dto.getMatricule())) {
            throw new MatriculeAlreadyExistsException(dto.getMatricule());
        }

        Role role = roleRepository.findById(dto.getRoleId())
                .orElseThrow(() -> new RoleNotFoundException(dto.getRoleId()));

        Utilisateur u = new Utilisateur();
        u.setNom(dto.getNom());
        u.setPrenom(dto.getPrenom());
        u.setEmail(dto.getEmail());
        u.setMotDePasse(passwordEncoder.encode(dto.getMotDePasse()));
        u.setRole(role);
        u.setFonction(dto.getFonction());
        u.setMatricule(dto.getMatricule());
        u.setSite(dto.getSite());
        u.setService(dto.getService());
        u.setDateRecrutement(dto.getDateRecrutement());
        u.setSoldeConge(dto.getSoldeConge() != null ? dto.getSoldeConge() : BigDecimal.ZERO);
        u.setStatut("Actif");

        Utilisateur saved = utilisateurRepository.save(u);

        String nomComplet = saved.getPrenom() + " " + saved.getNom();

        auditService.log(
                authenticatedEmail,
                "CREATION_UTILISATEUR",
                "UTILISATEUR",
                saved.getId(),
                "Création de l'utilisateur " + nomComplet
                        + " (" + saved.getEmail() + "), rôle " + role.getLibelle(),
                ipAddress
        );

        // NOUVEAU — notification dédiée si ce compte vient de la promotion
        // d'un employé (bouton "Créer un compte" sur /personnel).
        if (dto.isPromuDepuisEmploye()) {
            notificationService.notifyCreationUtilisateurDepuisEmploye(
                    nomComplet,
                    saved.getId(),
                    authenticatedEmail
            );
        }

        return mapper.toResponseDto(saved);
    }

    @Override
    @Transactional
    public UtilisateurResponseDto update(
            Long id,
            UtilisateurUpdateDto dto,
            String authenticatedEmail,
            String ipAddress) {
        Utilisateur u = findOrThrow(id);

        if (!u.getEmail().equalsIgnoreCase(dto.getEmail())
                && utilisateurRepository.existsByEmail(dto.getEmail())) {
            throw new EmailAlreadyExistsException(dto.getEmail());
        }
        if (StringUtils.hasText(dto.getMatricule())
                && !dto.getMatricule().equals(u.getMatricule())
                && utilisateurRepository.existsByMatricule(dto.getMatricule())) {
            throw new MatriculeAlreadyExistsException(dto.getMatricule());
        }

        Role role = roleRepository.findById(dto.getRoleId())
                .orElseThrow(() -> new RoleNotFoundException(dto.getRoleId()));

        boolean soldeChanged = dto.getSoldeConge() != null && u.getSoldeConge().compareTo(dto.getSoldeConge()) != 0;
        boolean roleChanged = !u.getRole().getId().equals(role.getId());
        String previousRoleLabel = u.getRole().getLibelle();

        mapper.applyUpdate(u, dto, role);

        if (soldeChanged) {
            u.setDernierMajSoldeConge(LocalDateTime.now());
        }

        Utilisateur saved = utilisateurRepository.save(u);

        auditService.log(
                authenticatedEmail,
                "MODIFICATION_UTILISATEUR",
                "UTILISATEUR",
                saved.getId(),
                "Modification de l'utilisateur " + saved.getPrenom() + " " + saved.getNom(),
                ipAddress
        );

        if (roleChanged) {
            auditService.log(
                    authenticatedEmail,
                    "CHANGEMENT_ROLE",
                    "UTILISATEUR",
                    saved.getId(),
                    "Changement de rôle de " + saved.getPrenom() + " " + saved.getNom()
                            + " : " + previousRoleLabel + " → " + saved.getRole().getLibelle(),
                    ipAddress
            );
        }

        return mapper.toResponseDto(saved);
    }

    @Override
    @Transactional
    public UtilisateurResponseDto changeStatut(
            Long id,
            String statut,
            String authenticatedEmail,
            String ipAddress) {
        Utilisateur u = findOrThrow(id);
        String previousStatut = u.getStatut();
        u.setStatut(statut);
        Utilisateur saved = utilisateurRepository.save(u);

        auditService.log(
                authenticatedEmail,
                "MODIFICATION_UTILISATEUR",
                "UTILISATEUR",
                saved.getId(),
                "Changement de statut de " + saved.getPrenom() + " " + saved.getNom()
                        + " : " + previousStatut + " → " + statut,
                ipAddress
        );

        String nomComplet = saved.getPrenom() + " " + saved.getNom();
        if ("Actif".equals(statut) && !"Actif".equals(previousStatut)) {
            notificationService.notifyActivationCompte(nomComplet, saved.getId(), authenticatedEmail);
        } else if (!"Actif".equals(statut) && "Actif".equals(previousStatut)) {
            notificationService.notifyDesactivationCompte(nomComplet, saved.getId(), authenticatedEmail);
        }

        return mapper.toResponseDto(saved);
    }

    @Override
    @Transactional
    public void delete(
            Long id,
            String authenticatedEmail,
            String ipAddress) {
        Utilisateur u = findOrThrow(id);

        notificationRepository.deleteByUtilisateurId(id);
        journalAuditRepository.deleteByUtilisateurId(id);
        droitAccesRepository.deleteByUtilisateurId(id);
        utilisateurRepository.delete(u);

        String nomComplet = u.getPrenom() + " " + u.getNom();

        auditService.log(
                authenticatedEmail,
                "SUPPRESSION_UTILISATEUR",
                "UTILISATEUR",
                id,
                "Suppression définitive de l'utilisateur " + nomComplet,
                ipAddress
        );

        notificationService.notifySuppressionUtilisateur(nomComplet, id, authenticatedEmail);
    }

    private Utilisateur findOrThrow(Long id) {
        return utilisateurRepository.findById(id)
                .orElseThrow(() -> new UtilisateurNotFoundException(id));
    }
}
