@echo off
echo ============================================
echo     BATTERY MONITOR - Add to Startup
echo ============================================
echo.
echo This will add Battery Monitor to Windows Startup
echo so it runs automatically when you log in.
echo.

set "STARTUP_FOLDER=%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup"
set "SCRIPT_DIR=%~dp0"
set "VBS_PATH=%SCRIPT_DIR%StartBatteryMonitorHidden.vbs"
set "SHORTCUT_PATH=%STARTUP_FOLDER%\BatteryMonitor.lnk"

echo Method 1: Creating shortcut in Startup folder...

powershell -ExecutionPolicy Bypass -Command "$ws = New-Object -ComObject WScript.Shell; $s = $ws.CreateShortcut('%SHORTCUT_PATH%'); $s.TargetPath = 'wscript.exe'; $s.Arguments = '\"%VBS_PATH%\"'; $s.WorkingDirectory = '%SCRIPT_DIR%'; $s.Description = 'Battery Monitor - Custom Low Battery Notifications'; $s.Save()"

if exist "%SHORTCUT_PATH%" (
    echo.
    echo SUCCESS! Battery Monitor has been added to Windows Startup.
    echo.
    echo Shortcut created at: %SHORTCUT_PATH%
) else (
    echo.
    echo Shortcut creation failed. Trying Method 2...
)

echo.
echo Method 2: Adding to Registry Run key...
reg add "HKCU\Software\Microsoft\Windows\CurrentVersion\Run" /v "BatteryMonitor" /t REG_SZ /d "wscript.exe \"%VBS_PATH%\"" /f

if %errorlevel% equ 0 (
    echo SUCCESS! Registry entry added.
) else (
    echo Failed to add registry entry.
)

echo.
echo ============================================
echo Battery Monitor will now start automatically 
echo when you log into Windows.
echo ============================================
echo.
echo To start it now, run: StartBatteryMonitorHidden.vbs
echo.
pause
