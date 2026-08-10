package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.dto.FolderCompletenessResponseDto;

public interface FolderCompletenessService {

    FolderCompletenessResponseDto findMissingDocuments(String employeeQuery);
}
