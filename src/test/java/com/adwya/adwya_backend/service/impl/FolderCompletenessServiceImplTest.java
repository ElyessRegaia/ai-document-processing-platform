package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.dto.FolderCompletenessResponseDto;
import com.adwya.adwya_backend.entity.DocumentEntity;
import com.adwya.adwya_backend.entity.Dossier;
import com.adwya.adwya_backend.entity.TypeDocument;
import com.adwya.adwya_backend.repository.DocumentRepository;
import com.adwya.adwya_backend.repository.DossierRepository;
import com.adwya.adwya_backend.repository.TypeDocumentRepository;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class FolderCompletenessServiceImplTest {

    @Mock
    private DossierRepository dossierRepository;
    @Mock
    private DocumentRepository documentRepository;
    @Mock
    private TypeDocumentRepository typeDocumentRepository;

    private FolderCompletenessServiceImpl service;

    @BeforeEach
    void setUp() {
        service = new FolderCompletenessServiceImpl(
                dossierRepository,
                documentRepository,
                typeDocumentRepository
        );
    }

    @Test
    void answersNaturalQuestionWithMissingApprovedDocumentTypes() {
        Dossier mariem = dossier(7L, "0074", "ABBASSI", "MARIEM");
        TypeDocument contract = type(1L, "CONTRAT", "Contrat de travail");
        TypeDocument identity = type(2L, "PIECE_ADMIN", "Pièce administrative");

        when(dossierRepository.findAll()).thenReturn(List.of(mariem));
        when(typeDocumentRepository
                .findByActifTrueAndObligatoireDossierTrueOrderByLibelleAsc())
                .thenReturn(List.of(contract, identity));
        when(documentRepository.findByDossierIdOrderByDateNumerisationDesc(7L))
                .thenReturn(List.of(document(contract, "APPROUVE")));

        FolderCompletenessResponseDto result = service.findMissingDocuments(
                "Quels documents manquent à Mariem Abbassi ?"
        );

        assertThat(result.employeeName()).isEqualTo("MARIEM ABBASSI");
        assertThat(result.missingCount()).isEqualTo(1);
        assertThat(result.completionPercentage()).isEqualTo(50);
        assertThat(result.requirements())
                .extracting(item -> item.code() + ":" + item.present())
                .containsExactly("CONTRAT:true", "PIECE_ADMIN:false");
    }

    @Test
    void ignoresPendingDocumentsAndResolvesExactMatricule() {
        Dossier mariem = dossier(7L, "0074", "ABBASSI", "MARIEM");
        TypeDocument contract = type(1L, "CONTRAT", "Contrat de travail");

        when(dossierRepository.findAll()).thenReturn(List.of(mariem));
        when(typeDocumentRepository
                .findByActifTrueAndObligatoireDossierTrueOrderByLibelleAsc())
                .thenReturn(List.of(contract));
        when(documentRepository.findByDossierIdOrderByDateNumerisationDesc(7L))
                .thenReturn(List.of(document(contract, "EN_ATTENTE")));

        FolderCompletenessResponseDto result = service.findMissingDocuments(
                "0074"
        );

        assertThat(result.presentCount()).isZero();
        assertThat(result.missingCount()).isEqualTo(1);
    }

    private static Dossier dossier(
            Long id,
            String matricule,
            String lastName,
            String firstName) {
        Dossier dossier = new Dossier();
        dossier.setId(id);
        dossier.setMatricule(matricule);
        dossier.setNomEmploye(lastName);
        dossier.setPrenomEmploye(firstName);
        return dossier;
    }

    private static TypeDocument type(Long id, String code, String label) {
        TypeDocument type = new TypeDocument();
        type.setId(id);
        type.setCode(code);
        type.setLibelle(label);
        type.setObligatoireDossier(true);
        return type;
    }

    private static DocumentEntity document(
            TypeDocument type,
            String validationStatus) {
        DocumentEntity document = new DocumentEntity();
        document.setTypeDocument(type);
        document.setStatutValidation(validationStatus);
        return document;
    }
}
