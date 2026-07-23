@echo off
setlocal
cd /d "%~dp0.."

if not exist "node_modules" (
  echo Dependances Angular absentes.
  echo Execute d'abord : npm install
  exit /b 1
)

echo Frontend Angular : http://localhost:4200
call npm start
