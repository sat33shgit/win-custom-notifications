' Battery Monitor - Hidden Launcher
' This script starts the battery monitor without showing a console window
' Double-click this file to run the monitor silently in the background

Set objShell = CreateObject("WScript.Shell")
Set objFSO = CreateObject("Scripting.FileSystemObject")

' Get the directory where this script is located
strScriptPath = objFSO.GetParentFolderName(WScript.ScriptFullName)
strPowerShellScript = strScriptPath & "\BatteryMonitor.ps1"

' Check if the PowerShell script exists
If objFSO.FileExists(strPowerShellScript) Then
    ' Run PowerShell with -NoExit to keep it running, hidden window
    strCommand = "powershell.exe -ExecutionPolicy Bypass -NoProfile -WindowStyle Hidden -Command ""& {Set-Location '" & strScriptPath & "'; & '" & strPowerShellScript & "'}"""
    objShell.Run strCommand, 0, False
Else
    MsgBox "Error: BatteryMonitor.ps1 not found!" & vbCrLf & vbCrLf & "Expected location: " & strPowerShellScript, vbCritical, "Battery Monitor"
End If

Set objShell = Nothing
Set objFSO = Nothing
