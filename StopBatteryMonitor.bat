@echo off
echo ============================================
echo     BATTERY MONITOR - Stop Service
echo ============================================
echo.
echo Stopping Battery Monitor processes...

powershell -Command "Get-Process powershell -ErrorAction SilentlyContinue | Where-Object {$_.CommandLine -like '*BatteryMonitor*'} | Stop-Process -Force -ErrorAction SilentlyContinue"

echo.
echo Battery Monitor stopped.
echo.
pause
