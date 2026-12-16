# Windows-native QA runner for Starlight Hollow.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1
#   ... -Fast                 skip the slow full-campaign scripts
#   ... -Scenario tools/qa/qa_alpha10_art.gd -Out build/qa/alpha10
#
# The headless script list is read from tools/qa/run_suite.sh so Windows and
# Linux CI can never drift apart. Graphical scenarios run on the real desktop
# with the engine's own screenshot grab.
param(
    [switch]$Fast,
    [switch]$Campaign,
    [string]$Godot = "",
    [string]$Out = "build/qa/windows",
    [string[]]$Scenario = @(),
    [string[]]$Env = @(),
    [switch]$GpuProfile
)

# 269: a switch that is claimed must be a switch that is set. 268 lost a whole
# experiment because this runner had no way to pass an environment variable and
# the run silently went out with the switch off. Every KEY=VALUE here is set in
# this process before any child starts, so the child inherits it; the value is
# echoed once so the log says what the run was given.
foreach ($pair in $Env) {
    $split = $pair.Split("=", 2)
    if ($split.Count -ne 2 -or $split[0].Trim() -eq "") {
        throw "-Env expects KEY=VALUE, got '$pair'"
    }
    Set-Item -Path "env:$($split[0].Trim())" -Value $split[1]
    Write-Output "env  $($split[0].Trim())=$($split[1])"
}

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$suitePath = Join-Path $root "tools/qa/run_suite.sh"
if (-not (Test-Path $suitePath)) { throw "Cannot find $suitePath" }

if (-not $Godot) {
    if ($env:GODOT) { $Godot = $env:GODOT }
    elseif (Get-Command godot -ErrorAction SilentlyContinue) { $Godot = (Get-Command godot).Source }
    else {
        $portable = Join-Path (Join-Path $root "../.toolchain") "Godot_v4.7.2-stable_win64_console.exe"
        if (Test-Path $portable) { $Godot = (Resolve-Path $portable).Path }
    }
}
if (-not $Godot -or -not (Test-Path $Godot)) { throw "Godot binary not found. Pass -Godot or set GODOT." }

$outPath = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $root $Out }
New-Item -ItemType Directory -Force $outPath | Out-Null
$env:STARLIGHT_QA_GRABBER = "0"

Push-Location $root
try {
    & $Godot --headless --path $root --import | Out-Null

    if ($Scenario.Count -gt 0) {
        $fail = 0
        foreach ($script in $Scenario) {
            $name = [System.IO.Path]::GetFileNameWithoutExtension($script)
            $log = Join-Path $outPath "$name.log"
            Write-Output "run  $name"
            # Same native-stream rule as the suite loop: a benign Godot warning
            # on stderr must not become a terminating NativeCommandError.
            $arguments = @("--path", $root, "--audio-driver", "Dummy", "--resolution", "1280x720", "--qa-no-focus-pause")
            if ($GpuProfile) { $arguments += "--gpu-profile" }
            # 269: the switch is passed to the child through the environment above;
            # this line makes the log say so next to the run it belongs to.
            if ($Env.Count -gt 0) { Write-Output "env  $($Env -join ' ')" }
            $arguments += @("--script", "res://$script", "--", $outPath)
            $errLog = "$log.err"
            $process = Start-Process -FilePath $Godot -ArgumentList $arguments -NoNewWindow -Wait -PassThru `
                -RedirectStandardOutput $log -RedirectStandardError $errLog
            if (Test-Path $errLog) {
                Get-Content $errLog | Add-Content -Path $log
                Remove-Item $errLog -ErrorAction SilentlyContinue
            }
            $code = $process.ExitCode
            $failureMatch = (Select-String -Path $log -Pattern "(\d+) failure\(s\)" | Select-Object -Last 1)
            $failureCount = 0
            if ($failureMatch) { $failureCount = [int]$failureMatch.Matches[0].Groups[1].Value }
            if ($code -ne 0 -or $failureCount -gt 0) {
                $fail++
                Write-Output "FAIL $name (exit=$code, $failureCount failure(s)) -> $log"
            }
            else { Write-Output "ok   $name" }
        }
        if ($fail -gt 0) { Write-Output "SCENARIOS FAILED: $fail"; exit 1 }
        Write-Output "SCENARIOS PASSED"
        exit 0
    }

    $entries = @()
    foreach ($line in Get-Content $suitePath) {
        if ($line -match '^\s*"([^"|]+)\|([^|]*)\|([^"]+)"') {
            $entries += [pscustomobject]@{ Name = $Matches[1]; Flags = $Matches[2]; Script = $Matches[3]; Slow = $false }
        }
    }
    if ($entries.Count -eq 0) { throw "No test entries parsed from $suitePath" }

    # Entries after the "if [ $FAST -eq 0 ]" guard are the slow full-campaign ones.
    $guard = (Select-String -Path $suitePath -Pattern 'FAST -eq 0' | Select-Object -First 1).LineNumber
    if ($guard) {
        $line = 0
        for ($i = 0; $i -lt $entries.Count; $i++) { $entries[$i].Slow = $false }
        $allLines = Get-Content $suitePath
        $slowScripts = @()
        for ($n = $guard; $n -lt $allLines.Count; $n++) {
            if ($allLines[$n] -match '^\s*"([^"|]+)\|([^|]*)\|([^"]+)"') { $slowScripts += $Matches[3] }
        }
        foreach ($entry in $entries) { if ($slowScripts -contains $entry.Script) { $entry.Slow = $true } }
    }

    $fail = 0
    $summary = @()
    # Every run writes its own proof beside its logs, so a later reader never
    # has to trust a summary line that only ever went to a terminal.
    $ran = 0
    $passLines = 0
    $failLines = 0
    foreach ($entry in $entries) {
        if ($Fast -and $entry.Slow) { continue }
        $log = Join-Path $outPath "$($entry.Name).log"
        # A `window` token in the flags field marks a window-only entry (see
        # run_suite.sh): run it without --headless, the same way a -Scenario run
        # starts.
        $windowed = [bool]($entry.Flags -match '(^|\s)window(\s|$)')
        $flags = if ($entry.Flags) { ($entry.Flags -replace '(^|\s)window(\s|$)', ' ').Trim() } else { '' }
        $arguments = if ($windowed) { @("--audio-driver", "Dummy", "--resolution", "1280x720", "--qa-no-focus-pause") } else { @("--headless", "--audio-driver", "Dummy", "--qa-no-focus-pause") }
        if ($flags) { $arguments += $flags.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries) }
        $arguments += @("--path", $root, "--script", "res://$($entry.Script)")
        # Never pipe a native command's stderr into Windows PowerShell with
        # ErrorActionPreference=Stop: the first Godot warning becomes a
        # terminating NativeCommandError and the run dies with exit 1 and no
        # summary, which is a fake failure. Redirect streams and read the real
        # exit code instead.
        $errLog = "$log.err"
        $process = Start-Process -FilePath $Godot -ArgumentList $arguments -NoNewWindow -Wait -PassThru `
            -RedirectStandardOutput $log -RedirectStandardError $errLog
        if (Test-Path $errLog) {
            # Append through .NET in a try: a just-exited process can still hold
            # the redirect handle for a moment, and a failed append must not end
            # the suite with no summary.
            try {
                [System.IO.File]::AppendAllText($log, [System.IO.File]::ReadAllText($errLog))
            } catch {
                Write-Output "warn append $($entry.Name): $($_.Exception.Message)"
            }
            try { Remove-Item $errLog -ErrorAction Stop } catch { }
        }
        $code = $process.ExitCode
        $ran++
        $passLines += @(Select-String -Path $log -Pattern '^PASS' -List:$false).Count
        $failLines += @(Select-String -Path $log -Pattern '^FAIL' -List:$false).Count
        $match = Select-String -Path $log -Pattern "(\d+) failure\(s\)" | Select-Object -Last 1
        $failures = if ($match) { [int]$match.Matches[0].Groups[1].Value } else { $null }
        # Entries that must leave no engine ERROR line behind. 234: the editor
        # build could leak a cached zone at exit and still return 0, so the exit
        # code alone cannot see it; the leak and the buried sound are both
        # ERROR lines.
        $errorLines = 0
        if ($entry.Name -eq 'close_clean') {
            $errorLines = @(Select-String -Path $log -Pattern '^ERROR').Count
        }
        # guard_fixture (360): the unguarded crash fixture MUST crash and fail
        # loud. The entry passes only on non-zero exit, failure count >= 1 and
        # the guard's own FAIL line; otherwise the suite fails.
        if ($entry.Name -eq 'guard_fixture') {
            $guardLine = @(Select-String -Path $log -Pattern 'FAIL: the probe reached its own end').Count
            if ($code -ne 0 -and $null -ne $failures -and $failures -ge 1 -and $guardLine -ge 1) {
                $summary += "ok   $($entry.Name) (expected loud crash: exit=$code failures=$failures)"
            }
            else {
                $fail++
                $summary += "FAIL $($entry.Name) (guard fixture did not fail loud: exit=$code failures=$failures) -> $log"
            }
            continue
        }
        if ($code -ne 0 -or ($null -ne $failures -and $failures -ne 0) -or $errorLines -ne 0) {
            $fail++
            $summary += "FAIL $($entry.Name) (exit=$code failures=$failures error-lines=$errorLines) -> $log"
        }
        else {
            $summary += "ok   $($entry.Name)$(if ($null -ne $failures) { " ($failures failures)" })"
        }
    }
    # suite-summary.txt: the exit code, the entry count, the PASS and FAIL line
    # counts and the commit the suite ran on, saved in this run's own folder.
    $commit = "unknown"
    $tree = "unknown"
    try {
        $commit = (& git -C $root rev-parse HEAD 2>$null | Out-String).Trim()
        $tree = if (& git -C $root status --porcelain 2>$null) { "dirty" } else { "clean" }
    } catch { }
    $verdict = if ($fail -ne 0) { "SUITE FAILED: $fail script(s)" } else { "SUITE PASSED" }
    $status = if ($fail -ne 0) { 1 } else { 0 }
    @(
        "suite run $((Get-Date).ToUniversalTime().ToString('yyyy-MM-dd HH:mm:ss')) UTC",
        "commit=$commit",
        "tree=$tree",
        "entries=$ran",
        "pass-lines=$passLines",
        "fail-lines=$failLines",
        "exit=$status",
        "verdict=$verdict"
    ) | Set-Content -Path (Join-Path $outPath "suite-summary.txt")

    $summary | ForEach-Object { Write-Output $_ }
    Write-Output $verdict
    Write-Output "summary $outPath/suite-summary.txt"
    if ($status -ne 0) { exit 1 }

    if ($Campaign) {
        # A green headless suite is not campaign evidence. This explicit gate
        # runs the native full route and fails the whole QA command on a red
        # campaign, so a green suite cannot hide one when -Campaign is used.
        $campaignOut = Join-Path $outPath "campaign"
        New-Item -ItemType Directory -Force $campaignOut | Out-Null
        $campaignLog = Join-Path $campaignOut "qa_complete_campaign.log"
        $campaignArgs = @("--path", $root, "--audio-driver", "Dummy", "--resolution", "1280x720", "--qa-no-focus-pause",
            "--script", "res://tools/qa/qa_complete_campaign.gd", "--", $campaignOut)
        $campaignErr = "$campaignLog.err"
        $campaignProcess = Start-Process -FilePath $Godot -ArgumentList $campaignArgs -NoNewWindow -Wait -PassThru `
            -RedirectStandardOutput $campaignLog -RedirectStandardError $campaignErr
        if (Test-Path $campaignErr) {
            Get-Content $campaignErr | Add-Content -Path $campaignLog
            Remove-Item $campaignErr -ErrorAction SilentlyContinue
        }
        $campaignCode = $campaignProcess.ExitCode
        $campaignMatch = (Select-String -Path $campaignLog -Pattern "(\d+) failure\(s\)" | Select-Object -Last 1)
        $campaignFailures = if ($campaignMatch) { [int]$campaignMatch.Matches[0].Groups[1].Value } else { 0 }
        if ($campaignCode -ne 0 -or $campaignFailures -ne 0) {
            Write-Output "CAMPAIGN FAILED (exit=$campaignCode failures=$campaignFailures) -> $campaignLog"
            exit 1
        }
        Write-Output "CAMPAIGN PASSED -> $campaignLog"
    }
}
finally {
    Pop-Location
}
