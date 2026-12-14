# Piece 294: launch-to-control and per-frame luminance on a windowed run, with
# the cache state and the machine load recorded beside every number so a cold
# run is never compared with a warm one.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_294_start.ps1 `
#       -Out build/qa/294 -Runs 2 -Tag before -Mode timing
#
# -Mode timing  : frame times only (the timing evidence)
# -Mode lum     : per-frame mean luminance (what was on screen)
# -SetEnv       : KEY=VALUE that the child inherits, e.g. STARLIGHT_QA_NO_START_PICTURE=1
param(
    [string]$Out = "build/qa/294",
    [int]$Runs = 1,
    [string]$Tag = "before",
    [string]$Mode = "timing",
    [string]$Size = "1920x1080",
    [string]$SetEnv = "",
    [string]$Godot = ""
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
if (-not $Godot) {
    if ($env:GODOT) { $Godot = $env:GODOT }
    else {
        $portable = Join-Path (Join-Path $root "../.toolchain") "Godot_v4.7.2-stable_win64_console.exe"
        if (Test-Path $portable) { $Godot = (Resolve-Path $portable).Path }
    }
}
if (-not $Godot -or -not (Test-Path $Godot)) { throw "Godot binary not found. Pass -Godot or set GODOT." }

$outPath = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $root $Out }
New-Item -ItemType Directory -Force $outPath | Out-Null
$env:STARLIGHT_QA_GRABBER = "0"
$cores = [Environment]::ProcessorCount
$godotCache = Join-Path $env:APPDATA "Godot/app_userdata/Starlight Hollow/shader_cache"
$amdCache = Join-Path $env:LOCALAPPDATA "AMD/OglCache"

function CacheFiles([string]$path) {
    if ([string]::IsNullOrEmpty($path) -or -not (Test-Path $path)) { return 0 }
    return (Get-ChildItem -Path $path -Recurse -File -ErrorAction SilentlyContinue | Measure-Object).Count
}
function TotalCpu() {
    $sum = 0.0
    foreach ($p in Get-Process -ErrorAction SilentlyContinue) {
        try { $sum += $p.CPU } catch { }
    }
    return $sum
}

$summary = @()
for ($i = 1; $i -le $Runs; $i++) {
    $runDir = Join-Path $outPath ("$Tag-$Mode-r$i")
    New-Item -ItemType Directory -Force $runDir | Out-Null
    $log = Join-Path $outPath ("$Tag-$Mode-r$i.log")
    $errLog = "$log.err"
    $cacheBefore = CacheFiles $godotCache
    $amdBefore = CacheFiles $amdCache
    $procBefore = (Get-Process -ErrorAction SilentlyContinue | Measure-Object).Count
    $cpuBefore = TotalCpu
    $envName = "(none)"
    if ($SetEnv) {
        $bits = $SetEnv.Split("=", 2)
        if ($bits.Count -eq 2) { Set-Item -Path ("env:" + $bits[0]) -Value $bits[1]; $envName = $SetEnv }
    }
    $watch = [System.Diagnostics.Stopwatch]::StartNew()
    $arguments = @("--path", $root, "--audio-driver", "Dummy", "--resolution", $Size, "--qa-no-focus-pause", "--",
        "--qa-start294", "--qa-out=$runDir", "--qa-tag=$Tag", "--data-root=$runDir/data")
    if ($Mode -eq "lum") { $arguments += "--qa-lum" }
    $process = Start-Process -FilePath $Godot -ArgumentList $arguments -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $log -RedirectStandardError $errLog
    $watch.Stop()
    if (Test-Path $errLog) {
        try { [System.IO.File]::AppendAllText($log, [System.IO.File]::ReadAllText($errLog)) } catch { }
        Remove-Item $errLog -ErrorAction SilentlyContinue
    }
    $cpuAfter = TotalCpu
    $gameCpu = 0.0
    try { if ($process.TotalProcessorTime) { $gameCpu = $process.TotalProcessorTime.TotalSeconds } } catch { }
    $elapsed = [Math]::Max($watch.Elapsed.TotalSeconds, 0.001)
    $systemCpu = [Math]::Max(0.0, $cpuAfter - $cpuBefore - $gameCpu)
    $loadPct = 100.0 * $systemCpu / ($elapsed * $cores)
    $cacheAfter = CacheFiles $godotCache
    $text = if (Test-Path $log) { Get-Content $log -Raw } else { "" }
    $firstFrame = -1; $control = -1; $veil = -1; $enter = -1
    if ($text -match "START294 first_frame_ms=(\d+)") { $firstFrame = [int]$Matches[1] }
    if ($text -match "START294 control_ms=(\d+) veil_ms=(-?\d+)") { $control = [int]$Matches[1]; $veil = [int]$Matches[2] }
    if ($text -match "START294 enter_ms=(\d+)") { $enter = [int]$Matches[1] }
    $errors = ([regex]::Matches($text, "(?m)^ERROR: ")).Count
    $line = "{0} {1} r{2} size={3} env='{4}' exit={5} first_frame_ms={6} enter_ms={7} control_ms={8} veil_ms={9} cache_godot_before={10} after={11} amd_before={12} procs={13} load_pct={14:N1} errors={15}" -f `
        $Tag, $Mode, $i, $Size, $envName, $process.ExitCode, $firstFrame, $enter, $control, $veil,
        $cacheBefore, $cacheAfter, $amdBefore, $procBefore, $loadPct, $errors
    Write-Output $line
    $summary += $line
}
$summary | Set-Content -Path (Join-Path $outPath ("{0}-{1}-summary.txt" -f $Tag, $Mode))
