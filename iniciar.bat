@echo off
setlocal
title Conversao HTML para APK
cd /d "%~dp0"

echo ==========================================
echo   Conversao do projeto para APK Android
echo ==========================================
echo.

where node >nul 2>nul
if errorlevel 1 (
    echo ERRO: Node.js nao foi encontrado. Instale o Node.js e tente novamente.
    goto :erro
)

where npm >nul 2>nul
if errorlevel 1 (
    echo ERRO: npm nao foi encontrado. Reinstale o Node.js com o npm incluido.
    goto :erro
)

where java >nul 2>nul
if errorlevel 1 (
    echo ERRO: Java nao foi encontrado. Instale um JDK compativel e tente novamente.
    goto :erro
)

if not exist "package.json" (
    echo ERRO: package.json nao foi encontrado. Execute este arquivo na pasta do projeto.
    goto :erro
)

if not exist "package-lock.json" (
    echo ERRO: package-lock.json nao foi encontrado.
    goto :erro
)

if not exist "www\index.html" (
    echo ERRO: www\index.html nao foi encontrado. Nao ha conteudo HTML para converter.
    goto :erro
)

if not exist "android\gradlew.bat" (
    echo ERRO: android\gradlew.bat nao foi encontrado.
    goto :erro
)

if not exist "android\gradle\wrapper\gradle-wrapper.jar" (
    echo ERRO: Gradle Wrapper incompleto. O arquivo gradle-wrapper.jar esta ausente.
    goto :erro
)

if not exist "node_modules\.bin\cap.cmd" (
    echo Dependencias do projeto ausentes. Instalando com npm ci...
    call npm.cmd ci
    if errorlevel 1 (
        echo ERRO: Nao foi possivel instalar as dependencias do projeto.
        goto :erro
    )
)

echo.
echo Sincronizando o conteudo web com o projeto Android...
call npx.cmd cap sync android
if errorlevel 1 (
    echo ERRO: A sincronizacao do Capacitor falhou.
    goto :erro
)

echo.
echo Compilando o APK Release...
pushd "android"
call gradlew.bat --no-daemon assembleRelease
set "BUILD_RESULT=%ERRORLEVEL%"
popd

if not "%BUILD_RESULT%"=="0" (
    echo ERRO: A compilacao Android falhou. Confira as mensagens acima.
    goto :erro
)

if not exist "android\app\build\outputs\apk\release\*.apk" (
    echo ERRO: A compilacao terminou, mas nenhum APK foi encontrado.
    goto :erro
)

echo.
echo Conversao concluida com sucesso!
echo APK gerado em: android\app\build\outputs\apk\release\
echo.
pause
exit /b 0

:erro
echo.
pause
exit /b 1
