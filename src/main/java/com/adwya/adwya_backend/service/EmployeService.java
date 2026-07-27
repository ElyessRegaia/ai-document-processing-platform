package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.dto.EmployeFacetsDto;
import com.adwya.adwya_backend.dto.EmployeRequestDto;
import com.adwya.adwya_backend.dto.EmployeResponseDto;
import com.adwya.adwya_backend.dto.EmployeSyncResultDto;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface EmployeService {

    Page<EmployeResponseDto> getAll(
            String search,
            String site,
            String service,
            String statut,
            Pageable pageable
    );

    EmployeFacetsDto getFacets();

    EmployeResponseDto create(EmployeRequestDto request);

    EmployeResponseDto update(Long id, EmployeRequestDto request);

    EmployeResponseDto changeStatut(Long id, String statut);

    void delete(Long id);

    EmployeSyncResultDto synchronizeFromExcel();
}
