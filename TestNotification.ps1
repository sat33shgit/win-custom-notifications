# Test Script - Shows the notification for testing
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

$testPercentage = 15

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
            <TextBlock Grid.Row="2" Text="$testPercentage% Remaining" FontSize="34" FontWeight="Bold" 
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
    
    $window.Opacity = 0
    $window.Add_Loaded({
        $anim = New-Object System.Windows.Media.Animation.DoubleAnimation(0, 1, [TimeSpan]::FromMilliseconds(300))
        $window.BeginAnimation([System.Windows.UIElement]::OpacityProperty, $anim)
    })
    
    [System.Media.SystemSounds]::Exclamation.Play()
    $window.ShowDialog() | Out-Null
} catch { Write-Host "Error: $_" -ForegroundColor Red }
