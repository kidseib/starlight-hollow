# Launch the packaged Windows build on the real GPU and record its frame pacing.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/smoke.ps1
#   ... -Exe build\windows\StarlightHollow.exe -Seconds 20
#
# The game is run with --qa-benchmark against a throwaway data root, so this
# never reads or writes the player's own saves. It is a runtime check of the
# exported executable, not of the editor.
param(
    [string]$Exe = "build/windows/StarlightHollow.exe",
    [int]$Seconds = 20,
    [int]$TimeoutSeconds = 180,
    [string]$Resolution = "1280x720"
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$exePath = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
if (-not (Test-Path $exePath)) { throw "Missing executable: $exePath" }

$dataRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("starlight-qa-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $dataRoot | Out-Null
Write-Output "data root: $dataRoot"

$arguments = @("--qa-benchmark", "--qa-benchmark-seconds=$Seconds", "--data-root=$dataRoot", "--resolution", $Resolution)
$process = Start-Process -FilePath $exePath -ArgumentList $arguments -PassThru
Write-Output "launched pid $($process.Id)"

if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
    $process.Kill()
    throw "The packaged game did not finish its benchmark within $TimeoutSeconds s"
}
Write-Output "exit code: $($process.ExitCode)"

$reportPath = Join-Path $dataRoot "data/logs/benchmark.json"
if (-not (Test-Path $reportPath)) {
    throw "No benchmark report at $reportPath (exit $($process.ExitCode)). The build may have failed to boot."
}
$report = Get-Content $reportPath -Raw | ConvertFrom-Json
$expectedVersion = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
if (-not $report.version) { throw "The packaged benchmark did not report a game version." }
if ($report.version -ne $expectedVersion) { throw "Packaged version '$($report.version)' does not match VERSION '$expectedVersion'." }
Write-Output ""
Write-Output ("version      : {0}" -f $report.version)
Write-Output ("adapter      : {0} ({1})" -f $report.adapter, $report.vendor)
Write-Output ("window       : {0}x{1} {2}" -f $report.window_width, $report.window_height, $report.mode)
Write-Output ("frames       : {0} over {1:N0} s" -f $report.frames, $report.seconds)
Write-Output ("fps mean     : {0:N1}" -f $report.fps_mean)
Write-Output ("frame ms     : mean {0:N2}  median {1:N2}  p95 {2:N2}  max {3:N2}" -f $report.frame_ms_mean, $report.frame_ms_median, $report.frame_ms_p95, $report.frame_ms_max)
Write-Output ("draw calls   : mean {0:N0} max {1:N0}" -f $report.draw_calls_mean, $report.draw_calls_max)
Write-Output ("primitives   : mean {0:N0}" -f $report.primitives_mean)
Write-Output ("static memory: {0:N1} MB" -f ($report.memory_static_bytes / 1MB))
Write-Output ("video memory : {0:N1} MB" -f ($report.video_memory_bytes / 1MB))

$keep = Join-Path $root "build/qa/windows"
New-Item -ItemType Directory -Force $keep | Out-Null
$keepName = "benchmark-{0}.json" -f $Resolution
Copy-Item $reportPath (Join-Path $keep $keepName) -Force
Write-Output ""
Write-Output "report copied to build/qa/windows/$keepName"
