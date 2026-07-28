package com.adwya.adwya_backend.entity;

/**
 * Niveau d'accès accordé pour une permission donnée.
 * AUCUN   = ❌ pas d'accès
 * LECTURE = 👁️ consultation seule
 * COMPLET = ✅ accès total (créer/modifier/supprimer selon le contexte)
 */
public enum NiveauAcces {
    AUCUN, LECTURE, COMPLET
}
