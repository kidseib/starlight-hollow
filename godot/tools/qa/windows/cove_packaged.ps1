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
$ia = $null
$ib = $null
try {
    $ia = [Drawing.Bitmap]::FromFile($a)
    $ib = [Drawing.Bitmap]::FromFile($b)
    if ($ia.Width -ne $ib.Width -or $ia.Height -ne $ib.Height) {
        throw "Packaged Cove stills have different sizes."
    }
    $width = $ia.Width
    $height = $ia.Height
    $pixels = $width * $height
    $diff12 = 0
    $diff30 = 0
    $maxDiff = 0
    $minX = $width
    $minY = $height
    $maxX = -1
    $maxY = -1
    for ($y = 0; $y -lt $height; $y++) {
        for ($x = 0; $x -lt $width; $x++) {
            $pa = $ia.GetPixel($x, $y)
            $pb = $ib.GetPixel($x, $y)
            $d = [Math]::Abs($pa.R - $pb.R) + [Math]::Abs($pa.G - $pb.G) + [Math]::Abs($pa.B - $pb.B)
            if ($d -gt 12) {
                $diff12++
                if ($x -lt $minX) { $minX = $x }
                if ($x -gt $maxX) { $maxX = $x }
                if ($y -lt $minY) { $minY = $y }
                if ($y -gt $maxY) { $maxY = $y }
            }
            if ($d -gt 30) { $diff30++ }
            if ($d -gt $maxDiff) { $maxDiff = $d }
        }
    }
    if ($diff12 -eq 0) { $minX = 0; $minY = 0; $maxX = 0; $maxY = 0 }
} finally {
    if ($null -ne $ia) { $ia.Dispose() }
    if ($null -ne $ib) { $ib.Dispose() }
}

$diff12Pct = 100.0 * $diff12 / $pixels
$bbox = [pscustomobject]@{ min_x = $minX; min_y = $minY; max_x = $maxX; max_y = $maxY }
$report | Add-Member -NotePropertyName process_peak_working_set_bytes -NotePropertyValue $peak -Force
$report | Add-Member -NotePropertyName still_pixels -NotePropertyValue $pixels -Force
$report | Add-Member -NotePropertyName still_diff_gt12 -NotePropertyValue $diff12 -Force
$report | Add-Member -NotePropertyName still_diff_gt12_pct -NotePropertyValue ([Math]::Round($diff12Pct, 4)) -Force
$report | Add-Member -NotePropertyName still_diff_gt30 -NotePropertyValue $diff30 -Force
$report | Add-Member -NotePropertyName still_max_diff -NotePropertyValue $maxDiff -Force
$report | Add-Member -NotePropertyName still_bbox -NotePropertyValue $bbox -Force
$report | ConvertTo-Json -Depth 5 | Set-Content -Path $reportPath -Encoding utf8

if (-not $report.hud_visible) { throw "Packaged Cove capture did not keep the HUD visible." }
if (-not $report.vsync_disabled) { throw "Packaged Cove capture did not disable VSync." }
if ([int]$report.window_width -ne 1920 -or [int]$report.window_height -ne 1010) {
    throw "Packaged capture resolution was $($report.window_width)x$($report.window_height), expected 1920x1010."
}
if ([double]$report.merged_draw_mean -gt 450.0) {
    throw "Packaged batched Cove is over the 450-call budget ($($report.merged_draw_mean))."
}
if ([double]$report.saved_draws -lt 200.0) {
    throw "Packaged batching saved only $($report.saved_draws) draw calls; expected at least 200."
}
if ($diff12Pct -gt 0.5) {
    throw "Packaged stills differ on $($diff12Pct.ToString('0.000'))% of pixels (>12/765); expected at most 0.5%."
}
if ($maxDiff -gt 500) {
    throw "Packaged still difference reaches $maxDiff/765; expected no localized prop change above 500."
}
if ($diff12 -gt 0 -and ($minY -lt [int]($height * 0.55) -or $maxY -gt [int]($height * 0.80))) {
    throw "Packaged still difference leaves the bottom band (y=$minY..$maxY, expected $([int]($height * 0.55))..$([int]($height * 0.80)))."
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
Write-Output ("pixels       : {0} differ >12={1} ({2:N3}%) >30={3} max={4} bbox=({5},{6})-({7},{8})" -f $pixels, $diff12, $diff12Pct, $diff30, $maxDiff, $minX, $minY, $maxX, $maxY)
Write-Output "report: $reportPath"
