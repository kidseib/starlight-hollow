# Run the packaged Windows build's HUD-visible Cove batching comparison.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/cove_packaged.ps1
#   ... -Exe build/windows/StarlightHollow.exe -Out build/qa/w13-packaged
#
# This launches the exported EXE, not the editor. QaBenchmark travels to the
# Cove, stages the same camera as the native capture, samples authored and
# merged batching with the HUD visible, captures both stills and writes
# cove_packaged.json. The wrapper adds the process peak working set and a
# pixel comparison of the two stills.
param(
    [string]$Exe = "build/windows/StarlightHollow.exe",
    [string]$Out = "build/qa/w13-packaged",
    [int]$TimeoutSeconds = 180
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$exePath = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
if (-not (Test-Path $exePath)) { throw "Missing executable: $exePath" }

$outDir = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $root $Out }
New-Item -ItemType Directory -Force $outDir | Out-Null
$dataRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("starlight-cove-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $dataRoot | Out-Null

$arguments = @(
    "--qa-cove-batch",
    "--data-root=$dataRoot",
    "--qa-out=$outDir",
    "--resolution", "1920x1010",
    "--audio-driver", "Dummy"
)
Write-Output "data root: $dataRoot"
Write-Output "out dir  : $outDir"
$process = Start-Process -FilePath $exePath -ArgumentList $arguments -PassThru
Write-Output "launched pid $($process.Id)"

$peak = 0L
$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
while (-not $process.HasExited -and (Get-Date) -lt $deadline) {
    try {
        $process.Refresh()
        $peak = [Math]::Max($peak, [int64]$process.PeakWorkingSet64)
    } catch { }
    Start-Sleep -Milliseconds 100
}
if (-not $process.HasExited) {
    $process.Kill()
    throw "The packaged Cove capture did not finish within $TimeoutSeconds s"
}
$peak = [Math]::Max($peak, [int64]$process.PeakWorkingSet64)
Write-Output "exit code: $($process.ExitCode)"
Write-Output ("peak working set: {0:N1} MB" -f ($peak / 1MB))
if ($process.ExitCode -ne 0) { throw "Packaged Cove capture failed with exit $($process.ExitCode)" }

$reportPath = Join-Path $outDir "cove_packaged.json"
if (-not (Test-Path $reportPath)) { throw "No packaged Cove report at $reportPath" }
$report = Get-Content $reportPath -Raw | ConvertFrom-Json

$a = Join-Path $outDir "packaged-cove-authored.png"
$b = Join-Path $outDir "packaged-cove-merged.png"
if (-not (Test-Path $a) -or -not (Test-Path $b)) { throw "Missing packaged Cove stills in $outDir" }

Add-Type -AssemblyName System.Drawing
$ia = [Drawing.Bitmap]::FromFile($a)
$ib = [Drawing.Bitmap]::FromFile($b)
$diff12 = 0
$diff30 = 0
$maxDiff = 0
for ($y = 0; $y -lt $ia.Height; $y++) {
    for ($x = 0; $x -lt $ia.Width; $x++) {
        $pa = $ia.GetPixel($x, $y)
        $pb = $ib.GetPixel($x, $y)
        $d = [Math]::Abs($pa.R - $pb.R) + [Math]::Abs($pa.G - $pb.G) + [Math]::Abs($pa.B - $pb.B)
        if ($d -gt 12) { $diff12++ }
        if ($d -gt 30) { $diff30++ }
        if ($d -gt $maxDiff) { $maxDiff = $d }
    }
}
$pixels = $ia.Width * $ia.Height
$ia.Dispose()
$ib.Dispose()

$report | Add-Member -NotePropertyName process_peak_working_set_bytes -NotePropertyValue $peak -Force
$report | Add-Member -NotePropertyName still_pixels -NotePropertyValue $pixels -Force
$report | Add-Member -NotePropertyName still_diff_gt12 -NotePropertyValue $diff12 -Force
$report | Add-Member -NotePropertyName still_diff_gt30 -NotePropertyValue $diff30 -Force
$report | Add-Member -NotePropertyName still_max_diff -NotePropertyValue $maxDiff -Force
$report | ConvertTo-Json -Depth 5 | Set-Content -Path $reportPath -Encoding utf8

if (-not $report.hud_visible) { throw "Packaged Cove capture did not keep the HUD visible." }
if ([int]$report.window_width -ne 1920 -or [int]$report.window_height -ne 1010) {
    throw "Packaged capture resolution was $($report.window_width)x$($report.window_height), expected 1920x1010."
}
if ([double]$report.merged_draw_mean -ge [double]$report.authored_draw_mean) {
    throw "Packaged batching did not reduce draw calls ($($report.authored_draw_mean) -> $($report.merged_draw_mean))."
}

Write-Output ""
Write-Output ("version      : {0}" -f $report.version)
Write-Output ("adapter      : {0}" -f $report.adapter)
Write-Output ("window       : {0}x{1}  HUD visible={2}" -f $report.window_width, $report.window_height, $report.hud_visible)
Write-Output ("authored     : {0:N1} draw mean, {1:N0} max, {2:N2} ms" -f $report.authored_draw_mean, $report.authored_draw_max, $report.authored_ms_mean)
Write-Output ("merged       : {0:N1} draw mean, {1:N0} max, {2:N2} ms" -f $report.merged_draw_mean, $report.merged_draw_max, $report.merged_ms_mean)
Write-Output ("saved        : {0:N1} draw calls ({1:N1}%)" -f $report.saved_draws, $report.saved_pct)
Write-Output ("peak working : {0:N1} MB" -f ($peak / 1MB))
Write-Output ("static peak  : {0:N1} MB" -f ([double]$report.memory_static_peak_bytes / 1MB))
Write-Output ("video memory : {0:N1} MB" -f ([double]$report.video_memory_bytes / 1MB))
Write-Output ("pixels       : {0} differ >12={1} >30={2} max={3}" -f $pixels, $diff12, $diff30, $maxDiff)
Write-Output "report: $reportPath"
