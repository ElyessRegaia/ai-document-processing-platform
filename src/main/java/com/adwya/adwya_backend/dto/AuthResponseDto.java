package com.adwya.adwya_backend.dto;

import lombok.*;

@Getter @Setter @NoArgsConstructor @AllArgsConstructor @Builder
public class AuthResponseDto {
    private String token;
    private String nom;
    private String prenom;
    private String email;
    private String role;
}
