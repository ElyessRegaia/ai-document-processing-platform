package com.adwya.adwya_backend.service.impl;

import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.mapper.UtilisateurMapper;
import com.adwya.adwya_backend.repository.RoleRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.service.AuditService;
import com.adwya.adwya_backend.service.NotificationService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.util.Optional;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class UtilisateurServiceImplTest {

    @Mock
    private UtilisateurRepository utilisateurRepository;

    @Mock
    private RoleRepository roleRepository;

    @Mock
    private UtilisateurMapper mapper;

    @Mock
    private PasswordEncoder passwordEncoder;

    @Mock
    private AuditService auditService;

    @Mock
    private NotificationService notificationService;

    @Mock
    private com.adwya.adwya_backend.repository.NotificationRepository notificationRepository;

    @Mock
    private com.adwya.adwya_backend.repository.JournalAuditRepository journalAuditRepository;

    @Mock
    private com.adwya.adwya_backend.repository.DroitAccesRepository droitAccesRepository;

    private UtilisateurServiceImpl utilisateurService;

    @BeforeEach
    void setUp() {
        utilisateurService = new UtilisateurServiceImpl(
                utilisateurRepository,
                roleRepository,
                mapper,
                passwordEncoder,
                auditService,
                notificationService,
                notificationRepository,
                journalAuditRepository,
                droitAccesRepository
        );
    }

    @Test
    void delete_shouldRemoveUserFromRepository() {
        Utilisateur user = new Utilisateur();
        user.setId(42L);
        user.setNom("Doe");
        user.setPrenom("Jane");
        user.setEmail("jane@example.com");
        user.setStatut("Actif");

        when(utilisateurRepository.findById(42L)).thenReturn(Optional.of(user));

        utilisateurService.delete(42L, "admin@example.com", "127.0.0.1");

        verify(utilisateurRepository).delete(user);
        verify(utilisateurRepository, never()).save(any(Utilisateur.class));
    }
}
