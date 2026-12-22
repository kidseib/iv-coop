@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Install iv-coop.ps1" %*
echo.
if not defined IVCOOP_NOPAUSE pause
