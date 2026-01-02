# Battery Monitor - Custom Low Battery Notifications

A Windows application that displays a custom, large, centered notification when your laptop battery is low. Unlike the small Windows notification in the corner, this notification is impossible to miss!

## Features

- **Large Centered Notification** - Big, impossible-to-miss notification displayed in the center of your screen
- **Matches Windows Settings** - Uses your Windows Battery Saver threshold (default: 30%)
- **Smart Auto-Dismiss** - Notification automatically closes when you plug in the charger
- **Power Event Detection** - Shows notification immediately when you unplug with low battery
- **Silent Background Operation** - Runs hidden without a console window
- **Auto-Startup** - Can be configured to start automatically with Windows
- **Sound Alert** - Plays system notification sound

## Files Included

| File | Description |
|------|-------------|
| `BatteryMonitor.ps1` | Main PowerShell script that monitors battery |
| `StartBatteryMonitor.bat` | Start monitor with visible console window |
| `StartBatteryMonitorHidden.vbs` | Start monitor silently (no window) |
| `StopBatteryMonitor.bat` | Stop all running monitor instances |
| `TestNotification.bat` | Test the notification appearance |
| `AddToStartup.bat` | Add monitor to Windows startup |
| `RemoveFromStartup.bat` | Remove monitor from Windows startup |

## Quick Start

### 1. Test the Notification
Double-click `TestNotification.bat` to see what the notification looks like.

### 2. Start Monitoring

**With Console Window (for debugging):**
```
Double-click: StartBatteryMonitor.bat
```

**Silent/Hidden (recommended):**
```
Double-click: StartBatteryMonitorHidden.vbs
```

### 3. Auto-Start with Windows
Run `AddToStartup.bat` to automatically start the monitor when you log in.

## How It Works

1. The monitor checks your battery status every 5 seconds
2. When battery drops below the threshold AND you're on battery power:
   - A large notification appears in the center of your screen
   - A system alert sound plays
3. The notification closes when:
   - You click the **DISMISS** button
   - You plug in the charger (auto-dismiss)
4. When you plug in → unplug while battery is still low, the notification shows again immediately

## Notification Behavior

| Event | Action |
|-------|--------|
| Battery below threshold + On battery | Show notification |
| Charger plugged in | Auto-dismiss notification |
| Charger unplugged (battery still low) | Show notification again |
| Click DISMISS button | Close notification |
| Battery charged above threshold | Reset (will notify again if drops) |

## Configuration

### Change Low Battery Threshold
The monitor uses Windows' built-in Battery Saver setting. To change it:
1. Open **Settings** → **System** → **Power & battery**
2. Expand **Battery saver**
3. Adjust "Turn battery saver on automatically at" (e.g., 30%)

### Modify Notification Cooldown
Edit `BatteryMonitor.ps1` line 12:
```powershell
$script:NotificationCooldownMinutes = 5  # Change this value
```

### Modify Check Interval
Edit `BatteryMonitor.ps1` line 14:
```powershell
$script:CheckIntervalSeconds = 10  # Change this value
```

## Stopping the Monitor

**If console is visible:**
- Close the console window, or
- Press `Ctrl+C`

**If running hidden:**
- Run `StopBatteryMonitor.bat`, or
- Open Task Manager → find `powershell.exe` → End task

## Troubleshooting

### "Execution Policy" Error
If PowerShell scripts are blocked, run this in PowerShell as Administrator:
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

### Notification Not Appearing
1. Make sure you're on battery power (not plugged in)
2. Check that battery is below the threshold (default 30%)
3. Run `TestNotification.bat` to verify notifications work
4. Check `BatteryMonitor.log` for error messages

### Monitor Not Starting at Login
1. Run `AddToStartup.bat` again
2. Check if antivirus is blocking the script
3. Verify the files are in the correct location

### Check if Monitor is Running
Open Task Manager and look for `powershell.exe` processes.

## Log File

The monitor creates `BatteryMonitor.log` in the same folder with timestamped events:
- Monitor start/stop
- Low battery notifications shown
- Errors (if any)

## System Requirements

- Windows 10 or Windows 11
- PowerShell 5.1 or later (included with Windows)
- .NET Framework 4.5 or later (included with Windows)

## Uninstall

1. Run `RemoveFromStartup.bat` to remove from Windows startup
2. Run `StopBatteryMonitor.bat` to stop any running instances
3. Delete the `customNotifications` folder

## License

Free to use and modify for personal use.
