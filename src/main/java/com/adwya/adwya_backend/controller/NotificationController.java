package com.adwya.adwya_backend.controller;

import com.adwya.adwya_backend.dto.NotificationResponseDto;
import com.adwya.adwya_backend.dto.UnreadCountDto;
import com.adwya.adwya_backend.entity.Notification;
import com.adwya.adwya_backend.entity.Utilisateur;
import com.adwya.adwya_backend.repository.NotificationRepository;
import com.adwya.adwya_backend.repository.UtilisateurRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDateTime;

@RestController
@RequestMapping("/api/notifications")
@RequiredArgsConstructor
public class NotificationController {

    private final NotificationRepository notificationRepository;
    private final UtilisateurRepository utilisateurRepository;

    @GetMapping
    public ResponseEntity<Page<NotificationResponseDto>> getAll(
            Authentication authentication,
            @PageableDefault(size = 20, sort = "dateCreation", direction = Sort.Direction.DESC)
            Pageable pageable) {
        Utilisateur user = currentUser(authentication);
        Page<NotificationResponseDto> page = notificationRepository
                .findByUtilisateurIdOrderByDateCreationDesc(user.getId(), pageable)
                .map(this::toDto);
        return ResponseEntity.ok(page);
    }

    @GetMapping("/unread-count")
    public ResponseEntity<UnreadCountDto> getUnreadCount(Authentication authentication) {
        Utilisateur user = currentUser(authentication);
        long count = notificationRepository.countByUtilisateurIdAndLuFalse(user.getId());
        return ResponseEntity.ok(new UnreadCountDto(count));
    }

    @PatchMapping("/{id}/read")
    @Transactional
    public ResponseEntity<Void> markAsRead(
            @PathVariable Long id,
            Authentication authentication) {
        Utilisateur user = currentUser(authentication);
        notificationRepository.markAsRead(id, user.getId(), LocalDateTime.now());
        return ResponseEntity.ok().build();
    }

    @PatchMapping("/read-all")
    @Transactional
    public ResponseEntity<Void> markAllAsRead(Authentication authentication) {
        Utilisateur user = currentUser(authentication);
        notificationRepository.markAllAsRead(user.getId(), LocalDateTime.now());
        return ResponseEntity.ok().build();
    }

    private Utilisateur currentUser(Authentication authentication) {
        return utilisateurRepository.findByEmail(authentication.getName())
                .orElseThrow(() -> new IllegalStateException(
                        "Utilisateur authentifié introuvable"));
    }

    private NotificationResponseDto toDto(Notification n) {
        return new NotificationResponseDto(
                n.getId(),
                n.getType(),
                n.getTitre(),
                n.getMessage(),
                n.getEntite(),
                n.getEntiteId(),
                n.getLien(),
                n.getDeclenchePar(),
                n.isLu(),
                n.getDateCreation(),
                n.getDateLecture()
        );
    }
}
