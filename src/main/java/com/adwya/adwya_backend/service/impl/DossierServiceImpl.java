package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.dto.DocumentResponseDto;
import com.adwya.adwya_backend.dto.DossierResponseDto;
import com.adwya.adwya_backend.dto.TypeDocumentResponseDto;
import com.adwya.adwya_backend.entity.DocumentEntity;
import com.adwya.adwya_backend.entity.Dossier;
import com.adwya.adwya_backend.entity.JournalAudit;
import com.adwya.adwya_backend.entity.TypeDocument;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.exception.DocumentNotFoundException;
import com.adwya.adwya_backend.exception.DossierNotFoundException;
import com.adwya.adwya_backend.exception.InvalidDocumentException;
import com.adwya.adwya_backend.repository.DocumentRepository;
import com.adwya.adwya_backend.repository.DossierRepository;
import com.adwya.adwya_backend.repository.JournalAuditRepository;
import com.adwya.adwya_backend.repository.TypeDocumentRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.service.DossierService;
import com.adwya.adwya_backend.service.DocumentAnalysisService;
import com.adwya.adwya_backend.service.NotificationService;
import com.adwya.adwya_backend.service.StorageService;
import org.springframework.core.io.Resource;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.multipart.MultipartFile;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.nio.file.InvalidPathException;
import java.nio.file.Path;
import java.time.LocalDateTime;
import java.util.Arrays;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Optional;
import java.util.zip.ZipEntry;
import java.util.zip.ZipInputStream;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.node.ObjectNode;

@Service
public class DossierServiceImpl implements DossierService {

    private static final Map<String, String> MIME_TYPES = Map.of(
            "pdf", "application/pdf",
            "docx", "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
            "png", "image/png",
            "jpg", "image/jpeg",
            "jpeg", "image/jpeg"
    );

    private final DossierRepository dossierRepository;
    private final DocumentRepository documentRepository;
    private final TypeDocumentRepository typeDocumentRepository;
    private final UtilisateurRepository utilisateurRepository;
    private final JournalAuditRepository journalAuditRepository;
    private final StorageService storageService;
    private final DocumentAnalysisService documentAnalysisService;
    private final NotificationService notificationService;

    public DossierServiceImpl(
            DossierRepository dossierRepository,
            DocumentRepository documentRepository,
            TypeDocumentRepository typeDocumentRepository,
            UtilisateurRepository utilisateurRepository,
            JournalAuditRepository journalAuditRepository,
            StorageService storageService,
            DocumentAnalysisService documentAnalysisService,
            NotificationService notificationService) {
        this.dossierRepository = dossierRepository;
        this.documentRepository = documentRepository;
        this.typeDocumentRepository = typeDocumentRepository;
        this.utilisateurRepository = utilisateurRepository;
        this.journalAuditRepository = journalAuditRepository;
        this.storageService = storageService;
        this.documentAnalysisService = documentAnalysisService;
        this.notificationService = notificationService;
    }

    @Override
    @Transactional(readOnly = true)
    public Page<DossierResponseDto> getAll(
            String search,
            Pageable pageable) {
        String normalizedSearch = StringUtils.hasText(search)
                ? search.trim()
                : null;
        Page<Dossier> dossiers = normalizedSearch == null
                ? dossierRepository.findAll(pageable)
                : dossierRepository.search(normalizedSearch, pageable);
        return dossiers
                .map(this::toDossierResponse);
    }

    @Override
    @Transactional(readOnly = true)
    public DossierResponseDto getById(Long id) {
        return toDossierResponse(findDossier(id));
    }

    @Override
    @Transactional(readOnly = true)
    public List<DocumentResponseDto> getDocuments(Long dossierId) {
        findDossier(dossierId);
        return documentRepository
                .findByDossierIdOrderByDateNumerisationDesc(dossierId)
                .stream()
                .map(this::toDocumentResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public Page<DocumentResponseDto> getAllDocuments(
            String search,
            Pageable pageable) {
        String normalizedSearch = StringUtils.hasText(search)
                ? search.trim()
                : null;
        Page<DocumentEntity> documents = normalizedSearch == null
                ? documentRepository.findAll(pageable)
                : documentRepository.search(normalizedSearch, pageable);
        return documents.map(this::toDocumentResponse);
    }

    @Override
    @Transactional
    public DocumentResponseDto importDocument(
            Long dossierId,
            MultipartFile file,
            Long typeDocumentId,
            String authenticatedEmail,
            String ipAddress) {
        Dossier dossier = findDossier(dossierId);
        Utilisateur user = findAuthenticatedUser(authenticatedEmail);
        ValidatedFile validated = validateFile(file);
        DocumentEntity document = persistDocument(
                dossier,
                validated,
                user,
                ipAddress
        );

        if ("docx".equals(validated.extension())) {
            analyzeAndApply(document, validated.content(), user, ipAddress);
        }

        return toDocumentResponse(document);
    }

    @Override
    @Transactional
    public JsonNode smartImport(
            List<MultipartFile> documents,
            String authenticatedEmail,
            String ipAddress) {
        Utilisateur user = findAuthenticatedUser(authenticatedEmail);
        JsonNode response = documentAnalysisService.analyze(documents);
        JsonNode results = response.path("results");
        int stored = 0;

        for (int index = 0; index < documents.size(); index++) {
            JsonNode result = results.path(index);
            if (!(result instanceof ObjectNode resultObject)) {
                continue;
            }

            String matricule = result
                    .path("matching")
                    .path("employee_matricule")
                    .asText("");
            Optional<Dossier> matchedDossier = StringUtils.hasText(matricule)
                    ? dossierRepository.findByMatricule(matricule)
                    : Optional.empty();

            if (matchedDossier.isEmpty()) {
                resultObject.put("persisted", false);
                resultObject.put(
                        "persistence_message",
                        "Aucun dossier employé fiable : document non enregistré"
                );
                continue;
            }

            ValidatedFile validated = validateFile(documents.get(index));
            DocumentEntity document = persistDocument(
                    matchedDossier.get(),
                    validated,
                    user,
                    ipAddress
            );
            applyAnalysis(document, result);
            documentRepository.save(document);
            audit(
                    user,
                    "ANALYSE_DOCUMENT",
                    "DOCUMENT",
                    document.getId(),
                    "Proposition IA " + document.getTypeDocumentPropose()
                            + ", validation RH requise",
                    ipAddress
            );

            resultObject.put("persisted", true);
            resultObject.put("document_id", document.getId());
            resultObject.put("dossier_id", document.getDossier().getId());
            stored++;
        }

        if (response instanceof ObjectNode responseObject) {
            responseObject.put("stored", stored);
        }
        return response;
    }

    @Override
    @Transactional(readOnly = true)
    public DocumentResponseDto getDocument(Long documentId) {
        return toDocumentResponse(findDocument(documentId));
    }

    @Override
    @Transactional
    public DocumentResponseDto analyzeDocument(
            Long documentId,
            String authenticatedEmail,
            String ipAddress) {
        DocumentEntity document = findDocument(documentId);
        Utilisateur user = findAuthenticatedUser(authenticatedEmail);
        if (!"docx".equalsIgnoreCase(document.getFormat())) {
            throw new InvalidDocumentException(
                    "L'analyse intelligente est actuellement disponible pour les fichiers DOCX"
            );
        }

        try {
            byte[] content = storageService
                    .load(document.getCheminStockage())
                    .getInputStream()
                    .readAllBytes();
            analyzeAndApply(document, content, user, ipAddress);
            return toDocumentResponse(document);
        } catch (IOException error) {
            throw new InvalidDocumentException(
                    "Impossible de lire le document stocké"
            );
        }
    }

    @Override
    @Transactional
    public DocumentResponseDto validateDocument(
            Long documentId,
            String decision,
            String authenticatedEmail,
            String ipAddress) {
        DocumentEntity document = findDocument(documentId);
        Utilisateur user = findAuthenticatedUser(authenticatedEmail);
        String normalizedDecision = decision == null
                ? ""
                : decision.trim().toUpperCase(Locale.ROOT);

        if (!"APPROUVER".equals(normalizedDecision)
                && !"REFUSER".equals(normalizedDecision)) {
            throw new InvalidDocumentException(
                    "La décision doit être APPROUVER ou REFUSER"
            );
        }
        if (!"ANALYSE".equals(document.getStatutTraitement())) {
            throw new InvalidDocumentException(
                    "Le document doit être analysé avant sa validation"
            );
        }

        LocalDateTime now = LocalDateTime.now();
        if ("APPROUVER".equals(normalizedDecision)) {
            document.setTypeDocument(resolveFinalType(
                    document.getTypeDocumentPropose()
            ));
            if (document.getDossierPropose() != null) {
                document.setDossier(document.getDossierPropose());
            }
            document.setStatutValidation("APPROUVE");
        } else {
            document.setTypeDocument(resolveType(null));
            document.setStatutValidation("REFUSE");
        }
        document.setValidePar(user);
        document.setDateValidation(now);
        document.setDateMaj(now);
        documentRepository.save(document);
        audit(
                user,
                "VALIDATION_DOCUMENT",
                "DOCUMENT",
                document.getId(),
                normalizedDecision + " de la proposition IA",
                ipAddress
        );

        String nomActeur = user.getPrenom() + " " + user.getNom();
        if ("APPROUVER".equals(normalizedDecision)) {
            notificationService.notifyDocumentValide(document.getNomFichier(), document.getId(), nomActeur);
        } else {
            notificationService.notifyDocumentRefuse(document.getNomFichier(), document.getId(), nomActeur);
        }

        return toDocumentResponse(document);
    }

    @Override
    @Transactional
    public Resource getDocumentContent(
            Long documentId,
            String authenticatedEmail,
            String ipAddress) {
        DocumentEntity document = findDocument(documentId);
        Utilisateur user = findAuthenticatedUser(authenticatedEmail);
        Resource resource = storageService.load(document.getCheminStockage());
        audit(
                user,
                "TELECHARGEMENT_DOCUMENT",
                "DOCUMENT",
                document.getId(),
                "Téléchargement de " + document.getNomFichier(),
                ipAddress
        );
        return resource;
    }

    @Override
    @Transactional
    public DocumentResponseDto consultDocument(
            Long documentId,
            String authenticatedEmail,
            String ipAddress) {
        DocumentEntity document = findDocument(documentId);
        Utilisateur user = findAuthenticatedUser(authenticatedEmail);
        audit(
                user,
                "CONSULTATION_DOCUMENT",
                "DOCUMENT",
                document.getId(),
                "Consultation de " + document.getNomFichier(),
                ipAddress
        );
        return toDocumentResponse(document);
    }

    @Override
    @Transactional
    public void deleteDocument(
            Long documentId,
            String authenticatedEmail,
            String ipAddress) {
        DocumentEntity document = findDocument(documentId);
        Utilisateur user = findAuthenticatedUser(authenticatedEmail);
        String nomFichier = document.getNomFichier();

        storageService.delete(document.getCheminStockage());
        documentRepository.delete(document);
        audit(
                user,
                "SUPPRESSION_DOCUMENT",
                "DOCUMENT",
                documentId,
                "Suppression de " + nomFichier,
                ipAddress
        );

        notificationService.notifyDocumentSupprime(
                nomFichier, documentId, user.getPrenom() + " " + user.getNom());
    }

    @Override
    @Transactional(readOnly = true)
    public List<TypeDocumentResponseDto> getDocumentTypes() {
        return typeDocumentRepository
                .findByActifTrueOrderByLibelleAsc()
                .stream()
                .map(type -> new TypeDocumentResponseDto(
                        type.getId(),
                        type.getCode(),
                        type.getLibelle(),
                        type.getDescription()
                ))
                .toList();
    }

    private DocumentEntity persistDocument(
            Dossier dossier,
            ValidatedFile validated,
            Utilisateur user,
            String ipAddress) {
        LocalDateTime now = LocalDateTime.now();
        DocumentEntity document = new DocumentEntity();
        document.setDossier(dossier);
        document.setTypeDocument(resolveType(null));
        document.setNomFichier(validated.safeName());
        document.setCheminStockage("PENDING");
        document.setFormat(validated.extension());
        document.setTailleOctets((long) validated.content().length);
        document.setVersion(1);
        document.setNumerisePar(user);
        document.setStatutTraitement("A_ANALYSER");
        document.setStatutValidation("EN_ATTENTE");
        document.setDateNumerisation(now);
        document.setDateMaj(now);
        document = documentRepository.saveAndFlush(document);

        String relativePath = storageService.store(
                dossier.getId(),
                document.getId(),
                validated.extension(),
                validated.content()
        );
        document.setCheminStockage(relativePath);
        document = documentRepository.save(document);
        audit(
                user,
                "IMPORT_DOCUMENT",
                "DOCUMENT",
                document.getId(),
                "Import de " + validated.safeName()
                        + " dans le dossier " + dossier.getMatricule(),
                ipAddress
        );

        notificationService.notifyNouveauDocument(
                validated.safeName(),
                dossier.getPrenomEmploye() + " " + dossier.getNomEmploye(),
                document.getId(),
                user.getPrenom() + " " + user.getNom()
        );

        return document;
    }

    private void analyzeAndApply(
            DocumentEntity document,
            byte[] content,
            Utilisateur user,
            String ipAddress) {
        document.setStatutTraitement("EN_COURS");
        document.setErreurTraitement(null);
        documentRepository.saveAndFlush(document);

        try {
            JsonNode response = documentAnalysisService.analyze(
                    document.getNomFichier(),
                    content
            );
            JsonNode result = response.path("results").path(0);
            if (result.isMissingNode() || result.isNull()) {
                throw new InvalidDocumentException(
                        "Le service IA n'a retourné aucun résultat"
                );
            }
            applyAnalysis(document, result);
            documentRepository.save(document);
            audit(
                    user,
                    "ANALYSE_DOCUMENT",
                    "DOCUMENT",
                    document.getId(),
                    "Proposition IA " + document.getTypeDocumentPropose()
                            + ", validation RH requise",
                    ipAddress
            );
        } catch (RuntimeException error) {
            document.setStatutTraitement("ERREUR");
            document.setErreurTraitement(safeErrorMessage(error));
            document.setDateTraitement(LocalDateTime.now());
            document.setDateMaj(LocalDateTime.now());
            documentRepository.save(document);

            notificationService.notifyEchecOcr(
                    document.getNomFichier(),
                    document.getId(),
                    safeErrorMessage(error)
            );
        }
    }

    private void applyAnalysis(
            DocumentEntity document,
            JsonNode result) {
        JsonNode classification = result.path("classification");
        JsonNode extractedFields = result.path("extracted_fields");
        JsonNode matching = result.path("matching");
        String matchedMatricule = matching
                .path("employee_matricule")
                .asText("");

        document.setTypeDocumentPropose(
                classification.path("document_type").asText("unknown")
        );
        document.setScoreClassification(decimalScore(
                classification.path("confidence").asDouble(0)
        ));
        document.setScoreCompletude(decimalScore(
                extractedFields.path("completeness_score").asDouble(0)
        ));
        document.setScoreMatching(decimalScore(
                matching.path("confidence").asDouble(0)
        ));
        document.setDossierPropose(
                StringUtils.hasText(matchedMatricule)
                        ? dossierRepository
                                .findByMatricule(matchedMatricule)
                                .orElse(null)
                        : null
        );
        document.setTexteOcr(result.path("text_preview").asText(""));
        document.setResultatAnalyse(result.toString());
        document.setStatutTraitement("ANALYSE");
        document.setStatutValidation("EN_ATTENTE");
        document.setErreurTraitement(null);
        document.setDateTraitement(LocalDateTime.now());
        document.setDateMaj(LocalDateTime.now());
    }

    private TypeDocument resolveFinalType(String proposedType) {
        String code = switch (
                proposedType == null
                        ? ""
                        : proposedType.toLowerCase(Locale.ROOT)) {
            case "contrat_cdi" -> "CONTRAT";
            case "mise_en_demeure",
                 "mise_a_pied",
                 "suspension",
                 "blame",
                 "avertissement",
                 "questionnaire_disciplinaire" -> "DISCIPLINAIRE";
            case "attestation_travail" -> "PIECE_ADMIN";
            default -> throw new InvalidDocumentException(
                    "Le type proposé n'est pas reconnu et ne peut pas être approuvé"
            );
        };
        return typeDocumentRepository.findByCode(code)
                .orElseThrow(() -> new InvalidDocumentException(
                        "Le type final " + code + " n'est pas configuré"
                ));
    }

    private BigDecimal decimalScore(double value) {
        return BigDecimal.valueOf(Math.max(0, Math.min(1, value)));
    }

    private String safeErrorMessage(RuntimeException error) {
        String message = error.getMessage();
        if (!StringUtils.hasText(message)) {
            return "Erreur inconnue pendant l'analyse";
        }
        return message.length() <= 1000
                ? message
                : message.substring(0, 1000);
    }

    private ValidatedFile validateFile(MultipartFile file) {
        if (file == null || file.isEmpty()) {
            throw new InvalidDocumentException(
                    "Le fichier est obligatoire et ne doit pas être vide"
            );
        }

        String safeName = safeFilename(file.getOriginalFilename());
        int separator = safeName.lastIndexOf('.');
        if (separator < 1 || separator == safeName.length() - 1) {
            throw new InvalidDocumentException(
                    "Le fichier doit posséder une extension autorisée"
            );
        }

        String extension = safeName
                .substring(separator + 1)
                .toLowerCase(Locale.ROOT);
        if (!MIME_TYPES.containsKey(extension)) {
            throw new InvalidDocumentException(
                    "Formats autorisés : PDF, DOCX, PNG, JPG et JPEG"
            );
        }

        try {
            byte[] content = file.getBytes();
            if (!matchesRealFormat(extension, content)) {
                throw new InvalidDocumentException(
                        "Le contenu réel du fichier ne correspond pas à son extension"
                );
            }
            return new ValidatedFile(safeName, extension, content);
        } catch (IOException error) {
            throw new InvalidDocumentException(
                    "Impossible de lire le fichier envoyé"
            );
        }
    }

    private String safeFilename(String originalFilename) {
        if (!StringUtils.hasText(originalFilename)) {
            throw new InvalidDocumentException(
                    "Le nom du fichier est obligatoire"
            );
        }

        try {
            String name = Path.of(originalFilename)
                    .getFileName()
                    .toString()
                    .replaceAll("[\\p{Cntrl}]", "_")
                    .trim();
            if (!StringUtils.hasText(name) || name.length() > 255) {
                throw new InvalidDocumentException(
                        "Le nom du fichier est invalide ou trop long"
                );
            }
            return name;
        } catch (InvalidPathException error) {
            throw new InvalidDocumentException(
                    "Le nom du fichier est invalide"
            );
        }
    }

    private boolean matchesRealFormat(String extension, byte[] content) {
        return switch (extension) {
            case "pdf" -> startsWith(
                    content,
                    "%PDF-".getBytes(StandardCharsets.US_ASCII)
            );
            case "png" -> startsWith(
                    content,
                    new byte[]{
                            (byte) 0x89, 0x50, 0x4E, 0x47,
                            0x0D, 0x0A, 0x1A, 0x0A
                    }
            );
            case "jpg", "jpeg" -> content.length >= 3
                    && content[0] == (byte) 0xFF
                    && content[1] == (byte) 0xD8
                    && content[2] == (byte) 0xFF;
            case "docx" -> isDocx(content);
            default -> false;
        };
    }

    private boolean isDocx(byte[] content) {
        boolean contentTypes = false;
        boolean documentXml = false;

        try (ZipInputStream zip = new ZipInputStream(
                new ByteArrayInputStream(content))) {
            ZipEntry entry;
            while ((entry = zip.getNextEntry()) != null) {
                contentTypes |= "[Content_Types].xml".equals(entry.getName());
                documentXml |= "word/document.xml".equals(entry.getName());
                if (contentTypes && documentXml) {
                    return true;
                }
            }
        } catch (IOException ignored) {
            return false;
        }
        return false;
    }

    private boolean startsWith(byte[] content, byte[] signature) {
        return content.length >= signature.length
                && Arrays.equals(
                Arrays.copyOf(content, signature.length),
                signature
        );
    }

    private TypeDocument resolveType(Long typeDocumentId) {
        if (typeDocumentId != null) {
            return typeDocumentRepository.findById(typeDocumentId)
                    .orElseThrow(() -> new InvalidDocumentException(
                            "Type de document introuvable"
                    ));
        }
        return typeDocumentRepository.findByCode("A_CLASSER")
                .orElseThrow(() -> new InvalidDocumentException(
                        "Le type A_CLASSER n'est pas configuré"
                ));
    }

    private Dossier findDossier(Long id) {
        return dossierRepository.findById(id)
                .orElseThrow(() -> new DossierNotFoundException(id));
    }

    private DocumentEntity findDocument(Long id) {
        return documentRepository.findById(id)
                .orElseThrow(() -> new DocumentNotFoundException(id));
    }

    private Utilisateur findAuthenticatedUser(String email) {
        return utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new InvalidDocumentException(
                        "Utilisateur authentifié introuvable"
                ));
    }

    private DossierResponseDto toDossierResponse(Dossier dossier) {
        return new DossierResponseDto(
                dossier.getId(),
                dossier.getMatricule(),
                dossier.getNomEmploye(),
                dossier.getPrenomEmploye(),
                dossier.getDepartement(),
                dossier.getPoste(),
                dossier.getDateEmbauche(),
                dossier.getStatut(),
                dossier.getDateCreation(),
                documentRepository.countByDossierId(dossier.getId())
        );
    }

    private DocumentResponseDto toDocumentResponse(DocumentEntity document) {
        Utilisateur importedBy = document.getNumerisePar();
        Utilisateur validatedBy = document.getValidePar();
        Dossier dossier = document.getDossier();
        Dossier proposedFolder = document.getDossierPropose();
        String importedByName = importedBy == null
                ? null
                : importedBy.getPrenom() + " " + importedBy.getNom();
        String validatedByName = validatedBy == null
                ? null
                : validatedBy.getPrenom() + " " + validatedBy.getNom();

        return new DocumentResponseDto(
                document.getId(),
                dossier.getId(),
                dossier.getMatricule(),
                employeeName(dossier),
                document.getTypeDocument().getId(),
                document.getTypeDocument().getCode(),
                document.getTypeDocument().getLibelle(),
                document.getTypeDocumentPropose(),
                proposedFolder == null ? null : proposedFolder.getId(),
                proposedFolder == null ? null : proposedFolder.getMatricule(),
                proposedFolder == null ? null : employeeName(proposedFolder),
                document.getStatutTraitement(),
                document.getStatutValidation(),
                doubleValue(document.getScoreClassification()),
                doubleValue(document.getScoreCompletude()),
                doubleValue(document.getScoreMatching()),
                document.getTexteOcr(),
                document.getNomFichier(),
                document.getFormat(),
                document.getTailleOctets(),
                document.getVersion(),
                importedBy == null ? null : importedBy.getId(),
                importedByName,
                validatedBy == null ? null : validatedBy.getId(),
                validatedByName,
                document.getDateNumerisation(),
                document.getDateMaj(),
                document.getDateTraitement(),
                document.getDateValidation()
        );
    }

    private String employeeName(Dossier dossier) {
        return (dossier.getPrenomEmploye() + " " + dossier.getNomEmploye())
                .trim();
    }

    private Double doubleValue(BigDecimal value) {
        return value == null ? null : value.doubleValue();
    }

    private void audit(
            Utilisateur user,
            String action,
            String entity,
            Long entityId,
            String details,
            String ipAddress) {
        JournalAudit audit = new JournalAudit();
        audit.setUtilisateur(user);
        audit.setAction(action);
        audit.setEntite(entity);
        audit.setEntiteId(entityId);
        audit.setDetails(details);
        audit.setAdresseIp(ipAddress);
        audit.setDateAction(LocalDateTime.now());
        journalAuditRepository.save(audit);
    }

    private record ValidatedFile(
            String safeName,
            String extension,
            byte[] content
    ) {
    }
}
