package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.dto.DocumentRequirementDto;
import com.adwya.adwya_backend.dto.FolderCompletenessResponseDto;
import com.adwya.adwya_backend.entity.DocumentEntity;
import com.adwya.adwya_backend.entity.Dossier;
import com.adwya.adwya_backend.entity.TypeDocument;
import com.adwya.adwya_backend.exception.EmployeeFolderQueryException;
import com.adwya.adwya_backend.repository.DocumentRepository;
import com.adwya.adwya_backend.repository.DossierRepository;
import com.adwya.adwya_backend.repository.TypeDocumentRepository;
import com.adwya.adwya_backend.service.FolderCompletenessService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

import java.text.Normalizer;
import java.util.Comparator;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class FolderCompletenessServiceImpl implements FolderCompletenessService {

    private final DossierRepository dossierRepository;
    private final DocumentRepository documentRepository;
    private final TypeDocumentRepository typeDocumentRepository;

    public FolderCompletenessServiceImpl(
            DossierRepository dossierRepository,
            DocumentRepository documentRepository,
            TypeDocumentRepository typeDocumentRepository) {
        this.dossierRepository = dossierRepository;
        this.documentRepository = documentRepository;
        this.typeDocumentRepository = typeDocumentRepository;
    }

    @Override
    @Transactional(readOnly = true)
    public FolderCompletenessResponseDto findMissingDocuments(
            String employeeQuery) {
        Dossier dossier = resolveDossier(employeeQuery);
        List<TypeDocument> requiredTypes = typeDocumentRepository
                .findByActifTrueAndObligatoireDossierTrueOrderByLibelleAsc();

        Map<Long, Long> approvedCounts = documentRepository
                .findByDossierIdOrderByDateNumerisationDesc(dossier.getId())
                .stream()
                .filter(this::isApproved)
                .map(DocumentEntity::getTypeDocument)
                .collect(Collectors.groupingBy(
                        TypeDocument::getId,
                        Collectors.counting()
                ));

        List<DocumentRequirementDto> requirements = requiredTypes.stream()
                .map(type -> {
                    long count = approvedCounts.getOrDefault(type.getId(), 0L);
                    return new DocumentRequirementDto(
                            type.getId(),
                            type.getCode(),
                            type.getLibelle(),
                            count > 0,
                            count
                    );
                })
                .toList();

        int presentCount = (int) requirements.stream()
                .filter(DocumentRequirementDto::present)
                .count();
        int requiredCount = requirements.size();
        int completionPercentage = requiredCount == 0
                ? 100
                : Math.round((presentCount * 100f) / requiredCount);

        return new FolderCompletenessResponseDto(
                dossier.getId(),
                dossier.getMatricule(),
                fullName(dossier),
                requiredCount,
                presentCount,
                requiredCount - presentCount,
                completionPercentage,
                requirements
        );
    }

    private Dossier resolveDossier(String employeeQuery) {
        if (!StringUtils.hasText(employeeQuery)) {
            throw new EmployeeFolderQueryException(
                    "Indiquez le nom ou le matricule de l'employé."
            );
        }

        String normalizedQuery = normalize(employeeQuery);
        List<ScoredDossier> candidates = dossierRepository.findAll().stream()
                .map(dossier -> new ScoredDossier(
                        dossier,
                        score(dossier, normalizedQuery)
                ))
                .filter(candidate -> candidate.score() > 0)
                .sorted(Comparator.comparingInt(ScoredDossier::score).reversed())
                .toList();

        if (candidates.isEmpty()) {
            throw new EmployeeFolderQueryException(
                    "Aucun dossier employé ne correspond à « "
                            + employeeQuery.trim()
                            + " ». Essayez avec le matricule exact."
            );
        }

        ScoredDossier best = candidates.get(0);
        if (candidates.size() > 1
                && candidates.get(1).score() == best.score()) {
            String matches = candidates.stream()
                    .filter(candidate -> candidate.score() == best.score())
                    .limit(4)
                    .map(candidate -> fullName(candidate.dossier())
                            + " (" + candidate.dossier().getMatricule() + ")")
                    .collect(Collectors.joining(", "));
            throw new EmployeeFolderQueryException(
                    "Plusieurs employés correspondent : " + matches
                            + ". Utilisez le matricule pour préciser."
            );
        }
        return best.dossier();
    }

    private int score(Dossier dossier, String query) {
        String matricule = normalize(dossier.getMatricule());
        String firstLast = normalize(
                dossier.getPrenomEmploye() + " " + dossier.getNomEmploye()
        );
        String lastFirst = normalize(
                dossier.getNomEmploye() + " " + dossier.getPrenomEmploye()
        );

        if (!matricule.isBlank() && query.equals(matricule)) {
            return 1000;
        }
        if (!matricule.isBlank() && containsToken(query, matricule)) {
            return 900;
        }
        if (query.equals(firstLast) || query.equals(lastFirst)) {
            return 800;
        }
        if ((!firstLast.isBlank() && query.contains(firstLast))
                || (!lastFirst.isBlank() && query.contains(lastFirst))) {
            return 700 + Math.max(firstLast.length(), lastFirst.length());
        }
        return 0;
    }

    private boolean isApproved(DocumentEntity document) {
        return "APPROUVE".equalsIgnoreCase(document.getStatutValidation());
    }

    private static boolean containsToken(String text, String token) {
        return (" " + text + " ").contains(" " + token + " ");
    }

    private static String fullName(Dossier dossier) {
        return (dossier.getPrenomEmploye() + " " + dossier.getNomEmploye())
                .trim();
    }

    private static String normalize(String value) {
        String withoutAccents = Normalizer.normalize(
                value == null ? "" : value,
                Normalizer.Form.NFD
        ).replaceAll("\\p{M}", "");
        return withoutAccents
                .toLowerCase(Locale.ROOT)
                .replaceAll("[^a-z0-9]+", " ")
                .trim();
    }

    private record ScoredDossier(Dossier dossier, int score) {
    }
}
