@echo off
title Battery Monitor - Starting...
echo ============================================
echo     BATTERY MONITOR - Custom Notifications
echo ============================================
echo.
echo Starting Battery Monitor...
echo The monitor will run in the background and display
echo a centered notification when battery is low.
echo.
echo Close this window to stop monitoring.
echo.

cd /d "%~dp0"
powershell -ExecutionPolicy Bypass -File "%~dp0BatteryMonitor.ps1"

pause
