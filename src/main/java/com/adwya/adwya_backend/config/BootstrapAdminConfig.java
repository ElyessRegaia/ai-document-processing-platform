package com.adwya.adwya_backend.config;

import com.adwya.adwya_backend.entity.Role;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.RoleRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;

@Component
@RequiredArgsConstructor
public class BootstrapAdminConfig implements ApplicationRunner {

    private final UtilisateurRepository utilisateurRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;

    @Value("${adwya.bootstrap.admin.enabled}")
    private boolean enabled;

    @Value("${adwya.bootstrap.admin.email}")
    private String email;

    @Value("${adwya.bootstrap.admin.password}")
    private String password;

    @Value("${adwya.bootstrap.admin.nom}")
    private String nom;

    @Value("${adwya.bootstrap.admin.prenom}")
    private String prenom;

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        if (!enabled || utilisateurRepository.existsByEmail(email)) {
            return;
        }

        if (!StringUtils.hasText(email) || !StringUtils.hasText(password)) {
            throw new IllegalStateException(
                    "BOOTSTRAP_ADMIN_EMAIL et BOOTSTRAP_ADMIN_PASSWORD "
                            + "sont obligatoires quand le bootstrap est activé"
            );
        }

        Role role = roleRepository.findByCode("SUPER_ADMIN")
                .orElseThrow(() -> new IllegalStateException(
                        "Le rôle SUPER_ADMIN est absent de la base"
                ));

        Utilisateur admin = new Utilisateur();
        admin.setNom(nom);
        admin.setPrenom(prenom);
        admin.setEmail(email);
        admin.setMotDePasse(passwordEncoder.encode(password));
        admin.setRole(role);
        admin.setStatut("Actif");

        utilisateurRepository.save(admin);
    }
}
