package com.adwya.adwya_backend.dto;

import lombok.AllArgsConstructor;
import lombok.Getter;

@Getter
@AllArgsConstructor
public class RecentDocumentDTO {
    private String name;
    private String meta;
    private String status; // "expired" | "valid" | "pending" | null
}
