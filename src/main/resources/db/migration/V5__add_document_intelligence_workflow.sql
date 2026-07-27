ALTER TABLE documents
    ADD COLUMN type_document_propose VARCHAR(50),
    ADD COLUMN dossier_propose_id BIGINT REFERENCES dossiers(id),
    ADD COLUMN statut_traitement VARCHAR(30) NOT NULL DEFAULT 'A_ANALYSER',
    ADD COLUMN statut_validation VARCHAR(30) NOT NULL DEFAULT 'EN_ATTENTE',
    ADD COLUMN score_classification NUMERIC(6, 5),
    ADD COLUMN score_completude NUMERIC(6, 5),
    ADD COLUMN score_matching NUMERIC(6, 5),
    ADD COLUMN resultat_analyse TEXT,
    ADD COLUMN erreur_traitement TEXT,
    ADD COLUMN date_traitement TIMESTAMP,
    ADD COLUMN valide_par BIGINT REFERENCES utilisateurs(id),
    ADD COLUMN date_validation TIMESTAMP;

CREATE INDEX idx_documents_traitement
    ON documents(statut_traitement);

CREATE INDEX idx_documents_validation
    ON documents(statut_validation);

CREATE INDEX idx_documents_dossier_propose
    ON documents(dossier_propose_id);
