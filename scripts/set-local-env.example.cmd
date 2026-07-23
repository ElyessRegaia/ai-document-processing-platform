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

rem Active ces variables uniquement pour créer le premier compte local.
set "BOOTSTRAP_ADMIN_ENABLED=false"
set "BOOTSTRAP_ADMIN_EMAIL="
set "BOOTSTRAP_ADMIN_PASSWORD="
set "BOOTSTRAP_ADMIN_NOM=Administrateur"
set "BOOTSTRAP_ADMIN_PRENOM=Local"
