@echo off
setlocal

set "PROJECT_ROOT=%~dp0.."
docker compose ^
  --env-file "%PROJECT_ROOT%\neo4j\.env" ^
  -f "%PROJECT_ROOT%\neo4j\compose.yaml" ^
  stop
