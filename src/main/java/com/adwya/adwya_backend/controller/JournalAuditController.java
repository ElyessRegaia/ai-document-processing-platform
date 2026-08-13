package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.JournalAuditResponseDto;
import com.adwya.adwya_backend.entity.JournalAudit;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.JournalAuditRepository;
import com.adwya.adwya_backend.repository.JournalAuditSpecifications;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/api/journal-audit")
@RequiredArgsConstructor
public class JournalAuditController {

    private final JournalAuditRepository journalAuditRepository;

    @PreAuthorize(
        "hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_JOURNAL_AUDIT_LECTURE','PERM_JOURNAL_AUDIT_COMPLET')"
    )
    @GetMapping
    public ResponseEntity<Page<JournalAuditResponseDto>> getAll(
            @RequestParam(required = false) String action,
            @RequestParam(required = false) String entite,
            @RequestParam(required = false) Long utilisateurId,
            @RequestParam(required = false)
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime dateDebut,
            @RequestParam(required = false)
            @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime dateFin,
            @PageableDefault(size = 20, sort = "dateAction", direction = Sort.Direction.DESC)
            Pageable pageable) {

        var spec = JournalAuditSpecifications.search(
                action, entite, utilisateurId, dateDebut, dateFin);

        Page<JournalAuditResponseDto> page = journalAuditRepository
                .findAll(spec, pageable)
                .map(this::toDto);

        return ResponseEntity.ok(page);
    }

    private JournalAuditResponseDto toDto(JournalAudit audit) {
        Utilisateur user = audit.getUtilisateur();
        return new JournalAuditResponseDto(
                audit.getId(),
                user == null ? null : user.getId(),
                user == null
                        ? "Utilisateur supprimé"
                        : user.getPrenom() + " " + user.getNom(),
                audit.getAction(),
                audit.getEntite(),
                audit.getEntiteId(),
                audit.getDetails(),
                audit.getAdresseIp(),
                audit.getDateAction()
        );
    }
}
