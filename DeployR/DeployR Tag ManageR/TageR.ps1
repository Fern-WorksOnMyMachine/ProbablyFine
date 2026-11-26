# DeployR Tag ManageR - PowerShell 7 / WPF / Windows
# Standalone: imports DeployR.Utility and connects automatically.
# Changes ContentItem tags only, not ContentItemVersion tags.
# No automatic writes: preview and explicit confirmation are required.

# CONFIGURATION
$DeployRModule = 'C:\Program Files\2Pint Software\DeployR\Client\PSModules\DeployR.Utility'
$DeployRPasscode = 'ChangeMe'

if ($PSVersionTable.PSVersion.Major -lt 7 -or $env:OS -ne 'Windows_NT') {
    throw 'Run this script using PowerShell 7 on Windows.'
}
if ([System.Threading.Thread]::CurrentThread.GetApartmentState() -ne 'STA') {
    throw 'WPF requires STA. Start with: pwsh.exe -STA -File "C:\Path\DeployR-TagManager.ps1"'
}
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase

# Connect before opening the GUI; stop if authentication fails.
try {
    Import-Module $DeployRModule -ErrorAction Stop
    Connect-DeployR -Passcode $DeployRPasscode -ErrorAction Stop
} catch {
    throw "DeployR connection failed: $($_.Exception.Message)"
}

[xml]$xaml = @'
<Window xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" Title="DeployR Tag ManageR" WindowStyle="None" ResizeMode="CanResize" Height="790" Width="1200" MinHeight="610" MinWidth="840" WindowStartupLocation="CenterScreen" Background="#0B1220" Foreground="#E5EDF8" FontFamily="Segoe UI">
 <Window.Resources>
  <Style TargetType="Button"><Setter Property="Background" Value="#22334C"/><Setter Property="Foreground" Value="#F2F6FD"/><Setter Property="BorderThickness" Value="0"/><Setter Property="Padding" Value="15,9"/><Setter Property="Margin" Value="0,0,8,0"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
    <Border x:Name="ButtonSurface" Background="{TemplateBinding Background}" CornerRadius="4" Padding="{TemplateBinding Padding}">
     <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center" RecognizesAccessKey="True"/>
    </Border>
    <ControlTemplate.Triggers>
     <Trigger Property="IsEnabled" Value="False"><Setter TargetName="ButtonSurface" Property="Opacity" Value="0.55"/></Trigger>
     <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="ButtonSurface" Property="Opacity" Value="0.85"/></Trigger>
    </ControlTemplate.Triggers>
   </ControlTemplate></Setter.Value></Setter>
  </Style>
  <Style TargetType="TextBox"><Setter Property="Background" Value="#121F31"/><Setter Property="Foreground" Value="#F2F6FD"/><Setter Property="BorderBrush" Value="#344761"/><Setter Property="Padding" Value="9,8"/><Setter Property="FontSize" Value="14"/></Style>
  <SolidColorBrush x:Key="{x:Static SystemColors.HighlightBrushKey}" Color="#24517B"/>
  <SolidColorBrush x:Key="{x:Static SystemColors.InactiveSelectionHighlightBrushKey}" Color="#24517B"/>
  <SolidColorBrush x:Key="{x:Static SystemColors.InactiveSelectionHighlightTextBrushKey}" Color="#FFFFFF"/>
  <Style TargetType="DataGridColumnHeader">
   <Setter Property="Background" Value="#22334C"/><Setter Property="Foreground" Value="#B9CDE4"/>
   <Setter Property="BorderBrush" Value="#344761"/><Setter Property="BorderThickness" Value="0,0,1,0"/>
   <Setter Property="Padding" Value="9,0"/><Setter Property="FontWeight" Value="SemiBold"/>
  </Style>
  <Style TargetType="DataGridRow">
   <Setter Property="Foreground" Value="#E5EDF8"/>
   <Style.Triggers>
    <Trigger Property="IsSelected" Value="True">
     <Setter Property="Background" Value="#24517B"/><Setter Property="Foreground" Value="White"/>
    </Trigger>
   </Style.Triggers>
  </Style>
  <Style TargetType="DataGridCell">
   <Setter Property="BorderThickness" Value="0"/><Setter Property="Foreground" Value="{Binding Foreground, RelativeSource={RelativeSource AncestorType=DataGridRow}}"/>
   <Style.Triggers><Trigger Property="IsSelected" Value="True"><Setter Property="Background" Value="#24517B"/><Setter Property="Foreground" Value="White"/></Trigger></Style.Triggers>
  </Style>
  <Style TargetType="ScrollBar">
   <Setter Property="Background" Value="#19283B"/><Setter Property="Foreground" Value="#52708D"/>
  </Style>
  <Style TargetType="DataGrid"><Setter Property="Background" Value="#111D2D"/><Setter Property="Foreground" Value="#E5EDF8"/><Setter Property="RowBackground" Value="#111D2D"/><Setter Property="AlternatingRowBackground" Value="#19283B"/><Setter Property="BorderThickness" Value="0"/><Setter Property="GridLinesVisibility" Value="None"/><Setter Property="HeadersVisibility" Value="Column"/><Setter Property="CanUserAddRows" Value="False"/><Setter Property="AutoGenerateColumns" Value="False"/><Setter Property="SelectionMode" Value="Extended"/><Setter Property="SelectionUnit" Value="FullRow"/><Setter Property="RowHeight" Value="33"/><Setter Property="ColumnHeaderHeight" Value="37"/></Style>
 </Window.Resources>
 <DockPanel LastChildFill="True">
  <Border DockPanel.Dock="Top" Background="#162438" Height="38" Name="TitleBar">
   <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="42"/><ColumnDefinition Width="42"/></Grid.ColumnDefinitions>
    <TextBlock Text="  DeployR Tag ManageR" VerticalAlignment="Center" FontWeight="SemiBold" Foreground="#4FD1C5" FontSize="13"/>
    <Button Name="MinButton" Grid.Column="1" Content="&#x2013;" Margin="0" Padding="0" Background="Transparent" FontSize="17"/>
    <Button Name="CloseButton" Grid.Column="2" Content="&#xD7;" Margin="0" Padding="0" Background="#804251" FontSize="18"/>
   </Grid>
  </Border>
 <Grid Margin="24"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
  <StackPanel Grid.Row="0" Margin="0,0,0,20"><TextBlock Text="DeployR Tag ManageR" Foreground="#4FD1C5" FontSize="13" FontWeight="Bold"/><TextBlock Text="Content tagging, without the chaos." FontSize="27" FontWeight="SemiBold" Margin="0,5,0,4"/><TextBlock Text="Search by wildcard. Select exact items. Preview every change." Foreground="#9CB0C8" FontSize="13"/></StackPanel>
  <Border Grid.Row="1" Background="#162438" CornerRadius="10" Padding="15" Margin="0,0,0,14">
   <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
    <StackPanel Margin="0,0,12,0"><TextBlock Text="SEARCH CONTENT ITEMS" Foreground="#9CB0C8" FontWeight="Bold" FontSize="11" Margin="0,0,0,6"/><TextBox Name="SearchBox" Text="" ToolTip="Contains search; wildcards * and ? also supported"/></StackPanel>
    <StackPanel Grid.Column="1" Margin="0,0,12,0"><TextBlock Text="FILTER BY TAG" Foreground="#9CB0C8" FontWeight="Bold" FontSize="11" Margin="0,0,0,6"/><TextBox Name="TagSearchBox" Text="" ToolTip="Matches existing tags; contains search and * ? supported"/></StackPanel>
    <Button Name="SearchButton" Grid.Column="2" Content="Search" Background="#24517B" Margin="0,22,8,0"/>
    <Button Name="RefreshButton" Grid.Column="3" Content="Reload from DeployR" Margin="0,22,0,0"/>
   </Grid>
  </Border>
  <Grid Grid.Row="2" Margin="0,0,0,10"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><TextBlock Name="CountText" Text="Not loaded" Foreground="#9CB0C8" VerticalAlignment="Center"/><Button Name="SelectVisibleButton" Grid.Column="1" Content="Select all results"/><Button Name="ClearSelectionButton" Grid.Column="2" Content="Clear selection" Margin="0"/></Grid>
  <Border Grid.Row="3" Background="#111D2D" CornerRadius="10" Padding="6"><DataGrid Name="ItemsGrid" IsReadOnly="True"><DataGrid.Columns><DataGridTextColumn Header="CONTENT ITEM" Binding="{Binding Name}" Width="2.5*"/><DataGridTextColumn Header="CURRENT TAGS" Binding="{Binding TagsText}" Width="1.5*"/><DataGridTextColumn Header="STATE" Binding="{Binding State}" Width="95"/></DataGrid.Columns></DataGrid></Border>
  <Border Grid.Row="4" Background="#162438" CornerRadius="10" Padding="15" Margin="0,14,0,10"><Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><StackPanel><TextBlock Text="TAG TO MANAGE" Foreground="#9CB0C8" FontWeight="Bold" FontSize="11" Margin="0,0,0,6"/><TextBox Name="TagBox" Text=""/></StackPanel><Button Name="AddButton" Grid.Column="1" Content="+ Preview add" Background="#24517B" Margin="12,22,8,0"/><Button Name="RemoveButton" Grid.Column="2" Content="- Preview remove" Background="#804251" Margin="0,22,0,0"/></Grid></Border>
  <Grid Grid.Row="5"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions><TextBlock Name="StatusText" Text="Ready. Load content to begin." Foreground="#A7BED6" TextWrapping="Wrap"/><TextBlock Grid.Row="1" Text="SAFETY: Exact ID selection  •  Preview before write  •  Existing tags preserved  •  Read-only items skipped  •  Content Item only" Foreground="#6E879F" FontSize="11" Margin="0,8,0,0" TextWrapping="Wrap"/></Grid>
  <Grid Name="DialogOverlay" Grid.RowSpan="6" Panel.ZIndex="100" Visibility="Collapsed" Background="#B9000712">
   <Border Width="530" MaxWidth="530" MaxHeight="490" HorizontalAlignment="Center" VerticalAlignment="Center" Background="#162438" BorderBrush="#38516E" BorderThickness="1" CornerRadius="12" Padding="24">
    <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
     <StackPanel Grid.Row="0" Margin="0,0,0,16"><TextBlock Name="DialogEyebrow" Text="DEPLOYR TAG MANAGER" FontSize="11" FontWeight="Bold" Foreground="#7EACC9"/><TextBlock Name="DialogTitle" Text="Confirm changes" FontSize="22" FontWeight="SemiBold" Foreground="#F2F6FD" Margin="0,6,0,0"/></StackPanel>
     <ScrollViewer Grid.Row="1" MaxHeight="305" VerticalScrollBarVisibility="Auto"><TextBlock Name="DialogBody" TextWrapping="Wrap" FontSize="13" Foreground="#C8D8E9" LineHeight="21"/></ScrollViewer>
     <StackPanel Grid.Row="2" Orientation="Horizontal" HorizontalAlignment="Right" Margin="0,20,0,0"><Button Name="DialogCancel" Content="Cancel" Background="#283C56" MinWidth="105"/><Button Name="DialogConfirm" Content="Confirm" Background="#24517B" MinWidth="120" Margin="0"/></StackPanel>
    </Grid>
   </Border>
  </Grid>
 </Grid>
</DockPanel>
</Window>
'@
$reader = [System.Xml.XmlNodeReader]::new($xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)
# Application-specific taskbar/window icon. Does not change PowerShell globally.
# Keep TageR.ico next to this script.
$IconFile = "$PSScriptRoot\TageR.ico"
if (Test-Path -LiteralPath $IconFile -PathType Leaf) {
    try {
        $IconUri = [System.Uri]::new($IconFile, [System.UriKind]::Absolute)
        $window.Icon = [System.Windows.Media.Imaging.BitmapFrame]::Create($IconUri)
    } catch {
        Write-Warning "Unable to load TageR icon: $($_.Exception.Message)"
    }
} else {
    Write-Warning "TageR.ico not found next to script: $IconFile"
}
# Keep native resize borders without the bright Windows title bar.
$chrome = [System.Windows.Shell.WindowChrome]::new()
$chrome.CaptionHeight = 0
$chrome.ResizeBorderThickness = [System.Windows.Thickness]::new(6)
$chrome.GlassFrameThickness = [System.Windows.Thickness]::new(0)
[System.Windows.Shell.WindowChrome]::SetWindowChrome($window, $chrome)
$controls = @{}
foreach ($name in 'SearchBox','TagSearchBox','TitleBar','MinButton','CloseButton','SearchButton','RefreshButton','SelectVisibleButton','ClearSelectionButton','CountText','ItemsGrid','TagBox','AddButton','RemoveButton','StatusText','DialogOverlay','DialogEyebrow','DialogTitle','DialogBody','DialogCancel','DialogConfirm') {
    $controls[$name] = $window.FindName($name)
}
$script:allItems = @()
$script:rows = [System.Collections.ObjectModel.ObservableCollection[object]]::new()
$controls.ItemsGrid.ItemsSource = $script:rows
$script:busy = $false

function Set-Status([string]$message) { $controls.StatusText.Text = $message }
# In-window modal keeps the main window visually unchanged while confirmation is open.
# A nested dispatcher frame waits for a deliberate choice without opening a native MessageBox.
function Show-ThemeDialog([string]$title, [string]$message, [bool]$confirm = $false, [string]$tone = 'Info') {
    $controls.DialogTitle.Text = $title
    $controls.DialogBody.Text = $message
    $controls.DialogEyebrow.Text = if ($tone -eq 'Error') { 'ERROR' } elseif ($tone -eq 'Warning') { 'REVIEW CHANGES' } else { 'DEPLOYR TAG MANAGER' }
    $controls.DialogCancel.Visibility = if ($confirm) { 'Visible' } else { 'Collapsed' }
    $controls.DialogConfirm.Content = if ($confirm) { 'Apply changes' } else { 'OK' }
    $controls.DialogOverlay.Visibility = 'Visible'
    $frame = [System.Windows.Threading.DispatcherFrame]::new()
    $script:dialogResult = $false
    $onConfirm = [System.Windows.RoutedEventHandler]{ $script:dialogResult = $true; $frame.Continue = $false }
    $onCancel = [System.Windows.RoutedEventHandler]{ $script:dialogResult = $false; $frame.Continue = $false }
    $controls.DialogConfirm.Add_Click($onConfirm)
    $controls.DialogCancel.Add_Click($onCancel)
    try {
        $controls.DialogConfirm.Focus() | Out-Null
        [System.Windows.Threading.Dispatcher]::PushFrame($frame)
        return $script:dialogResult
    } finally {
        $controls.DialogConfirm.Remove_Click($onConfirm)
        $controls.DialogCancel.Remove_Click($onCancel)
        $controls.DialogOverlay.Visibility = 'Collapsed'
    }
}
function Show-Error([string]$message) {
    Set-Status $message
    Show-ThemeDialog 'Something went wrong' $message $false 'Error' | Out-Null
}
function Set-Busy([bool]$value) {
    $script:busy = $value
    foreach ($name in 'SearchButton','RefreshButton','AddButton','RemoveButton','SelectVisibleButton','ClearSelectionButton') {
        $controls[$name].IsEnabled = -not $value
    }
    $window.Cursor = if ($value) { [System.Windows.Input.Cursors]::Wait } else { [System.Windows.Input.Cursors]::Arrow }
}
function Render-Results {
    $nameText = $controls.SearchBox.Text.Trim()
    $tagText = $controls.TagSearchBox.Text.Trim()
    $namePattern = "*$nameText*"
    $tagPattern = "*$tagText*"
    $script:rows.Clear()
    foreach ($item in $script:allItems) {
        if ([string]$item.name -notlike $namePattern) { continue }
        if ($tagText -and -not @($item.tags | Where-Object { [string]$_ -like $tagPattern }).Count) { continue }
        $tags = @($item.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) })
        $state = if ($item.readOnly -eq $true) { 'Read-only' } else { 'Editable' }
        $script:rows.Add([pscustomobject]@{
            Id = [string]$item.id
            Name = [string]$item.name
            TagsText = ($tags -join ', ')
            State = $state
        })
    }
    $controls.CountText.Text = "Showing $($script:rows.Count) of $($script:allItems.Count) content items  |  Selected: 0"
    Set-Status "Search complete: $($script:rows.Count) matching items."
}
function Load-Items {
    if ($script:busy) { return }
    Set-Busy $true
    try {
        Set-Status 'Loading Content Items from DeployR...'
        $window.Dispatcher.Invoke([Action]{}, [System.Windows.Threading.DispatcherPriority]::Background)
        $script:allItems = @(Get-DeployRMetadata -Type ContentItem -ErrorAction Stop | Where-Object { $null -ne $_ -and $_.id })
        Render-Results
    } catch { Show-Error "Unable to load DeployR metadata: $($_.Exception.Message)" }
    finally { Set-Busy $false }
}
function Invoke-TagPreview([string]$operation) {
    if ($script:busy) { return }
    $tag = $controls.TagBox.Text.Trim()
    if ([string]::IsNullOrWhiteSpace($tag)) { Show-Error 'Enter a tag first.'; return }
    $selected = @($controls.ItemsGrid.SelectedItems | ForEach-Object { $_ })
    if ($selected.Count -eq 0) { Show-Error 'Select one or more Content Items first.'; return }
    $changes = [System.Collections.Generic.List[object]]::new()
    $skipped = [System.Collections.Generic.List[string]]::new()
    Set-Busy $true
    try {
        # Fresh read by ID prevents overwriting stale tags from the search snapshot.
        foreach ($row in $selected) {
            try {
                $item = Get-DeployRMetadata -Type ContentItem -Id $row.Id -ErrorAction Stop
                if ($null -eq $item) { throw 'Item not returned by server' }
                if ($item.readOnly -eq $true) { $skipped.Add("$($row.Name): read-only"); continue }
                $oldTags = @($item.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
                $exists = $oldTags -contains $tag
                if ($operation -eq 'Add' -and $exists) { $skipped.Add("$($row.Name): tag already exists"); continue }
                if ($operation -eq 'Remove' -and -not $exists) { $skipped.Add("$($row.Name): tag not present"); continue }
                $changes.Add([pscustomobject]@{ Id = $row.Id; Name = $row.Name; Before = ($oldTags -join ', ') })
            } catch { $skipped.Add("$($row.Name): ERROR $($_.Exception.Message)") }
        }
        if ($changes.Count -eq 0) {
            Show-ThemeDialog 'No changes needed' "Skipped: $($skipped.Count)" | Out-Null
            Set-Status 'No changes needed.'
            return
        }
        $examples = @($changes | Select-Object -First 12 | ForEach-Object { "  - $($_.Name)" }) -join "`n"
        if ($changes.Count -gt 12) { $examples += "`n  ... and $($changes.Count - 12) more" }
        $verb = if ($operation -eq 'Add') { 'ADD' } else { 'REMOVE' }
        $message = "PREVIEW ONLY`n`nOperation: $verb tag '$tag'`nItems to change: $($changes.Count)`nAlready correct/read-only/errors: $($skipped.Count)`n`n$examples`n`nOnly Content Item tags are affected. Existing unrelated tags will be preserved.`n`nApply these changes to DeployR?"
        $answer = Show-ThemeDialog 'Review tag changes' $message $true 'Warning'
        if (-not $answer) { Set-Status 'Cancelled. Nothing changed.'; return }
        $ok = 0; $failed = [System.Collections.Generic.List[string]]::new(); $unchanged = 0
        foreach ($change in $changes) {
            try {
                # Re-read immediately before writing; never send the stale preview object.
                $item = Get-DeployRMetadata -Type ContentItem -Id $change.Id -ErrorAction Stop
                if ($null -eq $item -or $item.readOnly -eq $true) { throw 'Item unavailable or read-only' }
                $currentTags = @($item.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
                if ($operation -eq 'Add') {
                    if ($currentTags -contains $tag) { $unchanged++; continue }
                    $newTags = @($currentTags) + @($tag)
                } else {
                    if ($currentTags -notcontains $tag) { $unchanged++; continue }
                    $newTags = @($currentTags | Where-Object { $_ -ine $tag })
                }
                $item | Add-Member -NotePropertyName tags -NotePropertyValue ([string[]]$newTags) -Force
                $null = $item | Set-DeployRMetadata -Type ContentItem -ErrorAction Stop
                # Verify server state after the write.
                $verified = Get-DeployRMetadata -Type ContentItem -Id $change.Id -ErrorAction Stop
                $isPresent = @($verified.tags) -contains $tag
                if (($operation -eq 'Add' -and -not $isPresent) -or ($operation -eq 'Remove' -and $isPresent)) {
                    throw 'Post-write verification failed'
                }
                $ok++
            } catch { $failed.Add("$($change.Name): $($_.Exception.Message)") }
        }
        $summary = "Verified updates: $ok`nSkipped before write: $($skipped.Count)`nUnchanged during write: $unchanged`nFailed/verification errors: $($failed.Count)"
        if ($failed.Count -gt 0) { $summary += "`n`n" + (@($failed | Select-Object -First 15) -join "`n") }
        Set-Status ($summary -replace "`n", '  |  ')
        Show-ThemeDialog 'Update results' $summary $false $(if ($failed.Count) { 'Warning' } else { 'Info' }) | Out-Null
        # Reload results so tags shown are server data, not optimistic UI state.
        $script:allItems = @(Get-DeployRMetadata -Type ContentItem -ErrorAction Stop | Where-Object { $null -ne $_ -and $_.id })
        Render-Results
        Set-Status ($summary -replace "`n", '  |  ')
    } catch { Show-Error "Operation failed: $($_.Exception.Message)" }
    finally { Set-Busy $false }
}
$controls.SearchButton.Add_Click({ Render-Results })
$controls.RefreshButton.Add_Click({ Load-Items })
$controls.SearchBox.Add_KeyDown({ if ($_.Key -eq 'Return') { Render-Results } })
$controls.TagSearchBox.Add_KeyDown({ if ($_.Key -eq 'Return') { Render-Results } })
$controls.MinButton.Add_Click({ $window.WindowState = 'Minimized' })
$controls.CloseButton.Add_Click({ $window.Close() })
$controls.TitleBar.Add_MouseLeftButtonDown({ if ($_.ClickCount -eq 2) { $window.WindowState = if ($window.WindowState -eq 'Maximized') { 'Normal' } else { 'Maximized' } } else { $window.DragMove() } })
$controls.SelectVisibleButton.Add_Click({ $controls.ItemsGrid.SelectAll() })
$controls.ClearSelectionButton.Add_Click({ $controls.ItemsGrid.UnselectAll() })
$controls.ItemsGrid.Add_SelectionChanged({
    $controls.CountText.Text = "Showing $($script:rows.Count) of $($script:allItems.Count) content items  |  Selected: $($controls.ItemsGrid.SelectedItems.Count)"
})
$controls.AddButton.Add_Click({ Invoke-TagPreview 'Add' })
$controls.RemoveButton.Add_Click({ Invoke-TagPreview 'Remove' })

$window.Add_ContentRendered({ Load-Items })
$null = $window.ShowDialog()
