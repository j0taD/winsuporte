@echo off
title WINSUPORTE - REPARO OFFLINE DE BOOT (WinRE)
color 0F

:MENU
cls
echo ====================================================================
echo         WINSUPORTE  ^|  REPARO OFFLINE DO WINDOWS (MODO WINRE)
echo                Kit Portatil de Suporte TI Windows
echo ====================================================================
echo.
echo  [1] Listar discos e letras (conferir onde esta o Windows)
echo  [2] Reconstruir arquivos de boot (bcdboot - UEFI / Legacy)
echo  [3] Reparar setor de inicializacao (bootrec - MBR / Legacy)
echo  [4] Reparar arquivos do sistema offline (SFC)
echo  [5] Reparar imagem do Windows offline (DISM)
echo  [6] Verificar e corrigir erros no disco (CHKDSK /f /r)
echo  [7] Abrir Prompt de Comando livre (CMD)
echo.
echo  [0] Sair / Reiniciar computador
echo.
set "op="
set /p op="Escolha uma opcao: "

if "%op%"=="1" goto LISTAR
if "%op%"=="2" goto BCDBOOT
if "%op%"=="3" goto BOOTREC
if "%op%"=="4" goto SFC_OFF
if "%op%"=="5" goto DISM_OFF
if "%op%"=="6" goto CHKDSK_OFF
if "%op%"=="7" goto CMD_LIVRE
if "%op%"=="0" goto SAIR
goto MENU

:LISTAR
cls
echo Listando volumes disponiveis...
echo list volume | diskpart
echo.
pause
goto MENU

:BCDBOOT
cls
set "letra="
set /p letra="Informe a letra da particao do Windows (ex: C): "
if "%letra%"=="" goto MENU
echo.
echo Reconstruindo arquivos de boot a partir de %letra%:\Windows ...
bcdboot %letra%:\Windows
echo.
pause
goto MENU

:BOOTREC
cls
echo Executando reparo de MBR e BCD...
bootrec /fixmbr
bootrec /fixboot
bootrec /scanos
bootrec /rebuildbcd
echo.
pause
goto MENU

:SFC_OFF
cls
set "letra="
set /p letra="Informe a letra da particao do Windows (ex: C): "
if "%letra%"=="" goto MENU
echo.
echo Rodando SFC offline em %letra%:\Windows ...
sfc /scannow /offbootdir=%letra%:\ /offwindir=%letra%:\Windows
echo.
pause
goto MENU

:DISM_OFF
cls
set "letra="
set /p letra="Informe a letra da particao do Windows (ex: C): "
if "%letra%"=="" goto MENU
echo.
echo Rodando DISM offline em %letra%:\ ...
DISM /Image:%letra%:\ /Cleanup-Image /RestoreHealth
echo.
pause
goto MENU

:CHKDSK_OFF
cls
set "letra="
set /p letra="Informe a letra do disco para verificar (ex: C): "
if "%letra%"=="" goto MENU
echo.
echo Verificando e corrigindo disco %letra%: (pode demorar)...
chkdsk %letra%: /f /r
echo.
pause
goto MENU

:CMD_LIVRE
cls
echo Digite EXIT para voltar ao menu do WinSuporte.
cmd
goto MENU

:SAIR
cls
set "rein="
set /p rein="Deseja reiniciar o computador agora? (S/N): "
if /i "%rein%"=="S" wpeutil reboot
exit /b
