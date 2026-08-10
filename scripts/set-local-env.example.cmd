@echo off
rem Copie ce fichier vers scripts\set-local-env.cmd, puis remplace les valeurs.
rem Ne versionne jamais scripts\set-local-env.cmd.

set "DB_URL=jdbc:postgresql://localhost:5432/Adwya"
set "DB_USERNAME=postgres"
set "DB_PASSWORD=CHANGE_ME"
set "SERVER_PORT=8082"

rem Utilise une valeur aléatoire d'au moins 32 caractères.
set "JWT_SECRET=CHANGE_ME_WITH_AT_LEAST_32_RANDOM_CHARACTERS"

set "AI_SERVICE_URL=http://127.0.0.1:8000"
set "CORS_ALLOWED_ORIGINS=http://localhost:4200"

rem Recherche semantique PostgreSQL/pgvector.
set "EMBEDDING_MODEL_PATH=%CD%\models\multilingual-e5-small"
set "EMBEDDING_DEVICE=cpu"
set "EMBEDDING_LOCAL_FILES_ONLY=true"
set "SEARCH_CHUNK_SIZE=1000"
set "SEARCH_CHUNK_OVERLAP=150"
set "SEARCH_DB_POOL_SIZE=5"
set "SEARCH_DB_MAX_OVERFLOW=5"

rem Projection automatique PostgreSQL vers Neo4j.
rem Le mot de passe Neo4j reste dans neo4j\.env et n'est jamais versionne.
set "GRAPH_AUTO_SYNC_ENABLED=true"
set "GRAPH_SYNC_ON_STARTUP=true"
set "GRAPH_SYNC_INTERVAL_SECONDS=300"

rem Assistant GraphRAG et LLM local Ollama.
set "OLLAMA_ENABLED=true"
set "OLLAMA_BASE_URL=http://127.0.0.1:11434"
set "OLLAMA_MODEL=qwen3:4b-instruct"
set "OLLAMA_TIMEOUT_SECONDS=90"

rem Active ces variables uniquement pour créer le premier compte local.
set "BOOTSTRAP_ADMIN_ENABLED=false"
set "BOOTSTRAP_ADMIN_EMAIL="
set "BOOTSTRAP_ADMIN_PASSWORD="
set "BOOTSTRAP_ADMIN_NOM=Administrateur"
set "BOOTSTRAP_ADMIN_PRENOM=Local"
