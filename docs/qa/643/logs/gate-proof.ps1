# Piece 643: prove the Assert-Gate log-name check with the real build.ps1.
# Builds a throwaway git repo in %TEMP%\643-gate-proof from the repo's own
# build.ps1, run_suite.sh, VERSION and a project.godot with config/version.
#   run 1: good stamp commit (gate commit + one stamp commit touching only
#          godot/VERSION and godot/project.godot) -> expects GATE OK.
#   run 2: same gate folder with ending643.log renamed to ending643_renamed.log
#          (same count, same pass lines) -> expects exit 2 and REFUSED.
$ErrorActionPreference = "Stop"
$repo = "C:\Users\error\freebuff\projects\StarlightHollow"
$tmp = Join-Path $env:TEMP "643-gate-proof"
if (Test-Path -LiteralPath $tmp) { Remove-Item -Recurse -Force -LiteralPath $tmp }
$repoDir = Join-Path $tmp "repo"
$godot = Join-Path $repoDir "godot"
New-Item -ItemType Directory -Force -Path (Join-Path $godot "tools/qa/windows") | Out-Null
Copy-Item -LiteralPath (Join-Path $repo "godot/tools/qa/windows/build.ps1") -Destination (Join-Path $godot "tools/qa/windows/build.ps1")
Copy-Item -LiteralPath (Join-Path $repo "godot/tools/qa/run_suite.sh") -Destination (Join-Path $godot "tools/qa/run_suite.sh")
Set-Content -LiteralPath (Join-Path $godot "VERSION") -Value "godot-alpha.11.75" -NoNewline
Set-Content -LiteralPath (Join-Path $godot "project.godot") -Value @('[application]', 'config/name="Starlight Hollow"', 'config/version="godot-alpha.11.75"')

Push-Location $repoDir
try {
    & git init -q .
    & git config user.email "proof@example.invalid"
    & git config user.name "gate proof"
    & git add -A
    & git commit -q -m "gate commit"
    $gateCommit = (& git rev-parse HEAD).Trim()
    Write-Output "TEMP_REPO=$repoDir"
    Write-Output "GATE_COMMIT=$gateCommit"

    # Suite entry names, read the same way Assert-Gate reads them.
    $names = @()
    foreach ($line in Get-Content -LiteralPath (Join-Path $godot "tools/qa/run_suite.sh")) {
        if ($line -match '^\s*"([^"|]+)\|([^|]*)\|([^"]+)"') { $names += $Matches[1] }
    }
    $names = @($names | Sort-Object -Unique)
    Write-Output "SUITE_ENTRIES=$($names.Count)"

    function New-Gate([string]$dir) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $pass = 0
        foreach ($n in $names) {
            $lines = @("PASS: proof line 1 for $n", "PASS: proof line 2 for $n", "QA ${n}: 2 check(s), 0 failure(s)")
            if ($n -eq "version_stamp") { $lines += "Version stamp smoke: 0 failure(s)" }
            Set-Content -LiteralPath (Join-Path $dir "$n.log") -Value $lines
            $pass += 2
        }
        @(
            "suite run 2026-12-28 00:00:00 UTC",
            "commit=$gateCommit",
            "tree=clean",
            "entries=$($names.Count)",
            "pass-lines=$pass",
            "fail-lines=0",
            "exit=0",
            "verdict=SUITE PASSED"
        ) | Set-Content -LiteralPath (Join-Path $dir "suite-summary.txt")
        return $pass
    }

    # Gate folders sit outside the git work tree (untracked logs must not enter
    # the stamp diff); Assert-Gate accepts an absolute -Gate path.
    $good = Join-Path $tmp "gates/gate-good"
    $bad = Join-Path $tmp "gates/gate-bad"
    $passGood = New-Gate $good
    Write-Output "GOOD_GATE entries=$($names.Count) pass-lines=$passGood"
    Copy-Item -Recurse -LiteralPath $good -Destination $bad
    Rename-Item -LiteralPath (Join-Path $bad "ending643.log") -NewName "ending643_renamed.log"

    # Stamp commit: only godot/VERSION and godot/project.godot (config/version).
    Set-Content -LiteralPath (Join-Path $godot "VERSION") -Value "godot-alpha.11.112" -NoNewline
    Set-Content -LiteralPath (Join-Path $godot "project.godot") -Value @('[application]', 'config/name="Starlight Hollow"', 'config/version="godot-alpha.11.112"')
    & git add -A
    & git commit -q -m "stamp"
    $stampCommit = (& git rev-parse HEAD).Trim()
    Write-Output "STAMP_COMMIT=$stampCommit"
    Write-Output ("STAMP_DIFF=" + ((& git diff --name-only "$gateCommit..$stampCommit") -join ","))

    $env:GODOT = ""
    # Run build.ps1 through cmd so stdout and stderr land in one plain file and
    # the exit code is cmd's (assert-gate's own exit 2, or the throw's exit 1).
    $buildPs1 = Join-Path $godot "tools/qa/windows/build.ps1"
    foreach ($case in @(@{ Name = "good"; Gate = $good }, @{ Name = "renamed"; Gate = $bad })) {
        Write-Output "=== RUN $($case.Name) gate=$($case.Gate) ==="
        $outFile = Join-Path $tmp ("run-" + $case.Name + ".txt")
        & cmd.exe /c "powershell.exe -NoProfile -ExecutionPolicy Bypass -File ""$buildPs1"" -Gate ""$($case.Gate)"" > ""$outFile"" 2>&1"
        $code = $LASTEXITCODE
        Write-Output ((Get-Content -LiteralPath $outFile -Raw).Trim())
        Write-Output "EXIT_CODE=$code"
    }
} finally {
    Pop-Location
}
