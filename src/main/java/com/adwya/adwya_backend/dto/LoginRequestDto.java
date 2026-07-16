package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import lombok.*;

@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class LoginRequestDto {

    @NotBlank @Email
    private String email;

    @NotBlank
    private String password;
}
