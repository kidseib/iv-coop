@echo off
setlocal DisableDelayedExpansion
title GTA IV Co-op Setup 0.11.0
set "ICOOP_HOME=%~dp0"
powershell.exe -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Install iv-coop.ps1" %*
set "ICOOP_STATUS=%ERRORLEVEL%"
echo.
echo Setup exit code: %ICOOP_STATUS%
echo Send INSTALL-LOG.txt if anything failed.
if not defined IVCOOP_NOPAUSE pause
exit /b %ICOOP_STATUS%
