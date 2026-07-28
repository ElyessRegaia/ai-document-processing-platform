package com.adwya.adwya_backend.dto;

/** niveau attendu: "AUCUN" | "LECTURE" | "COMPLET" */
public record UpdatePermissionDto(Long permissionId, String niveau) {}
