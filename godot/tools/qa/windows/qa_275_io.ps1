# 275: sample the game process's disk I/O from outside the game, every 250 ms.
#
# The question: while the main loop is stuck for a second, is the process reading
# the disk? A burst of reads, or a run of zero reads with the CPU still busy, both
# mean something, so the raw samples are written beside the summary.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_275_io.ps1 `
#       -Out build/qa/275/io.csv
#
# Win32_Process gives per-process ReadTransferCount (bytes) and ReadOperationCount,
# which are cumulative, so each line carries the delta since the previous sample.
# The wall clock is absolute, so a run's `WATCHDOG started unix_ms=` lines up with
# it to the millisecond.

param(
    [string]$Out = "build/qa/275/io.csv",
    [int]$IntervalMs = 250,
    [int]$MaxSeconds = 180
)

$dir = Split-Path -Parent $Out
if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }

"unix_ms,read_bytes,read_ops,write_bytes,procs" | Set-Content -Path $Out -Encoding ASCII

$started = Get-Date
$lastBytes = 0.0
$lastOps = 0.0
$seen = $false

while (((Get-Date) - $started).TotalSeconds -lt $MaxSeconds) {
    $procs = @(Get-CimInstance Win32_Process -Filter "Name LIKE '%odot%'" -ErrorAction SilentlyContinue)
    if ($procs.Count -eq 0) {
        if ($seen) { break }
        Start-Sleep -Milliseconds $IntervalMs
        continue
    }
    $seen = $true
    $bytes = 0.0
    $ops = 0.0
    $writes = 0.0
    foreach ($p in $procs) {
        $bytes += [double]$p.ReadTransferCount
        $ops += [double]$p.ReadOperationCount
        $writes += [double]$p.WriteTransferCount
    }
    $wall = [DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds()
    $dB = if ($lastBytes -gt 0) { $bytes - $lastBytes } else { 0 }
    $dO = if ($lastOps -gt 0) { $ops - $lastOps } else { 0 }
    "{0},{1:F0},{2:F0},{3:F0},{4}" -f $wall, $dB, $dO, $writes, $procs.Count | Add-Content -Path $Out -Encoding ASCII
    $lastBytes = $bytes
    $lastOps = $ops
    Start-Sleep -Milliseconds $IntervalMs
}
Write-Output "IO275 samples written to $Out"
