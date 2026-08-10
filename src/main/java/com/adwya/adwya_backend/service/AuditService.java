package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.entity.JournalAudit;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.JournalAuditRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
@RequiredArgsConstructor
public class AuditService {

    private final JournalAuditRepository journalAuditRepository;
    private final UtilisateurRepository utilisateurRepository;

    public void log(
            Utilisateur utilisateur,
            String action,
            String entite,
            Long entiteId,
            String details,
            String ipAddress) {
        JournalAudit audit = new JournalAudit();
        audit.setUtilisateur(utilisateur);
        audit.setAction(action);
        audit.setEntite(entite);
        audit.setEntiteId(entiteId);
        audit.setDetails(details);
        audit.setAdresseIp(ipAddress);
        audit.setDateAction(LocalDateTime.now());
        journalAuditRepository.save(audit);
    }

    public void log(
            String authenticatedEmail,
            String action,
            String entite,
            Long entiteId,
            String details,
            String ipAddress) {
        Utilisateur utilisateur = utilisateurRepository
                .findByEmail(authenticatedEmail)
                .orElse(null);
        log(utilisateur, action, entite, entiteId, details, ipAddress);
    }
}
