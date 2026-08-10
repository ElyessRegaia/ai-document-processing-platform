package com.adwya.adwya_backend.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

import java.util.List;

public record GraphRagChatRequestDto(
        @NotBlank(message = "La question est obligatoire")
        @Size(min = 3, max = 1000, message = "La question doit contenir entre 3 et 1000 caractères")
        String question,

        @Size(max = 10, message = "L'historique est limité à 10 messages")
        List<@Valid GraphRagHistoryMessageDto> history
) {
}
