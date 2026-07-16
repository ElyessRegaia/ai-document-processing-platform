package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.RoleResponseDto;
import com.adwya.adwya_backend.repository.RoleRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/roles")
@RequiredArgsConstructor
public class RoleController {

    private final RoleRepository roleRepository;

    @GetMapping
    public ResponseEntity<List<RoleResponseDto>> getAll() {
        List<RoleResponseDto> roles = roleRepository.findAll().stream()
                .map(r -> new RoleResponseDto(r.getId(), r.getCode(), r.getLibelle()))
                .toList();
        return ResponseEntity.ok(roles);
    }
}