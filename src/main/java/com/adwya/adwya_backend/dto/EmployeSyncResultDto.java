package com.adwya.adwya_backend.dto;

import java.time.LocalDateTime;

public record EmployeSyncResultDto(
        int sourceCount,
        int inserted,
        int updated,
        int skipped,
        long databaseCount,
        LocalDateTime synchronizedAt
) {
}
