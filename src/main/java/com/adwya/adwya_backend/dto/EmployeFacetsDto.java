package com.adwya.adwya_backend.dto;

import java.util.List;

public record EmployeFacetsDto(
        List<String> sites,
        List<String> services,
        List<String> statuts
) {
}
