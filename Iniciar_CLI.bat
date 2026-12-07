@echo off
:: WinSuporte - Kit Portatil de Suporte TI Windows (Modo Terminal / CLI)
:: Verifica se esta como Administrador; se nao, solicita elevacao
net session >nul 2>&1
if %errorlevel% neq 0 (
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)

powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0WinSuporteCLI.ps1"
