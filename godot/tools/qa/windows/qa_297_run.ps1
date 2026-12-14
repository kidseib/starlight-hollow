# Piece 297: one boot run, measured from outside, with its machine state beside it.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_297_run.ps1 `
#       -Tag pack-win -Out build/qa/297 -Exe build/windows-11.59-final/StarlightHollow.exe `
#       -Size 1920x1080 -GameArgs "--qa-start294 --qa-out=<dir>"
#
#   powershell ... -Tag dev-head -Out build/qa/297 -Godot <Godot console exe> -Headless
#
# What it records for every run:
#   * the moment each output line arrives, in ms from process start (`<tag>.timeline.txt`)
#   * the moment the process owns a visible window (`window_ms`)
#   * AMD driver cache files/bytes before and after, so no run is compared warm-to-cold
#   * machine load over the run: total CPU seconds of every other process, divided by
#     the run's wall time and the core count
#   * the engine's own stamps out of the log: `START294 begin ready_ms`, `frame=N ms`,
#     `first_frame_ms`, `PERF ...`, `ERROR:` count
#
# It writes no picture and it never writes beside a sealed build: the game gets a
# throwaway `--data-root`, and every file this script makes goes to `-Out`.
param(
    [Parameter(Mandatory = $true)][string]$Tag,
    [Parameter(Mandatory = $true)][string]$Out,
    [string]$Exe = "",
    [string]$Godot = "",
    [switch]$Headless,
    [string]$Size = "1920x1080",
    [string]$SetEnv = "",
    [string]$GameArgs = "",
    [int]$TimeoutMs = 140000,
    [switch]$VerboseLog
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$outDir = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $root $Out }
New-Item -ItemType Directory -Force $outDir | Out-Null
$dataRoot = Join-Path $env:TEMP ("297data-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $dataRoot | Out-Null

Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win297 {
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
$null = [Win297]::SetProcessDPIAware()

$GodotCache = Join-Path $env:APPDATA "Godot/app_userdata/Starlight Hollow/shader_cache"
$AmdCache = Join-Path $env:LOCALAPPDATA "AMD/OglCache"

function CacheStat([string]$path) {
    if ([string]::IsNullOrEmpty($path) -or -not (Test-Path $path)) { return @(0, 0) }
    $files = Get-ChildItem -Path $path -Recurse -File -ErrorAction SilentlyContinue
    return @(($files | Measure-Object).Count, (($files | Measure-Object -Property Length -Sum).Sum))
}
function TotalCpu() {
    $sum = 0.0
    foreach ($p in Get-Process -ErrorAction SilentlyContinue) {
        try { $sum += $p.CPU } catch { }
    }
    return $sum
}
function InstLoad() {
    try {
        return (Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average
    } catch { return -1 }
}

$exeArgs = @("--data-root=$dataRoot", "--audio-driver", "Dummy", "--qa-no-focus-pause")
if ($Headless) { $exeArgs += "--headless" } else { $exeArgs += @("--resolution", $Size) }
if ($VerboseLog) { $exeArgs += "--verbose" }
if ($GameArgs) { $exeArgs += $GameArgs.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries) }
$file = ""
if ($Exe) {
    $file = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
    $arguments = $exeArgs
} else {
    if (-not $Godot) {
        if ($env:GODOT) { $Godot = $env:GODOT }
        else {
            $portable = Join-Path (Join-Path $root "../.toolchain") "Godot_v4.7.2-stable_win64_console.exe"
            if (Test-Path $portable) { $Godot = (Resolve-Path $portable).Path }
        }
    }
    if (-not $Godot -or -not (Test-Path $Godot)) { throw "Godot binary not found. Pass -Godot or set GODOT." }
    $file = $Godot
    $arguments = @("--path", $root) + $exeArgs
}

if ($SetEnv) {
    $bits = $SetEnv.Split("=", 2)
    if ($bits.Count -eq 2) { Set-Item -Path ("env:" + $bits[0]) -Value $bits[1] }
}

$log = Join-Path $outDir ("$Tag.log")
$errLog = "$log.err"
$timeLine = Join-Path $outDir ("$Tag.timeline.txt")
Remove-Item $log, $errLog, $timeLine -ErrorAction SilentlyContinue

$amdBefore = CacheStat $AmdCache
$godotBefore = CacheStat $GodotCache
$dataBefore = CacheStat (Join-Path $dataRoot "shader_cache")
$procsBefore = (Get-Process -ErrorAction SilentlyContinue | Measure-Object).Count
$instBefore = InstLoad
$cpuBefore = TotalCpu

$watch = [System.Diagnostics.Stopwatch]::StartNew()
$proc = Start-Process -FilePath $file -ArgumentList $arguments -PassThru -NoNewWindow `
    -RedirectStandardOutput $log -RedirectStandardError $errLog
$rows = New-Object System.Collections.Generic.List[string]
$cpuRows = New-Object System.Collections.Generic.List[string]
$read = 0
$windowMs = -1
$carry = ""
while (-not $proc.HasExited -and $watch.Elapsed.TotalMilliseconds -lt $TimeoutMs) {
    $t = [Math]::Round($watch.Elapsed.TotalMilliseconds)
    if ($windowMs -lt 0) {
        try {
            $proc.Refresh()
            if ($proc.MainWindowHandle -ne [IntPtr]::Zero) { $windowMs = $t; $rows.Add("$t WINDOW handle=$($proc.MainWindowHandle)") }
        } catch { }
    }
    # CPU the game itself has burned by this moment: the number that says
    # whether a long frame is work on the CPU or a wait on the driver.
    try {
        $proc.Refresh()
        $ws = [Math]::Round([double]$proc.WorkingSet64 / 1MB)
        $cpuRows.Add(("{0},{1:N2},{2:N0}" -f $t, [double]$proc.TotalProcessorTime.TotalSeconds, $ws))
    } catch { }
    $chunk = ""
    try {
        if (Test-Path $log) {
            $fs = [System.IO.File]::Open($log, "Open", "Read", "ReadWrite")
            try {
                if ($fs.Length -gt $read) {
                    $fs.Position = $read
                    $buf = New-Object byte[] ($fs.Length - $read)
                    $null = $fs.Read($buf, 0, $buf.Length)
                    $read = [int]$fs.Length
                    $chunk = [System.Text.Encoding]::UTF8.GetString($buf)
                }
            } finally { $fs.Dispose() }
        }
    } catch { }
    if ($chunk) {
        $text = $carry + $chunk
        $parts = $text -split "`r?`n"
        $carry = $parts[-1]
        for ($i = 0; $i -lt $parts.Count - 1; $i++) {
            if ($parts[$i].Trim()) { $rows.Add("$t $($parts[$i])") }
        }
    }
    Start-Sleep -Milliseconds 20
}
$timedOut = -not $proc.HasExited
if ($timedOut) { try { $proc.Kill() } catch { } }
try { $proc.WaitForExit(10000) | Out-Null } catch { }
$watch.Stop()
if ($carry.Trim()) { $rows.Add("$([Math]::Round($watch.Elapsed.TotalMilliseconds)) $carry") }
$rows | Set-Content -Path $timeLine
$cpuRows | Set-Content -Path (Join-Path $outDir ("$Tag.cpu.csv"))

$cpuAfter = TotalCpu
$elapsed = [Math]::Max($watch.Elapsed.TotalSeconds, 0.001)
$gameCpu = 0.0
try { $gameCpu = [double]$proc.TotalProcessorTime.TotalSeconds } catch { }
$systemCpu = [Math]::Max(0.0, $cpuAfter - $cpuBefore - $gameCpu)
$loadPct = 100.0 * $systemCpu / ($elapsed * [Environment]::ProcessorCount)
$amdAfter = CacheStat $AmdCache
$godotAfter = CacheStat $GodotCache
$dataAfter = CacheStat (Join-Path $dataRoot "shader_cache")
$instAfter = InstLoad

$text = ""
if (Test-Path $log) { $text = Get-Content $log -Raw }
if (Test-Path $errLog) { $text += "`n" + (Get-Content $errLog -Raw) }
$ready = -1; $firstFrame = -1; $enter = -1; $control = -1; $veil = -1
if ($text -match "START294 begin .*ready_ms=(\d+)") { $ready = [int]$Matches[1] }
if ($text -match "START294 first_frame_ms=(\d+)") { $firstFrame = [int]$Matches[1] }
if ($text -match "START294 enter_ms=(\d+)") { $enter = [int]$Matches[1] }
if ($text -match "START294 control_ms=(\d+)") { $control = [int]$Matches[1] }
if ($text -match "START294 control_ms=\d+ veil_ms=(-?\d+)") { $veil = [int]$Matches[1] }
$frames = @()
foreach ($m in [regex]::Matches($text, "START294 frame=(\d+) ms=(\d+)")) { $frames += "$($m.Groups[1].Value):$($m.Groups[2].Value)" }
$warm = ""
if ($text -match "PERF warmup total=(\d+)") { $warm = $Matches[1] }
$falls = ""
if ($text -match "falls_build_ms=(\d+)") { $falls = $Matches[1] }
$errors = ([regex]::Matches($text, "(?m)^ERROR: ")).Count
$gap = -1
if ($ready -ge 0 -and $firstFrame -ge 0) { $gap = $firstFrame - $ready }
$line = ("{0} file='{1}' headless={2} env='{3}' exit={4} timed_out={5} wall_ms={6} window_ms={7} ready_ms={8} first_frame_ms={9} gap_ready_to_frame={10} enter_ms={11} control_ms={12} veil_ms={13} warmup_ms={14} falls_ms={15} frames='{16}' load_pct={17:N1} inst_load_before={18} after={19} proc_cpu_s={20:N1} amd_before={21}/{22} amd_after={23}/{24} godot_before={25} godot_after={26} data_shader_before={27} after={28} procs_before={29} errors={30}" -f `
    $Tag, (Split-Path $file -Leaf), [bool]$Headless, $SetEnv, $proc.ExitCode, $timedOut,
    [Math]::Round($watch.Elapsed.TotalMilliseconds), $windowMs, $ready, $firstFrame,
    $gap,
    $enter, $control, $veil, $warm, $falls, ($frames -join ","),
    $loadPct, $instBefore, $instAfter, $gameCpu,
    $amdBefore[0], $amdBefore[1], $amdAfter[0], $amdAfter[1], $godotBefore[0], $godotAfter[0],
    $dataBefore[0], $dataAfter[0], $procsBefore, $errors)
Write-Output $line
$line | Set-Content -Path (Join-Path $outDir ("$Tag.summary.txt"))
Remove-Item -Recurse -Force $dataRoot -ErrorAction SilentlyContinue
