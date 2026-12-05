@echo off
setlocal EnableDelayedExpansion
set "ERR=0"
set "AUTO="
if not "%~1"=="" set "AUTO=1"
title Modo Prova - Controle do arquivo HOSTS

rem ============================================================
rem  hosts_modo_prova.bat
rem  1) ATIVAR   : guarda o hosts atual e aplica o hosts_prova.txt
rem  2) RESTAURAR: devolve o hosts exatamente como estava antes
rem
rem  Coloque na MESMA pasta deste .bat o arquivo: hosts_prova.txt
rem  (o arquivo de bloqueios). Execute como Administrador.
rem ============================================================

set "HOSTS=%SystemRoot%\System32\drivers\etc\hosts"
set "PASTA=%~dp0"
set "PROVA=%PASTA%hosts_prova.txt"
set "BACKUP=%SystemRoot%\System32\drivers\etc\hosts.original_backup"
set "LOG=%PASTA%hosts_modo_prova.log"

rem ---- Verifica administrador ----
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo.
    echo [ERRO] Execute este arquivo como ADMINISTRADOR.
    echo        Clique com o botao direito ^> Executar como administrador.
    echo.
    if not defined AUTO pause
    exit /b 1
)

rem ---- Aceita argumento: ativar / restaurar (para uso automatico) ----
if /i "%~1"=="ativar"    goto ATIVAR
if /i "%~1"=="restaurar" goto RESTAURAR

:MENU
cls
echo ==========================================
echo    MODO PROVA - ARQUIVO HOSTS
echo ==========================================
echo.
if exist "%BACKUP%" (
    echo  Situacao: MODO PROVA ATIVO ^(backup do original existe^)
) else (
    echo  Situacao: hosts normal ^(sem backup pendente^)
)
echo.
echo  [1] ATIVAR   modo prova  ^(aplica os bloqueios^)
echo  [2] RESTAURAR hosts original
echo  [3] Ver hosts atual
echo  [0] Sair
echo.
set /p OPC=Escolha: 
if "%OPC%"=="1" goto ATIVAR
if "%OPC%"=="2" goto RESTAURAR
if "%OPC%"=="3" goto VER
if "%OPC%"=="0" exit /b 0
goto MENU

:ATIVAR
if not exist "%PROVA%" (
    echo.
    echo [ERRO] Arquivo nao encontrado: %PROVA%
    echo        Salve o arquivo de bloqueios com o nome hosts_prova.txt
    echo        na mesma pasta deste .bat.
    echo.
    if not defined AUTO pause
    set "ERR=1"
    goto FIM
)

rem Faz backup SOMENTE se ainda nao existe (evita sobrescrever o original
rem com o hosts ja bloqueado se rodar ATIVAR duas vezes).
if exist "%BACKUP%" (
    echo [AVISO] Ja existe backup do original. Mantendo o backup existente.
) else (
    attrib -r -s -h "%HOSTS%" >nul 2>&1
    copy /y "%HOSTS%" "%BACKUP%" >nul
    if errorlevel 1 (
        echo [ERRO] Falha ao criar o backup. Abortado, hosts nao foi alterado.
        if not defined AUTO pause
        set "ERR=1"
        goto FIM
    )
    echo [OK] Backup criado: %BACKUP%
)

attrib -r -s -h "%HOSTS%" >nul 2>&1
copy /y "%PROVA%" "%HOSTS%" >nul
if errorlevel 1 (
    echo [ERRO] Falha ao gravar o novo hosts.
    if not defined AUTO pause
    set "ERR=1"
    goto FIM
)

ipconfig /flushdns >nul 2>&1
echo [OK] Bloqueios aplicados e cache DNS limpo.
echo      Reinicie os navegadores para valer.
echo %date% %time% - ATIVADO  >> "%LOG%"
echo.
if /i "%~1"=="ativar" goto FIM
if not defined AUTO pause
goto MENU

:RESTAURAR
if exist "%BACKUP%" (
    attrib -r -s -h "%HOSTS%" >nul 2>&1
    copy /y "%BACKUP%" "%HOSTS%" >nul
    if errorlevel 1 (
        echo [ERRO] Falha ao restaurar a partir do backup.
        if not defined AUTO pause
        set "ERR=1"
        goto FIM
    )
    del /f /q "%BACKUP%" >nul 2>&1
    echo [OK] hosts restaurado a partir do backup ^(como estava antes^).
) else (
    echo [AVISO] Backup nao encontrado. Gravando o hosts PADRAO do Windows.
    call :HOSTS_PADRAO
    echo [OK] hosts padrao gravado.
)

ipconfig /flushdns >nul 2>&1
echo [OK] Cache DNS limpo. Reinicie os navegadores.
echo %date% %time% - RESTAURADO >> "%LOG%"
echo.
if /i "%~1"=="restaurar" goto FIM
if not defined AUTO pause
goto MENU

:VER
cls
echo ===== %HOSTS% =====
echo.
more "%HOSTS%"
echo.
if not defined AUTO pause
goto MENU

rem ------------------------------------------------------------
rem  Recria o hosts padrao da Microsoft (usado se nao houver backup)
rem ------------------------------------------------------------
:HOSTS_PADRAO
attrib -r -s -h "%HOSTS%" >nul 2>&1
> "%HOSTS%" (
    echo # Copyright ^(c^) 1993-2009 Microsoft Corp.
    echo #
    echo # This is a sample HOSTS file used by Microsoft TCP/IP for Windows.
    echo #
    echo # This file contains the mappings of IP addresses to host names. Each
    echo # entry should be kept on an individual line. The IP address should
    echo # be placed in the first column followed by the corresponding host name.
    echo # The IP address and the host name should be separated by at least one
    echo # space.
    echo #
    echo # Additionally, comments ^(such as these^) may be inserted on individual
    echo # lines or following the machine name denoted by a '#' symbol.
    echo #
    echo # For example:
    echo #
    echo #      102.54.94.97     rhino.acme.com          # source server
    echo #       38.25.63.10     x.acme.com              # x client host
    echo.
    echo # localhost name resolution is handled within DNS itself.
    echo #	127.0.0.1       localhost
    echo #	::1             localhost
)
exit /b 0

:FIM
endlocal & exit /b %ERR%
