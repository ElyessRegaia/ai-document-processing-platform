package com.adwya.adwya_backend.security;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jws;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import javax.crypto.SecretKey;
import java.util.Date;

@Service
public class JwtService {

    private static final Logger log = LoggerFactory.getLogger(JwtService.class);

    @Value("${adwya.security.jwt.secret}")
    private String secret;

    @Value("${adwya.security.jwt.expiration}")
    private long expirationMs;

    private static final long RESET_TOKEN_EXPIRATION_MS = 30 * 60 * 1000; // 30 minutes

    private SecretKey key() {
        return Keys.hmacShaKeyFor(secret.getBytes());
    }

    public String generateToken(String email, String role) {
        Date now = new Date();
        Date expiry = new Date(now.getTime() + expirationMs);
        return Jwts.builder()
                .subject(email)
                .claim("role", role)
                .issuedAt(now)
                .expiration(expiry)
                .signWith(key())
                .compact();
    }

    public String extractEmail(String token) {
        return Jwts.parser().verifyWith(key()).build()
                .parseSignedClaims(token).getPayload().getSubject();
    }

    public boolean isTokenValid(String token) {
        try {
            Jwts.parser().verifyWith(key()).build().parseSignedClaims(token);
            return true;
        } catch (Exception e) {
            log.error("JWT validation failed: {} - {}", e.getClass().getSimpleName(), e.getMessage());
            return false;
        }
    }

    // ==================== Password reset (stateless, no DB table) ====================

    public String generateResetToken(String email) {
        Date now = new Date();
        Date expiry = new Date(now.getTime() + RESET_TOKEN_EXPIRATION_MS);
        return Jwts.builder()
                .subject(email)
                .claim("purpose", "reset")
                .issuedAt(now)
                .expiration(expiry)
                .signWith(key())
                .compact();
    }

    public String extractResetEmail(String token) {
        Jws<Claims> claims = Jwts.parser().verifyWith(key()).build().parseSignedClaims(token);
        Object purpose = claims.getPayload().get("purpose");
        if (!"reset".equals(purpose)) {
            throw new IllegalArgumentException("Token invalide.");
        }
        return claims.getPayload().getSubject();
    }
}
