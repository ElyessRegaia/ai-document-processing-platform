package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.dto.UtilisateurRequestDto;
import com.adwya.adwya_backend.dto.UtilisateurResponseDto;
import com.adwya.adwya_backend.dto.UtilisateurUpdateDto;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface UtilisateurService {

    Page<UtilisateurResponseDto> getAll(String search, String site, String service, String statut, Pageable pageable);

    UtilisateurResponseDto getById(Long id);

    UtilisateurResponseDto create(
            UtilisateurRequestDto dto,
            String authenticatedEmail,
            String ipAddress
    );

    UtilisateurResponseDto update(
            Long id,
            UtilisateurUpdateDto dto,
            String authenticatedEmail,
            String ipAddress
    );

    UtilisateurResponseDto changeStatut(
            Long id,
            String statut,
            String authenticatedEmail,
            String ipAddress
    );

    void delete(
            Long id,
            String authenticatedEmail,
            String ipAddress
    );
}
