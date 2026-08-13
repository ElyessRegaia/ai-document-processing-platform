package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.AuthResponseDto;
import com.adwya.adwya_backend.dto.ForgotPasswordRequestDto;
import com.adwya.adwya_backend.dto.LoginRequestDto;
import com.adwya.adwya_backend.dto.ResetPasswordRequestDto;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.security.JwtService;
import com.adwya.adwya_backend.service.PasswordResetService;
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
    @Autowired private PasswordResetService passwordResetService;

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

    @PostMapping("/forgot-password")
    public ResponseEntity<?> forgotPassword(@Valid @RequestBody ForgotPasswordRequestDto request) {
        passwordResetService.requestReset(request.getEmail());
        return ResponseEntity.ok(new ErrorMessage(
                "Si un compte existe avec cet email, un lien de réinitialisation a été envoyé."));
    }

    @PostMapping("/reset-password")
    public ResponseEntity<?> resetPassword(@Valid @RequestBody ResetPasswordRequestDto request) {
        try {
            passwordResetService.resetPassword(request.getToken(), request.getNewPassword());
            return ResponseEntity.ok(new ErrorMessage("Mot de passe réinitialisé avec succès."));
        } catch (IllegalArgumentException e) {
            return ResponseEntity.badRequest().body(new ErrorMessage(e.getMessage()));
        }
    }

    record ErrorMessage(String message) {}
}
