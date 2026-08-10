@echo off
setlocal

set "PROJECT_ROOT=%~dp0.."
set "NEO4J_ENV=%PROJECT_ROOT%\neo4j\.env"
set "NEO4J_COMPOSE=%PROJECT_ROOT%\neo4j\compose.yaml"

if not exist "%NEO4J_ENV%" (
  echo Fichier manquant : neo4j\.env
  echo Copiez neo4j\.env.example puis choisissez un mot de passe local.
  exit /b 1
)

findstr /X /C:"NEO4J_PASSWORD=CHANGE_ME_BEFORE_START" "%NEO4J_ENV%" >nul
if not errorlevel 1 (
  echo Remplacez CHANGE_ME_BEFORE_START dans neo4j\.env avant de continuer.
  exit /b 1
)

echo Demarrage de Neo4j...
docker compose --env-file "%NEO4J_ENV%" -f "%NEO4J_COMPOSE%" up -d
if errorlevel 1 exit /b 1

echo.
echo Neo4j Browser : http://localhost:7474
echo Connexion Bolt : bolt://localhost:7687
docker compose --env-file "%NEO4J_ENV%" -f "%NEO4J_COMPOSE%" ps
