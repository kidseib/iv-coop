@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0Undo GTA IV Co-op.ps1" %*
if not defined IVCOOP_NOPAUSE pause
