CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS document_chunks (
    id BIGSERIAL PRIMARY KEY,
    document_id BIGINT NOT NULL,
    document_version INTEGER NOT NULL DEFAULT 1,
    chunk_index INTEGER NOT NULL,
    contenu TEXT NOT NULL,
    start_position INTEGER,
    end_position INTEGER,
    embedding vector(384) NOT NULL,
    modele_embedding VARCHAR(150) NOT NULL
        DEFAULT 'intfloat/multilingual-e5-small',
    contenu_hash VARCHAR(64),
    date_creation TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    date_maj TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_document_chunks_document
        FOREIGN KEY (document_id)
        REFERENCES documents(id)
        ON DELETE CASCADE,
    CONSTRAINT uq_document_chunks
        UNIQUE (
            document_id,
            document_version,
            chunk_index,
            modele_embedding
        )
);

CREATE INDEX IF NOT EXISTS idx_document_chunks_document_id
    ON document_chunks(document_id);

CREATE INDEX IF NOT EXISTS idx_document_chunks_document_version
    ON document_chunks(document_id, document_version);

CREATE INDEX IF NOT EXISTS idx_document_chunks_embedding_hnsw
    ON document_chunks
    USING hnsw (embedding vector_cosine_ops);
