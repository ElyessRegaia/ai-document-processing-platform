-- The Employees page and /api/employes endpoints use this dedicated
-- permission.  It was referenced by the integrated application code but
-- was missing from the restored database, so the sidebar filtered the page
-- out even for administrators.
INSERT INTO permissions (code, libelle, ordre)
VALUES ('GESTION_EMPLOYES', 'Gestion des employés', 17)
ON CONFLICT (code) DO NOTHING;

-- Preserve the access policy that existed before the permission refactor:
-- SUPER_ADMIN and RH manage employees; the other roles do not see this page
-- unless their role matrix is explicitly changed later by an administrator.
INSERT INTO role_permissions (role_id, permission_id, niveau)
SELECT
    role.id,
    permission.id,
    CASE
        WHEN role.code IN ('SUPER_ADMIN', 'RH') THEN 'COMPLET'
        ELSE 'AUCUN'
    END
FROM roles role
CROSS JOIN permissions permission
WHERE permission.code = 'GESTION_EMPLOYES'
ON CONFLICT (role_id, permission_id) DO NOTHING;
