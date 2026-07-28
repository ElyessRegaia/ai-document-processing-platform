package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.entity.NiveauAcces;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.DroitAccesRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Set;

/**
 * Combine les DEUX couches de contrôle d'accès :
 *   1. Permission globale (résolue par PermissionResolutionService) : a-t-il
 *      seulement le droit fonctionnel de voir/modifier des documents ?
 *   2. droits_acces : sur QUEL dossier précis ?
 *
 * A utiliser partout où un document/dossier est retourné à un utilisateur :
 * liste de documents, recherche, futur RAG/assistant IA (pour ne jamais
 * exposer un dossier non autorisé dans le contexte envoyé au LLM).
 *
 * NOTE : adapte `dossierId` ci-dessous au getter réel de ton entité Document
 * si le nom de champ diffère (ex: document.getDossier().getId()).
 */
@Service
@RequiredArgsConstructor
public class AccesDocumentService {

    private final PermissionResolutionService permissionResolutionService;
    private final DroitAccesRepository droitAccesRepository;

    /** Rôles qui voient tous les dossiers dès lors qu'ils ont la permission globale (pas de restriction fine). */
    private static final Set<String> ROLES_ACCES_GLOBAL = Set.of("SUPER_ADMIN", "RH");

    public boolean peutVoirDocument(Utilisateur utilisateur, Long dossierId) {
        NiveauAcces niveau = permissionResolutionService.resolveOne(utilisateur, "VOIR_DOCUMENTS");
        if (niveau == NiveauAcces.AUCUN) {
            return false;
        }
        if (ROLES_ACCES_GLOBAL.contains(utilisateur.getRole().getCode())) {
            return true;
        }
        return droitAccesRepository.existsByUtilisateurIdAndDossierIdAndPeutLireTrueAndActifTrue(
                utilisateur.getId(), dossierId);
    }

    public boolean peutModifierDocument(Utilisateur utilisateur, Long dossierId) {
        NiveauAcces niveau = permissionResolutionService.resolveOne(utilisateur, "MODIFIER_DOCUMENTS");
        if (niveau != NiveauAcces.COMPLET) {
            return false;
        }
        if (ROLES_ACCES_GLOBAL.contains(utilisateur.getRole().getCode())) {
            return true;
        }
        return droitAccesRepository.existsByUtilisateurIdAndDossierIdAndPeutEcrireTrueAndActifTrue(
                utilisateur.getId(), dossierId);
    }

    public boolean peutSupprimerDocument(Utilisateur utilisateur, Long dossierId) {
        NiveauAcces niveau = permissionResolutionService.resolveOne(utilisateur, "SUPPRIMER_DOCUMENTS");
        if (niveau != NiveauAcces.COMPLET) {
            return false;
        }
        if (ROLES_ACCES_GLOBAL.contains(utilisateur.getRole().getCode())) {
            return true;
        }
        return droitAccesRepository.existsByUtilisateurIdAndDossierIdAndPeutSupprimerTrueAndActifTrue(
                utilisateur.getId(), dossierId);
    }
}
