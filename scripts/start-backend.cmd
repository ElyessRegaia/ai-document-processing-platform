@echo off
setlocal
cd /d "%~dp0.."

set "MAVEN_USER_HOME=%CD%\.tools\maven-home"

if exist ".tools\jdk17" (
  for /d %%D in (".tools\jdk17\*") do set "JAVA_HOME=%%~fD"
  set "PATH=%JAVA_HOME%\bin;%PATH%"
)

if exist "scripts\set-local-env.cmd" (
  call "scripts\set-local-env.cmd"
)

if not "%~1"=="" (
  set "SERVER_PORT=%~1"
)

if "%DB_PASSWORD%"=="" (
  echo DB_PASSWORD n'est pas configure.
  echo Copie scripts\set-local-env.example.cmd vers scripts\set-local-env.cmd.
  exit /b 1
)

if /I "%DB_PASSWORD%"=="CHANGE_ME" (
  echo DB_PASSWORD contient encore la valeur CHANGE_ME.
  exit /b 1
)

if "%JWT_SECRET%"=="" (
  echo JWT_SECRET n'est pas configure.
  echo Utilise une valeur aleatoire d'au moins 32 caracteres.
  exit /b 1
)

if /I "%JWT_SECRET%"=="CHANGE_ME_WITH_AT_LEAST_32_RANDOM_CHARACTERS" (
  echo JWT_SECRET contient encore la valeur d'exemple.
  exit /b 1
)

echo Backend Spring : http://localhost:8082
call mvnw.cmd spring-boot:run
