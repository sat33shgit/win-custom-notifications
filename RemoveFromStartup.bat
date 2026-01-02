@echo off
echo ============================================
echo     BATTERY MONITOR - Remove from Startup
echo ============================================
echo.

set "STARTUP_FOLDER=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"
set "SHORTCUT_PATH=%STARTUP_FOLDER%\BatteryMonitor.lnk"

echo Removing startup shortcut...
if exist "%SHORTCUT_PATH%" (
    del "%SHORTCUT_PATH%"
    echo Shortcut removed.
) else (
    echo Shortcut not found.
)

echo.
echo Removing registry entry...
reg delete "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "BatteryMonitor" /f 2>nul
if %errorlevel% equ 0 (
    echo Registry entry removed.
) else (
    echo Registry entry not found.
)

echo.
echo Battery Monitor has been removed from Windows Startup.
echo.
pause
