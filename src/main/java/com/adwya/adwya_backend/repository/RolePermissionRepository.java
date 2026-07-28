package com.adwya.adwya_backend.repository;

import com.adwya.adwya_backend.entity.RolePermission;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface RolePermissionRepository extends JpaRepository<RolePermission, Long> {

    List<RolePermission> findByRoleId(Integer roleId);

    List<RolePermission> findByRole_Code(String roleCode);

    Optional<RolePermission> findByRoleIdAndPermissionId(Integer roleId, Long permissionId);
}
