package com.adwya.adwya_backend.security;

import com.adwya.adwya_backend.entity.NiveauAcces;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import com.adwya.adwya_backend.service.PermissionResolutionService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.security.core.authority.SimpleGrantedAuthority;
import org.springframework.security.core.userdetails.User;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Service;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Service
@RequiredArgsConstructor
public class CustomUserDetailsService implements UserDetailsService {

    private final UtilisateurRepository utilisateurRepository;
    private final PermissionResolutionService permissionResolutionService;

    @Override
    public UserDetails loadUserByUsername(String email) throws UsernameNotFoundException {
        Utilisateur utilisateur = utilisateurRepository.findByEmail(email)
                .orElseThrow(() -> new UsernameNotFoundException("Utilisateur introuvable: " + email));

        return new User(
                utilisateur.getEmail(),
                utilisateur.getMotDePasse(),
                getAuthorities(utilisateur)
        );
    }

    /**
     * Chargé depuis la base à CHAQUE requête authentifiée (pas mis en cache
     * dans le JWT) -> toute modification de permission par l'admin
     * (défaut de rôle OU override individuel) s'applique immédiatement,
     * sans que l'utilisateur ait besoin de se reconnecter.
     */
    private List<GrantedAuthority> getAuthorities(Utilisateur utilisateur) {
        List<GrantedAuthority> authorities = new ArrayList<>();
        authorities.add(new SimpleGrantedAuthority("ROLE_" + utilisateur.getRole().getCode()));

        Map<String, NiveauAcces> effective = permissionResolutionService.resolveForUser(utilisateur);
        effective.forEach((code, niveau) -> {
            if (niveau != NiveauAcces.AUCUN) {
                // ex: PERM_SUPPRIMER_UTILISATEUR_COMPLET, PERM_JOURNAL_AUDIT_LECTURE
                authorities.add(new SimpleGrantedAuthority("PERM_" + code + "_" + niveau.name()));
            }
        });

        return authorities;
    }
}
