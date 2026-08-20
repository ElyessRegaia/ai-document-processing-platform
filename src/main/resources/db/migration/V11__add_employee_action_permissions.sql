-- The personnel page already contains the create, edit and delete controls,
-- but these dedicated permission codes were omitted from the integrated
-- database. Angular therefore hid the controls for every user.
INSERT INTO permissions (code, libelle, ordre)
VALUES
    ('CREER_EMPLOYE', 'Créer un employé', 18),
    ('MODIFIER_EMPLOYE', 'Modifier un employé', 19),
    ('SUPPRIMER_EMPLOYE', 'Supprimer un employé', 20)
ON CONFLICT (code) DO NOTHING;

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
WHERE permission.code IN (
    'CREER_EMPLOYE',
    'MODIFIER_EMPLOYE',
    'SUPPRIMER_EMPLOYE'
)
ON CONFLICT (role_id, permission_id) DO NOTHING;
