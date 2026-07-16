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
import com.adwya.adwya_backend.repository.RoleRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.repository.UtilisateurSpecifications;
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
    private final RoleRepository roleRepository; // already exists in your project
    private final UtilisateurMapper mapper;
    private final PasswordEncoder passwordEncoder; // see SecurityConfig note if this bean is missing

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
    public UtilisateurResponseDto create(UtilisateurRequestDto dto) {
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
        // TODO (optional): insert a row into journal_audit here
        // (action=CREATION, entite=UTILISATEUR, entite_id=saved.getId())
        return mapper.toResponseDto(saved);
    }

    @Override
    @Transactional
    public UtilisateurResponseDto update(Long id, UtilisateurUpdateDto dto) {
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

        mapper.applyUpdate(u, dto, role);

        if (soldeChanged) {
            u.setDernierMajSoldeConge(LocalDateTime.now());
        }

        Utilisateur saved = utilisateurRepository.save(u);
        // TODO (optional): insert a row into journal_audit here (action=MODIFICATION)
        return mapper.toResponseDto(saved);
    }

    @Override
    @Transactional
    public UtilisateurResponseDto changeStatut(Long id, String statut) {
        Utilisateur u = findOrThrow(id);
        u.setStatut(statut);
        Utilisateur saved = utilisateurRepository.save(u);
        // TODO (optional): insert a row into journal_audit here (action=MODIFICATION)
        return mapper.toResponseDto(saved);
    }

    @Override
    @Transactional
    public void delete(Long id) {
        Utilisateur u = findOrThrow(id);
        // Soft delete is recommended (HR documents may reference this user via
        // documents.numerise_par / droits_acces.utilisateur_id, so a hard delete
        // can violate FK constraints). Switch to utilisateurRepository.delete(u)
        // only if you're sure no related rows exist.
        u.setStatut("Inactif");
        utilisateurRepository.save(u);
        // TODO (optional): insert a row into journal_audit here (action=SUPPRESSION)
    }

    private Utilisateur findOrThrow(Long id) {
        return utilisateurRepository.findById(id)
                .orElseThrow(() -> new UtilisateurNotFoundException(id));
    }
}
