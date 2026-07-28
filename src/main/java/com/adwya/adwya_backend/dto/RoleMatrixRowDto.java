package com.adwya.adwya_backend.dto;

import java.util.List;

public record RoleMatrixRowDto(
        Integer roleId,
        String roleCode,
        String roleLibelle,
        List<RolePermissionDto> permissions
) {}
