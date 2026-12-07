# Packaged Starlight Hollow full-campaign route.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/full_campaign.ps1
#       [-Exe build/windows-11.17/StarlightHollow.exe] [-Resolution 1920x1080]
#       [-TimeoutSeconds 2400] [-Page mossy|starry] [-Ending hat|shade]
#       [-RequirePerformance]
#
# Starts a fresh EXE save, presses the real Play button, finishes all seven
# zones, every learning stop, both story branches, the Hollow wish and a clean
# quit. Teleports are reported separately and are never counted as walking.
param(
    [string]$Exe = "build/windows-11.17/StarlightHollow.exe",
    [string]$Resolution = "1920x1080",
    [int]$TimeoutSeconds = 2400,
    [ValidateSet("mossy", "starry")][string]$Page = "mossy",
    [ValidateSet("hat", "shade")][string]$Ending = "hat",
    [switch]$RequirePerformance
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$exePath = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
if (-not (Test-Path $exePath)) { throw "Missing executable: $exePath" }

$tag = "full-campaign-$Page-$Ending"
$dataRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("starlight-hollow-" + $tag + "-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $dataRoot | Out-Null
Write-Output "data root: $dataRoot"

$arguments = @(
    "--qa-full-campaign",
    "--qa-page=$Page",
    "--qa-ending=$Ending",
    "--qa-out=$dataRoot",
    "--qa-full-campaign-budget=2400",
    "--data-root=$dataRoot",
    "--resolution", $Resolution
)
$process = Start-Process -FilePath $exePath -ArgumentList $arguments -PassThru -WindowStyle Normal
Write-Output "launched pid $($process.Id)"

if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
    $process.Kill()
    throw "The packaged full campaign did not finish within $TimeoutSeconds s"
}
Write-Output "exit code: $($process.ExitCode)"
if ($process.ExitCode -ne 0) {
    throw "The packaged full campaign exited with code $($process.ExitCode); see $dataRoot"
}

$reportPath = Join-Path $dataRoot "full_campaign.json"
if (-not (Test-Path $reportPath)) {
    throw "No full-campaign report at $reportPath (exit $($process.ExitCode)). The build may have failed to boot."
}
$report = Get-Content $reportPath -Raw | ConvertFrom-Json
$details = $report.route_details
if ($null -eq $details) { throw "The packaged route did not write route_details." }

$expectedVersion = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
if (-not $report.version) { throw "The packaged route did not report a game version." }
if ($report.version -ne $expectedVersion) { throw "Packaged version '$($report.version)' does not match VERSION '$expectedVersion'." }
if ($report.phase -ne "full-campaign") { throw "The report phase is '$($report.phase)', expected 'full-campaign'." }
if ($report.failures -ne 0) { throw "The packaged full campaign recorded $($report.failures) failure(s); see $reportPath" }
if (-not $report.route_complete) { throw "The packaged full campaign did not complete." }
if (-not $report.play_pressed) { throw "The packaged route did not report a real Play-button press." }
if ($report.turn_injections -le 0 -or $report.pitch_injections -le 0) {
    throw "The packaged route reported non-positive input injections (turn $($report.turn_injections), pitch $($report.pitch_injections))."
}
if ($report.look_fallbacks -ne 0 -or $report.move_fallbacks -ne 0) {
    throw "The packaged route used input fallbacks (look $($report.look_fallbacks), move $($report.move_fallbacks)); real input was not proven."
}
if ($report.soft_locks -ne 0) { throw "The packaged route recovered from $($report.soft_locks) soft lock(s)." }
if ($details.branch -ne "$Page/$Ending") {
    throw "The report branch is '$($details.branch)', expected '$Page/$Ending'."
}
if ($details.zones.Count -ne 7) { throw "The route visited $($details.zones.Count) zones, expected 7." }
foreach ($zone in @("meadow", "grove", "falls", "peaks", "words", "cove", "hollow")) {
    if ($details.zones -notcontains $zone) { throw "The route never visited $zone." }
}
if ($details.learning_stops -ne $details.learning_stops_expected -or $details.learning_stops -ne 53) {
    throw "The route visited $($details.learning_stops) physical learning stops, expected 53."
}
if ($details.story_pages -ne 7) { throw "The route found $($details.story_pages) story pages, expected 7." }
if ($details.secrets -ne 25) { throw "The route found $($details.secrets) secrets, expected 25." }
if ($details.quests -ne 5) { throw "The route completed $($details.quests) quests, expected 5." }
if ($details.stars -ne 5) { throw "The route saved $($details.stars) Starberries, expected 5." }
if (-not $details.checkpoint_certified) { throw "The route did not certify a checkpoint reload." }
if (-not $details.clean_quit) { throw "The route did not quit cleanly." }
if (-not $report.performance_pass -and $RequirePerformance) {
    throw (("The packaged route missed its frame goal: mean {0:N1} fps, worst {1:N2} ms, {2} over budget." -f $report.fps_mean, $report.frame_ms_max, $report.frames_over_budget))
}

$failedChecks = @($report.check_results | Where-Object { $_.result -ne $true })
if ($failedChecks.Count -ne 0) {
    throw "The packaged route has $($failedChecks.Count) failed check result(s): $($failedChecks[0].name)"
}

$keep = Join-Path $root "build/qa/windows"
New-Item -ItemType Directory -Force $keep | Out-Null
Copy-Item $reportPath (Join-Path $keep ("$tag-$Resolution.json")) -Force
$summary = Join-Path $keep ("$tag-$Resolution.txt")
@(
    "Starlight Hollow packaged full campaign",
    "exe: $exePath",
    "version: $($report.version)",
    "adapter: $($report.adapter) ($($report.vendor))",
    "route_complete: $($report.route_complete)",
    "checks: $($report.checks) failures: $($report.failures) soft_locks: $($report.soft_locks)",
    "branch: $($details.branch)",
    "zones: $($details.zones -join ', ')",
    "learning nodes: $($details.learning_stops)/$($details.learning_stops_expected) unique ids: $($details.learning_stops_unique) collision: $($details.known_id_collision) story: $($details.story_pages) secrets: $($details.secrets) quests: $($details.quests) stars: $($details.stars)",
    "checkpoint: $($details.checkpoint_certified) clean_quit: $($details.clean_quit)",
    "input: turns=$($report.turn_injections) pitch=$($report.pitch_injections) look_fallbacks=$($report.look_fallbacks) move_fallbacks=$($report.move_fallbacks) teleports=$($report.teleports) play_pressed=$($report.play_pressed)",
    "frames: $($report.frames) seconds=$($report.seconds)",
    "fps_mean: $($report.fps_mean)",
    "frame_ms: mean=$($report.frame_ms_mean) median=$($report.frame_ms_median) p95=$($report.frame_ms_p95) p99=$($report.frame_ms_p99) max=$($report.frame_ms_max) over_budget=$($report.frames_over_budget)",
    "",
    "checks:"
) + @($report.check_results | ForEach-Object { "  $(if ($_.result -eq $true) { 'PASS' } else { 'FAIL' })  $($_.name)" }) |
    Set-Content -Path $summary -Encoding UTF8
Write-Output ""
Write-Output "report: $(Join-Path $keep ("$tag-$Resolution.json"))"
Write-Output "summary: $summary"
