package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.dto.SemanticSearchRequestDto;
import com.adwya.adwya_backend.entity.DocumentEntity;
import com.adwya.adwya_backend.exception.AiServiceException;
import com.adwya.adwya_backend.repository.DocumentRepository;
import com.adwya.adwya_backend.service.SemanticSearchService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import tools.jackson.databind.node.ArrayNode;
import tools.jackson.databind.node.ObjectNode;

import java.util.List;

@Service
public class SemanticSearchServiceImpl implements SemanticSearchService {

    private final RestClient aiServiceRestClient;
    private final DocumentRepository documentRepository;
    private final ObjectMapper objectMapper;

    public SemanticSearchServiceImpl(
            @Qualifier("aiServiceRestClient") RestClient aiServiceRestClient,
            DocumentRepository documentRepository,
            ObjectMapper objectMapper) {
        this.aiServiceRestClient = aiServiceRestClient;
        this.documentRepository = documentRepository;
        this.objectMapper = objectMapper;
    }

    @Override
    public JsonNode status() {
        try {
            return aiServiceRestClient
                    .get()
                    .uri("/api/search/index/status")
                    .retrieve()
                    .body(JsonNode.class);
        } catch (RestClientException error) {
            throw unavailable(error);
        }
    }

    @Override
    public JsonNode search(SemanticSearchRequestDto request) {
        ObjectNode payload = objectMapper.createObjectNode();
        payload.put("query", request.query().trim());
        payload.put("top_k", request.topK() == null ? 10 : request.topK());
        payload.put(
                "min_score",
                request.minScore() == null ? 0.0 : request.minScore()
        );
        putOptional(payload, "document_type", request.documentType());
        putOptional(payload, "employee_id", request.employeeId());

        try {
            return aiServiceRestClient
                    .post()
                    .uri("/api/search")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(payload)
                    .retrieve()
                    .body(JsonNode.class);
        } catch (RestClientException error) {
            throw unavailable(error);
        }
    }

    @Override
    @Transactional(readOnly = true)
    public JsonNode reindexApprovedDocuments() {
        List<DocumentEntity> documents = documentRepository
                .findByStatutValidationIgnoreCaseAndTexteOcrIsNotNull(
                        "APPROUVE"
                )
                .stream()
                .filter(document -> StringUtils.hasText(document.getTexteOcr()))
                .toList();
        int indexed = 0;
        ArrayNode errors = objectMapper.createArrayNode();

        for (DocumentEntity document : documents) {
            try {
                indexDocument(document);
                indexed++;
            } catch (AiServiceException error) {
                ObjectNode item = errors.addObject();
                item.put("document_id", document.getId());
                item.put("file_name", document.getNomFichier());
                item.put("message", error.getMessage());
            }
        }

        ObjectNode response = objectMapper.createObjectNode();
        response.put("eligible_documents", documents.size());
        response.put("indexed_documents", indexed);
        response.put("failed_documents", errors.size());
        response.set("errors", errors);
        return response;
    }

    @Override
    public void indexDocument(DocumentEntity document) {
        if (!StringUtils.hasText(document.getTexteOcr())) {
            return;
        }

        ObjectNode payload = objectMapper.createObjectNode();
        payload.put("document_id", String.valueOf(document.getId()));
        payload.put("document_version", document.getVersion());
        payload.put("full_text", document.getTexteOcr());
        payload.put("file_name", document.getNomFichier());
        payload.put("dossier_id", String.valueOf(document.getDossier().getId()));
        payload.put("employee_id", document.getDossier().getMatricule());
        payload.put(
                "employee_name",
                (
                        document.getDossier().getPrenomEmploye()
                                + " "
                                + document.getDossier().getNomEmploye()
                ).trim()
        );
        payload.put(
                "document_type",
                document.getTypeDocument().getCode()
        );
        ObjectNode metadata = payload.putObject("metadata");
        metadata.put("matricule", document.getDossier().getMatricule());
        metadata.put("version", document.getVersion());
        if (document.getDateValidation() != null) {
            metadata.put(
                    "date_validation",
                    document.getDateValidation().toString()
            );
        }

        try {
            aiServiceRestClient
                    .post()
                    .uri("/api/search/index")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(payload)
                    .retrieve()
                    .toBodilessEntity();
        } catch (RestClientException error) {
            throw unavailable(error);
        }
    }

    @Override
    public void deleteDocument(Long documentId) {
        try {
            aiServiceRestClient
                    .delete()
                    .uri("/api/search/index/{documentId}", documentId)
                    .retrieve()
                    .toBodilessEntity();
        } catch (RestClientException error) {
            throw unavailable(error);
        }
    }

    private void putOptional(
            ObjectNode payload,
            String name,
            String value) {
        if (StringUtils.hasText(value)) {
            payload.put(name, value.trim());
        }
    }

    private AiServiceException unavailable(RestClientException error) {
        String detail = error instanceof RestClientResponseException response
                ? " : " + response.getResponseBodyAsString()
                : "";
        return new AiServiceException(
                "Le moteur de recherche IA est indisponible" + detail,
                error
        );
    }
}
