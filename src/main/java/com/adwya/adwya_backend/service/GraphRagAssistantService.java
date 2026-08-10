package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.dto.GraphRagHistoryMessageDto;
import tools.jackson.databind.JsonNode;

import java.util.List;

public interface GraphRagAssistantService {

    JsonNode status();

    JsonNode ask(
            String question,
            List<GraphRagHistoryMessageDto> history,
            String authenticatedEmail
    );
}
