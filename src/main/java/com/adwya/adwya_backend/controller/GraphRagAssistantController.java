package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.GraphRagChatRequestDto;
import com.adwya.adwya_backend.service.GraphRagAssistantService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import tools.jackson.databind.JsonNode;

@RestController
@RequestMapping("/api/graphrag")
@RequiredArgsConstructor
@PreAuthorize("hasAnyRole('SUPER_ADMIN', 'RH', 'DIRECTION', 'MANAGER')")
public class GraphRagAssistantController {

    private final GraphRagAssistantService graphRagAssistantService;

    @GetMapping("/status")
    public ResponseEntity<JsonNode> status() {
        return ResponseEntity.ok(graphRagAssistantService.status());
    }

    @PostMapping("/chat")
    public ResponseEntity<JsonNode> chat(
            @Valid @RequestBody GraphRagChatRequestDto request,
            Authentication authentication) {
        return ResponseEntity.ok(
                graphRagAssistantService.ask(
                        request.question(),
                        request.history(),
                        authentication.getName()
                )
        );
    }
}
