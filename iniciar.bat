@echo off
setlocal
title Gerar APK pelo GitHub Actions
cd /d "%~dp0"

set "REPO=rafael6barbosa/html-to-apk"
set "WORKFLOW_URL=https://github.com/%REPO%/actions/workflows/build-apk.yml"

echo ==========================================
echo   Geracao do APK pelo GitHub Actions
echo ==========================================
echo.

if not exist ".github\workflows\build-apk.yml" (
    echo ERRO: O workflow .github\workflows\build-apk.yml nao foi encontrado.
    goto :erro
)

if not exist ".git\config" (
    echo ERRO: Esta pasta nao parece ser uma copia Git do projeto.
    goto :erro
)

where gh >nul 2>nul
if errorlevel 1 goto :manual

gh auth status >nul 2>nul
if errorlevel 1 goto :manual

echo Iniciando o workflow de compilacao no GitHub...
gh workflow run build-apk.yml --repo "%REPO%" --ref main
if errorlevel 1 (
    echo Nao foi possivel iniciar pelo GitHub CLI. Abrindo a pagina para iniciar manualmente.
    goto :manual
)

echo.
echo Workflow iniciado. Abrindo a pagina para acompanhar e baixar o APK...
start "" "%WORKFLOW_URL%"
goto :sucesso

:manual
echo Node.js e Java nao precisam estar instalados neste computador.
echo O GitHub Actions instala essas ferramentas e compila o APK na nuvem.
echo.
echo A pagina do workflow sera aberta. No GitHub, clique em:
echo Actions, selecione "Build Android APK", "Run workflow" e confirme.
echo Quando terminar, baixe o artifact "chakra-sadhana-apk" na execucao.
echo.
echo URL: %WORKFLOW_URL%
start "" "%WORKFLOW_URL%"
goto :sucesso

:sucesso
echo.
pause
exit /b 0

:erro
echo.
pause
exit /b 1
