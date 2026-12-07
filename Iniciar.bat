@echo off
:: WinSuporte - Kit Portatil de Suporte TI Windows (Interface Grafica)
:: O proprio script solicita elevacao para Administrador automaticamente.
start "" powershell.exe -NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "%~dp0WinSuporte.ps1"
