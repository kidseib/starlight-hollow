# 312: say which of the seal logs are present. 332 adds the build console
# transcript (logs/build.log) as a required record beside the three boots and
# the gate summary.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/seal_check.ps1 -Seal godot/build/windows-11.60-final
#
# 310 §10 found that the 11.60 seal held `logs/window.log` and
# `logs/gl-fallback.log` but no `logs/headless.log`, where 11.59 shipped one:
# the same file count, weaker evidence. This reads the logs a seal must carry
# and exits 1 if any is missing, so a cutting chat sees the gap before it
# publishes. It writes nothing and rewrites no part of the seal pipeline.
param(
    [string]$Seal = ""
)

$ErrorActionPreference = "Stop"
if (-not $Seal) { throw "Pass -Seal <seal folder>." }
if (-not (Test-Path -LiteralPath $Seal)) { throw "No such folder: $Seal" }
$root = (Resolve-Path -LiteralPath $Seal).Path

$required = @(
    @{ Name = "logs/headless.log"; Why = "the packed EXE's headless boot" },
    @{ Name = "logs/window.log"; Why = "the packed EXE's windowed boot" },
    @{ Name = "logs/gl-fallback.log"; Why = "the packed EXE's gl_compatibility boot" },
    @{ Name = "logs/build.log"; Why = "the guarded build's console transcript" }
)

Write-Output "seal  $root"
$missing = 0
foreach ($entry in $required) {
    $path = Join-Path $root ($entry.Name -replace '/', [System.IO.Path]::DirectorySeparatorChar)
    if (Test-Path -LiteralPath $path) {
        $size = (Get-Item -LiteralPath $path).Length
        Write-Output ("present  {0,-22} {1,9:N0} bytes  {2}" -f $entry.Name, $size, $entry.Why)
        if ($entry.Name -eq "logs/headless.log") {
            $errors = @(Select-String -Path $path -Pattern '^ERROR').Count
            $scriptErrors = @(Select-String -Path $path -Pattern 'SCRIPT ERROR').Count
            Write-Output ("         headless.log lines: ERROR={0} SCRIPT ERROR={1}" -f $errors, $scriptErrors)
            if ($errors -ne 0 -or $scriptErrors -ne 0) {
                Write-Output "         the headless boot must read 0 ERROR and 0 SCRIPT ERROR"
                $missing++
            }
        }
        elseif ($entry.Name -eq "logs/build.log") {
            $gateLines = @(Select-String -Path $path -Pattern 'GATE OK ').Count
            $builtLines = @(Select-String -Path $path -Pattern 'Built ').Count
            Write-Output ("         build.log lines: GATE OK={0} Built={1}" -f $gateLines, $builtLines)
            if ($gateLines -lt 1 -or $builtLines -lt 1) {
                Write-Output "         the build transcript must record the GATE OK line and the Built line"
                $missing++
            }
        }
    }
    else {
        $missing++
        Write-Output ("MISSING  {0,-22} {1}" -f $entry.Name, $entry.Why)
    }
}

$summary = Join-Path $root "logs/suite-summary.txt"
if (Test-Path -LiteralPath $summary) {
    $exitLine = (Select-String -Path $summary -Pattern '^exit=' | Select-Object -Last 1).Line
    Write-Output ("present  logs/suite-summary.txt  {0}" -f $exitLine)
}
else {
    Write-Output "MISSING  logs/suite-summary.txt    the gate this build was cut from"
    $missing++
}

if ($missing -gt 0) {
    Write-Output "SEAL INCOMPLETE: $missing of 5 required records missing or bad. See docs/BUILD-CHECKLIST.md step 4."
    exit 1
}
Write-Output "SEAL LOGS OK: headless, windowed, fallback, build console and the gate summary are all present"
exit 0
