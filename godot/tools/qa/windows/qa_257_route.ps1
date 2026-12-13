# Piece 257: repeated packaged first-five route runs, with the machine's load and
# the shader/pipeline cache state recorded beside every timing.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_257_route.ps1 `
#       -Out build/qa/257 -Runs 5 -Size 1920x1080 -Tag before
#
#   -Loaded starts N busy PowerShell processes for the whole batch, the same
#   proxy pieces 208 and 179 used. -Cold clears the shader and driver caches
#   before every run (the engine can only read a cache at launch, so the clear
#   has to happen outside it).
param(
    [string]$Out = "build/qa/257",
    [int]$Runs = 5,
    [string]$Size = "1920x1080",
    [string]$Tag = "before",
    [switch]$Loaded,
    [int]$Load = 8,
    [switch]$Cold,
    [string]$Extra = "",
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

$spinners = @()
if ($Loaded) {
    for ($i = 0; $i -lt $Load; $i++) {
        $spinners += Start-Process -FilePath "powershell.exe" -ArgumentList @("-NoProfile", "-Command", "while(`$true){}") -WindowStyle Hidden -PassThru
    }
    Start-Sleep -Seconds 2
}

$summary = @()
try {
    for ($i = 1; $i -le $Runs; $i++) {
        if ($Cold) {
            foreach ($path in @($godotCache, $amdCache)) {
                if (Test-Path $path) { Get-ChildItem -Path $path -Recurse -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue }
                if (Test-Path $path) { Get-ChildItem -Path $path -Recurse -Directory -ErrorAction SilentlyContinue | Sort-Object FullName -Descending | ForEach-Object { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue } }
            }
        }
        $runDir = Join-Path $outPath ("run-{0}-{1}-{2}" -f $Tag, ($Size -replace "x", "x"), $i)
        New-Item -ItemType Directory -Force $runDir | Out-Null
        $log = Join-Path $outPath ("{0}-{1}-r{2}.log" -f $Tag, $Size, $i)
        $errLog = "$log.err"
        $cacheBefore = CacheFiles $godotCache
        $amdBefore = CacheFiles $amdCache
        $procBefore = (Get-Process -ErrorAction SilentlyContinue | Measure-Object).Count
        $cpuBefore = TotalCpu
        $envNames = @()
        if ($SetEnv) {
            foreach ($pair in $SetEnv.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries)) {
                $bits = $pair.Split("=", 2)
                if ($bits.Count -eq 2) { Set-Item -Path ("env:" + $bits[0]) -Value $bits[1]; $envNames += $pair }
            }
        }
        $watch = [System.Diagnostics.Stopwatch]::StartNew()
        $extraArgs = @()
        if ($Extra) { $extraArgs = $Extra.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries) }
        $arguments = @("--path", $root, "--audio-driver", "Dummy", "--resolution", $Size, "--qa-no-focus-pause", "--",
            "--qa-first-five", "--qa-out=$runDir", "--data-root=$runDir/data") + $extraArgs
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
        $veil = if ($text -match "PERF warmup total=(\d+)") { [int]$Matches[1] } else { -1 }
        $control = if ($text -match "PERF control total=(\d+) veil=(\d+)") { [int]$Matches[1] } else { -1 }
        $fails = ([regex]::Matches($text, "(?m)^FAIL: ")).Count
        $passes = ([regex]::Matches($text, "(?m)^PASS: ")).Count
        $stage = @{}
        foreach ($m in [regex]::Matches($text, "PERF warm (turn|sprites|labels|hud|previews|unhide|ring|audio|exports)=(\d+)")) {
            $stage[$m.Groups[1].Value] = [int]$m.Groups[2].Value
        }
        $beat = @{}
        $firstMove = 0.0
        if ($text -match "FIRSTFIVE MOVE .*?max_ms=([0-9.]+)") { $firstMove = [double]$Matches[1] }
        $json = Join-Path $runDir "first_five.json"
        if (Test-Path $json) {
            try {
                $report = Get-Content $json -Raw | ConvertFrom-Json
                foreach ($name in @("grove_arch", "golden_bud", "mossy_vines")) {
                    if ($report.stage_max_ms.PSObject.Properties.Name -contains $name) {
                        $beat[$name] = [math]::Round([double]$report.stage_max_ms.$name, 1)
                    }
                }
            } catch { }
        }
        $line = "{0} r{1} size={2} extra='{3}' env='{4}' exit={5} fail={6} pass={7} veil={8} control={9} turn={10} sprites={11} labels={12} hud={13} unhide={14} cache_godot_before={15} after={16} amd_before={17} procs={18} load_pct={19:N1} grove_arch_max={20} golden_bud_max={21}" -f `
            $Tag, $i, $Size, $Extra, $SetEnv, $process.ExitCode, $fails, $passes, $veil, $control,
            $stage["turn"], $stage["sprites"], $stage["labels"], $stage["hud"], $stage["unhide"],
            $cacheBefore, $cacheAfter, $amdBefore, $procBefore, $loadPct,
            $beat["grove_arch"], $beat["golden_bud"]
        Write-Output $line
        $summary += $line
    }
}
finally {
    foreach ($p in $spinners) { try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch { } }
    $summary | Set-Content -Path (Join-Path $outPath ("{0}-{1}-summary.txt" -f $Tag, $Size))
}
