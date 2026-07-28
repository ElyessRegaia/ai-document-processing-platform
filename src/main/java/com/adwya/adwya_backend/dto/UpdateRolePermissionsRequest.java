package com.adwya.adwya_backend.dto;

import java.util.List;

public record UpdateRolePermissionsRequest(List<UpdatePermissionDto> permissions) {}
