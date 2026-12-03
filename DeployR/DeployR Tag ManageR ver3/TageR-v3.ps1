# DeployR Tag ManageR - PowerShell 7 / WPF / Windows
# Standalone: imports DeployR.Utility and connects automatically.
# Content Item tags and optional per-version management are separate workflows.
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
  <Border Grid.Row="2" Background="#162438" CornerRadius="10" Padding="12,10" Margin="0,0,0,12">
   <Grid><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
    <Grid Grid.Row="0" Margin="0,0,0,10"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
     <TextBlock Name="CountText" Text="Not loaded" Foreground="#9CB0C8" VerticalAlignment="Center" FontWeight="SemiBold"/>
     <Button Name="SelectVisibleButton" Grid.Column="1" Content="Select all" ToolTip="Select all filtered results"/>
     <Button Name="ClearSelectionButton" Grid.Column="2" Content="Clear selection" Margin="0"/>
    </Grid>
    <Grid Grid.Row="1"><Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions>
     <Button Name="EditTagsButton" Grid.Column="0" Content="Edit selected" Background="#197C77" ToolTip="Edit tags for one selected content item"/>
     <Button Name="CopyButton" Grid.Column="1" Content="Copy" ToolTip="Copy selected rows to clipboard"/>
     <Button Name="VersionButton" Grid.Column="2" Content="Manage versions" Background="#197C77" ToolTip="Manage selected item versions"/><Button Name="LogViewerButton" Grid.Column="3" Content="Change log" ToolTip="View locally recorded changes"/>
     <TextBlock Grid.Column="4" Text="DATA TOOLS" Foreground="#6E879F" FontSize="10" FontWeight="Bold" HorizontalAlignment="Right" VerticalAlignment="Center" Margin="0,0,16,0"/>
     <Button Name="ExportMenuButton" Grid.Column="5" Content="Export  &#x25BE;" Background="#24517B" ToolTip="Export filtered results to CSV or HTML">
      <Button.ContextMenu><ContextMenu><MenuItem Header="Export CSV" Name="ExportCsvMenu"/><MenuItem Header="Export HTML" Name="ExportHtmlMenu"/></ContextMenu></Button.ContextMenu>
     </Button>
     <Button Name="ImportCsvButton" Grid.Column="6" Content="Import CSV" Background="#24517B" Margin="0" ToolTip="Preview and synchronize tags from CSV"/>
    </Grid>
   </Grid>
  </Border>
  <Border Grid.Row="3" Background="#111D2D" CornerRadius="10" Padding="6"><DataGrid Name="ItemsGrid" IsReadOnly="True"><DataGrid.ContextMenu><ContextMenu><MenuItem Header="Copy content item name(s)"/><MenuItem Header="Copy tag(s)"/><Separator/><MenuItem Header="Copy selected rows"/></ContextMenu></DataGrid.ContextMenu><DataGrid.Columns><DataGridTextColumn Header="CONTENT ITEM" Binding="{Binding Name}" Width="2.5*"/><DataGridTextColumn Header="CURRENT TAGS" Binding="{Binding TagsText}" Width="1.5*"/><DataGridTextColumn Header="STATE" Binding="{Binding State}" Width="95"/></DataGrid.Columns></DataGrid></Border>
  <Border Grid.Row="4" Background="#162438" CornerRadius="10" Padding="15" Margin="0,14,0,10"><Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/><ColumnDefinition Width="Auto"/></Grid.ColumnDefinitions><StackPanel><TextBlock Text="TAG TO MANAGE" Foreground="#9CB0C8" FontWeight="Bold" FontSize="11" Margin="0,0,0,6"/><TextBox Name="TagBox" Text=""/></StackPanel><Button Name="AddButton" Grid.Column="1" Content="+ Preview add" Background="#24517B" Margin="12,22,8,0"/><Button Name="RemoveButton" Grid.Column="2" Content="- Preview remove" Background="#804251" Margin="0,22,0,0"/></Grid></Border>
  <Grid Grid.Row="5"><Grid.RowDefinitions><RowDefinition Height="Auto"/><RowDefinition Height="Auto"/></Grid.RowDefinitions><TextBlock Name="StatusText" Text="Ready. Load content to begin." Foreground="#A7BED6" TextWrapping="Wrap"/><TextBlock Grid.Row="1" Text="SAFETY: Exact ID selection  •  Preview before write  •  Existing tags preserved  •  Read-only items skipped  •  Content Item tags and separate Version Manager" Foreground="#6E879F" FontSize="11" Margin="0,8,0,0" TextWrapping="Wrap"/></Grid>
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
foreach ($name in 'SearchBox','TagSearchBox','TitleBar','MinButton','CloseButton','SearchButton','RefreshButton','SelectVisibleButton','ClearSelectionButton','CopyButton','ExportMenuButton','ImportCsvButton','EditTagsButton','LogViewerButton','VersionButton','CountText','ItemsGrid','TagBox','AddButton','RemoveButton','StatusText','DialogOverlay','DialogEyebrow','DialogTitle','DialogBody','DialogCancel','DialogConfirm') {
    $controls[$name] = $window.FindName($name)
}
$script:allItems = @()
$script:rows = [System.Collections.ObjectModel.ObservableCollection[object]]::new()
$controls.ItemsGrid.ItemsSource = $script:rows
$script:busy = $false

function Set-Status([string]$message) { $controls.StatusText.Text = $message }

# Local append-only CSV change history, beside the script. No passcode is logged.
$script:ChangeLogPath = "$PSScriptRoot\TageR-Changes.csv"
function Write-ChangeLog([string]$action, [string]$id, [string]$name, [string[]]$before, [string[]]$after, [string]$result, [string]$details = '') {
    try {
        $entry = [pscustomobject]@{
            Timestamp = (Get-Date).ToString('o')
            User = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
            Action = $action
            ContentItemId = $id
            ContentItem = $name
            BeforeTagsJson = (ConvertTo-Json -InputObject ([string[]]$before) -Compress)
            AfterTagsJson = (ConvertTo-Json -InputObject ([string[]]$after) -Compress)
            Result = $result
            Details = $details
        }
        if (Test-Path -LiteralPath $script:ChangeLogPath) {
            $entry | Export-Csv -LiteralPath $script:ChangeLogPath -NoTypeInformation -Append -Encoding utf8BOM -ErrorAction Stop
        } else {
            $entry | Export-Csv -LiteralPath $script:ChangeLogPath -NoTypeInformation -Encoding utf8BOM -ErrorAction Stop
        }
    } catch { Set-Status "WARNING: Could not save change log: $($_.Exception.Message)" }
}
function Set-ContentItemTags([string]$id, [string]$name, [string[]]$desired, [string]$action) {
    $before = @()
    try {
        $item = Get-DeployRMetadata -Type ContentItem -Id $id -ErrorAction Stop
        if ($null -eq $item -or $item.readOnly -eq $true) { throw 'Item missing or read-only' }
        $before = @($item.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
        $item | Add-Member -NotePropertyName tags -NotePropertyValue ([string[]]$desired) -Force
        $null = $item | Set-DeployRMetadata -Type ContentItem -ErrorAction Stop
        $verified = Get-DeployRMetadata -Type ContentItem -Id $id -ErrorAction Stop
        $actual = @($verified.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
        if (@($desired | Where-Object { $actual -notcontains $_ }).Count -gt 0 -or @($actual | Where-Object { $desired -notcontains $_ }).Count -gt 0) { throw 'Post-write verification failed' }
        Write-ChangeLog $action $id $name $before $actual 'Verified'
    } catch {
        Write-ChangeLog $action $id $name $before $desired 'FailedOrUnverified' $_.Exception.Message
        throw
    }
}
function Edit-SelectedTags {
    if ($script:busy) { return }
    $selected = @($controls.ItemsGrid.SelectedItems)
    if ($selected.Count -ne 1) { Show-Error 'Select exactly one Content Item to edit.'; return }
    $row = $selected[0]
    try {
        $item = Get-DeployRMetadata -Type ContentItem -Id $row.Id -ErrorAction Stop
        if ($null -eq $item -or $item.readOnly -eq $true) { Show-Error 'This item cannot be edited.'; return }
        $before = @($item.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
        # A separate modal editor keeps existing main window layout and tag operations intact.
        $editor = [System.Windows.Window]::new()
        $editor.Title = "Edit tags - $($row.Name)"
        $editor.Width = 580; $editor.Height = 480; $editor.MinWidth = 440; $editor.MinHeight = 350
        $editor.WindowStartupLocation = 'CenterOwner'; $editor.Owner = $window
        $editor.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#0B1220')
        $editor.Foreground = [System.Windows.Media.Brushes]::White
        $editor.FontFamily = [System.Windows.Media.FontFamily]::new('Segoe UI')
        $layout = [System.Windows.Controls.DockPanel]::new(); $layout.Margin = [System.Windows.Thickness]::new(20)
        $editor.Content = $layout
        $heading = [System.Windows.Controls.TextBlock]::new(); $heading.Text = "Edit tags for $($row.Name)"; $heading.FontSize = 19; $heading.Margin = [System.Windows.Thickness]::new(0,0,0,12)
        [System.Windows.Controls.DockPanel]::SetDock($heading,'Top'); $layout.Children.Add($heading) | Out-Null
        $hint = [System.Windows.Controls.TextBlock]::new(); $hint.Text = 'One tag per line. Empty editor removes all tags. Changes require preview and confirmation.'; $hint.TextWrapping = 'Wrap'; $hint.Margin = [System.Windows.Thickness]::new(0,0,0,12)
        [System.Windows.Controls.DockPanel]::SetDock($hint,'Top'); $layout.Children.Add($hint) | Out-Null
        $buttons = [System.Windows.Controls.StackPanel]::new(); $buttons.Orientation = 'Horizontal'; $buttons.HorizontalAlignment = 'Right'; $buttons.Margin = [System.Windows.Thickness]::new(0,12,0,0)
        [System.Windows.Controls.DockPanel]::SetDock($buttons,'Bottom'); $layout.Children.Add($buttons) | Out-Null
        $cancel = [System.Windows.Controls.Button]::new(); $cancel.Content = 'Cancel'; $cancel.Padding = [System.Windows.Thickness]::new(16,9,16,9); $cancel.Margin = [System.Windows.Thickness]::new(0,0,10,0)
        $save = [System.Windows.Controls.Button]::new(); $save.Content = 'Preview changes'; $save.Padding = [System.Windows.Thickness]::new(16,9,16,9)
        $buttons.Children.Add($cancel) | Out-Null; $buttons.Children.Add($save) | Out-Null
        $textbox = [System.Windows.Controls.TextBox]::new(); $textbox.AcceptsReturn = $true; $textbox.VerticalScrollBarVisibility = 'Auto'; $textbox.TextWrapping = 'NoWrap'; $textbox.FontSize = 15
        $textbox.Text = $before -join "`r`n"; $layout.Children.Add($textbox) | Out-Null
        $cancel.Add_Click({ $editor.DialogResult = $false })
        $save.Add_Click({ $editor.DialogResult = $true })
        if ($editor.ShowDialog() -ne $true) { return }
        $desired = @($textbox.Text -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique)
        $added = @($desired | Where-Object { $before -notcontains $_ })
        $removed = @($before | Where-Object { $desired -notcontains $_ })
        if ($added.Count -eq 0 -and $removed.Count -eq 0) { Set-Status 'No tag changes needed.'; return }
        $preview = "Content Item: $($row.Name)`n`nADD ($($added.Count)):`n$($added -join ', ')`n`nREMOVE ($($removed.Count)):`n$($removed -join ', ')`n`nApply these changes?"
        if (-not (Show-ThemeDialog 'Preview direct edit' $preview $true 'Warning')) { return }
        Set-Busy $true
        try {
            Set-ContentItemTags ([string]$row.Id) ([string]$row.Name) ([string[]]$desired) 'DirectEdit'
            $script:allItems = @(Get-DeployRMetadata -Type ContentItem -ErrorAction Stop | Where-Object { $null -ne $_ -and $_.id })
            Render-Results
            Set-Status "Verified direct edit for $($row.Name). Change recorded in TageR-Changes.csv."
        } finally { Set-Busy $false }
    } catch { Show-Error "Direct edit failed: $($_.Exception.Message)" }
}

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
    foreach ($name in 'SearchButton','RefreshButton','AddButton','RemoveButton','SelectVisibleButton','ClearSelectionButton','CopyButton','ExportMenuButton','ImportCsvButton','EditTagsButton','LogViewerButton','VersionButton') {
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
                Set-ContentItemTags ([string]$change.Id) ([string]$change.Name) ([string[]]$newTags) "Tag$operation"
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

# Read-only copy and export; CSV import is a separate preview-and-confirm workflow.
function Copy-SelectedRows([string]$mode) {
    $selected = @($controls.ItemsGrid.SelectedItems)
    if ($selected.Count -eq 0) { Set-Status 'Select one or more rows first.'; return }
    $lines = foreach ($row in $selected) {
        switch ($mode) {
            'Name' { [string]$row.Name }
            'Tags' { [string]$row.TagsText }
            default { "$($row.Name)`t$($row.TagsText)`t$($row.State)" }
        }
    }
    try {
        [System.Windows.Clipboard]::SetText(($lines -join "`r`n"))
        Set-Status "Copied $($selected.Count) selected row(s) ($mode)."
    } catch { Show-Error "Copy failed: $($_.Exception.Message)" }
}
function New-SaveDialog([string]$extension, [string]$label) {
    $dialog = [Microsoft.Win32.SaveFileDialog]::new()
    $dialog.Title = $label
    $dialog.Filter = if ($extension -eq 'csv') { 'CSV files (*.csv)|*.csv' } else { 'HTML files (*.html)|*.html' }
    $dialog.DefaultExt = $extension
    $dialog.AddExtension = $true
    $dialog.FileName = 'TageR-' + (Get-Date -Format 'yyyyMMdd-HHmm') + '.' + $extension
    return $dialog
}
function Export-FilteredCsv {
    if ($script:busy) { return }
    if ($script:rows.Count -eq 0) { Set-Status 'Nothing to export.'; return }
    $dialog = New-SaveDialog 'csv' 'Export filtered content tags to CSV'
    if ($dialog.ShowDialog($window) -ne $true) { return }
    try {
        # JSON array preserves commas, semicolons, quotes and Unicode inside tag names.
        $records = foreach ($row in $script:rows) {
            $item = $script:allItems | Where-Object { [string]$_.id -eq [string]$row.Id } | Select-Object -First 1
            if ($null -eq $item) { throw "Cannot find source metadata for $($row.Name)" }
            $tags = @($item.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
            [pscustomobject]@{
                ContentItemId = [string]$row.Id
                ContentItem = [string]$row.Name
                TagsJson = (ConvertTo-Json -InputObject ([string[]]$tags) -Compress -Depth 5)
            }
        }
        $records | Export-Csv -LiteralPath $dialog.FileName -NoTypeInformation -Encoding utf8BOM -Delimiter ',' -ErrorAction Stop
        Set-Status "Exported $(@($records).Count) filtered content items to CSV."
    } catch { Show-Error "CSV export failed: $($_.Exception.Message)" }
}
function Export-FilteredHtml {
    if ($script:busy) { return }
    if ($script:rows.Count -eq 0) { Set-Status 'Nothing to export.'; return }
    $dialog = New-SaveDialog 'html' 'Export filtered TageR results to HTML'
    if ($dialog.ShowDialog($window) -ne $true) { return }
    try {
        $lines = [System.Text.StringBuilder]::new()
        foreach ($row in $script:rows) {
            $name = [System.Net.WebUtility]::HtmlEncode([string]$row.Name)
            $tags = [System.Net.WebUtility]::HtmlEncode([string]$row.TagsText)
            $state = [System.Net.WebUtility]::HtmlEncode([string]$row.State)
            $null = $lines.AppendLine("<tr><td>$name</td><td>$tags</td><td>$state</td></tr>")
        }
        $date = Get-Date -Format 'yyyy-MM-dd HH:mm'
        $count = $script:rows.Count
        $contentFilter = [System.Net.WebUtility]::HtmlEncode($controls.SearchBox.Text.Trim())
        $tagFilter = [System.Net.WebUtility]::HtmlEncode($controls.TagSearchBox.Text.Trim())
        $html = @"
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>TageR Content Report</title><style>
:root{color-scheme:dark}*{box-sizing:border-box}body{margin:0;background:#0b1220;color:#e5edf8;font:14px 'Segoe UI',Arial,sans-serif}.wrap{max-width:1320px;margin:auto;padding:32px 20px}h1{font-size:30px}.brand{color:#4fd1c5;font-weight:bold;letter-spacing:.1em}.muted{color:#9cb0c8}.cards{display:flex;gap:12px;flex-wrap:wrap;margin:24px 0}.card{background:#162438;border:1px solid #293e56;border-radius:12px;padding:18px;min-width:180px}.card strong{display:block;font-size:20px;color:#4fd1c5;margin-top:7px}.panel{background:#162438;border-radius:12px;padding:18px;overflow:auto}table{width:100%;border-collapse:collapse;text-align:left}th{background:#22334c;color:#b9cde4}td,th{padding:12px;border-bottom:1px solid #29384c;vertical-align:top}tr:nth-child(even){background:#19283b}input{background:#101d2e;color:white;border:1px solid #405671;border-radius:7px;padding:10px;width:100%;max-width:420px;margin-bottom:14px}button{background:#24517b;color:white;border:0;border-radius:6px;padding:10px;cursor:pointer}@media print{body{background:white;color:black}.panel,.card{background:white;color:black}input,button{display:none}}
</style></head><body><div class="wrap"><div class="brand">DEPLOYR / TAGER</div><h1>Content inventory</h1><p class="muted">Exported $date</p><button type="button" onclick="window.print()">Print / Save PDF</button><div class="cards"><div class="card">Content items<strong>$count</strong></div><div class="card">Content filter<strong>$contentFilter</strong></div><div class="card">Tag filter<strong>$tagFilter</strong></div></div><div class="panel"><input id="quick" type="search" placeholder="Search exported results" aria-label="Search exported results"><table><thead><tr><th>CONTENT ITEM</th><th>CURRENT TAGS</th><th>STATE</th></tr></thead><tbody id="results">$($lines.ToString())</tbody></table><p class="muted" id="visible"></p></div></div><script>const rows=[...document.querySelectorAll('#results tr')],q=document.querySelector('#quick'),n=document.querySelector('#visible');function filter(){const s=q.value.toLocaleLowerCase();let c=0;rows.forEach(r=>{const ok=r.textContent.toLocaleLowerCase().includes(s);r.hidden=!ok;if(ok)c++});n.textContent=c+' of '+rows.length+' items shown'}q.addEventListener('input',filter);filter();</script></body></html>
"@
        [System.IO.File]::WriteAllText($dialog.FileName, $html, [System.Text.UTF8Encoding]::new($false))
        Set-Status "Exported $count filtered content items to HTML."
    } catch { Show-Error "HTML export failed: $($_.Exception.Message)" }
}
function Import-ContentTagsCsv {
    if ($script:busy) { return }
    $dialog = [Microsoft.Win32.OpenFileDialog]::new()
    $dialog.Title = 'Import TageR tag settings from CSV'
    $dialog.Filter = 'CSV files (*.csv)|*.csv'
    if ($dialog.ShowDialog($window) -ne $true) { return }
    Set-Busy $true
    try {
        $records = @(Import-Csv -LiteralPath $dialog.FileName -Delimiter ',' -Encoding utf8BOM -ErrorAction Stop)
        if ($records.Count -eq 0) { throw 'CSV is empty.' }
        foreach ($col in @('ContentItemId','ContentItem','TagsJson')) {
            if ($records[0].PSObject.Properties.Name -cnotcontains $col) { throw "Missing required column: $col. Use a TageR CSV export." }
        }
        $seen = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
        $plan = [System.Collections.Generic.List[object]]::new()
        $skipped = [System.Collections.Generic.List[string]]::new()
        foreach ($record in $records) {
            $id = [string]$record.ContentItemId
            if ([string]::IsNullOrWhiteSpace($id)) { throw 'CSV contains an empty ContentItemId.' }
            if (-not $seen.Add($id)) { throw "Duplicate ContentItemId in CSV: $id" }
            try {
                $desiredRaw = ConvertFrom-Json -InputObject ([string]$record.TagsJson) -NoEnumerate -ErrorAction Stop
                if ($desiredRaw -isnot [array]) { throw 'TagsJson must be a JSON array, e.g. ["Verkstad"].' }
                $desired = @($desiredRaw | ForEach-Object {
                    if ($_ -isnot [string] -or [string]::IsNullOrWhiteSpace($_)) { throw 'Tag must be a nonempty string.' }
                    [string]$_
                } | Select-Object -Unique)
            } catch { throw "Invalid TagsJson for $id : $($_.Exception.Message)" }
            try {
                # Match by stable ID, not by potentially duplicated or renamed display names.
                $item = Get-DeployRMetadata -Type ContentItem -Id $id -ErrorAction Stop
                if ($null -eq $item -or [string]$item.id -ne $id) { throw 'ID not found on server' }
                if ($item.readOnly -eq $true) { $skipped.Add("$id : read-only"); continue }
                $current = @($item.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ })
                $add = @($desired | Where-Object { $current -notcontains $_ })
                $remove = @($current | Where-Object { $desired -notcontains $_ })
                if ($add.Count -eq 0 -and $remove.Count -eq 0) { $skipped.Add("$id : unchanged"); continue }
                $plan.Add([pscustomobject]@{ Id = $id; Name = [string]$item.name; Desired = [string[]]$desired; Add = [string[]]$add; Remove = [string[]]$remove })
            } catch { $skipped.Add("$id : $($_.Exception.Message)") }
        }
        if ($plan.Count -eq 0) {
            Show-ThemeDialog 'CSV import preview' "No changes needed. Skipped/unchanged: $($skipped.Count)." | Out-Null
            return
        }
        $addCount = @($plan | ForEach-Object { $_.Add }).Count
        $removeCount = @($plan | ForEach-Object { $_.Remove }).Count
        $examples = @($plan | Select-Object -First 10 | ForEach-Object {
            "$($_.Name): +[$($_.Add -join ', ')] -[$($_.Remove -join ', ')]"
        }) -join "`n"
        $message = "CSV rows: $($records.Count)`nItems to update: $($plan.Count)`nTags to add: $addCount`nTags to remove: $removeCount`nSkipped/unchanged: $($skipped.Count)`n`nIMPORT SYNCHRONIZES TAGS EXACTLY.`nTags missing from the CSV will be removed on matched items. Empty [] clears all tags.`nOnly ContentItem tags are changed.`n`n$examples"
        if ($plan.Count -gt 10) { $message += "`n... and $($plan.Count - 10) more" }
        if (-not (Show-ThemeDialog 'Preview CSV import' $message $true 'Warning')) { Set-Status 'CSV import cancelled. No changes made.'; return }
        $ok = 0
        $failures = [System.Collections.Generic.List[string]]::new()
        foreach ($entry in $plan) {
            try {
                # Re-read before each write. Never overwrite read-only items.
                $item = Get-DeployRMetadata -Type ContentItem -Id $entry.Id -ErrorAction Stop
                if ($null -eq $item -or $item.readOnly -eq $true) { throw 'Item missing or read-only' }
                Set-ContentItemTags ([string]$entry.Id) ([string]$entry.Name) ([string[]]$entry.Desired) 'CsvImport' 
                $ok++
            } catch { $failures.Add("$($entry.Id): $($_.Exception.Message)") }
        }
        $summary = "CSV import complete. Verified: $ok. Skipped/unchanged: $($skipped.Count). Failed: $($failures.Count)."
        if ($failures.Count -gt 0) { $summary += "`n" + (@($failures | Select-Object -First 12) -join "`n") }
        try {
            $script:allItems = @(Get-DeployRMetadata -Type ContentItem -ErrorAction Stop | Where-Object { $null -ne $_ -and $_.id })
            Render-Results
        } catch { $summary += "`nReload failed: $($_.Exception.Message)" }
        Set-Status ($summary -replace "`n", ' | ')
        Show-ThemeDialog 'CSV import results' $summary $false $(if ($failures.Count) { 'Warning' } else { 'Info' }) | Out-Null
    } catch { Show-Error "CSV import failed: $($_.Exception.Message)" }
    finally { Set-Busy $false }
}

function Show-ChangeLogViewer {
    try {
        $logWindow = [System.Windows.Window]::new()
        $logWindow.Title = 'TageR | Change history'
        $logWindow.Width = 1100; $logWindow.Height = 660; $logWindow.MinWidth = 750; $logWindow.MinHeight = 440
        $logWindow.Owner = $window; $logWindow.WindowStartupLocation = 'CenterOwner'
        $logWindow.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#0B1220')
        $logWindow.Foreground = [System.Windows.Media.Brushes]::White
        $logWindow.FontFamily = [System.Windows.Media.FontFamily]::new('Segoe UI')

        # Match the borderless, dark main TageR window.
        $logWindow.WindowStyle = [System.Windows.WindowStyle]::None
        $logWindow.ResizeMode = [System.Windows.ResizeMode]::CanResize
        $logChrome = [System.Windows.Shell.WindowChrome]::new()
        $logChrome.CaptionHeight = 0
        $logChrome.ResizeBorderThickness = [System.Windows.Thickness]::new(6)
        $logChrome.GlassFrameThickness = [System.Windows.Thickness]::new(0)
        [System.Windows.Shell.WindowChrome]::SetWindowChrome($logWindow, $logChrome)
        $shell = [System.Windows.Controls.DockPanel]::new()
        $logWindow.Content = $shell
        $topBar = [System.Windows.Controls.Grid]::new()
        $topBar.Height = 42
        $topBar.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#162438')
        $topBar.ColumnDefinitions.Add([System.Windows.Controls.ColumnDefinition]::new()) | Out-Null
        foreach ($i in 1..2) { $c = [System.Windows.Controls.ColumnDefinition]::new(); $c.Width = [System.Windows.GridLength]::Auto; $topBar.ColumnDefinitions.Add($c) | Out-Null }
        [System.Windows.Controls.DockPanel]::SetDock($topBar,'Top'); $shell.Children.Add($topBar) | Out-Null
        $caption = [System.Windows.Controls.TextBlock]::new(); $caption.Text = '  TAGER  /  CHANGE HISTORY'; $caption.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#9CB0C8')
        $caption.FontSize = 12; $caption.FontWeight = 'SemiBold'; $caption.VerticalAlignment = 'Center'; $caption.Margin = [System.Windows.Thickness]::new(14,0,0,0)
        $topBar.Children.Add($caption) | Out-Null
        $minimize = [System.Windows.Controls.Button]::new(); $minimize.Content = '_'; $minimize.Width = 44; $minimize.Height = 42
        $minimize.Background = [System.Windows.Media.Brushes]::Transparent; $minimize.Foreground = [System.Windows.Media.Brushes]::White; $minimize.BorderThickness = [System.Windows.Thickness]::new(0)
        [System.Windows.Controls.Grid]::SetColumn($minimize,1); $topBar.Children.Add($minimize) | Out-Null
        $close = [System.Windows.Controls.Button]::new(); $close.Content = 'X'; $close.Width = 44; $close.Height = 42
        $close.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#804251'); $close.Foreground = [System.Windows.Media.Brushes]::White; $close.BorderThickness = [System.Windows.Thickness]::new(0)
        [System.Windows.Controls.Grid]::SetColumn($close,2); $topBar.Children.Add($close) | Out-Null
        $minimize.Add_Click({ $logWindow.WindowState = 'Minimized' }.GetNewClosure())
        $close.Add_Click({ $logWindow.Close() }.GetNewClosure())
        $topBar.Add_MouseLeftButtonDown({
            if ($_.ClickCount -eq 2) { $logWindow.WindowState = if ($logWindow.WindowState -eq 'Maximized') { 'Normal' } else { 'Maximized' } }
            else { $logWindow.DragMove() }
        }.GetNewClosure())

        $root = [System.Windows.Controls.DockPanel]::new(); $root.Margin = [System.Windows.Thickness]::new(20)
        $shell.Children.Add($root) | Out-Null
        $head = [System.Windows.Controls.StackPanel]::new(); $head.Margin = [System.Windows.Thickness]::new(0,0,0,16)
        [System.Windows.Controls.DockPanel]::SetDock($head,'Top'); $root.Children.Add($head) | Out-Null
        $title = [System.Windows.Controls.TextBlock]::new(); $title.Text = 'CHANGE HISTORY'; $title.FontSize = 23; $title.FontWeight = 'SemiBold'; $title.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#4FD1C5')
        $head.Children.Add($title) | Out-Null
        $summary = [System.Windows.Controls.TextBlock]::new(); $summary.Margin = [System.Windows.Thickness]::new(0,6,0,0); $summary.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#9CB0C8')
        $head.Children.Add($summary) | Out-Null
        $bar = [System.Windows.Controls.DockPanel]::new(); $bar.Margin = [System.Windows.Thickness]::new(0,0,0,12)
        [System.Windows.Controls.DockPanel]::SetDock($bar,'Top'); $root.Children.Add($bar) | Out-Null
        $search = [System.Windows.Controls.TextBox]::new(); $search.FontSize = 14; $search.Padding = [System.Windows.Thickness]::new(10,8,10,8)
        $search.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#111D2D')
        $search.Foreground = [System.Windows.Media.Brushes]::White
        $search.CaretBrush = [System.Windows.Media.Brushes]::White
        $search.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#334A65')
        $search.ToolTip = 'Type to filter the history by item, user, action or tag'; $bar.Children.Add($search) | Out-Null
        $detail = [System.Windows.Controls.TextBox]::new(); $detail.IsReadOnly = $true; $detail.AcceptsReturn = $true; $detail.TextWrapping = 'Wrap'; $detail.VerticalScrollBarVisibility = 'Auto'
        $detail.Height = 155; $detail.Margin = [System.Windows.Thickness]::new(0,12,0,0); $detail.Padding = [System.Windows.Thickness]::new(12)
        $detail.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#162438'); $detail.Foreground = [System.Windows.Media.Brushes]::White
        [System.Windows.Controls.DockPanel]::SetDock($detail,'Bottom'); $root.Children.Add($detail) | Out-Null
        $grid = [System.Windows.Controls.DataGrid]::new(); $grid.IsReadOnly = $true; $grid.AutoGenerateColumns = $false
        $grid.SelectionMode = 'Single'; $grid.HeadersVisibility = 'Column'; $grid.GridLinesVisibility = 'None'
        $grid.RowBackground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#142235')
        $grid.AlternatingRowBackground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#1C3048')
        $grid.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#111D2D')
        $grid.Foreground = [System.Windows.Media.Brushes]::White
        $grid.ColumnHeaderHeight = 38
        $grid.RowHeight = 34
        $headerStyle = [System.Windows.Style]::new([System.Windows.Controls.Primitives.DataGridColumnHeader])
        $headerStyle.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.Control]::BackgroundProperty, [System.Windows.Media.BrushConverter]::new().ConvertFromString('#22334C')))
        $headerStyle.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.Control]::ForegroundProperty, [System.Windows.Media.BrushConverter]::new().ConvertFromString('#B9CDE4')))
        $headerStyle.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.Control]::BorderBrushProperty, [System.Windows.Media.BrushConverter]::new().ConvertFromString('#334A65')))
        $headerStyle.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.Control]::PaddingProperty, [System.Windows.Thickness]::new(10,0,8,0)))
        $headerStyle.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.Control]::FontWeightProperty, [System.Windows.FontWeights]::SemiBold))
        $grid.ColumnHeaderStyle = $headerStyle
        $cellStyle = [System.Windows.Style]::new([System.Windows.Controls.DataGridCell])
        $cellStyle.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.Control]::ForegroundProperty, [System.Windows.Media.Brushes]::White))
        $cellStyle.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.Control]::BorderThicknessProperty, [System.Windows.Thickness]::new(0)))
        $cellStyle.Setters.Add([System.Windows.Setter]::new([System.Windows.Controls.Control]::PaddingProperty, [System.Windows.Thickness]::new(8,0,6,0)))
        $grid.CellStyle = $cellStyle
        $grid.BorderBrush = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#334A65')
        $grid.BorderThickness = [System.Windows.Thickness]::new(1)

        $grid.HorizontalGridLinesBrush = [System.Windows.Media.Brushes]::Transparent
        $grid.VerticalGridLinesBrush = [System.Windows.Media.Brushes]::Transparent

        foreach ($spec in @(@('DisplayTime','DATE / TIME','170'),@('User','USER','170'),@('Action','ACTION','100'),@('ContentItem','CONTENT ITEM','*'),@('Result','RESULT','130'))) {
            $col = [System.Windows.Controls.DataGridTextColumn]::new(); $col.Header = $spec[1]
            $col.Binding = [System.Windows.Data.Binding]::new($spec[0]); $col.Width = [System.Windows.Controls.DataGridLengthConverter]::new().ConvertFromString($spec[2])
            $grid.Columns.Add($col) | Out-Null
        }
        $root.Children.Add($grid) | Out-Null
        # Always load a fresh snapshot when the viewer is opened. No refresh required.
        $logPath = $script:ChangeLogPath
        $entries = @()
        try {
            if (Test-Path -LiteralPath $logPath -PathType Leaf) {
                $entries = @(Import-Csv -LiteralPath $logPath -Encoding utf8BOM -ErrorAction Stop | Sort-Object Timestamp -Descending | ForEach-Object {
                    $record = $_
                    $record | Add-Member -NotePropertyName DisplayTime -NotePropertyValue $(try { ([datetimeoffset]::Parse($record.Timestamp)).ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss') } catch { [string]$record.Timestamp }) -Force
                    $record
                })
                $summary.Text = "$($entries.Count) recorded changes"
                $detail.Text = 'Select a row to inspect the tags before and after the change.'
            } else {
                $summary.Text = 'No changes recorded yet.'
                $detail.Text = 'The change log is created automatically after the first tag update. Existing changes made before logging was enabled cannot be reconstructed.'
            }
            $grid.ItemsSource = $entries
        } catch {
            $summary.Text = 'Could not read change history.'
            $detail.Text = "Log: $logPath`r`n$($_.Exception.Message)"
            $grid.ItemsSource = @()
        }
        $search.Add_TextChanged({
            $q = $search.Text.Trim()
            if ($q) { $grid.ItemsSource = @($entries | Where-Object { ($_.Timestamp,$_.User,$_.Action,$_.ContentItem,$_.ContentItemId,$_.Result,$_.BeforeTagsJson,$_.AfterTagsJson -join ' ') -like "*$q*" }) }
            else { $grid.ItemsSource = $entries }
        }.GetNewClosure())
        $grid.Add_SelectionChanged({
            $entry = $grid.SelectedItem
            if ($null -ne $entry) {
                try {
                    $before = @($entry.BeforeTagsJson | ConvertFrom-Json -ErrorAction Stop)
                    $after = @($entry.AfterTagsJson | ConvertFrom-Json -ErrorAction Stop)
                    $added = @($after | Where-Object { $before -notcontains $_ })
                    $removed = @($before | Where-Object { $after -notcontains $_ })
                    $beforeText = if ($before.Count) { $before -join ', ' } else { '(none)' }
                    $afterText = if ($after.Count) { $after -join ', ' } else { '(none)' }
                    $changeText = if ($added.Count -or $removed.Count) {
                        "Added: $(if ($added.Count) { $added -join ', ' } else { '(none)' })`r`nRemoved: $(if ($removed.Count) { $removed -join ', ' } else { '(none)' })"
                    } else { 'No tag differences recorded.' }
                    $detail.Text = "CONTENT ITEM  $($entry.ContentItem)`r`nID  $($entry.ContentItemId)`r`n`r`n$changeText`r`n`r`nBefore: $beforeText`r`nAfter:  $afterText"
                    if (-not [string]::IsNullOrWhiteSpace([string]$entry.Details)) { $detail.Text += "`r`n`r`nError / note: $($entry.Details)" }
                } catch {
                    $detail.Text = "Content Item: $($entry.ContentItem)`r`nBefore: $($entry.BeforeTagsJson)`r`nAfter: $($entry.AfterTagsJson)"
                    if ($entry.Details) { $detail.Text += "`r`nNote: $($entry.Details)" }
                }
            }
        }.GetNewClosure())
        $null = $logWindow.ShowDialog()
    } catch { Show-Error "Could not open change log viewer: $($_.Exception.Message)" }
}

# Version management is isolated from existing Content Item tag workflows.
function Get-TageRVersionTags($version) {
    return ,([string[]]@($version.tags | Where-Object { -not [string]::IsNullOrWhiteSpace([string]$_) } | ForEach-Object { [string]$_ }))
}
function Test-TageRTagEquality([string[]]$a, [string[]]$b) {
    return ($a.Count -eq $b.Count -and @($a | Where-Object { $b -notcontains $_ }).Count -eq 0)
}
function Write-TageRVersionLog($entry) {
    # Separate schema preserves compatibility with the existing change history CSV.
    $path = "$PSScriptRoot\TageR-VersionChanges.csv"
    $record = [pscustomobject]@{
        Timestamp = (Get-Date).ToString('o')
        User = [System.Security.Principal.WindowsIdentity]::GetCurrent().Name
        ContentItemId = $entry.ContentItemId
        ContentItem = $entry.ContentItem
        VersionNo = $entry.VersionNo
        VersionId = $entry.VersionId
        Action = $entry.Action
        BeforeStatus = $entry.BeforeStatus
        AfterStatus = $entry.AfterStatus
        BeforeTagsJson = (ConvertTo-Json -InputObject ([string[]]$entry.BeforeTags) -Compress)
        AfterTagsJson = (ConvertTo-Json -InputObject ([string[]]$entry.AfterTags) -Compress)
        Result = $entry.Result
        Details = $entry.Details
    }
    if (Test-Path -LiteralPath $path) { $record | Export-Csv -LiteralPath $path -Append -NoTypeInformation -Encoding utf8BOM -ErrorAction Stop }
    else { $record | Export-Csv -LiteralPath $path -NoTypeInformation -Encoding utf8BOM -ErrorAction Stop }
}
function Show-TageRVersions {
    if ($script:busy) { return }
    $selectedItems = @($controls.ItemsGrid.SelectedItems)
    if ($selectedItems.Count -ne 1) { Show-Error 'Select exactly one Content Item to manage its versions.'; return }
    $parentRow = $selectedItems[0]
    $parentId = [string]$parentRow.Id
    $parentName = [string]$parentRow.Name
    $parent = Get-DeployRMetadata -Type ContentItem -Id $parentId -ErrorAction Stop
    if ($null -eq $parent -or $parent.readOnly -eq $true) { Show-Error 'This Content Item is unavailable or read-only.'; return }

    [xml]$versionXaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml" Title="TageR | Manage Versions" Width="1030" Height="730" MinWidth="740" MinHeight="550" WindowStartupLocation="CenterOwner" Background="#0B1220" Foreground="#E5EDF8" FontFamily="Segoe UI">
 <Window.Resources>
  <Style TargetType="Button"><Setter Property="Background" Value="#24517B"/><Setter Property="Foreground" Value="White"/><Setter Property="Padding" Value="13,9"/><Setter Property="Margin" Value="0,0,8,0"/><Setter Property="BorderThickness" Value="0"/></Style>
  <Style TargetType="TextBox"><Setter Property="Background" Value="#111D2D"/><Setter Property="Foreground" Value="White"/><Setter Property="BorderBrush" Value="#344761"/><Setter Property="Padding" Value="9"/></Style>
  <Style TargetType="ComboBox"><Setter Property="Padding" Value="7"/><Setter Property="Margin" Value="0,0,8,0"/></Style>
 </Window.Resources>
 <DockPanel Margin="20">
  <StackPanel DockPanel.Dock="Top" Margin="0,0,0,16">
   <TextBlock Text="TAGER / VERSION MANAGER" Foreground="#4FD1C5" FontSize="12" FontWeight="Bold"/>
   <TextBlock Name="VersionHeading" FontSize="24" FontWeight="SemiBold" Margin="0,5,0,5" TextTrimming="CharacterEllipsis"/>
   <TextBlock Text="Select one or multiple versions. Every proposed change is previewed before writing." Foreground="#9CB0C8" TextWrapping="Wrap"/>
  </StackPanel>
  <StackPanel DockPanel.Dock="Bottom" Margin="0,12,0,0">
   <TextBlock Name="VersionStatus" Foreground="#9CB0C8" TextWrapping="Wrap" Margin="0,0,0,10"/>
   <WrapPanel HorizontalAlignment="Right">
    <Button Name="VersionReload" Content="Reload versions"/>
    <Button Name="VersionHistory" Content="Version history"/>
    <Button Name="VersionApply" Content="Preview changes" Background="#197C77"/>
    <Button Name="VersionClose" Content="Close" Margin="0"/>
   </WrapPanel>
  </StackPanel>
  <Border DockPanel.Dock="Bottom" Background="#162438" CornerRadius="8" Padding="14" Margin="0,12,0,0">
   <StackPanel>
    <TextBlock Text="BULK EDIT / SELECTED VERSIONS" Foreground="#4FD1C5" FontWeight="Bold" Margin="0,0,0,10"/>
    <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="175"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
     <StackPanel Grid.Column="0" Margin="0,0,14,0"><TextBlock Text="TAG OPERATION" Foreground="#9CB0C8"/><ComboBox Name="VersionTagMode" SelectedIndex="0"><ComboBoxItem Content="Keep tags"/><ComboBoxItem Content="Add tags"/><ComboBoxItem Content="Remove tags"/><ComboBoxItem Content="Replace all tags"/></ComboBox></StackPanel>
     <StackPanel Grid.Column="1"><TextBlock Text="TAGS (one per line; replace with empty clears all)" Foreground="#9CB0C8"/><TextBox Name="VersionTagInput" Height="75" AcceptsReturn="True" VerticalScrollBarVisibility="Auto"/></StackPanel>
    </Grid>
    <StackPanel Orientation="Horizontal" Margin="0,12,0,0"><TextBlock Text="VERSION STATUS" VerticalAlignment="Center" Foreground="#9CB0C8" Margin="0,0,12,0"/><ComboBox Name="VersionStatusMode" Width="195" SelectedIndex="0"><ComboBoxItem Content="Keep status"/><ComboBoxItem Content="In Development"/><ComboBoxItem Content="Active"/><ComboBoxItem Content="Deprecated"/></ComboBox><TextBlock Text="Only selected versions will be modified." VerticalAlignment="Center" Foreground="#9CB0C8"/></StackPanel>
   </StackPanel>
  </Border>
  <DataGrid Name="VersionGrid" IsReadOnly="True" SelectionMode="Extended" SelectionUnit="FullRow" AutoGenerateColumns="False" CanUserAddRows="False" HeadersVisibility="Column" RowHeight="34" Background="#111D2D" Foreground="#E5EDF8" RowBackground="#111D2D" AlternatingRowBackground="#19283B" BorderThickness="0" GridLinesVisibility="None">
   <DataGrid.Columns>
    <DataGridTextColumn Header="VERSION" Binding="{Binding VersionNo}" Width="90"/>
    <DataGridTextColumn Header="STATUS" Binding="{Binding Status}" Width="150"/>
    <DataGridTextColumn Header="VERSION TAGS" Binding="{Binding TagsText}" Width="*"/>
    <DataGridTextColumn Header="VERSION ID" Binding="{Binding VersionId}" Width="270"/>
   </DataGrid.Columns>
  </DataGrid>
 </DockPanel>
</Window>
'@
    $vw = [Windows.Markup.XamlReader]::Load([System.Xml.XmlNodeReader]::new($versionXaml))
    $vw.Owner = $window
    $vw.FindName('VersionHeading').Text = $parentName
    $vg = $vw.FindName('VersionGrid')
    $vstatus = $vw.FindName('VersionStatus')
    $tagMode = $vw.FindName('VersionTagMode')
    $tagInput = $vw.FindName('VersionTagInput')
    $statusMode = $vw.FindName('VersionStatusMode')
    function Show-VersionDialog([string]$title, [string]$body, [bool]$confirm = $false) {
        $dialog = [System.Windows.Window]::new()
        $dialog.Owner = $vw; $dialog.Title = $title
        $dialog.Width = 720; $dialog.Height = 510; $dialog.MinWidth = 460; $dialog.MinHeight = 300
        $dialog.WindowStartupLocation = 'CenterOwner'
        $dialog.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#162438')
        $dialog.Foreground = [System.Windows.Media.Brushes]::White
        $root = [System.Windows.Controls.DockPanel]::new(); $root.Margin = [System.Windows.Thickness]::new(20); $dialog.Content = $root
        $head = [System.Windows.Controls.TextBlock]::new(); $head.Text = $title; $head.FontSize = 21; $head.Foreground = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#4FD1C5'); $head.Margin = [System.Windows.Thickness]::new(0,0,0,12)
        [System.Windows.Controls.DockPanel]::SetDock($head,'Top'); $null = $root.Children.Add($head)
        $bar = [System.Windows.Controls.StackPanel]::new(); $bar.Orientation = 'Horizontal'; $bar.HorizontalAlignment = 'Right'; $bar.Margin = [System.Windows.Thickness]::new(0,12,0,0)
        [System.Windows.Controls.DockPanel]::SetDock($bar,'Bottom'); $null = $root.Children.Add($bar)
        if ($confirm) {
            $cancel = [System.Windows.Controls.Button]::new(); $cancel.Content = 'Cancel'; $cancel.Padding = [System.Windows.Thickness]::new(16,9,16,9); $cancel.Margin = [System.Windows.Thickness]::new(0,0,10,0)
            $null = $bar.Children.Add($cancel); $cancel.Add_Click({ $dialog.DialogResult = $false }.GetNewClosure())
        }
        $accept = [System.Windows.Controls.Button]::new(); $accept.Content = if ($confirm) { 'Apply changes' } else { 'OK' }; $accept.Padding = [System.Windows.Thickness]::new(16,9,16,9)
        $null = $bar.Children.Add($accept); $accept.Add_Click({ $dialog.DialogResult = $true }.GetNewClosure())
        $text = [System.Windows.Controls.TextBox]::new(); $text.Text = $body; $text.IsReadOnly = $true; $text.AcceptsReturn = $true; $text.TextWrapping = 'Wrap'; $text.VerticalScrollBarVisibility = 'Auto'
        $text.Background = [System.Windows.Media.BrushConverter]::new().ConvertFromString('#111D2D'); $text.Foreground = [System.Windows.Media.Brushes]::White; $text.Padding = [System.Windows.Thickness]::new(12)
        $null = $root.Children.Add($text)
        return ($dialog.ShowDialog() -eq $true)
    }
    $reload = {
        try {
            $freshParent = Get-DeployRMetadata -Type ContentItem -Id $parentId -ErrorAction Stop
            if ($null -eq $freshParent) { throw 'Content Item no longer exists.' }
            $rows = foreach ($versionInfo in @($freshParent.versions)) {
                if ($null -eq $versionInfo -or $null -eq $versionInfo.versionNo) { continue }
                $v = Get-DeployRMetadata -Type ContentItemVersion -Id $parentId -Version $versionInfo.versionNo -ErrorAction Stop
                if ($null -eq $v) { throw "Version $($versionInfo.versionNo) could not be loaded." }
                [pscustomobject]@{ VersionNo = [long]$v.versionNo; VersionId = [string]$v.id; Status = [string]$v.status; TagsText = ((Get-TageRVersionTags $v) -join ', ') }
            }
            $vg.ItemsSource = @($rows | Sort-Object VersionNo)
            $vstatus.Text = "$(@($vg.ItemsSource).Count) versions loaded. Ctrl/Shift-click to select multiple."
        } catch { $vstatus.Text = "Reload failed: $($_.Exception.Message)"; Show-VersionDialog 'Version reload failed' $vstatus.Text | Out-Null }
    }.GetNewClosure()
    $vw.FindName('VersionReload').Add_Click($reload)
    $vw.FindName('VersionClose').Add_Click({ $vw.Close() }.GetNewClosure())
    $vw.FindName('VersionHistory').Add_Click({
        $path = "$PSScriptRoot\TageR-VersionChanges.csv"
        if (-not (Test-Path -LiteralPath $path)) { Show-VersionDialog 'Version history' 'No version changes recorded yet.' | Out-Null; return }
        try {
            $entries = @(Import-Csv -LiteralPath $path -Encoding utf8BOM | Where-Object { $_.ContentItemId -eq $parentId } | Select-Object -Last 100)
            $history = if ($entries.Count) { (@($entries | ForEach-Object { "$($_.Timestamp) | v$($_.VersionNo) | $($_.Action) | $($_.Result) | $($_.BeforeStatus) -> $($_.AfterStatus) | $($_.Details)" }) -join "`n") } else { 'No entries for this Content Item.' }
            Show-VersionDialog 'Version history (latest 100)' $history | Out-Null
        } catch { Show-VersionDialog 'History error' $_.Exception.Message | Out-Null }
    }.GetNewClosure())
    $vw.FindName('VersionApply').Add_Click({
        $selected = @($vg.SelectedItems)
        if ($selected.Count -eq 0) { Show-VersionDialog 'Select versions' 'Select one or more versions first.' | Out-Null; return }
        $mode = [string]$tagMode.SelectedIndex
        $newStatus = if ($statusMode.SelectedIndex -eq 0) { $null } else { [string]$statusMode.SelectedItem.Content }
        if ($tagMode.SelectedIndex -eq 0 -and $null -eq $newStatus) { Show-VersionDialog 'Nothing to change' 'Choose a tag operation or status.' | Out-Null; return }
        $requested = @($tagInput.Text -split '\r?\n' | ForEach-Object { $_.Trim() } | Where-Object { $_ } | Select-Object -Unique)
        if ($tagMode.SelectedIndex -in @(1,2) -and $requested.Count -eq 0) { Show-VersionDialog 'Missing tags' 'Enter at least one tag for Add or Remove.' | Out-Null; return }
        $plan = [System.Collections.Generic.List[object]]::new()
        try {
            $latestParent = Get-DeployRMetadata -Type ContentItem -Id $parentId -ErrorAction Stop
            if ($null -eq $latestParent -or $latestParent.readOnly -eq $true) { throw 'Parent item unavailable or read-only.' }
            foreach ($r in $selected) {
                $v = Get-DeployRMetadata -Type ContentItemVersion -Id $parentId -Version $r.VersionNo -ErrorAction Stop
                if ($null -eq $v -or [string]$v.id -ne [string]$r.VersionId -or [string]$v.contentItemId -ne $parentId) { throw "Version identity mismatch for v$($r.VersionNo)." }
                $before = [string[]](Get-TageRVersionTags $v)
                $after = [string[]]$before
                switch ($tagMode.SelectedIndex) {
                    1 { $after = [string[]]@(@($before) + @($requested) | Select-Object -Unique) }
                    2 { $after = [string[]]@($before | Where-Object { $requested -notcontains $_ }) }
                    3 { $after = [string[]]$requested }
                }
                $oldStatus = [string]$v.status
                $targetStatus = if ($null -eq $newStatus) { $oldStatus } else { $newStatus }
                if ((Test-TageRTagEquality $before $after) -and $oldStatus -ceq $targetStatus) { continue }
                $plan.Add([pscustomobject]@{ VersionNo = [long]$v.versionNo; VersionId = [string]$v.id; BeforeTags = $before; AfterTags = $after; BeforeStatus = $oldStatus; AfterStatus = $targetStatus; LastModifiedDate = $v.lastModifiedDate })
            }
        } catch { Show-VersionDialog 'Preview failed' $_.Exception.Message | Out-Null; return }
        if ($plan.Count -eq 0) { Show-VersionDialog 'No changes' 'All selected versions already match the requested state.' | Out-Null; return }
        # Full per-version preview, no truncation.
        $preview = "CONTENT ITEM: $parentName`nVersions selected: $($selected.Count)`nVersions to update: $($plan.Count)`n`n"
        foreach ($p in $plan) {
            $preview += "VERSION $($p.VersionNo) [$($p.VersionId)]`n  STATUS: $($p.BeforeStatus) -> $($p.AfterStatus)`n  TAGS BEFORE: $($p.BeforeTags -join ', ')`n  TAGS AFTER:  $($p.AfterTags -join ', ')`n`n"
        }
        $preview += 'Changes are applied per version. If a version changed since preview, it will be skipped. Continue?'
        if (-not (Show-VersionDialog 'Review version changes' $preview $true)) { $vstatus.Text = 'Cancelled. Nothing changed.'; return }
        $ok = 0; $failed = [System.Collections.Generic.List[string]]::new()
        foreach ($p in $plan) {
            $result = 'FailedOrUnverified'; $details = ''
            try {
                $checkParent = Get-DeployRMetadata -Type ContentItem -Id $parentId -ErrorAction Stop
                if ($null -eq $checkParent -or $checkParent.readOnly -eq $true) { throw 'Parent is missing or read-only.' }
                $current = Get-DeployRMetadata -Type ContentItemVersion -Id $parentId -Version $p.VersionNo -ErrorAction Stop
                if ($null -eq $current -or [string]$current.id -ne $p.VersionId -or [string]$current.contentItemId -ne $parentId) { throw 'Version identity changed.' }
                if ([string]$current.status -cne $p.BeforeStatus -or -not (Test-TageRTagEquality ([string[]](Get-TageRVersionTags $current)) $p.BeforeTags) -or $current.lastModifiedDate -ne $p.LastModifiedDate) { throw 'Version changed since preview. Reload and retry.' }
                $current | Add-Member -NotePropertyName tags -NotePropertyValue ([string[]]$p.AfterTags) -Force
                $current.status = $p.AfterStatus
                $null = $current | Set-DeployRMetadata -Type ContentItemVersion -ErrorAction Stop
                $verify = Get-DeployRMetadata -Type ContentItemVersion -Id $parentId -Version $p.VersionNo -ErrorAction Stop
                if ($null -eq $verify -or [string]$verify.id -ne $p.VersionId -or [string]$verify.status -cne $p.AfterStatus -or -not (Test-TageRTagEquality ([string[]](Get-TageRVersionTags $verify)) $p.AfterTags)) { throw 'Post-write verification failed.' }
                $result = 'Verified'; $ok++
            } catch { $details = $_.Exception.Message; $failed.Add("v$($p.VersionNo): $details") }
            try {
                Write-TageRVersionLog ([pscustomobject]@{ ContentItemId=$parentId; ContentItem=$parentName; VersionNo=$p.VersionNo; VersionId=$p.VersionId; Action='VersionEdit'; BeforeStatus=$p.BeforeStatus; AfterStatus=$p.AfterStatus; BeforeTags=$p.BeforeTags; AfterTags=$p.AfterTags; Result=$result; Details=$details })
            } catch { $failed.Add("v$($p.VersionNo) log: $($_.Exception.Message)") }
        }
        & $reload
        $message = "Verified versions: $ok / $($plan.Count)`nErrors: $($failed.Count)"
        if ($failed.Count) { $message += "`n`n" + ($failed -join "`n") }
        $vstatus.Text = $message -replace "`n", ' | '
        Show-VersionDialog 'Version update results' $message | Out-Null
    }.GetNewClosure())
    & $reload
    $null = $vw.ShowDialog()
}

$controls.VersionButton.Add_Click({ try { Show-TageRVersions } catch { Show-Error "Version manager failed: $($_.Exception.Message)" } })
$controls.LogViewerButton.Add_Click({ Show-ChangeLogViewer })
$controls.CopyButton.Add_Click({ Copy-SelectedRows 'Rows' })
$controls.ItemsGrid.ContextMenu.Items[0].Add_Click({ Copy-SelectedRows 'Name' })
$controls.ItemsGrid.ContextMenu.Items[1].Add_Click({ Copy-SelectedRows 'Tags' })
$controls.ItemsGrid.ContextMenu.Items[3].Add_Click({ Copy-SelectedRows 'Rows' })
$controls.ExportMenuButton.ContextMenu.Items[1].Add_Click({ Export-FilteredHtml })
$controls.ExportMenuButton.ContextMenu.Items[0].Add_Click({ Export-FilteredCsv })
$controls.ExportMenuButton.Add_Click({ $controls.ExportMenuButton.ContextMenu.PlacementTarget = $controls.ExportMenuButton; $controls.ExportMenuButton.ContextMenu.IsOpen = $true })
$controls.ImportCsvButton.Add_Click({ Import-ContentTagsCsv })
$controls.EditTagsButton.Add_Click({ Edit-SelectedTags })
$controls.ItemsGrid.Add_MouseDoubleClick({ if ($controls.ItemsGrid.SelectedItems.Count -eq 1) { Edit-SelectedTags } })
$controls.ItemsGrid.Add_PreviewKeyDown({
    if ($_.Key -eq [System.Windows.Input.Key]::C -and ([System.Windows.Input.Keyboard]::Modifiers -band [System.Windows.Input.ModifierKeys]::Control)) {
        Copy-SelectedRows 'Rows'
        $_.Handled = $true
    }
})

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
