# 273: sample the game process's CPU from outside the game, every 250 ms.
#
# The question this answers: while the main loop is stuck for a second, is the
# CPU busy or idle? Busy means work we can count; idle means the main thread is
# waiting on something outside itself.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_273_cpu.ps1 `
#       -Out build/qa/273/cpu.csv
#
# It follows any Godot process it finds, sums their processor time and writes one
# line per sample with the absolute wall clock, so the samples can be lined up
# against the game's own `at=` stamps through `WATCHDOG started unix_ms=`.

param(
    [string]$Out = "build/qa/273/cpu.csv",
    [int]$IntervalMs = 250,
    [int]$MaxSeconds = 180
)

$dir = Split-Path -Parent $Out
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }

"unix_ms,cpu_total_ms,cpu_pct,procs" | Set-Content -Path $Out -Encoding ASCII

$started = Get-Date
$lastCpu = 0.0
$lastWall = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
$seen = $false

while (((Get-Date) - $started).TotalSeconds -lt $MaxSeconds) {
    $procs = Get-Process | Where-Object { $_.ProcessName -like "*odot*" }
    if ($procs.Count -eq 0) {
        if ($seen) { break }
        Start-Sleep -Milliseconds $IntervalMs
        continue
    }
    $seen = $true
    $cpu = 0.0
    foreach ($p in $procs) {
        try { $cpu += $p.TotalProcessorTime.TotalMilliseconds } catch { }
    }
    $wall = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
    $pct = 0.0
    if ($lastCpu -gt 0 -and $wall -gt $lastWall) {
        $pct = 100.0 * ($cpu - $lastCpu) / [double]($wall - $lastWall)
    }
    "{0},{1:F1},{2:F1},{3}" -f $wall, $cpu, $pct, $procs.Count | Add-Content -Path $Out -Encoding ASCII
    $lastCpu = $cpu
    $lastWall = $wall
    Start-Sleep -Milliseconds $IntervalMs
}
Write-Output "CPU273 samples written to $Out"
