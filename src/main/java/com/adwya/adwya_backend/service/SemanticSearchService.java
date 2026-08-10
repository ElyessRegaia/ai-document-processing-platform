package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.dto.SemanticSearchRequestDto;
import com.adwya.adwya_backend.entity.DocumentEntity;
import tools.jackson.databind.JsonNode;

public interface SemanticSearchService {

    JsonNode status();

    JsonNode search(SemanticSearchRequestDto request);

    JsonNode reindexApprovedDocuments();

    void indexDocument(DocumentEntity document);

    void deleteDocument(Long documentId);
}
