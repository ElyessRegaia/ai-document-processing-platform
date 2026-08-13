package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.*;
import com.adwya.adwya_backend.entity.DocumentEntity;
import com.adwya.adwya_backend.entity.JournalAudit;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.*;
import org.springframework.data.domain.PageRequest;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.format.DateTimeFormatter;
import java.util.*;

@RestController
@RequestMapping("/api/dashboard")
public class DashboardController {

    private static final Map<String, String> TYPE_COLORS = Map.of(
            "CONTRAT", "#3b82f6",
            "PIECE_ADMIN", "#8b5cf6",
            "DISCIPLINAIRE", "#ef4444",
            "BULLETIN_PAIE", "#16a34a",
            "EVALUATION", "#f59e0b",
            "A_CLASSER", "#9ca3af"
    );

    private static final Map<String, String> ACTION_LABELS = Map.of(
            "IMPORT_DOCUMENT", "a importé",
            "SUPPRESSION_DOCUMENT", "a supprimé",
            "ANALYSE_DOCUMENT", "a analysé",
            "VALIDATION_DOCUMENT", "a validé",
            "MODIFICATION_UTILISATEUR", "a modifié",
            "CHANGEMENT_PERMISSION", "a modifié les permissions de"
    );

    private static final DateTimeFormatter META_DATE_FORMAT =
            DateTimeFormatter.ofPattern("d MMM yyyy", Locale.FRENCH);

    private final UtilisateurRepository utilisateurRepository;
    private final DocumentRepository documentRepository;
    private final EmployeRepository employeRepository;
    private final DossierRepository dossierRepository;
    private final JournalAuditRepository journalAuditRepository;

    public DashboardController(UtilisateurRepository utilisateurRepository,
                                DocumentRepository documentRepository,
                                EmployeRepository employeRepository,
                                DossierRepository dossierRepository,
                                JournalAuditRepository journalAuditRepository) {
        this.utilisateurRepository = utilisateurRepository;
        this.documentRepository = documentRepository;
        this.employeRepository = employeRepository;
        this.dossierRepository = dossierRepository;
        this.journalAuditRepository = journalAuditRepository;
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DASHBOARD_LECTURE','PERM_VOIR_DASHBOARD_COMPLET')")
    @GetMapping("/stats")
    public Map<String, Object> stats() {
        long totalEmployees = employeRepository.count();
        long activeUsers = utilisateurRepository.countByStatutIgnoreCase("Actif");
        long totalDocuments = documentRepository.count();
        long ocrSuccess = documentRepository.countByStatutTraitementIgnoreCase("ANALYSE");
        long pendingValidation = documentRepository.countByStatutValidationIgnoreCase("EN_ATTENTE");
        long expired = documentRepository.countExpiredDocuments();
        long missingDocs = dossierRepository.countDossiersWithoutDocuments();

        LocalDate today = LocalDate.now();
        long scannedToday = documentRepository.countByDateTraitementBetween(
                today.atStartOfDay(), today.atTime(LocalTime.MAX));

        Map<String, Object> stats = new LinkedHashMap<>();
        stats.put("totalEmployees", totalEmployees);
        stats.put("activeEmployees", activeUsers);
        stats.put("totalDocuments", totalDocuments);
        stats.put("scannedToday", scannedToday);
        stats.put("ocrSuccess", ocrSuccess);
        stats.put("pendingValidation", pendingValidation);
        stats.put("missingDocs", missingDocs);
        stats.put("expired", expired);
        return stats;
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DASHBOARD_LECTURE','PERM_VOIR_DASHBOARD_COMPLET')")
    @GetMapping("/recent-documents")
    public List<RecentDocumentDTO> recentDocuments() {
        List<DocumentEntity> docs = documentRepository.findRecentDocuments(PageRequest.of(0, 8));
        List<RecentDocumentDTO> result = new ArrayList<>();
        for (DocumentEntity doc : docs) {
            String meta = doc.getDossier().getMatricule() + " · " + doc.getTypeDocument().getLibelle()
                    + " · " + doc.getDateNumerisation().format(META_DATE_FORMAT);
            result.add(new RecentDocumentDTO(doc.getNomFichier(), meta, computeDocumentStatus(doc)));
        }
        return result;
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DASHBOARD_LECTURE','PERM_VOIR_DASHBOARD_COMPLET')")
    @GetMapping("/activity-feed")
    public List<ActivityItemDTO> activityFeed() {
        List<JournalAudit> entries = journalAuditRepository.findRecent(PageRequest.of(0, 10));
        List<ActivityItemDTO> result = new ArrayList<>();
        for (JournalAudit entry : entries) {
            String actor = entry.getUtilisateur() != null
                    ? entry.getUtilisateur().getPrenom() + " " + entry.getUtilisateur().getNom()
                    : "Système";
            result.add(new ActivityItemDTO(
                    actor,
                    ACTION_LABELS.getOrDefault(entry.getAction(), "a effectué une action sur"),
                    resolveSubject(entry),
                    formatRelativeTime(entry.getDateAction())
            ));
        }
        return result;
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DASHBOARD_LECTURE','PERM_VOIR_DASHBOARD_COMPLET')")
    @GetMapping("/type-distribution")
    public List<TypeDistributionDTO> typeDistribution() {
        List<Object[]> rows = documentRepository.countDocumentsByType();
        List<TypeDistributionDTO> result = new ArrayList<>();
        for (Object[] row : rows) {
            String code = (String) row[0];
            String libelle = (String) row[1];
            long count = ((Number) row[2]).longValue();
            result.add(new TypeDistributionDTO(libelle, count, TYPE_COLORS.getOrDefault(code, "#6b7280")));
        }
        return result;
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DASHBOARD_LECTURE','PERM_VOIR_DASHBOARD_COMPLET')")
    @GetMapping("/uploads-ocr-series")
    public SeriesDTO uploadsOcrSeries(@RequestParam(defaultValue = "week") String period) {
        return switch (period) {
            case "month" -> buildMonthSeries();
            case "year" -> buildYearSeries();
            default -> buildWeekSeries();
        };
    }

    @PreAuthorize("hasRole('SUPER_ADMIN') or hasAnyAuthority('PERM_VOIR_DASHBOARD_LECTURE','PERM_VOIR_DASHBOARD_COMPLET')")
    @GetMapping("/monthly-documents")
    public MonthlyDocumentsDTO monthlyDocuments() {
        return new MonthlyDocumentsDTO(buildMonthSeries().getUploads());
    }

    // ---------------------------------------------------------------
    // Helpers
    // ---------------------------------------------------------------

    private String computeDocumentStatus(DocumentEntity doc) {
        Integer duree = doc.getTypeDocument().getDureeArchivageMois();
        if (duree != null && doc.getDateNumerisation().plusMonths(duree).isBefore(LocalDateTime.now())) {
            return "expired";
        }
        String validation = doc.getStatutValidation();
        if ("EN_ATTENTE".equalsIgnoreCase(validation)) {
            return "pending";
        }
        if ("APPROUVE".equalsIgnoreCase(validation)) {
            return "valid";
        }
        return null;
    }

    private String resolveSubject(JournalAudit entry) {
        if ("DOCUMENT".equalsIgnoreCase(entry.getEntite()) && entry.getEntiteId() != null) {
            Optional<DocumentEntity> doc = documentRepository.findById(entry.getEntiteId());
            if (doc.isPresent()) {
                return doc.get().getNomFichier();
            }
        }
        if ("UTILISATEUR".equalsIgnoreCase(entry.getEntite()) && entry.getEntiteId() != null) {
            Optional<Utilisateur> user = utilisateurRepository.findById(entry.getEntiteId());
            if (user.isPresent()) {
                return user.get().getPrenom() + " " + user.get().getNom();
            }
        }
        String details = entry.getDetails();
        if (details != null) {
            int idx = details.lastIndexOf(" de ");
            if (idx >= 0) {
                String extracted = details.substring(idx + 4).trim()
                        .replaceAll("\\s+dans\\s+le\\s+dossier\\s+\\S+$", "");
                if (!extracted.isBlank()) {
                    return extracted;
                }
            }
        }
        return entry.getEntite().toLowerCase() + " #" + entry.getEntiteId();
    }

    private String formatRelativeTime(LocalDateTime dateTime) {
        Duration duration = Duration.between(dateTime, LocalDateTime.now());
        long minutes = duration.toMinutes();
        if (minutes < 1) return "à l'instant";
        if (minutes < 60) return "il y a " + minutes + " min";
        long hours = duration.toHours();
        if (hours < 24) return "il y a " + hours + " h";
        long days = duration.toDays();
        if (days < 7) return "il y a " + days + " j";
        long weeks = days / 7;
        if (weeks < 5) return "il y a " + weeks + " sem.";
        long months = days / 30;
        if (months < 12) return "il y a " + months + " mois";
        long years = days / 365;
        return "il y a " + years + (years > 1 ? " ans" : " an");
    }

    private SeriesDTO buildWeekSeries() {
        List<Object[]> rows = documentRepository.countWeekSeries();
        int[] uploads = new int[7];
        int[] ocr = new int[7];
        for (Object[] row : rows) {
            int idx = ((Number) row[0]).intValue() - 1; // ISODOW 1=Lun..7=Dim
            if (idx >= 0 && idx < 7) {
                uploads[idx] = ((Number) row[1]).intValue();
                ocr[idx] = ((Number) row[2]).intValue();
            }
        }
        return new SeriesDTO(toList(uploads), toList(ocr));
    }

    private SeriesDTO buildMonthSeries() {
        List<Object[]> rows = documentRepository.countMonthSeries();
        int[] uploads = new int[12];
        int[] ocr = new int[12];
        for (Object[] row : rows) {
            int idx = ((Number) row[0]).intValue() - 1; // 1=Jan..12=Déc
            if (idx >= 0 && idx < 12) {
                uploads[idx] = ((Number) row[1]).intValue();
                ocr[idx] = ((Number) row[2]).intValue();
            }
        }
        return new SeriesDTO(toList(uploads), toList(ocr));
    }

    private SeriesDTO buildYearSeries() {
        List<Object[]> rows = documentRepository.countYearSeries();
        Map<Integer, Object[]> byYear = new HashMap<>();
        for (Object[] row : rows) {
            byYear.put(((Number) row[0]).intValue(), row);
        }
        int currentYear = LocalDate.now().getYear();
        int[] uploads = new int[5];
        int[] ocr = new int[5];
        for (int i = 0; i < 5; i++) {
            Object[] row = byYear.get(currentYear - 4 + i);
            if (row != null) {
                uploads[i] = ((Number) row[1]).intValue();
                ocr[i] = ((Number) row[2]).intValue();
            }
        }
        return new SeriesDTO(toList(uploads), toList(ocr));
    }

    private List<Integer> toList(int[] arr) {
        List<Integer> list = new ArrayList<>(arr.length);
        for (int v : arr) list.add(v);
        return list;
    }
}