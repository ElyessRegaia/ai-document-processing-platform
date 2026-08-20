package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.service.DossierService;
import org.junit.jupiter.api.Test;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import tools.jackson.databind.ObjectMapper;

import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

class DocumentAnalysisControllerTest {

    private final DossierService dossierService = mock(DossierService.class);
    private final MockMvc mockMvc = MockMvcBuilders
            .standaloneSetup(new DocumentAnalysisController(dossierService))
            .build();

    @Test
    void acceptsPdfForOcrAnalysis() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "documents",
                "scan.pdf",
                "application/pdf",
                "%PDF-1.7 scan".getBytes()
        );
        when(dossierService.smartImport(anyList(), eq("rh@adwya.com"), eq("127.0.0.1")))
                .thenReturn(new ObjectMapper().createObjectNode());

        mockMvc.perform(multipart("/api/documents/analyze")
                        .file(file)
                        .principal(new UsernamePasswordAuthenticationToken(
                                "rh@adwya.com",
                                "ignored"
                        )))
                .andExpect(status().isOk());

        verify(dossierService).smartImport(
                anyList(),
                eq("rh@adwya.com"),
                eq("127.0.0.1")
        );
    }

    @Test
    void acceptsPngForOcrAnalysis() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "documents",
                "scan.png",
                "image/png",
                new byte[]{(byte) 0x89, 0x50, 0x4e, 0x47}
        );
        when(dossierService.smartImport(anyList(), eq("rh@adwya.com"), eq("127.0.0.1")))
                .thenReturn(new ObjectMapper().createObjectNode());

        mockMvc.perform(multipart("/api/documents/analyze")
                        .file(file)
                        .principal(new UsernamePasswordAuthenticationToken(
                                "rh@adwya.com",
                                "ignored"
                        )))
                .andExpect(status().isOk());
    }

    @Test
    void rejectsUnsupportedTextFile() throws Exception {
        MockMultipartFile file = new MockMultipartFile(
                "documents",
                "notes.txt",
                "text/plain",
                "contenu".getBytes()
        );

        mockMvc.perform(multipart("/api/documents/analyze")
                        .file(file)
                        .principal(new UsernamePasswordAuthenticationToken(
                                "rh@adwya.com",
                                "ignored"
                        )))
                .andExpect(status().isBadRequest());
    }
}
