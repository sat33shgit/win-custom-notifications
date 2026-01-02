# Battery Monitor with Custom Notification
# Displays a centered notification when battery is low

Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Windows.Forms

# Configuration
$script:NotificationShown = $false
$script:LastNotificationTime = [DateTime]::MinValue
$script:NotificationCooldownMinutes = 5
$script:WasCharging = $false
$script:CheckIntervalSeconds = 10

# Get Windows battery saver threshold
function Get-LowBatteryThreshold {
    # Method 1: Registry (fastest)
    try {
        $activeScheme = (Get-ItemProperty -Path "HKLM:\SYSTEM\CurrentControlSet\Control\Power" -Name "ActivePowerScheme" -ErrorAction Stop).ActivePowerScheme
        $batterySaverPath = "HKLM:\SYSTEM\CurrentControlSet\Control\Power\User\PowerSchemes\$activeScheme\e73a048d-bf27-4f12-9731-8b2076e8891f\1e133d45-a325-48da-8769-14ae6dc1170a"
        
        if (Test-Path $batterySaverPath) {
            $dcValue = (Get-ItemProperty -Path $batterySaverPath -Name "DCSettingIndex" -ErrorAction Stop).DCSettingIndex
            if ($dcValue -gt 0 -and $dcValue -le 100) { return [int]$dcValue }
        }
    } catch { }
    
    # Method 2: powercfg command
    try {
        $output = powercfg /q SCHEME_CURRENT SUB_ENERGYSAVER ESBATTTHRESHOLD 2>$null
        $dcLine = $output | Select-String "Current DC Power Setting Index:" | Select-Object -First 1
        if ($dcLine) {
            $hexValue = ($dcLine -split ":")[-1].Trim()
            $decValue = [Convert]::ToInt32($hexValue, 16)
            if ($decValue -gt 0 -and $decValue -le 100) { return $decValue }
        }
    } catch { }
    
    return 30  # Default
}

# Get battery status using fastest available method
function Get-BatteryStatus {
    # Use .NET method first (fastest)
    try {
        $powerStatus = [System.Windows.Forms.SystemInformation]::PowerStatus
        if ($powerStatus.BatteryChargeStatus -ne 'NoSystemBattery') {
            return @{
                Percentage = [int]($powerStatus.BatteryLifePercent * 100)
                IsCharging = $powerStatus.PowerLineStatus -eq 'Online'
                IsPresent = $true
            }
        }
    } catch { }
    
    # Fallback to WMI
    try {
        $battery = Get-CimInstance -ClassName Win32_Battery -ErrorAction Stop
        if ($battery) {
            return @{
                Percentage = [int]$battery.EstimatedChargeRemaining
                IsCharging = $battery.BatteryStatus -eq 2 -or $battery.BatteryStatus -eq 6
                IsPresent = $true
            }
        }
    } catch { }
    
    return @{ Percentage = 100; IsCharging = $true; IsPresent = $false }
}

# Check if currently charging (optimized for timer use)
function Test-IsCharging {
    try {
        return [System.Windows.Forms.SystemInformation]::PowerStatus.PowerLineStatus -eq 'Online'
    } catch {
        return $false
    }
}

# Show custom notification window
function Show-BatteryNotification {
    param([int]$BatteryPercentage)
    
    $xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Low Battery Warning" WindowStyle="None" AllowsTransparency="True"
        Background="Transparent" Topmost="True" ShowInTaskbar="False"
        WindowStartupLocation="CenterScreen" Width="520" Height="340">
    <Border Background="#F0111111" CornerRadius="20" BorderBrush="#FFFF4444" BorderThickness="3" ClipToBounds="True">
        <Border.Effect>
            <DropShadowEffect BlurRadius="20" ShadowDepth="0" Color="Black" Opacity="0.6"/>
        </Border.Effect>
        <Grid Margin="30,25">
            <Grid.RowDefinitions>
                <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/><RowDefinition Height="Auto"/>
                <RowDefinition Height="Auto"/>
            </Grid.RowDefinitions>
            <Viewbox Grid.Row="0" Width="80" Height="50" Margin="0,0,0,10">
                <Canvas Width="100" Height="60">
                    <Rectangle Canvas.Left="5" Canvas.Top="10" Width="80" Height="40" 
                               Stroke="#FFFF4444" StrokeThickness="4" RadiusX="5" RadiusY="5" Fill="Transparent"/>
                    <Rectangle Canvas.Left="85" Canvas.Top="20" Width="10" Height="20" Fill="#FFFF4444" RadiusX="2" RadiusY="2"/>
                    <Rectangle Canvas.Left="10" Canvas.Top="15" Width="30" Height="30" Fill="#FFFF4444" RadiusX="3" RadiusY="3"/>
                </Canvas>
            </Viewbox>
            <TextBlock Grid.Row="1" Text="⚠ LOW BATTERY WARNING" FontSize="26" FontWeight="Bold" 
                       Foreground="#FFFF4444" HorizontalAlignment="Center" Margin="0,5,0,8"/>
            <TextBlock Grid.Row="2" Text="$BatteryPercentage% Remaining" FontSize="34" FontWeight="Bold" 
                       Foreground="White" HorizontalAlignment="Center" Margin="0,5,0,8"/>
            <TextBlock Grid.Row="3" Text="Please connect your charger soon!" FontSize="15" 
                       Foreground="#CCCCCC" HorizontalAlignment="Center" Margin="0,5,0,15"/>
            <Button Grid.Row="4" x:Name="DismissButton" Content="DISMISS" FontSize="14" FontWeight="Bold"
                    Foreground="White" Background="#55FFFFFF" BorderThickness="0" Padding="40,12"
                    HorizontalAlignment="Center" Cursor="Hand" Margin="0,5,0,0">
                <Button.Template>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" CornerRadius="8" Padding="{TemplateBinding Padding}">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                    </ControlTemplate>
                </Button.Template>
            </Button>
        </Grid>
    </Border>
</Window>
"@

    try {
        $window = [Windows.Markup.XamlReader]::Load([System.Xml.XmlReader]::Create([System.IO.StringReader]::new($xaml)))
        
        $window.FindName("DismissButton").Add_Click({ $window.Close() })
        
        # Auto-dismiss when charger plugged in
        $timer = New-Object System.Windows.Threading.DispatcherTimer
        $timer.Interval = [TimeSpan]::FromSeconds(1)
        $timer.Add_Tick({
            if (Test-IsCharging) { $timer.Stop(); $window.Close() }
        })
        $timer.Start()
        
        $window.Add_Closed({ $timer.Stop() })
        
        # Fade-in animation
        $window.Opacity = 0
        $window.Add_Loaded({
            $anim = New-Object System.Windows.Media.Animation.DoubleAnimation(0, 1, [TimeSpan]::FromMilliseconds(300))
            $window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $anim)
        })
        
        [System.Media.SystemSounds]::Exclamation.Play()
        $window.ShowDialog() | Out-Null
    } catch { }
}

# Write to log file
function Write-Log {
    param([string]$Message)
    $logFile = Join-Path $PSScriptRoot "BatteryMonitor.log"
    "[$((Get-Date).ToString('yyyy-MM-dd HH:mm:ss'))] $Message" | Add-Content -Path $logFile -ErrorAction SilentlyContinue
}

# Main monitoring loop
function Start-BatteryMonitor {
    $threshold = Get-LowBatteryThreshold
    Write-Log "Battery Monitor Started (Threshold: $threshold%)"
    
    while ($true) {
        try {
            $battery = Get-BatteryStatus
            
            if (-not $battery.IsPresent) {
                Start-Sleep -Seconds 60
                continue
            }
            
            $percentage = $battery.Percentage
            $isCharging = $battery.IsCharging
            $justUnplugged = $script:WasCharging -and (-not $isCharging)
            
            # Determine if notification should show
            $shouldNotify = $false
            if ($percentage -le $threshold -and -not $isCharging) {
                $timeSinceLastNotification = (Get-Date) - $script:LastNotificationTime
                if ($justUnplugged -or -not $script:NotificationShown -or 
                    $timeSinceLastNotification.TotalMinutes -ge $script:NotificationCooldownMinutes) {
                    $shouldNotify = $true
                }
            }
            
            # Reset flags when appropriate
            if ($isCharging -or $percentage -gt $threshold) {
                $script:NotificationShown = $false
                if ($isCharging) { $script:LastNotificationTime = [DateTime]::MinValue }
            }
            
            $script:WasCharging = $isCharging
            
            # Show notification
            if ($shouldNotify) {
                Write-Log "LOW BATTERY: $percentage%"
                $script:NotificationShown = $true
                $script:LastNotificationTime = Get-Date
                Show-BatteryNotification -BatteryPercentage $percentage
            }
        } catch {
            Write-Log "Error: $_"
        }
        
        Start-Sleep -Seconds $script:CheckIntervalSeconds
    }
}

# Start
Start-BatteryMonitor
