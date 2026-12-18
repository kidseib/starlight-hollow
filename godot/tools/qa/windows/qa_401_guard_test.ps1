# Piece 401: test of the QA completion guard in godot/tools/qa/qa_base.gd.
#
# Shows the hole and its fix in two fresh headless runs of a probe that crashes
# inside an awaited helper and still reaches `_complete()`:
#   old  = qa_base.gd from the pre-401 commit, with a copy of the fixture that
#          extends it -> must read 0 failures and exit 0 (the old hole: a
#          crashed probe reported a pass)
#   new  = current qa_base.gd with the tracked fixture -> must report a failure
#          and exit 1
# Also checks `qa_360_fixture_unguarded.gd` still fails loud with the completion
# guard's own FAIL line, because the suite entry `guard_fixture` depends on it.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_401_guard_test.ps1
param(
    [string]$Godot = "",
    [string]$OldCommit = "d0a5f25112ce92811d8b462a065a30581ac11ce2"
)

$ErrorActionPreference = "Stop"
$repo = (Resolve-Path (Join-Path $PSScriptRoot "../../../..")).Path
$godotDir = Join-Path $repo "godot"
if (-not $Godot) { $Godot = Join-Path $repo ".toolchain/Godot_v4.7.2-stable_win64_console.exe" }
if (-not (Test-Path $Godot)) { throw "Missing Godot executable: $Godot" }
$work = Join-Path $godotDir "build/qa/401/guard-test"
if (Test-Path $work) { Remove-Item $work -Recurse -Force }
$oldDir = Join-Path $work "old"
New-Item -ItemType Directory -Force $oldDir | Out-Null
$utf8 = New-Object System.Text.UTF8Encoding($false)

# Old base from git, and a copy of the fixture that extends it.
$oldBaseText = (& git -C $repo show "${OldCommit}:godot/tools/qa/qa_base.gd" | Out-String)
if (-not $oldBaseText -or $oldBaseText -notmatch "extends SceneTree") {
    throw "Could not read the old qa_base.gd from commit $OldCommit"
}
[System.IO.File]::WriteAllText((Join-Path $oldDir "qa_base_old.gd"), $oldBaseText, $utf8)
$fixtureText = [System.IO.File]::ReadAllText((Join-Path $godotDir "tools/qa/qa_401_fixture_helper_crash.gd"))
$fixtureText = $fixtureText.Replace("extends `"res://tools/qa/qa_base.gd`"", "extends `"res://build/qa/401/guard-test/old/qa_base_old.gd`"")
[System.IO.File]::WriteAllText((Join-Path $oldDir "qa_401_fixture_helper_crash_old.gd"), $fixtureText, $utf8)

function Run-Probe([string]$Script, [string]$Tag) {
    $out = Join-Path $work $Tag
    New-Item -ItemType Directory -Force $out | Out-Null
    $log = Join-Path $work "$Tag.log"
    $err = Join-Path $work "$Tag.err.log"
    $arguments = @(
        "--headless", "--path", $godotDir, "--audio-driver", "Dummy",
        "--qa-no-focus-pause", "--script", $Script, "--", $out
    )
    $p = Start-Process -FilePath $Godot -ArgumentList $arguments -NoNewWindow -Wait -PassThru `
        -RedirectStandardOutput $log -RedirectStandardError $err
    $text = ""
    if (Test-Path $log) { $text += [System.IO.File]::ReadAllText($log) }
    if (Test-Path $err) { $text += [System.IO.File]::ReadAllText($err) }
    $summary = @($text -split "`r?`n" | Where-Object { $_ -match "^QA .*: \d+ check\(s\), \d+ failure\(s\)," }) | Select-Object -Last 1
    $failures = $null
    if ($summary -and $summary -match "(\d+) failure\(s\)") { $failures = [int]$Matches[1] }
    return [pscustomobject]@{
        Exit = $p.ExitCode
        Failures = $failures
        Summary = $summary
        Text = $text
        Log = $log
    }
}

$problems = @()
$old = Run-Probe "res://build/qa/401/guard-test/old/qa_401_fixture_helper_crash_old.gd" "old"
$new = Run-Probe "res://tools/qa/qa_401_fixture_helper_crash.gd" "new"
$unguarded = Run-Probe "res://tools/qa/qa_360_fixture_unguarded.gd" "unguarded"

Write-Output ("OLD commit={0} exit={1} failures={2} summary={3}" -f $OldCommit, $old.Exit, $old.Failures, $old.Summary)
Write-Output ("NEW exit={0} failures={1} summary={2}" -f $new.Exit, $new.Failures, $new.Summary)
Write-Output ("UNGUARDED exit={0} failures={1} summary={2}" -f $unguarded.Exit, $unguarded.Failures, $unguarded.Summary)

if (-not ($old.Text -match "SCRIPT ERROR")) {
    $problems += "the old run did not print the awaited-helper SCRIPT ERROR"
}
if (-not ($old.Text -match "QA401 continued after awaited helper crash")) {
    $problems += "the old fixture did not continue past the awaited helper crash"
}
if ($old.Exit -ne 0 -or $old.Failures -ne 0) {
    $problems += "old behaviour did not reproduce the hole (expected exit 0 and 0 failures)"
}
if (-not ($new.Text -match "QA401 continued after awaited helper crash")) {
    $problems += "the new fixture did not reach its own end after the helper crash"
}
if (-not ($new.Text -match "FAIL: the probe printed no engine SCRIPT ERROR")) {
    $problems += "the new guard did not print its SCRIPT ERROR FAIL line"
}
if ($new.Exit -eq 0 -or $null -eq $new.Failures -or $new.Failures -lt 1) {
    $problems += "the new guard did not fail the crashed probe (expected exit 1 and at least 1 failure)"
}
if (-not ($unguarded.Text -match "FAIL: the probe reached its own end")) {
    $problems += "the unguarded fixture lost the completion guard's FAIL line"
}
if ($unguarded.Exit -eq 0 -or $null -eq $unguarded.Failures -or $unguarded.Failures -lt 1) {
    $problems += "the unguarded fixture no longer fails loud"
}

if ($problems.Count -eq 0) {
    Write-Output "QA401_GUARD RESULT=PASS old_hole_reproduced=true new_failure_reported=true unguarded_still_loud=true"
    exit 0
}
foreach ($problem in $problems) { Write-Output ("QA401_GUARD PROBLEM: " + $problem) }
Write-Output "QA401_GUARD RESULT=FAIL"
exit 1
