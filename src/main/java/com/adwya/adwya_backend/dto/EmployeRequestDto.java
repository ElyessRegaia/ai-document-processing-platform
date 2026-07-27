package com.adwya.adwya_backend.dto;

import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Email;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Getter
@Setter
@NoArgsConstructor
public class EmployeRequestDto {

    @NotBlank
    @Size(max = 20)
    private String matricule;

    @NotBlank
    @Size(max = 100)
    private String nom;

    @Size(max = 100)
    private String prenom;

    @Size(max = 150)
    private String fonction;

    @Size(max = 100)
    private String site;

    @Size(max = 150)
    private String service;

    private LocalDate dateRecrutement;

    @Size(max = 20)
    private String signataire;

    @Email
    @Size(max = 150)
    private String email;

    @DecimalMin(value = "0.0")
    private BigDecimal soldeConge;

    private LocalDateTime dernierMajSoldeConge;

    @Size(max = 30)
    private String etat;

    @Size(max = 30)
    private String statut;

    @Size(max = 100)
    private String societe;
}
