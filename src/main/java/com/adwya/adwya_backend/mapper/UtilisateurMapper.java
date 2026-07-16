package com.adwya.adwya_backend.mapper;

import com.adwya.adwya_backend.dto.UtilisateurResponseDto;
import com.adwya.adwya_backend.dto.UtilisateurUpdateDto;
import com.adwya.adwya_backend.entity.Role;
import com.adwya.adwya_backend.entity.Utilisateur;
import org.springframework.stereotype.Component;

@Component
public class UtilisateurMapper {

    public UtilisateurResponseDto toResponseDto(Utilisateur u) {
        return new UtilisateurResponseDto(
                u.getId(),
                u.getNom(),
                u.getPrenom(),
                u.getEmail(),
                u.getRole() != null ? u.getRole().getId() : null,
                u.getRole() != null ? u.getRole().getCode() : null,
                u.getRole() != null ? u.getRole().getLibelle() : null,
                u.getFonction(),
                u.getMatricule(),
                u.getSite(),
                u.getService(),
                u.getDateRecrutement(),
                u.getSoldeConge(),
                u.getDernierMajSoldeConge(),
                u.getStatut()
        );
    }

    /** Applies an update DTO onto an already-loaded entity (in-place mutation). */
    public void applyUpdate(Utilisateur u, UtilisateurUpdateDto dto, Role role) {
        u.setNom(dto.getNom());
        u.setPrenom(dto.getPrenom());
        u.setEmail(dto.getEmail());
        u.setRole(role);
        u.setFonction(dto.getFonction());
        u.setMatricule(dto.getMatricule());
        u.setSite(dto.getSite());
        u.setService(dto.getService());
        u.setDateRecrutement(dto.getDateRecrutement());
        if (dto.getSoldeConge() != null) {
            u.setSoldeConge(dto.getSoldeConge());
        }
        if (dto.getStatut() != null) {
            u.setStatut(dto.getStatut());
        }
    }
}
