package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.repository.DocumentRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import org.junit.jupiter.api.Test;

import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.when;

class DashboardControllerTest {

    private final UtilisateurRepository utilisateurRepository = mock(UtilisateurRepository.class);
    private final DocumentRepository documentRepository = mock(DocumentRepository.class);
    private final DashboardController controller = new DashboardController(utilisateurRepository, documentRepository);

    @Test
    void statsReturnsRealCounts() {
        when(utilisateurRepository.count()).thenReturn(42L);
        when(utilisateurRepository.countByStatutIgnoreCase("Actif")).thenReturn(37L);
        when(documentRepository.count()).thenReturn(120L);
        when(documentRepository.countByStatutTraitementIgnoreCase("ANALYSE")).thenReturn(80L);
        when(documentRepository.countByStatutValidationIgnoreCase("EN_ATTENTE")).thenReturn(18L);
        when(documentRepository.countByStatutTraitementIgnoreCase("ERREUR")).thenReturn(3L);

        Map<String, Object> stats = controller.stats();

        assertEquals(42L, ((Number) stats.get("totalEmployees")).longValue());
        assertEquals(37L, ((Number) stats.get("activeEmployees")).longValue());
        assertEquals(120L, ((Number) stats.get("totalDocuments")).longValue());
        assertEquals(80L, ((Number) stats.get("ocrSuccess")).longValue());
        assertEquals(18L, ((Number) stats.get("pendingValidation")).longValue());
        assertEquals(3L, ((Number) stats.get("expired")).longValue());
    }
}
