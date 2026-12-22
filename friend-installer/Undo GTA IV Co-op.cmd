@echo off
setlocal DisableDelayedExpansion
title GTA IV Co-op - Undo
set "ICOOP_HOME=%~dp0"
powershell.exe -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Undo GTA IV Co-op.ps1" %*
set "ICOOP_STATUS=%ERRORLEVEL%"
echo.
echo Undo exit code: %ICOOP_STATUS%
if not defined IVCOOP_NOPAUSE pause
exit /b %ICOOP_STATUS%
