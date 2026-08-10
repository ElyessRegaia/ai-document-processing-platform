package com.adwya.adwya_backend.service;

import com.adwya.adwya_backend.entity.Notification;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.NotificationRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
@RequiredArgsConstructor
public class NotificationService {

    private final NotificationRepository notificationRepository;
    private final UtilisateurRepository utilisateurRepository;

    public static final String TYPE_CREATION_EMPLOYE = "CREATION_EMPLOYE";
    public static final String TYPE_ACTIVATION_COMPTE = "ACTIVATION_COMPTE";
    public static final String TYPE_DESACTIVATION_COMPTE = "DESACTIVATION_COMPTE";
    public static final String TYPE_NOUVEAU_DOCUMENT = "NOUVEAU_DOCUMENT";
    public static final String TYPE_DOCUMENT_VALIDE = "DOCUMENT_VALIDE";
    public static final String TYPE_DOCUMENT_REFUSE = "DOCUMENT_REFUSE";
    public static final String TYPE_DOCUMENT_SUPPRIME = "DOCUMENT_SUPPRIME";
    public static final String TYPE_DOCUMENT_EXPIRE_BIENTOT = "DOCUMENT_EXPIRE_BIENTOT";
    public static final String TYPE_ECHEC_OCR = "ECHEC_OCR";
    public static final String TYPE_SUPPRESSION_UTILISATEUR = "SUPPRESSION_UTILISATEUR";
    public static final String TYPE_CREATION_UTILISATEUR_DEPUIS_EMPLOYE = "CREATION_UTILISATEUR_DEPUIS_EMPLOYE";

    private static final List<String> ROLES_CREATION_EMPLOYE = List.of("SUPER_ADMIN");
    private static final List<String> ROLES_ACTIVATION_COMPTE = List.of("SUPER_ADMIN", "RH");
    private static final List<String> ROLES_DESACTIVATION_COMPTE = List.of("SUPER_ADMIN", "RH");
    private static final List<String> ROLES_SUPPRESSION_UTILISATEUR = List.of("SUPER_ADMIN", "RH");
    private static final List<String> ROLES_NOUVEAU_DOCUMENT = List.of("RH", "DIRECTION", "MANAGER");
    private static final List<String> ROLES_DOCUMENT_VALIDE = List.of("RH", "DIRECTION", "MANAGER");
    private static final List<String> ROLES_DOCUMENT_REFUSE = List.of("RH", "DIRECTION", "MANAGER");
    private static final List<String> ROLES_DOCUMENT_SUPPRIME = List.of("RH", "DIRECTION", "MANAGER");
    private static final List<String> ROLES_DOCUMENT_EXPIRE_BIENTOT = List.of("RH", "DIRECTION", "MANAGER");
    private static final List<String> ROLES_ECHEC_OCR = List.of("RH");
    private static final List<String> ROLES_CREATION_UTILISATEUR_DEPUIS_EMPLOYE = List.of("SUPER_ADMIN", "RH");

    /**
     * Envoie une notification à tous les utilisateurs actifs des rôles
     * indiqués, SAUF à l'auteur de l'action lui-même (identifié par
     * declenchePar, qui est son email). Ça évite qu'un admin/RH reçoive
     * une notification pour une action qu'il vient de faire lui-même.
     */
    public void notifyRoles(
            List<String> roleCodes,
            String type,
            String titre,
            String message,
            String entite,
            Long entiteId,
            String lien,
            String declenchePar) {
        List<Utilisateur> destinataires =
                utilisateurRepository.findByRole_CodeInAndStatut(roleCodes, "Actif");

        LocalDateTime now = LocalDateTime.now();
        for (Utilisateur destinataire : destinataires) {
            // NOUVEAU — ne pas notifier l'auteur de l'action lui-même
            if (declenchePar != null && declenchePar.equalsIgnoreCase(destinataire.getEmail())) {
                continue;
            }

            Notification notification = new Notification();
            notification.setUtilisateur(destinataire);
            notification.setType(type);
            notification.setTitre(titre);
            notification.setMessage(message);
            notification.setEntite(entite);
            notification.setEntiteId(entiteId);
            notification.setLien(lien);
            notification.setDeclenchePar(declenchePar);
            notification.setLu(false);
            notification.setDateCreation(now);
            notificationRepository.save(notification);
        }
    }

    public void notifyCreationEmploye(String nomComplet, Long employeId, String declenchePar) {
        notifyRoles(
                ROLES_CREATION_EMPLOYE,
                TYPE_CREATION_EMPLOYE,
                "Nouvel employé créé",
                "La fiche employé de " + nomComplet + " a été créée.",
                "EMPLOYE",
                employeId,
                "/employees/" + employeId,
                declenchePar
        );
    }

    public void notifyActivationCompte(String nomComplet, Long utilisateurId, String declenchePar) {
        notifyRoles(
                ROLES_ACTIVATION_COMPTE,
                TYPE_ACTIVATION_COMPTE,
                "Compte activé",
                "Le compte de " + nomComplet + " a été activé.",
                "UTILISATEUR",
                utilisateurId,
                "/personnel/" + utilisateurId,
                declenchePar
        );
    }

    public void notifyDesactivationCompte(String nomComplet, Long utilisateurId, String declenchePar) {
        notifyRoles(
                ROLES_DESACTIVATION_COMPTE,
                TYPE_DESACTIVATION_COMPTE,
                "Compte désactivé",
                "Le compte de " + nomComplet + " a été désactivé.",
                "UTILISATEUR",
                utilisateurId,
                "/personnel/" + utilisateurId,
                declenchePar
        );
    }

    public void notifySuppressionUtilisateur(String nomComplet, Long utilisateurId, String declenchePar) {
        notifyRoles(
                ROLES_DESACTIVATION_COMPTE,
                TYPE_SUPPRESSION_UTILISATEUR,
                "Compte utilisateur supprimé",
                "Le compte de " + nomComplet + " a été définitivement supprimé.",
                "UTILISATEUR",
                utilisateurId,
                null,
                declenchePar
        );
    }

    public void notifyCreationUtilisateurDepuisEmploye(String nomComplet, Long utilisateurId, String declenchePar) {
        notifyRoles(
                ROLES_CREATION_UTILISATEUR_DEPUIS_EMPLOYE,
                TYPE_CREATION_UTILISATEUR_DEPUIS_EMPLOYE,
                "Compte utilisateur créé depuis un employé",
                "Un compte utilisateur a été créé pour l'employé " + nomComplet + ".",
                "UTILISATEUR",
                utilisateurId,
                "/personnel/" + utilisateurId,
                declenchePar
        );
    }

    public void notifyNouveauDocument(String nomFichier, String employeNom, Long documentId, String declenchePar) {
        notifyRoles(
                ROLES_NOUVEAU_DOCUMENT,
                TYPE_NOUVEAU_DOCUMENT,
                "Nouveau document ajouté",
                "Le document " + nomFichier + " a été ajouté pour " + employeNom + ".",
                "DOCUMENT",
                documentId,
                "/documents/" + documentId,
                declenchePar
        );
    }

    public void notifyDocumentValide(String nomFichier, Long documentId, String declenchePar) {
        notifyRoles(
                ROLES_DOCUMENT_VALIDE,
                TYPE_DOCUMENT_VALIDE,
                "Document validé",
                "Le document " + nomFichier + " a été validé.",
                "DOCUMENT",
                documentId,
                "/documents/" + documentId,
                declenchePar
        );
    }

    public void notifyDocumentRefuse(String nomFichier, Long documentId, String declenchePar) {
        notifyRoles(
                ROLES_DOCUMENT_REFUSE,
                TYPE_DOCUMENT_REFUSE,
                "Document refusé",
                "Le document " + nomFichier + " a été refusé.",
                "DOCUMENT",
                documentId,
                "/documents/" + documentId,
                declenchePar
        );
    }

    public void notifyDocumentSupprime(String nomFichier, Long documentId, String declenchePar) {
        notifyRoles(
                ROLES_DOCUMENT_SUPPRIME,
                TYPE_DOCUMENT_SUPPRIME,
                "Document supprimé",
                "Le document " + nomFichier + " a été supprimé.",
                "DOCUMENT",
                documentId,
                null,
                declenchePar
        );
    }

    public void notifyDocumentExpireBientot(String nomFichier, Long documentId, int joursRestants) {
        notifyRoles(
                ROLES_DOCUMENT_EXPIRE_BIENTOT,
                TYPE_DOCUMENT_EXPIRE_BIENTOT,
                "Document bientôt expiré",
                "Le document " + nomFichier + " expire dans " + joursRestants + " jour(s).",
                "DOCUMENT",
                documentId,
                "/documents/" + documentId,
                "Système (planification automatique)"
        );
    }

    public void notifyEchecOcr(String nomFichier, Long documentId, String raison) {
        notifyRoles(
                ROLES_ECHEC_OCR,
                TYPE_ECHEC_OCR,
                "Échec de l'analyse OCR",
                "L'analyse du document " + nomFichier + " a échoué : " + raison,
                "DOCUMENT",
                documentId,
                "/documents/" + documentId,
                "Système (analyse IA)"
        );
    }
}
