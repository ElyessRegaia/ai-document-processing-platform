ALTER TABLE types_document
    ADD COLUMN IF NOT EXISTS obligatoire_dossier BOOLEAN NOT NULL DEFAULT FALSE;

UPDATE types_document
SET obligatoire_dossier = TRUE
WHERE code IN ('CONTRAT', 'PIECE_ADMIN');

UPDATE types_document
SET obligatoire_dossier = FALSE
WHERE code = 'A_CLASSER';

COMMENT ON COLUMN types_document.obligatoire_dossier IS
    'Indique si ce type doit être présent au moins une fois dans chaque dossier employé.';
