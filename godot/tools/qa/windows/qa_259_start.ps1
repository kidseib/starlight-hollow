# Piece 259: the start window, measured. Each round runs the packaged first-five
# route twice — once in the old 1280x720 start window (`--resolution 1280x720`),
# once with no size on the command line so the game sizes itself to the display —
# alternating inside one batch on one machine, with the process count and the
# desktop's CPU beside each run.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_259_start.ps1 `
#       -Out build/qa/259/start -Rounds 5
param(
    [string]$Out = "build/qa/259/start",
    [int]$Rounds = 5,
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
# The `old` case is a QA runner with its own window (project start 1280x720); the
# `new` case is the child's own start, so the QA marker is cleared for that child
# only. Without it the game sizes itself to the display.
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
for ($r = 1; $r -le $Rounds; $r++) {
    foreach ($case in @("old", "new")) {
        $runDir = Join-Path $outPath ("run-r{0}-{1}" -f $r, $case)
        New-Item -ItemType Directory -Force $runDir | Out-Null
        $log = Join-Path $outPath ("r{0}-{1}.log" -f $r, $case)
        $errLog = "$log.err"
        $cacheBefore = CacheFiles $godotCache
        $amdBefore = CacheFiles $amdCache
        $procBefore = (Get-Process -ErrorAction SilentlyContinue | Measure-Object).Count
        $cpuBefore = TotalCpu
        if ($case -eq "old") { $env:STARLIGHT_QA_GRABBER = "0" } else { $env:STARLIGHT_QA_GRABBER = "" }
        $arguments = @("--path", $root, "--audio-driver", "Dummy")
        $arguments += @("--qa-no-focus-pause", "--", "--qa-first-five", "--qa-out=$runDir", "--data-root=$runDir/data")
        $process = Start-Process -FilePath $Godot -ArgumentList $arguments -NoNewWindow -Wait -PassThru `
            -RedirectStandardOutput $log -RedirectStandardError $errLog
        if (Test-Path $errLog) {
            try { [System.IO.File]::AppendAllText($log, [System.IO.File]::ReadAllText($errLog)) } catch { }
            Remove-Item $errLog -ErrorAction SilentlyContinue
        }
        $cpuAfter = TotalCpu
        $text = if (Test-Path $log) { Get-Content $log -Raw } else { "" }
        $startLine = ""
        if ($text -match "(?m)^(START_WINDOW .*)$") { $startLine = $Matches[1].Trim() }
        $veil = if ($text -match "PERF warmup total=(\d+)") { [int]$Matches[1] } else { -1 }
        $fails = ([regex]::Matches($text, "(?m)^FAIL: ")).Count
        $passes = ([regex]::Matches($text, "(?m)^PASS: ")).Count
        $stage = @{}
        foreach ($m in [regex]::Matches($text, "PERF warm (turn|sprites|labels|hud|previews|unhide)=(\d+)")) {
            $stage[$m.Groups[1].Value] = [int]$m.Groups[2].Value
        }
        $win = ""; $render = ""; $gate = ""; $focus = ""; $vsync = ""; $fps = ""; $worst = ""; $checks = ""
        $json = Join-Path $runDir "first_five.json"
        if (Test-Path $json) {
            try {
                $rep = Get-Content $json -Raw | ConvertFrom-Json
                $win = "{0}x{1}" -f $rep.window_width, $rep.window_height
                $render = "{0}x{1}" -f $rep.render_width, $rep.render_height
                $gate = "beat={0}/over={1}" -f $rep.beat_frames_over_budget, $rep.frames_over_budget
                $focus = [string]$rep.focus_window
                $vsync = [string]$rep.vsync_mode
                $fps = "{0:N1}" -f [double]$rep.fps_mean
                $worst = "{0:N1}" -f [double]$rep.frame_ms_max
                $checks = "{0}/{1}" -f $rep.checks, $rep.failures
            } catch { }
        }
        $line = "r{0} case={1} window={2} render={3} veil={4} turn={5} labels={6} hud={7} checks={8} fps_mean={9} worst_ms={10} gate={11} focus={12} vsync={13} procs_before={14} cache={15}/{16}" -f `
            $r, $case, $win, $render, $veil, $stage["turn"], $stage["labels"], $stage["hud"], $checks, $fps, $worst, $gate, $focus, $vsync, $procBefore, $cacheBefore, $amdBefore
        Write-Output $line
        if ($startLine) { Write-Output ("    " + $startLine) }
        $summary += $line
    }
}
$summary | Set-Content -Path (Join-Path $outPath "start-window-summary.txt")
