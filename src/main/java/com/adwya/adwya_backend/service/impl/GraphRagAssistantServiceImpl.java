package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.entity.DroitAcces;
import com.adwya.adwya_backend.dto.GraphRagHistoryMessageDto;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.exception.AiServiceException;
import com.adwya.adwya_backend.repository.DroitAccesRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.service.GraphRagAssistantService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.ObjectMapper;
import tools.jackson.databind.node.ArrayNode;
import tools.jackson.databind.node.ObjectNode;

import java.time.LocalDateTime;
import java.util.Set;
import java.util.List;

@Service
public class GraphRagAssistantServiceImpl implements GraphRagAssistantService {

    private static final Set<String> GLOBAL_ROLES = Set.of("SUPER_ADMIN", "RH");

    private final RestClient aiServiceRestClient;
    private final UtilisateurRepository utilisateurRepository;
    private final DroitAccesRepository droitAccesRepository;
    private final ObjectMapper objectMapper;

    public GraphRagAssistantServiceImpl(
            @Qualifier("aiServiceRestClient") RestClient aiServiceRestClient,
            UtilisateurRepository utilisateurRepository,
            DroitAccesRepository droitAccesRepository,
            ObjectMapper objectMapper) {
        this.aiServiceRestClient = aiServiceRestClient;
        this.utilisateurRepository = utilisateurRepository;
        this.droitAccesRepository = droitAccesRepository;
        this.objectMapper = objectMapper;
    }

    @Override
    public JsonNode status() {
        try {
            return aiServiceRestClient.get()
                    .uri("/api/graphrag/status")
                    .retrieve()
                    .body(JsonNode.class);
        } catch (RestClientException error) {
            throw unavailable(error);
        }
    }

    @Override
    public JsonNode ask(
            String question,
            List<GraphRagHistoryMessageDto> history,
            String authenticatedEmail) {
        Utilisateur user = utilisateurRepository.findByEmail(authenticatedEmail)
                .orElseThrow(() -> new AiServiceException(
                        "Utilisateur connecté introuvable",
                        null
                ));

        ObjectNode payload = objectMapper.createObjectNode();
        payload.put("question", question.trim());
        ArrayNode conversation = payload.putArray("history");
        if (history != null) {
            history.stream().limit(10).forEach(message -> {
                ObjectNode item = conversation.addObject();
                item.put("role", message.role());
                item.put("content", message.content());
            });
        }
        if (GLOBAL_ROLES.contains(user.getRole().getCode())) {
            payload.putNull("allowed_dossier_ids");
        } else {
            ArrayNode allowed = payload.putArray("allowed_dossier_ids");
            droitAccesRepository.findByUtilisateurIdAndActifTrue(user.getId())
                    .stream()
                    .filter(this::isReadableNow)
                    .map(DroitAcces::getDossierId)
                    .filter(java.util.Objects::nonNull)
                    .distinct()
                    .forEach(allowed::add);
        }

        try {
            return aiServiceRestClient.post()
                    .uri("/api/graphrag/chat")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(payload)
                    .retrieve()
                    .body(JsonNode.class);
        } catch (RestClientException error) {
            throw unavailable(error);
        }
    }

    private boolean isReadableNow(DroitAcces access) {
        return Boolean.TRUE.equals(access.getPeutLire())
                && (access.getDateExpiration() == null
                || access.getDateExpiration().isAfter(LocalDateTime.now()));
    }

    private AiServiceException unavailable(RestClientException error) {
        return new AiServiceException(
                "L'assistant GraphRAG est temporairement indisponible",
                error
        );
    }
}
