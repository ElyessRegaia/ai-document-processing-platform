INSERT INTO types_document (
    code,
    libelle,
    description,
    duree_archivage_mois,
    actif
)
VALUES (
    'A_CLASSER',
    'À classer',
    'Document importé en attente de classification et de validation RH',
    NULL,
    TRUE
)
ON CONFLICT (code) DO NOTHING;

INSERT INTO dossiers (
    matricule,
    nom_employe,
    prenom_employe,
    departement,
    poste,
    date_embauche,
    statut
)
SELECT
    employe.matricule,
    employe.nom,
    COALESCE(employe.prenom, ''),
    employe.service,
    employe.fonction,
    employe.date_recrutement,
    CASE
        WHEN LOWER(COALESCE(employe.statut, 'actif')) = 'actif'
            THEN 'ACTIF'
        ELSE 'INACTIF'
    END
FROM employes employe
ON CONFLICT (matricule) DO UPDATE SET
    nom_employe = EXCLUDED.nom_employe,
    prenom_employe = EXCLUDED.prenom_employe,
    departement = EXCLUDED.departement,
    poste = EXCLUDED.poste,
    date_embauche = EXCLUDED.date_embauche,
    statut = EXCLUDED.statut;
