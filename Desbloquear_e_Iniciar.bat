@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0' -Recurse -File | Unblock-File"
wscript.exe "%~dp0Iniciar_ShiftDrop.vbs"
exit /b 0
