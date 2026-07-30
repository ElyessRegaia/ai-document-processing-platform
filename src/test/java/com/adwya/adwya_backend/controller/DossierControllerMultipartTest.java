package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.service.DossierService;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;

import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class DossierControllerMultipartTest {

    private final DossierService dossierService = mock(DossierService.class);
    private final MockMvc mockMvc = MockMvcBuilders
            .standaloneSetup(new DossierController(dossierService))
            .build();

    @Test
    void acceptsManualFieldsAsMultipartFormParameters() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "file",
                "contrat.docx",
                "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                new byte[]{1, 2, 3}
        );
        String fields = """
                {
                  "date_document":"2026-07-30",
                  "reference":"INTERNE",
                  "type_contrat":"CDI",
                  "poste":"Délégué médical",
                  "date_effet":"2026-08-01"
                }
                """;

        mockMvc.perform(multipart("/api/dossiers/74/documents")
                        .file(file)
                        .param("typeDocumentId", "1")
                        .param("importMode", "MANUAL")
                        .param("manualFields", fields)
                        .principal(new UsernamePasswordAuthenticationToken(
                                "rh@adwya.com",
                                "ignored"
                        )))
                .andExpect(status().isCreated());

        verify(dossierService).importDocument(
                eq(74L),
                eq(file),
                eq(1L),
                eq("MANUAL"),
                eq(fields),
                eq("rh@adwya.com"),
                eq("127.0.0.1")
        );
    }
}
