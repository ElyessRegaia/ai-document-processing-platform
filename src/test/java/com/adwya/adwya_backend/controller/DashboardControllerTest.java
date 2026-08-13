package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.RecentDocumentDTO;
import com.adwya.adwya_backend.dto.SeriesDTO;
import com.adwya.adwya_backend.dto.TypeDistributionDTO;
import com.adwya.adwya_backend.entity.*;
import com.adwya.adwya_backend.repository.*;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class DashboardControllerTest {

    @Mock
    private UtilisateurRepository utilisateurRepository;

    @Mock
    private DocumentRepository documentRepository;

    @Mock
    private EmployeRepository employeRepository;

    @Mock
    private DossierRepository dossierRepository;

    @Mock
    private JournalAuditRepository journalAuditRepository;

    private DashboardController controller;

    @BeforeEach
    void setUp() {
        controller = new DashboardController(
                utilisateurRepository,
                documentRepository,
                employeRepository,
                dossierRepository,
                journalAuditRepository
        );
    }

    @Test
    void stats_returnsAllExpectedKeysWithCorrectValues() {
        when(employeRepository.count()).thenReturn(774L);
        when(utilisateurRepository.countByStatutIgnoreCase("Actif")).thenReturn(4L);
        when(documentRepository.count()).thenReturn(7L);
        when(documentRepository.countByStatutTraitementIgnoreCase("ANALYSE")).thenReturn(7L);
        when(documentRepository.countByStatutValidationIgnoreCase("EN_ATTENTE")).thenReturn(1L);
        when(documentRepository.countExpiredDocuments()).thenReturn(0L);
        when(dossierRepository.countDossiersWithoutDocuments()).thenReturn(768L);
        when(documentRepository.countByDateTraitementBetween(any(), any())).thenReturn(0L);

        Map<String, Object> stats = controller.stats();

        assertThat(stats.get("totalEmployees")).isEqualTo(774L);
        assertThat(stats.get("activeEmployees")).isEqualTo(4L);
        assertThat(stats.get("totalDocuments")).isEqualTo(7L);
        assertThat(stats.get("scannedToday")).isEqualTo(0L);
        assertThat(stats.get("ocrSuccess")).isEqualTo(7L);
        assertThat(stats.get("pendingValidation")).isEqualTo(1L);
        assertThat(stats.get("missingDocs")).isEqualTo(768L);
        assertThat(stats.get("expired")).isEqualTo(0L);
    }

    @Test
    void recentDocuments_mapsEntityFieldsToDto() {
        Dossier dossier = new Dossier();
        dossier.setMatricule("0050");

        TypeDocument type = new TypeDocument();
        type.setLibelle("Contrat de travail");
        type.setDureeArchivageMois(120);

        DocumentEntity doc = new DocumentEntity();
        doc.setNomFichier("Contrat_CDI01.docx");
        doc.setDossier(dossier);
        doc.setTypeDocument(type);
        doc.setStatutValidation("APPROUVE");
        doc.setDateNumerisation(LocalDateTime.now().minusDays(1));

        when(documentRepository.findRecentDocuments(any())).thenReturn(List.of(doc));

        List<RecentDocumentDTO> result = controller.recentDocuments();

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getName()).isEqualTo("Contrat_CDI01.docx");
        assertThat(result.get(0).getStatus()).isEqualTo("valid");
        assertThat(result.get(0).getMeta()).contains("0050").contains("Contrat de travail");
    }

    @Test
    void activityFeed_fallsBackToSystemeWhenNoUser() {
        JournalAudit entry = new JournalAudit();
        entry.setAction("IMPORT_DOCUMENT");
        entry.setEntite("DOCUMENT");
        entry.setEntiteId(99L);
        entry.setDetails("Import de rapport.docx dans le dossier 0050");
        entry.setDateAction(LocalDateTime.now().minusMinutes(5));

        when(journalAuditRepository.findRecent(any())).thenReturn(List.of(entry));
        when(documentRepository.findById(99L)).thenReturn(Optional.empty());

        var result = controller.activityFeed();

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getActor()).isEqualTo("Système");
        assertThat(result.get(0).getAction()).isEqualTo("a importé");
        assertThat(result.get(0).getSubject()).isEqualTo("rapport.docx");
    }

    @Test
    void typeDistribution_mapsRowsWithKnownColor() {
        Object[] row = new Object[] { "CONTRAT", "Contrat de travail", 3L };
        when(documentRepository.countDocumentsByType()).thenReturn(List.<Object[]>of(row));

        List<TypeDistributionDTO> result = controller.typeDistribution();

        assertThat(result).hasSize(1);
        assertThat(result.get(0).getLabel()).isEqualTo("Contrat de travail");
        assertThat(result.get(0).getValue()).isEqualTo(3L);
        assertThat(result.get(0).getColor()).isEqualTo("#3b82f6");
    }

    @Test
    void uploadsOcrSeries_week_returnsSevenBucketsFilledFromRows() {
        // ISODOW: 1 = Monday
        Object[] mondayRow = new Object[] { 1, 4, 3 };
        when(documentRepository.countWeekSeries()).thenReturn(List.<Object[]>of(mondayRow));

        SeriesDTO series = controller.uploadsOcrSeries("week");

        assertThat(series.getUploads()).hasSize(7);
        assertThat(series.getUploads().get(0)).isEqualTo(4);
        assertThat(series.getOcr().get(0)).isEqualTo(3);
        assertThat(series.getUploads().subList(1, 7)).containsOnly(0);
    }

    @Test
    void monthlyDocuments_returnsTwelveMonthsFromMonthSeries() {
        Object[] julyRow = new Object[] { 7, 6, 6 };
        when(documentRepository.countMonthSeries()).thenReturn(List.<Object[]>of(julyRow));

        var result = controller.monthlyDocuments();

        assertThat(result.getDocuments()).hasSize(12);
        assertThat(result.getDocuments().get(6)).isEqualTo(6); // index 6 = July
    }
}
