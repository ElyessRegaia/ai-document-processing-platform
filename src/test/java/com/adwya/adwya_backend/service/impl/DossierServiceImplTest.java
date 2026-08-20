package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.dto.DocumentResponseDto;
import com.adwya.adwya_backend.entity.DocumentEntity;
import com.adwya.adwya_backend.entity.DocumentImportMode;
import com.adwya.adwya_backend.entity.Dossier;
import com.adwya.adwya_backend.entity.TypeDocument;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.DocumentRepository;
import com.adwya.adwya_backend.repository.DossierRepository;
import com.adwya.adwya_backend.repository.JournalAuditRepository;
import com.adwya.adwya_backend.repository.TypeDocumentRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.service.DocumentAnalysisService;
import com.adwya.adwya_backend.service.NotificationService;
import com.adwya.adwya_backend.service.SemanticSearchService;
import com.adwya.adwya_backend.service.StorageService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.mock.web.MockMultipartFile;
import tools.jackson.databind.ObjectMapper;

import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.zip.ZipEntry;
import java.util.zip.ZipOutputStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class DossierServiceImplTest {

    @Mock
    private DossierRepository dossierRepository;
    @Mock
    private DocumentRepository documentRepository;
    @Mock
    private TypeDocumentRepository typeDocumentRepository;
    @Mock
    private UtilisateurRepository utilisateurRepository;
    @Mock
    private JournalAuditRepository journalAuditRepository;
    @Mock
    private StorageService storageService;
    @Mock
    private DocumentAnalysisService documentAnalysisService;
    @Mock
    private SemanticSearchService semanticSearchService;
    @Mock
    private NotificationService notificationService;

    private DossierServiceImpl service;

    @BeforeEach
    void setUp() {
        service = new DossierServiceImpl(
                dossierRepository,
                documentRepository,
                typeDocumentRepository,
                utilisateurRepository,
                journalAuditRepository,
                storageService,
                documentAnalysisService,
                semanticSearchService,
                new ObjectMapper(),
                notificationService
        );
    }

    @Test
    void targetedImportKeepsTheSelectedEmployeeAfterApproval() {
        Dossier selectedFolder = dossier(10L, "0074", "MARIEM", "ABBASSI");
        Dossier proposedFolder = dossier(20L, "0005", "ANWER", "ABIDI");
        DocumentEntity document = analyzedDocument(
                DocumentImportMode.TARGETED_AI,
                selectedFolder,
                proposedFolder
        );
        mockValidationDependencies(document);

        DocumentResponseDto response = service.validateDocument(
                document.getId(),
                "APPROUVER",
                "rh@adwya.com",
                "127.0.0.1"
        );

        assertThat(document.getDossier()).isSameAs(selectedFolder);
        assertThat(response.dossierId()).isEqualTo(selectedFolder.getId());
        assertThat(response.statutValidation()).isEqualTo("APPROUVE");
    }

    @Test
    void smartImportAppliesTheEmployeeProposedByAiAfterApproval() {
        Dossier initialFolder = dossier(10L, "0074", "MARIEM", "ABBASSI");
        Dossier proposedFolder = dossier(20L, "0005", "ANWER", "ABIDI");
        DocumentEntity document = analyzedDocument(
                DocumentImportMode.SMART,
                initialFolder,
                proposedFolder
        );
        mockValidationDependencies(document);

        DocumentResponseDto response = service.validateDocument(
                document.getId(),
                "APPROUVER",
                "rh@adwya.com",
                "127.0.0.1"
        );

        assertThat(document.getDossier()).isSameAs(proposedFolder);
        assertThat(response.dossierId()).isEqualTo(proposedFolder.getId());
    }

    @Test
    void manualImportIsImmediatelyValidatedInTheSelectedFolder()
            throws IOException {
        Dossier selectedFolder = dossier(10L, "0074", "MARIEM", "ABBASSI");
        Utilisateur user = new Utilisateur();
        user.setId(1L);
        user.setEmail("rh@adwya.com");
        user.setPrenom("Responsable");
        user.setNom("RH");
        TypeDocument type = type(3L, "DISCIPLINAIRE", "Document disciplinaire");

        when(dossierRepository.findById(selectedFolder.getId()))
                .thenReturn(Optional.of(selectedFolder));
        when(utilisateurRepository.findByEmail(user.getEmail()))
                .thenReturn(Optional.of(user));
        when(typeDocumentRepository.findById(type.getId()))
                .thenReturn(Optional.of(type));
        when(documentRepository.saveAndFlush(any(DocumentEntity.class)))
                .thenAnswer(invocation -> {
                    DocumentEntity document = invocation.getArgument(0);
                    document.setId(101L);
                    return document;
                });
        when(documentRepository.save(any(DocumentEntity.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));
        when(storageService.store(
                any(Long.class),
                any(Long.class),
                any(String.class),
                any(byte[].class)
        )).thenReturn("dossiers/10/documents/101/version_1/test.docx");
        when(documentAnalysisService.extractText(
                any(String.class),
                any(byte[].class)
        )).thenReturn(new ObjectMapper().readTree(
                "{\"full_text\":\"Avertissement pour absence injustifiée\"}"
        ));

        DocumentResponseDto response = service.importDocument(
                selectedFolder.getId(),
                new MockMultipartFile(
                        "file",
                        "avertissement.docx",
                        "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
                        minimalDocx()
                ),
                type.getId(),
                "MANUAL",
                """
                {
                  "date_document":"2026-07-30",
                  "nature_sanction":"AVERTISSEMENT",
                  "motif":"Absence injustifiée"
                }
                """,
                user.getEmail(),
                "127.0.0.1"
        );

        assertThat(response.dossierId()).isEqualTo(selectedFolder.getId());
        assertThat(response.modeImport()).isEqualTo("MANUAL");
        assertThat(response.statutTraitement()).isEqualTo("MANUEL");
        assertThat(response.statutValidation()).isEqualTo("APPROUVE");
        assertThat(response.typeDocumentCode()).isEqualTo("DISCIPLINAIRE");
        assertThat(response.champsManuels()).contains("motif");
        assertThat(response.texteExtrait())
                .isEqualTo("Avertissement pour absence injustifiée");
    }

    @Test
    void correctionOcrUpdatesExtractedTextBeforeHumanValidation() {
        Dossier folder = dossier(10L, "0074", "MARIEM", "ABBASSI");
        DocumentEntity document = analyzedDocument(
                DocumentImportMode.TARGETED_AI,
                folder,
                folder
        );
        Utilisateur user = document.getNumerisePar();
        when(documentRepository.findById(document.getId()))
                .thenReturn(Optional.of(document));
        when(utilisateurRepository.findByEmail(user.getEmail()))
                .thenReturn(Optional.of(user));
        when(documentRepository.save(any(DocumentEntity.class)))
                .thenAnswer(invocation -> invocation.getArgument(0));

        DocumentResponseDto response = service.correctOcrText(
                document.getId(),
                "Texte OCR corrigé par le responsable RH",
                user.getEmail(),
                "127.0.0.1"
        );

        assertThat(response.texteExtrait())
                .isEqualTo("Texte OCR corrigé par le responsable RH");
        assertThat(response.statutValidation()).isEqualTo("EN_ATTENTE");
    }

    private void mockValidationDependencies(DocumentEntity document) {
        Utilisateur user = document.getNumerisePar();
        TypeDocument finalType = type(5L, "PIECE_ADMIN", "Pièce administrative");
        when(documentRepository.findById(document.getId()))
                .thenReturn(Optional.of(document));
        when(utilisateurRepository.findByEmail(user.getEmail()))
                .thenReturn(Optional.of(user));
        when(typeDocumentRepository.findByCode("PIECE_ADMIN"))
                .thenReturn(Optional.of(finalType));
    }

    private DocumentEntity analyzedDocument(
            DocumentImportMode mode,
            Dossier selectedFolder,
            Dossier proposedFolder) {
        Utilisateur user = new Utilisateur();
        user.setId(1L);
        user.setEmail("rh@adwya.com");
        user.setPrenom("Responsable");
        user.setNom("RH");

        DocumentEntity document = new DocumentEntity();
        document.setId(100L);
        document.setDossier(selectedFolder);
        document.setDossierPropose(proposedFolder);
        document.setModeImport(mode);
        document.setTypeDocument(type(6L, "A_CLASSER", "À classer"));
        document.setTypeDocumentPropose("attestation_travail");
        document.setStatutTraitement("ANALYSE");
        document.setStatutValidation("EN_ATTENTE");
        document.setNomFichier("attestation.docx");
        document.setCheminStockage("storage/test.docx");
        document.setFormat("docx");
        document.setTailleOctets(1024L);
        document.setVersion(1);
        document.setNumerisePar(user);
        document.setDateNumerisation(LocalDateTime.now());
        document.setDateMaj(LocalDateTime.now());
        return document;
    }

    private Dossier dossier(Long id, String matricule, String prenom, String nom) {
        Dossier dossier = new Dossier();
        dossier.setId(id);
        dossier.setMatricule(matricule);
        dossier.setPrenomEmploye(prenom);
        dossier.setNomEmploye(nom);
        dossier.setStatut("ACTIF");
        dossier.setDateCreation(LocalDateTime.now());
        return dossier;
    }

    private TypeDocument type(Long id, String code, String label) {
        TypeDocument type = new TypeDocument();
        type.setId(id);
        type.setCode(code);
        type.setLibelle(label);
        type.setActif(true);
        type.setDateCreation(LocalDateTime.now());
        type.setDateMaj(LocalDateTime.now());
        return type;
    }

    private byte[] minimalDocx() throws IOException {
        ByteArrayOutputStream output = new ByteArrayOutputStream();
        try (ZipOutputStream zip = new ZipOutputStream(output)) {
            zip.putNextEntry(new ZipEntry("[Content_Types].xml"));
            zip.write("<Types/>".getBytes());
            zip.closeEntry();
            zip.putNextEntry(new ZipEntry("word/document.xml"));
            zip.write("<document/>".getBytes());
            zip.closeEntry();
        }
        return output.toByteArray();
    }
}
