# Packaged Grove/Peaks character-beat route.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/new_beats.ps1
#       [-Exe build/windows-11.17/StarlightHollow.exe] [-Resolution 1920x1080]
#       [-TimeoutSeconds 420] [-RequirePerformance]
#
# Unlike the first-five route, this one leaves the Meadow, walks through the
# Grove and Peaks arches, earns both resident pages with real walking, aiming
# and E, saves, reloads the disk save, and proves neither page pays twice.
# Frame numbers are reported but not gated by default; the first-five route
# remains the 75 fps gate. A route failure throws; the report is copied to
# build/qa/windows.
param(
    [string]$Exe = "build/windows-11.17/StarlightHollow.exe",
    [string]$Resolution = "1920x1080",
    [int]$TimeoutSeconds = 420,
    [switch]$RequirePerformance
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$exePath = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
if (-not (Test-Path $exePath)) { throw "Missing executable: $exePath" }

$dataRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("starlight-new-beats-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $dataRoot | Out-Null
Write-Output "data root: $dataRoot"

$arguments = @(
    "--qa-new-beats",
    "--qa-out=$dataRoot",
    "--qa-new-beats-budget=420",
    "--data-root=$dataRoot",
    "--resolution", $Resolution
)
$process = Start-Process -FilePath $exePath -ArgumentList $arguments -PassThru -WindowStyle Normal
Write-Output "launched pid $($process.Id)"

if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
    $process.Kill()
    throw "The packaged new-beats route did not finish within $TimeoutSeconds s"
}
Write-Output "exit code: $($process.ExitCode)"
if ($process.ExitCode -ne 0) {
    throw "The packaged new-beats route exited with code $($process.ExitCode); see $dataRoot"
}

$reportPath = Join-Path $dataRoot "new_beats.json"
if (-not (Test-Path $reportPath)) {
    throw "No new-beats report at $reportPath (exit $($process.ExitCode)). The build may have failed to boot."
}
$report = Get-Content $reportPath -Raw | ConvertFrom-Json
$expectedChecks = 32
$requiredChecks = @(
    "The packaged EXE leaves the title through the real Play button",
    "The cold open hands control to the explorer",
    "The packaged cold open fires before control",
    "The packaged cold open plays its two authored lines",
    "The packaged tree snore and leaf cue fire",
    "The explorer is active after the cold open",
    "The packaged island has an arch to grove",
    "The packaged arch to grove is open",
    "The packaged route walks through the arch to grove",
    "The packaged grove island builds its character beat",
    "The packaged grove beat owns a Story page id",
    "walk into the grove resident's own space",
    "The packaged grove beat pays its Story page",
    "The packaged grove beat does not pay twice",
    "The packaged grove page is in the disk save",
    "The packaged grove beat restores from the disk save",
    "The reloaded grove beat still pays no second page",
    "The packaged island has an arch to meadow",
    "The packaged arch to meadow is open",
    "The packaged route walks through the arch to meadow",
    "The packaged island has an arch to peaks",
    "The packaged arch to peaks is open",
    "The packaged route walks through the arch to peaks",
    "The packaged peaks island builds its character beat",
    "The packaged peaks beat owns a Story page id",
    "walk into the peaks resident's own space",
    "The packaged peaks beat pays its Story page",
    "The packaged peaks beat does not pay twice",
    "The packaged peaks page is in the disk save",
    "The packaged peaks beat restores from the disk save",
    "The reloaded peaks beat still pays no second page",
    "The route reached both Grove and Peaks beats with injected mouse and W input, with no fallback path"
)
if ($requiredChecks.Count -ne $expectedChecks) {
    throw "The required-check manifest has $($requiredChecks.Count) entries, expected $expectedChecks."
}

$expectedVersion = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
if (-not $report.version) { throw "The packaged route did not report a game version." }
if ($report.version -ne $expectedVersion) { throw "Packaged version '$($report.version)' does not match VERSION '$expectedVersion'." }
if ($report.phase -ne "new-beats") { throw "The report phase is '$($report.phase)', expected 'new-beats'." }
if ($report.failures -ne 0) { throw "The packaged new-beats route recorded $($report.failures) failure(s); see $reportPath" }
if (-not $report.route_complete) { throw "The packaged new-beats route did not complete." }
if ($report.checks -ne $expectedChecks) {
    throw "The packaged route ran $($report.checks) checks, expected $expectedChecks; the report is incomplete."
}
if (-not $report.check_results -or @($report.check_results).Count -ne $expectedChecks) {
    throw "The packaged route did not write one result for every check."
}
$checkNames = @($report.check_results | ForEach-Object { [string]$_.name })
$uniqueNames = @($checkNames | Sort-Object -Unique)
if ($checkNames.Count -ne $uniqueNames.Count) {
    throw "The packaged route has duplicate check names; its all-true list is not the required manifest."
}
$missingChecks = @($requiredChecks | Where-Object { $checkNames -notcontains $_ })
$extraChecks = @($checkNames | Where-Object { $requiredChecks -notcontains $_ })
if ($missingChecks.Count -ne 0 -or $extraChecks.Count -ne 0) {
    throw "The packaged route did not run the exact required check manifest (missing $($missingChecks.Count), extra $($extraChecks.Count))."
}
if (-not $report.play_pressed) { throw "The packaged route did not report a real Play-button press." }
if ($report.turn_injections -le 0 -or $report.pitch_injections -le 0) {
    throw "The packaged route reported non-positive input injections (turn $($report.turn_injections), pitch $($report.pitch_injections))."
}
$failedChecks = @($report.check_results | Where-Object { $_.result -ne $true })
if ($failedChecks.Count -ne 0) {
    throw "The packaged route has $($failedChecks.Count) failed check result(s)."
}
if ($report.soft_locks -ne 0) { throw "The packaged route recovered from $($report.soft_locks) soft lock(s)." }
if ($report.look_fallbacks -ne 0 -or $report.move_fallbacks -ne 0) {
    throw "The packaged route used input fallbacks (look $($report.look_fallbacks), move $($report.move_fallbacks)); real input was not proven."
}
if (-not $report.beat_gate_pass -and $RequirePerformance) {
    throw "A measured story-beat stage crossed 22.2 ms (worst beat $([math]::Round([double]$report.beat_stage_max_ms, 2)) ms)."
}
if (-not $report.performance_pass -and $RequirePerformance) {
    throw ("The packaged route missed its frame goal: mean {0:N1} fps, worst {1:N2} ms ({2:N1} fps)." -f $report.fps_mean, $report.frame_ms_max, $report.worst_fps)
}

$details = $report.route_details
if ($null -eq $details) { throw "The packaged route did not write route_details." }
if ($details.grove_page -ne "grove-bramble-nap") { throw "The Grove page is '$($details.grove_page)', expected grove-bramble-nap." }
if ($details.peaks_page -ne "peaks-warm-inside") { throw "The Peaks page is '$($details.peaks_page)', expected peaks-warm-inside." }
if (-not $details.grove_reloaded -or -not $details.peaks_reloaded) { throw "A resident page was not rebuilt from the disk save." }
if (-not $details.grove_no_replay -or -not $details.peaks_no_replay) { throw "A resident page paid twice before reload." }

Write-Output ""
Write-Output ("version          : {0}" -f $report.version)
Write-Output ("adapter          : {0} ({1})" -f $report.adapter, $report.vendor)
Write-Output ("window           : {0}x{1} {2}" -f $report.window_width, $report.window_height, $report.mode)
Write-Output ("route            : complete={0} checks={1} failures={2} soft_locks={3}" -f $report.route_complete, $report.checks, $report.failures, $report.soft_locks)
Write-Output ("pages            : grove={0} reloaded={1} noReplay={2}; peaks={3} reloaded={4} noReplay={5}" -f $details.grove_page, $details.grove_reloaded, $details.grove_no_replay, $details.peaks_page, $details.peaks_reloaded, $details.peaks_no_replay)
Write-Output ("input            : turns={0} pitch={1} look_fallbacks={2} move_fallbacks={3} teleports={4} play_pressed={5}" -f $report.turn_injections, $report.pitch_injections, $report.look_fallbacks, $report.move_fallbacks, $report.teleports, $report.play_pressed)
Write-Output ("frames           : {0} over {1:N1} s" -f $report.frames, $report.seconds)
Write-Output ("fps mean         : {0:N1}" -f $report.fps_mean)
Write-Output ("frame ms         : mean {0:N2}  median {1:N2}  p95 {2:N2}  p99 {3:N2}  max {4:N2}" -f $report.frame_ms_mean, $report.frame_ms_median, $report.frame_ms_p95, $report.frame_ms_p99, $report.frame_ms_max)
Write-Output ("performance      : pass={0}" -f $report.performance_pass)
Write-Output ""
Write-Output "checks:"
foreach ($check in $report.check_results) {
    $state = if ($check.result -eq $true) { "PASS" } else { "FAIL" }
    Write-Output ("  {0}  {1}" -f $state, $check.name)
}

$keep = Join-Path $root "build/qa/windows"
New-Item -ItemType Directory -Force $keep | Out-Null
Copy-Item $reportPath (Join-Path $keep ("new-beats-{0}.json" -f $Resolution)) -Force
$summary = Join-Path $keep ("new-beats-{0}.txt" -f $Resolution)
@(
    "Starlight Hollow packaged Grove/Peaks character-beat route",
    "exe: $exePath",
    "version: $($report.version)",
    "adapter: $($report.adapter) ($($report.vendor))",
    "route_complete: $($report.route_complete)",
    "checks: $($report.checks) failures: $($report.failures) soft_locks: $($report.soft_locks)",
    "grove_page: $($details.grove_page) reloaded=$($details.grove_reloaded) noReplay=$($details.grove_no_replay)",
    "peaks_page: $($details.peaks_page) reloaded=$($details.peaks_reloaded) noReplay=$($details.peaks_no_replay)",
    "input: turns=$($report.turn_injections) pitch=$($report.pitch_injections) look_fallbacks=$($report.look_fallbacks) move_fallbacks=$($report.move_fallbacks) teleports=$($report.teleports) play_pressed=$($report.play_pressed)",
    "frames: $($report.frames) seconds=$($report.seconds)",
    "fps_mean: $($report.fps_mean)",
    "frame_ms: mean=$($report.frame_ms_mean) median=$($report.frame_ms_median) p95=$($report.frame_ms_p95) p99=$($report.frame_ms_p99) max=$($report.frame_ms_max)",
    "performance_pass: $($report.performance_pass)",
    "",
    "checks:"
) + @($report.check_results | ForEach-Object { "  $(if ($_.result -eq $true) { 'PASS' } else { 'FAIL' })  $($_.name)" }) |
    Set-Content -Path $summary -Encoding UTF8
Write-Output ""
Write-Output "report: $(Join-Path $keep ("new-beats-{0}.json" -f $Resolution))"
Write-Output "summary: $summary"
