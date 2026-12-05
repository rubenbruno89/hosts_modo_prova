@echo off
setlocal EnableDelayedExpansion
title Modo Prova - Execucao remota (PsExec)

rem ============================================================
rem  psexec_modo_prova.bat
rem  Ativa ou restaura o modo prova (hosts) em VARIAS maquinas
rem  a partir de uma unica maquina, usando o PsExec.
rem
rem  Uso:   psexec_modo_prova.bat            (menu)
rem         psexec_modo_prova.bat ativar
rem         psexec_modo_prova.bat restaurar
rem
rem  Requisitos:
rem   - Executar como administrador do dominio / das maquinas
rem   - psexec.exe (Sysinternals) no PATH ou na mesma pasta
rem   - maquinas.txt (um nome ou IP por linha) na mesma pasta
rem   - hosts_modo_prova.bat e hosts_prova.txt numa pasta de rede
rem     legivel pelas maquinas (ex.: \\SERVIDOR\scripts)
rem ============================================================

rem ---------- CONFIGURACAO (edite aqui) ----------
set "PSEXEC=psexec.exe"
set "LISTA=%~dp0maquinas.txt"
set "REMOTO=\\SERVIDOR\scripts\hosts_modo_prova.bat"
rem Opcional: credenciais. Ex.: set "CRED=-u DOMINIO\admin"   (a senha sera pedida)
set "CRED="
rem -----------------------------------------------

set "LOG=%~dp0psexec_modo_prova.log"
set "FALHAS=%~dp0maquinas_com_falha.txt"

rem ---- Verifica o PsExec ----
where "%PSEXEC%" >nul 2>&1
if errorlevel 1 if not exist "%PSEXEC%" (
    echo [ERRO] psexec.exe nao encontrado. Coloque-o nesta pasta ou no PATH.
    echo        Download: https://learn.microsoft.com/sysinternals/downloads/psexec
    pause
    exit /b 1
)

rem ---- Cria a lista de exemplo se nao existir ----
if not exist "%LISTA%" (
    > "%LISTA%" (
        echo # Um nome de maquina ou IP por linha. Linhas com # sao ignoradas.
        echo LAB-PC01
        echo LAB-PC02
        echo LAB-PC03
    )
    echo [AVISO] Criei o arquivo de exemplo: %LISTA%
    echo         Edite com os nomes das maquinas do laboratorio e rode de novo.
    pause
    exit /b 1
)

if /i "%~1"=="ativar"    set "ACAO=ativar"    & goto EXECUTAR
if /i "%~1"=="restaurar" set "ACAO=restaurar" & goto EXECUTAR

:MENU
cls
echo ==========================================
echo    MODO PROVA - EXECUCAO REMOTA (PsExec)
echo ==========================================
echo.
echo  Lista : %LISTA%
echo  Script: %REMOTO%
echo.
echo  [1] ATIVAR   modo prova em todas as maquinas
echo  [2] RESTAURAR hosts original em todas
echo  [3] VERIFICAR situacao de cada maquina
echo  [4] TESTAR conexao ^(ping^) com a lista
echo  [0] Sair
echo.
set /p OPC=Escolha: 
if "%OPC%"=="1" set "ACAO=ativar"    & goto EXECUTAR
if "%OPC%"=="2" set "ACAO=restaurar" & goto EXECUTAR
if "%OPC%"=="3" set "SUB=VERIFICA1"  & goto PERCORRER
if "%OPC%"=="4" set "SUB=PING1"      & goto PERCORRER
if "%OPC%"=="0" exit /b 0
goto MENU

:EXECUTAR
set "TOTAL=0" & set "OK=0" & set "FALHA=0" & set "OFF=0"
if exist "%FALHAS%" del /q "%FALHAS%" >nul 2>&1
echo.
echo === %ACAO% em todas as maquinas de %LISTA% ===
echo.
echo %date% %time% - INICIO %ACAO% >> "%LOG%"
for /f "usebackq eol=# tokens=1" %%M in ("%LISTA%") do call :UM %%M
echo.
echo ------------------------------------------
echo  Total: %TOTAL%   OK: %OK%   Falha: %FALHA%   Offline: %OFF%
echo ------------------------------------------
echo %date% %time% - FIM %ACAO%: total=%TOTAL% ok=%OK% falha=%FALHA% offline=%OFF% >> "%LOG%"
if exist "%FALHAS%" (
    echo  Maquinas com problema salvas em: %FALHAS%
    echo  Dica: copie esse arquivo para maquinas.txt e rode de novo.
)
echo.
if /i "%~1"=="ativar"    exit /b %FALHA%
if /i "%~1"=="restaurar" exit /b %FALHA%
pause
goto MENU

:UM
set "PC=%~1"
set /a TOTAL+=1
ping -n 1 -w 1500 %PC% >nul 2>&1
if errorlevel 1 (
    echo [OFFLINE] %PC%
    set /a OFF+=1
    >>"%FALHAS%" echo %PC%
    echo %date% %time% - %PC% OFFLINE >> "%LOG%"
    goto :EOF
)
"%PSEXEC%" \\%PC% -accepteula -nobanner -s -h %CRED% cmd /c ""%REMOTO%" %ACAO%" >nul 2>&1
if errorlevel 1 (
    echo [FALHA]   %PC%
    set /a FALHA+=1
    >>"%FALHAS%" echo %PC%
    echo %date% %time% - %PC% FALHA %ACAO% >> "%LOG%"
) else (
    echo [OK]      %PC%
    set /a OK+=1
    echo %date% %time% - %PC% OK %ACAO% >> "%LOG%"
)
goto :EOF

:PERCORRER
echo.
for /f "usebackq eol=# tokens=1" %%M in ("%LISTA%") do call :%SUB% %%M
echo.
pause
goto MENU

:PING1
ping -n 1 -w 1500 %~1 >nul 2>&1
if errorlevel 1 (echo [OFFLINE] %~1) else (echo [ONLINE]  %~1)
goto :EOF

:VERIFICA1
ping -n 1 -w 1500 %~1 >nul 2>&1
if errorlevel 1 (
    echo [OFFLINE]     %~1
    goto :EOF
)
rem Se existir o backup do hosts, o modo prova esta ATIVO
"%PSEXEC%" \\%~1 -accepteula -nobanner -s %CRED% cmd /c "dir /b %%SystemRoot%%\System32\drivers\etc\hosts.original_backup" >nul 2>&1
if errorlevel 1 (echo [NORMAL]      %~1) else (echo [MODO PROVA]  %~1)
goto :EOF
