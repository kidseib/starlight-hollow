# Drive the packaged Windows build through the first five minutes inside the
# EXE: title/Play, cold open, control, walking, zapping, the Meadow physical
# lesson, its replay ring and a save/reload.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/first_five.ps1 `
#     -Exe builds/2026-12-06_.../StarlightHollow.exe -Resolution 1920x1080
#
# The game runs with --qa-first-five against a throwaway data root. The route
# report is copied to godot/build/qa/windows/first-five-<resolution>.json.
param(
    [Parameter(Mandatory = $true)]
    [string]$Exe,
    [string]$Resolution = "1920x1080",
    [int]$TimeoutSeconds = 300,
    [switch]$AllowPerformanceFailure,
    [switch]$NoPrewarm
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$exePath = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
if (-not (Test-Path $exePath)) { throw "Missing executable: $exePath" }

$dataRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("starlight-first-five-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $dataRoot | Out-Null
Write-Output "data root: $dataRoot"

$arguments = @(
    "--qa-first-five",
    "--qa-out=$dataRoot",
    "--qa-first-five-budget=240",
    "--data-root=$dataRoot",
    "--resolution", $Resolution
)
if ($NoPrewarm) { $arguments += "--qa-first-five-no-prewarm" }
$process = Start-Process -FilePath $exePath -ArgumentList $arguments -PassThru -WindowStyle Normal
Write-Output "launched pid $($process.Id)"

if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
    $process.Kill()
    throw "The packaged first-five route did not finish within $TimeoutSeconds s"
}
Write-Output "exit code: $($process.ExitCode)"
if ($process.ExitCode -ne 0) {
    throw "The packaged route process exited with code $($process.ExitCode); the report is not a pass."
}

$reportPath = Join-Path $dataRoot "first_five.json"
if (-not (Test-Path $reportPath)) {
    throw "No first-five report at $reportPath (exit $($process.ExitCode)). The build may have failed to boot."
}
$report = Get-Content $reportPath -Raw | ConvertFrom-Json
$expectedChecks = 46

$expectedVersion = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
if (-not $report.version) { throw "The packaged route did not report a game version." }
if ($report.version -ne $expectedVersion) { throw "Packaged version '$($report.version)' does not match VERSION '$expectedVersion'." }
if ($report.failures -ne 0) {
    throw "The packaged first-five route recorded $($report.failures) failure(s); see $reportPath"
}
if (-not $report.route_complete) { throw "The packaged first-five route did not complete." }
if ($report.checks -ne $expectedChecks) {
    throw "The packaged route ran $($report.checks) checks, expected $expectedChecks; the report is incomplete."
}
if (-not $report.check_results -or @($report.check_results).Count -ne $expectedChecks) {
    throw "The packaged route did not write one result for every check."
}
$failedChecks = @($report.check_results | Where-Object { $_.result -ne $true })
if ($failedChecks.Count -ne 0) {
    throw "The packaged route has $($failedChecks.Count) unnamed failed check result(s)."
}
if ($report.soft_locks -ne 0) { throw "The packaged route recovered from $($report.soft_locks) soft lock(s)." }
if ($report.look_fallbacks -ne 0 -or $report.move_fallbacks -ne 0) {
    throw "The packaged route used input fallbacks (look $($report.look_fallbacks), move $($report.move_fallbacks)); real input was not proven."
}
if (-not $report.save_loaded -or -not $report.reload_solved) {
    throw "The packaged route did not prove a loaded save and a reloaded solved board."
}
if (-not $report.performance_pass -and -not $AllowPerformanceFailure) {
    throw ("The packaged route missed its frame goal: mean {0:N1} fps, worst {1:N2} ms ({2:N1} fps)." -f $report.fps_mean, $report.frame_ms_max, $report.worst_fps)
}

Write-Output ""
Write-Output ("version          : {0}" -f $report.version)
Write-Output ("adapter          : {0} ({1})" -f $report.adapter, $report.vendor)
Write-Output ("window           : {0}x{1} {2}" -f $report.window_width, $report.window_height, $report.mode)
Write-Output ("route            : complete={0} checks={1} failures={2} soft_locks={3}" -f $report.route_complete, $report.checks, $report.failures, $report.soft_locks)
Write-Output ("cold open        : lines={0} cues={1}" -f ($report.cold_open_lines -join ","), ($report.cold_open_cues -join ","))
Write-Output ("lesson           : {0} solved={1} practice={2} replaySolved={3} rewardUnchanged={4}" -f $report.lesson_id, $report.lesson_first_solved, $report.practice_started, $report.practice_solved, $report.practice_reward_unchanged)
Write-Output ("save/reload      : loaded={0} reloadSolved={1}" -f $report.save_loaded, $report.reload_solved)
Write-Output ("frames           : {0} over {1:N1} s" -f $report.frames, $report.seconds)
Write-Output ("fps mean         : {0:N1}" -f $report.fps_mean)
Write-Output ("frame ms         : mean {0:N2}  median {1:N2}  p95 {2:N2}  p99 {3:N2}  max {4:N2}" -f $report.frame_ms_mean, $report.frame_ms_median, $report.frame_ms_p95, $report.frame_ms_p99, $report.frame_ms_max)
Write-Output ("process/physics  : {0:N2} / {1:N2} ms mean" -f $report.process_ms_mean, $report.physics_ms_mean)
Write-Output ("draw calls       : mean {0:N0} max {1:N0}" -f $report.draw_calls_mean, $report.draw_calls_max)
Write-Output ("performance      : pass={0}" -f $report.performance_pass)
Write-Output ""
Write-Output "checks:"
foreach ($check in $report.check_results) {
    $state = if ($check.result -eq $true) { "PASS" } else { "FAIL" }
    Write-Output ("  {0}  {1}" -f $state, $check.name)
}
Write-Output ""
Write-Output "worst frames:"
foreach ($row in $report.frame_ms_worst) {
    $near = ($row.near | ForEach-Object { "$($_.kind):$($_.id)$($_.text)" }) -join " | "
    Write-Output ("  {0,7:N3} s  {1,7:N2} ms  process {2,6:N2}  physics {3,6:N2}  draws {4,5}  {5}  {6}" -f $row.at, $row.ms, $row.process_ms, $row.physics_ms, $row.draws, $row.stage, $near)
}

$keep = Join-Path $root "build/qa/windows"
New-Item -ItemType Directory -Force $keep | Out-Null
$keepName = "first-five-{0}.json" -f $Resolution
Copy-Item $reportPath (Join-Path $keep $keepName) -Force
$summary = Join-Path $keep ("first-five-{0}.txt" -f $Resolution)
@(
    "Starlight Hollow packaged first-five route",
    "exe: $exePath",
    "version: $($report.version)",
    "adapter: $($report.adapter) ($($report.vendor))",
    "route_complete: $($report.route_complete)",
    "checks: $($report.checks) failures: $($report.failures) soft_locks: $($report.soft_locks)",
    "input: turns=$($report.turn_injections) pitch=$($report.pitch_injections) look_fallbacks=$($report.look_fallbacks) move_fallbacks=$($report.move_fallbacks)",
    "cold_open_lines: $($report.cold_open_lines -join ',')",
    "cold_open_cues: $($report.cold_open_cues -join ',')",
    "lesson: $($report.lesson_id) first=$($report.lesson_first_solved) practice=$($report.practice_started) replay=$($report.practice_solved) reward_unchanged=$($report.practice_reward_unchanged)",
    "save_loaded: $($report.save_loaded) reload_solved: $($report.reload_solved)",
    "frames: $($report.frames) seconds: $($report.seconds)",
    "fps_mean: $($report.fps_mean)",
    "frame_ms_mean: $($report.frame_ms_mean) median: $($report.frame_ms_median) p95: $($report.frame_ms_p95) p99: $($report.frame_ms_p99) max: $($report.frame_ms_max)",
    "performance_pass: $($report.performance_pass)"
) | Set-Content -Path $summary
Write-Output ""
Write-Output "report copied to build/qa/windows/$keepName"
Write-Output "summary copied to build/qa/windows/$(Split-Path $summary -Leaf)"
