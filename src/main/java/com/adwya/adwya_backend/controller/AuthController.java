package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.AuthResponseDto;
import com.adwya.adwya_backend.dto.LoginRequestDto;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.security.JwtService;
import jakarta.validation.Valid;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired private AuthenticationManager authenticationManager;
    @Autowired private UtilisateurRepository utilisateurRepository;
    @Autowired private JwtService jwtService;

    @PostMapping("/login")
    public ResponseEntity<?> login(@Valid @RequestBody LoginRequestDto request) {
        try {
            authenticationManager.authenticate(
                    new UsernamePasswordAuthenticationToken(request.getEmail(), request.getPassword())
            );
        } catch (BadCredentialsException e) {
            return ResponseEntity.status(401).body(new ErrorMessage("Email ou mot de passe incorrect."));
        }

        Utilisateur user = utilisateurRepository.findByEmail(request.getEmail()).orElseThrow();

        // Any active account can log in. Role-specific restrictions (e.g. Super Admin
        // only for creating/deleting users) are enforced on those individual endpoints
        // via @PreAuthorize, not here.
        if (!"Actif".equals(user.getStatut())) {
            return ResponseEntity.status(403).body(new ErrorMessage("Ce compte est désactivé."));
        }

        String token = jwtService.generateToken(user.getEmail(), user.getRole().getCode());

        AuthResponseDto response = AuthResponseDto.builder()
                .token(token)
                .nom(user.getNom())
                .prenom(user.getPrenom())
                .email(user.getEmail())
                .role(user.getRole().getCode())
                .build();

        return ResponseEntity.ok(response);
    }

    record ErrorMessage(String message) {}
}