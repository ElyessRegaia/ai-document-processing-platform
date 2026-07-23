@echo off
setlocal
cd /d "%~dp0.."

if not exist ".venv\Scripts\python.exe" (
  echo Environnement Python introuvable.
  echo Cree-le avec : py -3.11 -m venv .venv
  exit /b 1
)

if not exist "storage\referentiels\personnel.xlsx" (
  echo Referentiel personnel introuvable :
  echo storage\referentiels\personnel.xlsx
  exit /b 1
)

echo Service IA : http://127.0.0.1:8000
".venv\Scripts\python.exe" -m uvicorn backend.main:app --reload --host 127.0.0.1 --port 8000
