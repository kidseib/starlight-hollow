# Piece 258: the same packaged first-five route, alternating window sizes inside
# one batch, with the engine's own CPU separated from the desktop's, the pixels
# the 3D pass really draws, and the top CPU consumers named.
#
# 257 measured this with a `load_pct` column that subtracted only the process it
# started. On Windows the Godot *console* launcher is the process that is started
# and the engine is its child, so that column included the game's own CPU. This
# driver credits the engine child, so `load_pct` is the desktop and `game_cores`
# is the game.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_258_sizes.ps1 `
#       -Out build/qa/258/sizes -Rounds 5 -Sizes 1920x1080,1152x648
param(
    [string]$Out = "build/qa/258/sizes",
    [int]$Rounds = 5,
    [string]$Sizes = "1920x1080,1152x648",
    [int]$Loaded = 0,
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
# The engine is the console launcher's child. Only processes that started inside
# this run are counted, so an earlier run's engine can never be credited twice.
function EngineCpu([datetime]$after) {
    $sum = 0.0
    foreach ($p in Get-Process -Name "Godot_v4.7.2-stable_win64" -ErrorAction SilentlyContinue) {
        try { if ($p.StartTime -ge $after) { $sum += $p.CPU } } catch { }
    }
    return $sum
}
function CpuSnapshot() {
    $h = @{}
    foreach ($p in Get-Process -ErrorAction SilentlyContinue) {
        try { $h[$p.Id] = @{ Name = $p.ProcessName; Cpu = [double]$p.CPU } } catch { }
    }
    return $h
}
function TopConsumers($before, $after) {
    $deltas = @()
    foreach ($id in $after.Keys) {
        if ($after[$id].Name -like "Godot_v4.7.2*") { continue }
        $was = if ($before.ContainsKey($id)) { $before[$id].Cpu } else { 0.0 }
        $d = $after[$id].Cpu - $was
        if ($d -gt 0.5) { $deltas += [pscustomobject]@{ Name = $after[$id].Name; Sec = [math]::Round($d, 2) } }
    }
    $top = $deltas | Sort-Object -Property Sec -Descending | Select-Object -First 3
    return (($top | ForEach-Object { "{0}:{1}" -f $_.Name, $_.Sec }) -join ",")
}

$spinners = @()
for ($i = 0; $i -lt $Loaded; $i++) {
    $spinners += Start-Process -FilePath "powershell.exe" -ArgumentList @("-NoProfile", "-Command", "while(`$true){}") -WindowStyle Hidden -PassThru
}
if ($Loaded -gt 0) { Start-Sleep -Seconds 2 }

$summary = @()
try {
    for ($r = 1; $r -le $Rounds; $r++) {
        foreach ($size in $Sizes.Split(",")) {
            $runDir = Join-Path $outPath ("run-r{0}-{1}" -f $r, $size)
            New-Item -ItemType Directory -Force $runDir | Out-Null
            $log = Join-Path $outPath ("r{0}-{1}.log" -f $r, $size)
            $errLog = "$log.err"
            $cacheBefore = CacheFiles $godotCache
            $amdBefore = CacheFiles $amdCache
            $procBefore = (Get-Process -ErrorAction SilentlyContinue | Measure-Object).Count
            $cpuBefore = TotalCpu
            $snapBefore = CpuSnapshot
            $runStart = Get-Date
            $watch = [System.Diagnostics.Stopwatch]::StartNew()
            $arguments = @("--path", $root, "--audio-driver", "Dummy", "--resolution", $size, "--qa-no-focus-pause", "--",
                "--qa-first-five", "--qa-out=$runDir", "--data-root=$runDir/data")
            $process = Start-Process -FilePath $Godot -ArgumentList $arguments -NoNewWindow -Wait -PassThru `
                -RedirectStandardOutput $log -RedirectStandardError $errLog
            $watch.Stop()
            if (Test-Path $errLog) {
                try { [System.IO.File]::AppendAllText($log, [System.IO.File]::ReadAllText($errLog)) } catch { }
                Remove-Item $errLog -ErrorAction SilentlyContinue
            }
            $cpuAfter = TotalCpu
            $gameCpu = EngineCpu $runStart
            try { if ($process.TotalProcessorTime) { $gameCpu += $process.TotalProcessorTime.TotalSeconds } } catch { }
            $desktopCpu = [Math]::Max(0.0, $cpuAfter - $cpuBefore - $gameCpu)
            $elapsed = [Math]::Max($watch.Elapsed.TotalSeconds, 0.001)
            $loadPct = 100.0 * $desktopCpu / ($elapsed * $cores)
            $gameCores = $gameCpu / $elapsed
            $top = TopConsumers $snapBefore (CpuSnapshot)
            $text = if (Test-Path $log) { Get-Content $log -Raw } else { "" }
            $veil = if ($text -match "PERF warmup total=(\d+)") { [int]$Matches[1] } else { -1 }
            $fails = ([regex]::Matches($text, "(?m)^FAIL: ")).Count
            $passes = ([regex]::Matches($text, "(?m)^PASS: ")).Count
            $stage = @{}
            foreach ($m in [regex]::Matches($text, "PERF warm (turn|sprites|labels|hud|previews|unhide)=(\d+)")) {
                $stage[$m.Groups[1].Value] = [int]$m.Groups[2].Value
            }
            $win = ""; $render = ""
            $json = Join-Path $runDir "first_five.json"
            if (Test-Path $json) {
                try {
                    $rep = Get-Content $json -Raw | ConvertFrom-Json
                    $win = "{0}x{1}" -f $rep.window_width, $rep.window_height
                    $render = "{0}x{1}" -f $rep.render_width, $rep.render_height
                } catch { }
            }
            $line = "r{0} asked={1} window={2} render={3} exit={4} fail={5} pass={6} veil={7} turn={8} sprites={9} labels={10} hud={11} unhide={12} cache_before={13} amd_before={14} procs={15} wall_s={16:N1} game_cores={17:N2} desktop_pct={18:N1} top='{19}'" -f `
                $r, $size, $win, $render, $process.ExitCode, $fails, $passes, $veil,
                $stage["turn"], $stage["sprites"], $stage["labels"], $stage["hud"], $stage["unhide"],
                $cacheBefore, $amdBefore, $procBefore, $elapsed, $gameCores, $loadPct, $top
            Write-Output $line
            $summary += $line
        }
    }
}
finally {
    foreach ($p in $spinners) { try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch { } }
    $summary | Set-Content -Path (Join-Path $outPath ("interleaved-loaded{0}-summary.txt" -f $Loaded))
}
