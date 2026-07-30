ALTER TABLE documents
    ADD COLUMN mode_import VARCHAR(20) NOT NULL DEFAULT 'SMART',
    ADD COLUMN champs_manuels TEXT;

ALTER TABLE documents
    ADD CONSTRAINT chk_documents_mode_import
    CHECK (mode_import IN ('SMART', 'TARGETED_AI', 'MANUAL'));

CREATE INDEX idx_documents_mode_import
    ON documents(mode_import);
