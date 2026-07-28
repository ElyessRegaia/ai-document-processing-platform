package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.repository.DocumentRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/dashboard")
public class DashboardController {

    private final UtilisateurRepository utilisateurRepository;
    private final DocumentRepository documentRepository;

    public DashboardController(UtilisateurRepository utilisateurRepository, DocumentRepository documentRepository) {
        this.utilisateurRepository = utilisateurRepository;
        this.documentRepository = documentRepository;
    }

    @GetMapping("/stats")
    public Map<String, Object> stats() {
        long totalEmployees = utilisateurRepository.count();
        long activeEmployees = utilisateurRepository.countByStatutIgnoreCase("Actif");
        long totalDocuments = documentRepository.count();
        long ocrSuccess = documentRepository.countByStatutTraitementIgnoreCase("ANALYSE");
        long pendingValidation = documentRepository.countByStatutValidationIgnoreCase("EN_ATTENTE");
        long expired = documentRepository.countByStatutTraitementIgnoreCase("ERREUR");

        LocalDate today = LocalDate.now();
        LocalDateTime startOfDay = today.atStartOfDay();
        LocalDateTime endOfDay = today.atTime(LocalTime.MAX);
        long scannedToday = documentRepository.countByDateTraitementBetween(startOfDay, endOfDay);

        Map<String, Object> stats = new LinkedHashMap<>();
        stats.put("totalEmployees", totalEmployees);
        stats.put("activeEmployees", activeEmployees);
        stats.put("totalDocuments", totalDocuments);
        stats.put("scannedToday", scannedToday);
        stats.put("ocrSuccess", ocrSuccess);
        stats.put("pendingValidation", pendingValidation);
        stats.put("missingDocs", Math.max(0, totalDocuments - ocrSuccess));
        stats.put("expired", expired);
        return stats;
    }
}