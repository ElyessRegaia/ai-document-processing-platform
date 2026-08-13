package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.security.JwtService;
import lombok.RequiredArgsConstructor;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class PasswordResetService {

    private static final Logger log = LoggerFactory.getLogger(PasswordResetService.class);

    private final UtilisateurRepository utilisateurRepository;
    private final PasswordEncoder passwordEncoder;
    private final EmailService emailService;
    private final JwtService jwtService;

    @Value("${adwya.frontend.url}")
    private String frontendUrl;

    public void requestReset(String email) {
        utilisateurRepository.findByEmail(email).ifPresent(user -> {
            String token = jwtService.generateResetToken(user.getEmail());
            String resetLink = frontendUrl + "/reset-password?token=" + token;

            // Fallback so you can test even if email delivery is slow/misconfigured
            log.info("Password reset link for {}: {}", user.getEmail(), resetLink);

            emailService.sendPasswordResetEmail(user.getEmail(), resetLink);
        });
        // If email doesn't exist in DB, we silently do nothing —
        // prevents attackers from discovering which emails are registered.
    }

    @Transactional
    public void resetPassword(String token, String newPassword) {
        String email;
        try {
            email = jwtService.extractResetEmail(token);
        } catch (Exception e) {
            throw new IllegalArgumentException("Lien invalide ou expiré.");
        }

        Utilisateur user = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new IllegalArgumentException("Utilisateur introuvable."));

        user.setMotDePasse(passwordEncoder.encode(newPassword));
        utilisateurRepository.save(user);
    }
}
