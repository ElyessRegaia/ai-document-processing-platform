@echo off
setlocal
cd /d "%~dp0.."

start "ADWYA - IA FastAPI" cmd /k call scripts\start-ai.cmd
start "ADWYA - Backend Spring" cmd /k call scripts\start-backend.cmd
start "ADWYA - Frontend Angular" cmd /k call scripts\start-frontend.cmd

echo Trois terminaux ont ete ouverts.
echo Frontend : http://localhost:4200
echo Backend  : http://localhost:8082
echo FastAPI  : http://127.0.0.1:8000/docs
