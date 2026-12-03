#Requires -Version 5.1
[CmdletBinding()]
param([string]$Path,[string]$OutputPath,[switch]$NoOpen,[int]$SlowStepThresholdSeconds=120)
$ErrorActionPreference = 'Stop'
$defaultFolder = [Environment]::GetFolderPath('MyDocuments')
if (Test-Path -LiteralPath 'D:\2Pint Software\DeployR\Logs') { $defaultFolder = 'D:\2Pint Software\DeployR\Logs' }
if ([string]::IsNullOrWhiteSpace($Path)) {
    Add-Type -AssemblyName System.Windows.Forms
    $picker = New-Object System.Windows.Forms.OpenFileDialog
    $picker.Title = 'Select DeployR ZIP log bundle'
    $picker.Filter = 'ZIP log bundles (*.zip)|*.zip'
    $picker.InitialDirectory = $defaultFolder
    if ($picker.ShowDialog() -ne [System.Windows.Forms.DialogResult]::OK) { return }
    $Path = $picker.FileName
}
$Path = (Resolve-Path -LiteralPath $Path).Path
if ([IO.Path]::GetExtension($Path) -ne '.zip') { throw 'Select a .zip archive containing DeployR.log.' }
if (-not $OutputPath) { $OutputPath = [IO.Path]::Combine([IO.Path]::GetDirectoryName($Path),[IO.Path]::GetFileNameWithoutExtension($Path) + '-Analysis.html') }
$parser = "$PSScriptRoot\Get-DeployRMetrics-Core.ps1"
$template = "$PSScriptRoot\DeployR-Analyzer-Template.html"
if (-not (Test-Path -LiteralPath $parser) -or -not (Test-Path -LiteralPath $template)) { throw 'Missing required parser or HTML template. Keep all files together.' }
$metrics = @(& $parser -Path $Path -NoClockCorrection)
if ($metrics.Count -ne 1) { throw "Expected one deployment record; got $($metrics.Count)." }
$m = $metrics[0]
function Iso($value) { if ($null -eq $value) { return $null }; return ([datetime]$value).ToString('yyyy-MM-ddTHH:mm:ss.fff',[cultureinfo]::InvariantCulture) }
function Seconds($value) { if ($null -eq $value) { return $null }; return [math]::Round(([timespan]$value).TotalSeconds,3) }
$steps = @($m.Steps | ForEach-Object {
    [ordered]@{ Name=$_.Name;Phase=$_.Phase;Start=(Iso $_.InitTime);End=(Iso $_.EndTime);Total=(Seconds $_.TotalTime);Prep=(Seconds $_.PrepTime);Exec=(Seconds $_.ExecTime);Result=$_.Result;ExitCode=$_.ExitCode;Script=$_.ScriptName;FullPath=$_.FullPath }
})
$downloads = @($m.Downloads | ForEach-Object {
    [ordered]@{ Name=$_.Name;Variable=$_.Variable;Bytes=$_.Bytes;Total=(Seconds $_.AcquireTime);Download=(Seconds $_.DownloadElapsed);Expand=(Seconds $_.ExpandTime);Cache=$_.FromLocalCache;Peers=$_.FromPeers;SpeedMbps=$_.SpeedMbps;ServedFromCache=$_.ServedFromCache }
})
$problems = @($m.Problems | ForEach-Object {
    [ordered]@{Time=(Iso $_.Time);Type=$_.Type;Component=$_.Component;Message=$_.Message}
})
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [IO.Compression.ZipFile]::OpenRead($Path)
$inventory = New-Object System.Collections.Generic.List[object]
$logEntries = New-Object System.Collections.Generic.List[object]
$findings = New-Object System.Collections.Generic.List[object]
$logText = @{}
$stats = @()
$downloadEfficiency = $null
function Add-Finding([string]$title,[string]$severity,[string]$confidence,[string]$detail,[string]$evidence,[string]$source) {
    $findings.Add([ordered]@{Title=$title;Severity=$severity;Confidence=$confidence;Detail=$detail;Evidence=$evidence;Source=$source})
}
try {
    foreach ($entry in $archive.Entries) {
        if ($entry.FullName.EndsWith('/') -or $entry.Length -gt 100MB) { continue }
        $stream = $entry.Open()
        $reader = New-Object IO.StreamReader($stream,[Text.Encoding]::UTF8,$true)
        try { $text = $reader.ReadToEnd() } finally { $reader.Dispose();$stream.Dispose() }
        if ($entry.Name -eq 'DeployR-DownloadStats.json') {
            try { $statsObject = ConvertFrom-Json -InputObject $text; $stats = @($statsObject.Contents); $downloadEfficiency = $statsObject.Efficiency }
            catch { Add-Finding 'Unreadable download statistics' 'warning' 'Verified' $_.Exception.Message $entry.Name $entry.Name }
            continue
        }
        if ($entry.Name -notmatch '\.(log|txt)$') { continue }
        $logText[$entry.Name] = $text
        $lines = $text -split '\r?\n'
        $issueHits = 0
        for ($i=0;$i -lt $lines.Count;$i++) {
            $line = $lines[$i]
            if ([string]::IsNullOrWhiteSpace($line)) { continue }
            if ($line -match '(?i)\b(error|warning|failed|exception)\b') { $issueHits++ }
            $message = $line
            $time = ''
            if ($line -match '^<!\[LOG\[(.*?)\]LOG\]!>') { $message = $Matches[1] }
            if ($line -match '<time="([\d:.]+)[+-]\d+" date="([\d-]+)"') { $time = $Matches[2]+' '+$Matches[1] }
            elseif ($line -match '(\d{4}-\d\d-\d\d[ T]\d\d:\d\d:\d\d)') { $time = $Matches[1] }
            $logEntries.Add([ordered]@{File=$entry.Name;Line=($i+1);Time=$time;Text=$message})
        }
        $inventory.Add([ordered]@{Name=$entry.Name;Bytes=$entry.Length;Lines=$lines.Count;IssueHits=$issueHits})
    }
} finally { $archive.Dispose() }
$corrected = $null
$shift = $null
$rawDuration = ([datetime]$m.DeploymentEnd - [datetime]$m.DeploymentStart).TotalSeconds
if ($logText.ContainsKey('DeployR.log')) {
    $rx = [regex]'<!\[LOG\[.*?\]LOG\]!><time="([\d:.]+)[+-]\d+" date="([\d-]+)"'
    $previous = $null
    $jumps = New-Object System.Collections.Generic.List[double]
    $count = 0
    foreach ($match in $rx.Matches($logText['DeployR.log'])) {
        try { $dt = [datetime]::ParseExact(($match.Groups[2].Value+' '+$match.Groups[1].Value),'MM-dd-yyyy HH:mm:ss.fff',[cultureinfo]::InvariantCulture) }
        catch { continue }
        $count++
        if ($null -ne $previous) { $delta = ($dt-$previous).TotalSeconds; if ($delta -lt -300) { $jumps.Add($delta) } }
        $previous = $dt
    }
    if ($jumps.Count -eq 1 -and $count -gt 50) {
        $candidateShift = [math]::Round($jumps[0]/3600)*3600
        $offsetError = [math]::Abs($jumps[0]-$candidateShift)
        $candidate = $rawDuration - $candidateShift
        if ($candidateShift -lt 0 -and $candidateShift -ge -7200 -and $offsetError -le 20 -and $candidate -gt 0 -and $candidate -lt 86400) {
            $corrected = [math]::Round($candidate,3)
            $shift = $candidateShift
            Add-Finding 'Clock discontinuity detected' 'warning' 'Estimated' "One backward jump of $([math]::Round($jumps[0],2)) seconds. Corrected wall time is estimated as $([math]::Round($corrected/60,2)) minutes. Raw timestamps preserved." "Raw: $($m.DeploymentStart) to $($m.DeploymentEnd). Offset applied: $candidateShift seconds." 'DeployR.log'
        }
    }
}
if ($null -eq $corrected -and $rawDuration -lt 0) { Add-Finding 'Unresolved clock skew' 'warning' 'Verified' 'Deployment timestamps run backwards; total duration cannot be trusted.' "Start $($m.DeploymentStart), end $($m.DeploymentEnd)" 'DeployR.log' }
if ($logText.ContainsKey('DeployR-bootstrap.log')) {
    $bootstrap = $logText['DeployR-bootstrap.log']
    $rebootLines = @(($bootstrap -split '\r?\n') | Where-Object { $_ -match 'exit code.*3010|3010.*reboot' } | Select-Object -First 10)
    if ($rebootLines.Count) { Add-Finding 'Bootstrap requested restart' 'info' 'Verified' "Found $($rebootLines.Count) bootstrap exit-code 3010 references. Reboot required is not necessarily failure." ($rebootLines -join "`n") 'DeployR-bootstrap.log' }
    $fatalLines = @(($bootstrap -split '\r?\n') | Where-Object { $_ -match 'TerminatingError|UnhandledException' } | Select-Object -First 10)
    if ($fatalLines.Count) { Add-Finding 'Bootstrap terminating error' 'warning' 'Verified event; cause unconfirmed' 'A terminating error was logged. Review surrounding bootstrap events and subsequent recovery.' ($fatalLines -join "`n") 'DeployR-bootstrap.log' }
}
if ($logText.ContainsKey('BGLeader.log') -and $logText['BGLeader.log'] -match 'PeerDiscoveryResponder') {
    Add-Finding 'Peer discovery present' 'info' 'Verified' 'BranchCache peer discovery activity was logged. This does not mean content was served by peers.' 'PeerDiscoveryResponder' 'BGLeader.log'
}
if ($logText.ContainsKey('TestDeployRConnect.log') -and $logText['TestDeployRConnect.log'] -match '(?i)successfully connected|connection succeeded') {
    Add-Finding 'Later connectivity success' 'info' 'Verified' 'A separate connectivity test succeeded. Earlier connection failures may still be relevant.' (($logText['TestDeployRConnect.log'] -split '\r?\n' | Where-Object {$_ -match '(?i)successfully connected|connection succeeded'} | Select-Object -First 3) -join "`n") 'TestDeployRConnect.log'
}
if ($stats.Count) {
    $retrySum = 0
    foreach ($s in $stats) { if ($null -ne $s.Retries) { $retrySum += [int]$s.Retries } }
    if ($retrySum -gt 0) { Add-Finding 'Download retries' 'warning' 'Verified' "$retrySum retries reported across $($stats.Count) content transfers." 'DeployR-DownloadStats.json' 'DeployR-DownloadStats.json' }
}
$rangeFallback = @($problems | Where-Object { $_.Message -match 'range requests' }).Count
if ($rangeFallback -gt 0) { Add-Finding 'Sequential HTTP fallback' 'warning' 'Verified warning, impact unconfirmed' "$rangeFallback BCMon range-request fallback warning(s). Check HTTP range support and compare actual throughput before treating as a performance problem." 'DeployR.log: BCMon warning' 'DeployR.log' }
$hashSkipped = @($problems | Where-Object { $_.Message -match 'No hash recorded' }).Count
if ($hashSkipped -gt 0) { Add-Finding 'Content hash verification skipped' 'warning' 'Verified warning' "$hashSkipped content acquisition(s) lacked a recorded hash. Integrity check was skipped for those items." 'DeployR.log: VerifyDownloadHashAsync' 'DeployR.log' }
foreach ($problem in $problems) {
    if ([int]$problem.Type -ge 3) {
        $evidenceLines = @("Time: $($problem.Time)","Component: $($problem.Component)")
        $needle = [string]$problem.Message
        if ($needle.Length -gt 90) { $needle = $needle.Substring(0,90) }
        $matched = @($logEntries | Where-Object { $_.File -eq 'DeployR.log' -and $_.Text.Contains($needle) } | Select-Object -First 1)
        if ($matched.Count) {
            $lineNumber = $matched[0].Line
            $context = @($logEntries | Where-Object { $_.File -eq 'DeployR.log' -and $_.Line -ge ($lineNumber-4) -and $_.Line -le ($lineNumber+4) })
            $evidenceLines += @($context | ForEach-Object { "L$($_.Line): $($_.Text)" })
        }
        $detail = [string]$problem.Message
        if ($detail -match 'Connectivity check failed') { $detail += ' | Investigation: check server reachability and compare with later connectivity tests. Cause not proven.' }
        Add-Finding "DeployR error: $($problem.Component)" 'error' 'Verified event' $detail ($evidenceLines -join "`n") 'DeployR.log'
    }
}
# Collapse propagated parent-step failures into the initiating failure, preserving all raw errors.
# Do not hardcode a root cause from a previous machine's crash.
$firstError = @($problems | Where-Object { [int]$_.Type -ge 3 } | Select-Object -First 1)
if ($firstError.Count) {
    Add-Finding 'First logged error (not necessarily root cause)' 'warning' 'Verified event' $firstError[0].Message "$($firstError[0].Time) / $($firstError[0].Component)" 'DeployR.log'
}
$failureStop = @($problems | Where-Object { $_.Message -match '^Task Sequence execution stopped due to error' } | Select-Object -Last 1)
if ($failureStop.Count) {
    Add-Finding 'Task sequence stopped' 'error' 'Verified failure, cause not independently proven' $failureStop[0].Message "$($failureStop[0].Time) / $($failureStop[0].Component)" 'DeployR.log'
}
$longSteps = @($steps | Where-Object { $null -ne $_.Total -and $_.Total -ge $SlowStepThresholdSeconds } | Sort-Object Total -Descending)
foreach ($s in $longSteps) { Add-Finding "Step duration: $($s.Name)" 'performance' 'Measured' "Step duration $([math]::Round($s.Total,1)) seconds. Execution: $($s.Exec)s, preparation: $($s.Prep)s. Investigate the step's own logs for why." "Phase: $($s.Phase); Result: $($s.Result); Script: $($s.Script)" 'DeployR.log' }
$outcomeText = [string]$m.Outcome
if ($outcomeText -match '^Incomplete' -and @($problems | Where-Object { $_.Message -match '^Task Sequence execution stopped due to error' }).Count -gt 0) {
    $failureMessage = @($problems | Where-Object { $_.Message -match '^Task Sequence execution stopped due to error' } | Select-Object -Last 1)
    $outcomeText = 'Failed: ' + $failureMessage[0].Message
}
$deviceModel = $null
if ($logText.ContainsKey('DeployR.log')) {
    $modelMatch = [regex]::Match($logText['DeployR.log'], "(?m)Setting MODEL = '([^'`r`n]+)'", [Text.RegularExpressions.RegexOptions]::IgnoreCase)
    if ($modelMatch.Success) { $deviceModel = $modelMatch.Groups[1].Value }
}
# Local IP is read only from the deployment computer's DeployR.log.
$deviceLocalIP = $null
if ($logText.ContainsKey('DeployR.log')) {
    $ipMatches = [regex]::Matches($logText['DeployR.log'], "Setting IPADDRESS001 = '([^'`r`n]+)'", [Text.RegularExpressions.RegexOptions]::IgnoreCase)
    foreach ($ipMatch in $ipMatches) {
        $candidateIP = $null
        if ([System.Net.IPAddress]::TryParse($ipMatch.Groups[1].Value, [ref]$candidateIP) -and
            $candidateIP.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork) {
            $deviceLocalIP = $candidateIP.ToString()
        }
    }
}
# Only use an explicitly logged client IPv4 subnet mask. Do not infer /24.
$deviceSubnetMask = $null
if ($logText.ContainsKey('DeployR.log')) {
    $maskCandidates = New-Object System.Collections.Generic.List[string]
    $maskPatterns = @(
        "(?im)Setting (?:IPSUBNET001|SUBNETMASK001|IPMASK001|IPV4SUBNETMASK|SUBNETMASK) = '([^'`r`n]+)'",
        "(?im)Setting (?:OSDAdapter0SubnetMask|IPSubnet) = '([^'`r`n]+)'"
    )
    foreach ($maskPattern in $maskPatterns) {
        foreach ($maskMatch in [regex]::Matches($logText['DeployR.log'], $maskPattern)) {
            $candidate = $maskMatch.Groups[1].Value.Trim()
            $parsed = $null
            if ([System.Net.IPAddress]::TryParse($candidate, [ref]$parsed) -and $parsed.AddressFamily -eq [System.Net.Sockets.AddressFamily]::InterNetwork) {
                $octets = $parsed.GetAddressBytes()
                $bits = -join ($octets | ForEach-Object { [Convert]::ToString($_, 2).PadLeft(8, '0') })
                if ($bits -match '^1*0*$') { $maskCandidates.Add($parsed.ToString()) }
            }
        }
    }
    if ($maskCandidates.Count -gt 0 -and @($maskCandidates | Select-Object -Unique).Count -eq 1) {
        $deviceSubnetMask = $maskCandidates[0]
    }
}
$payload = [ordered]@{
    Device=$m.ComputerName;Model=$deviceModel;LocalIP=$deviceLocalIP;LocalSubnetMask=$deviceSubnetMask;TaskSequence=$m.TaskSequence;Outcome=$outcomeText;Start=(Iso $m.DeploymentStart);End=(Iso $m.DeploymentEnd)
    RawDuration=[math]::Round($rawDuration,3);CorrectedDuration=$corrected;ClockJump=$shift;Reboots=$m.RebootCount;RebootSeconds=(Seconds $m.RebootTime)
    WarningCount=$m.WarningCount;ErrorCount=$m.ErrorCount;TotalBytes=$m.ContentTotalBytes;CacheBytes=$m.ContentFromLocalCache;PeerBytes=$m.ContentFromPeers;DeployREfficiency=$(if ($null -ne $downloadEfficiency) { $downloadEfficiency } else { $m.ContentEfficiencyPercent })
    FirstError=$(if($firstError.Count){$firstError[0]}else{$null}); FailureChain=$(if($failureStop.Count){$failureStop[0].Message}else{$null}); Steps=$steps;Downloads=$downloads;Problems=$problems;Stats=$stats;Inventory=@($inventory.ToArray());Logs=@($logEntries.ToArray());Findings=@($findings.ToArray())
}
$json = ConvertTo-Json -InputObject $payload -Depth 10 -Compress
$encoded = [Convert]::ToBase64String([Text.Encoding]::UTF8.GetBytes($json))
$html = [IO.File]::ReadAllText($template,[Text.Encoding]::UTF8).Replace('__EMBEDDED_JSON_BASE64__',$encoded)
[IO.File]::WriteAllText($OutputPath,$html,(New-Object Text.UTF8Encoding($false)))
Write-Host "Report saved: $OutputPath" -ForegroundColor Green
if (-not $NoOpen) { Start-Process -FilePath $OutputPath }
