package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.Notification;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;

public interface NotificationRepository extends JpaRepository<Notification, Long> {

    Page<Notification> findByUtilisateurIdOrderByDateCreationDesc(
            Long utilisateurId, Pageable pageable);

    long countByUtilisateurIdAndLuFalse(Long utilisateurId);

    void deleteByUtilisateurId(Long utilisateurId);

    @Modifying
    @Query("UPDATE Notification n SET n.lu = true, n.dateLecture = :now "
            + "WHERE n.id = :id AND n.utilisateur.id = :utilisateurId AND n.lu = false")
    int markAsRead(
            @Param("id") Long id,
            @Param("utilisateurId") Long utilisateurId,
            @Param("now") LocalDateTime now);

    @Modifying
    @Query("UPDATE Notification n SET n.lu = true, n.dateLecture = :now "
            + "WHERE n.utilisateur.id = :utilisateurId AND n.lu = false")
    int markAllAsRead(
            @Param("utilisateurId") Long utilisateurId,
            @Param("now") LocalDateTime now);
}
