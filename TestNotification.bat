@echo off
echo Testing Battery Notification...
echo.
cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0TestNotification.ps1"
pause
