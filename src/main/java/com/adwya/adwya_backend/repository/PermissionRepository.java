package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.Permission;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface PermissionRepository extends JpaRepository<Permission, Long> {
    List<Permission> findAllByOrderByOrdreAsc();
    Optional<Permission> findByCode(String code);
}
