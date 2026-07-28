package com.adwya.adwya_backend.dto;

import java.util.List;

public record UpdateUserPermissionsRequest(List<UpdatePermissionDto> permissions) {}
