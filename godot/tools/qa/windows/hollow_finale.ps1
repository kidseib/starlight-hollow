# Packaged Lantern Hollow final-chapter route.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/hollow_finale.ps1
#       [-Exe build/windows-11.17/StarlightHollow.exe] [-Resolution 1920x1080]
#       [-TimeoutSeconds 360] [-RequirePerformance]
#
# The route seeds only the already-earned campaign ending, walks through the
# Meadow arch into the Hollow, lights the welcome lantern with E, steps all
# three bell stones, walks the moon/star/moth pattern, touches the moon lantern,
# reloads the disk save, proves no second wish, and opens/closes the book.
param(
    [string]$Exe = "build/windows-11.17/StarlightHollow.exe",
    [string]$Resolution = "1920x1080",
    [int]$TimeoutSeconds = 360,
    [switch]$RequirePerformance
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$exePath = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
if (-not (Test-Path $exePath)) { throw "Missing executable: $exePath" }

$dataRoot = Join-Path ([System.IO.Path]::GetTempPath()) ("starlight-hollow-finale-" + [System.Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $dataRoot | Out-Null
Write-Output "data root: $dataRoot"

$arguments = @(
    "--qa-hollow-finale",
    "--qa-out=$dataRoot",
    "--qa-new-beats-budget=360",
    "--data-root=$dataRoot",
    "--resolution", $Resolution
)
$process = Start-Process -FilePath $exePath -ArgumentList $arguments -PassThru -WindowStyle Normal
Write-Output "launched pid $($process.Id)"

if (-not $process.WaitForExit($TimeoutSeconds * 1000)) {
    $process.Kill()
    throw "The packaged Hollow finale route did not finish within $TimeoutSeconds s"
}
Write-Output "exit code: $($process.ExitCode)"
if ($process.ExitCode -ne 0) {
    throw "The packaged Hollow finale route exited with code $($process.ExitCode); see $dataRoot"
}

$reportPath = Join-Path $dataRoot "hollow_finale.json"
if (-not (Test-Path $reportPath)) {
    throw "No Hollow finale report at $reportPath (exit $($process.ExitCode)). The build may have failed to boot."
}
$report = Get-Content $reportPath -Raw | ConvertFrom-Json
$expectedChecks = 39
$requiredChecks = @(
    "The packaged EXE leaves the title through the real Play button",
    "The cold open hands control to the explorer",
    "The packaged cold open fires before control",
    "The packaged cold open plays its two authored lines",
    "The packaged tree snore and leaf cue fire",
    "The explorer is active after the cold open",
    "The packaged island has an arch to hollow",
    "The packaged arch to hollow is open",
    "The packaged route walks through the arch to hollow",
    "The packaged Hollow builds its wishing-lights chapter",
    "The packaged Hollow starts with the wish unlit",
    "walk to the Hollow welcome lantern",
    "The packaged route lights the welcome lantern with a real zap",
    "walk onto bell stone 1",
    "Bell stone 1 rings on foot",
    "walk onto bell stone 2",
    "Bell stone 2 rings on foot",
    "walk onto bell stone 3",
    "Bell stone 3 rings on foot",
    "All three bell stones are singing",
    "The packaged Hollow builds the lantern-pattern gate",
    "walk to the lantern-pattern clearing",
    "step the moon lantern pad",
    "step the star lantern pad",
    "step the moth lantern pad",
    "The lantern pattern is solved by walking moon, star, moth",
    "Solving the pattern wakes the moon-lantern wish target",
    "walk to the moon lantern",
    "The packaged route completes the Hollow wish",
    "The wish writes its save flag",
    "The disk save keeps the lantern pattern",
    "The disk save keeps every Hollow gate",
    "The disk save still completes the festival",
    "The reloaded Hollow shows the finished celebration book",
    "The reloaded wish pays no second chime, star or sparkle",
    "walk to the celebration book",
    "The celebration book opens the credits",
    "Closing the book restores player control",
    "The packaged route walked the Hollow and finished the chapter with injected mouse and W input, with no fallback path"
)
if ($requiredChecks.Count -ne $expectedChecks) {
    throw "The required-check manifest has $($requiredChecks.Count) entries, expected $expectedChecks."
}

$expectedVersion = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
if (-not $report.version) { throw "The packaged route did not report a game version." }
if ($report.version -ne $expectedVersion) { throw "Packaged version '$($report.version)' does not match VERSION '$expectedVersion'." }
if ($report.phase -ne "hollow-finale") { throw "The report phase is '$($report.phase)', expected 'hollow-finale'." }
if ($report.failures -ne 0) { throw "The packaged Hollow finale recorded $($report.failures) failure(s); see $reportPath" }
if (-not $report.route_complete) { throw "The packaged Hollow finale did not complete." }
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
if (-not $report.performance_pass -and $RequirePerformance) {
    throw (("The packaged route missed its frame goal: mean {0:N1} fps, worst {1:N2} ms." -f $report.fps_mean, $report.frame_ms_max))
 }

$details = $report.route_details
if ($null -eq $details) { throw "The packaged route did not write route_details." }
if (-not $details.welcome_lit -or $details.bells_lit -ne 3) { throw "The Hollow welcome or three bells were not completed." }
if (-not $details.pattern_solved) { throw "The lantern pattern was not solved." }
if (-not $details.wish_complete) { throw "The Hollow wish was not completed." }
if (-not $details.chapter_reloaded) { throw "The finished chapter was not rebuilt from the disk save." }
if (-not $details.no_second_wish) { throw "The reloaded wish paid a second time." }
if (-not $details.book_opened -or -not $details.book_closed) { throw "The celebration book did not open and close cleanly." }

Write-Output ""
Write-Output ("version          : {0}" -f $report.version)
Write-Output ("adapter          : {0} ({1})" -f $report.adapter, $report.vendor)
Write-Output ("window           : {0}x{1} {2}" -f $report.window_width, $report.window_height, $report.mode)
Write-Output ("route            : complete={0} checks={1} failures={2} soft_locks={3}" -f $report.route_complete, $report.checks, $report.failures, $report.soft_locks)
Write-Output ("chapter          : welcome={0} bells={1} pattern={2} wish={3} reloaded={4} noSecondWish={5}" -f $details.welcome_lit, $details.bells_lit, $details.pattern_solved, $details.wish_complete, $details.chapter_reloaded, $details.no_second_wish)
Write-Output ("book             : opened={0} closed={1}" -f $details.book_opened, $details.book_closed)
Write-Output ("input            : turns={0} pitch={1} look_fallbacks={2} move_fallbacks={3} teleports={4} play_pressed={5}" -f $report.turn_injections, $report.pitch_injections, $report.look_fallbacks, $report.move_fallbacks, $report.teleports, $report.play_pressed)
Write-Output ("frames           : {0} over {1:N1} s" -f $report.frames, $report.seconds)
Write-Output ("fps mean         : {0:N1}" -f $report.fps_mean)
Write-Output ("frame ms         : mean {0:N2}  median {1:N2}  p95 {2:N2}  p99 {3:N2}  max {4:N2}" -f $report.frame_ms_mean, $report.frame_ms_median, $report.frame_ms_p95, $report.frame_ms_p99, $report.frame_ms_max)
Write-Output ""
Write-Output "checks:"
foreach ($check in $report.check_results) {
    $state = if ($check.result -eq $true) { "PASS" } else { "FAIL" }
    Write-Output ("  {0}  {1}" -f $state, $check.name)
}

$keep = Join-Path $root "build/qa/windows"
New-Item -ItemType Directory -Force $keep | Out-Null
Copy-Item $reportPath (Join-Path $keep ("hollow-finale-{0}.json" -f $Resolution)) -Force
$summary = Join-Path $keep ("hollow-finale-{0}.txt" -f $Resolution)
@(
    "Starlight Hollow packaged Lantern Hollow final-chapter route",
    "exe: $exePath",
    "version: $($report.version)",
    "adapter: $($report.adapter) ($($report.vendor))",
    "route_complete: $($report.route_complete)",
    "checks: $($report.checks) failures: $($report.failures) soft_locks: $($report.soft_locks)",
    "welcome: $($details.welcome_lit) bells: $($details.bells_lit) pattern: $($details.pattern_solved) wish: $($details.wish_complete)",
    "reloaded: $($details.chapter_reloaded) no_second_wish: $($details.no_second_wish) book: $($details.book_opened)/$($details.book_closed)",
    "input: turns=$($report.turn_injections) pitch=$($report.pitch_injections) look_fallbacks=$($report.look_fallbacks) move_fallbacks=$($report.move_fallbacks) teleports=$($report.teleports) play_pressed=$($report.play_pressed)",
    "frames: $($report.frames) seconds=$($report.seconds)",
    "fps_mean: $($report.fps_mean)",
    "frame_ms: mean=$($report.frame_ms_mean) median=$($report.frame_ms_median) p95=$($report.frame_ms_p95) p99=$($report.frame_ms_p99) max=$($report.frame_ms_max)",
    "",
    "checks:"
) + @($report.check_results | ForEach-Object { "  $(if ($_.result -eq $true) { 'PASS' } else { 'FAIL' })  $($_.name)" }) |
    Set-Content -Path $summary -Encoding UTF8
Write-Output ""
Write-Output "report: $(Join-Path $keep ("hollow-finale-{0}.json" -f $Resolution))"
Write-Output "summary: $summary"
