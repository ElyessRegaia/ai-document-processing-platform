@echo off
setlocal

set "PROJECT_ROOT=%~dp0.."
call "%PROJECT_ROOT%\scripts\set-local-env.cmd"
if errorlevel 1 exit /b 1

"%PROJECT_ROOT%\.venv\Scripts\python.exe" ^
  "%PROJECT_ROOT%\scripts\sync_knowledge_graph.py"
