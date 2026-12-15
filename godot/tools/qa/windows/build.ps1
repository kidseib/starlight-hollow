# Build the Windows x64 player for Starlight Hollow.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1
#   ... -Godot C:\tools\Godot_v4.7.2-stable_win64_console.exe -Out build\windows
#
# Uses the Godot binary on PATH, $env:GODOT, or the repository-local portable
# toolchain in .toolchain/. The export preset ("Windows Desktop") keeps the
# resource pack embedded so the executable is self-contained, and writes mutable
# data beside it in data/ at runtime.
param(
    [string]$Godot = "",
    [string]$Out = "build/windows",
    [string]$Gate = "",
    [switch]$Console
)

# 313: the build order is enforced here, at the front of the export, because in
# 309 the gate ran on `e3999dd` and the build was packed from `a2f4b25`, one
# commit later, and nothing in the tool refused it. `docs/BUILD-CHECKLIST.md`
# said the words; this function makes them a refusal.
#
# The export now needs the gate run's own folder. It refuses — non-zero exit, one
# clear REFUSED line, no output folder written — unless that folder's
# `suite-summary.txt`, written by the runner itself, reads `exit=0`,
# `fail-lines=0`, `tree=clean`, names THIS commit, and `godot/VERSION` has not
# changed since that commit. Nothing else about the pipeline is touched.
function Assert-Gate([string]$GatePath, [string]$ProjectRoot) {
    $repo = Split-Path $ProjectRoot -Parent
    if (-not $GatePath) {
        Write-Output "REFUSED: no -Gate folder given. Name the gate run that covers this commit, e.g. -Gate build/qa/313-suite (see docs/BUILD-CHECKLIST.md)."
        exit 2
    }
    $gateDir = if ([System.IO.Path]::IsPathRooted($GatePath)) { $GatePath } else { Join-Path $ProjectRoot $GatePath }
    $summary = Join-Path $gateDir "suite-summary.txt"
    if (-not (Test-Path -LiteralPath $summary)) {
        Write-Output "REFUSED: no suite-summary.txt in $gateDir. A gate folder is the runner's own -Out folder; without it there is no proof the suite saw this tree."
        exit 2
    }
    $head = (& git -C $repo rev-parse HEAD).Trim()
    $field = @{}
    foreach ($line in Get-Content -LiteralPath $summary) {
        if ($line -match '^([A-Za-z][A-Za-z0-9-]*)=(.*)$') { $field[$Matches[1]] = $Matches[2].Trim() }
    }
    $gateCommit = [string]$field['commit']
    Write-Output ("gate  {0}`n      commit={1} exit={2} fail-lines={3} tree={4}`n      head={5}" -f $summary, $gateCommit, $field['exit'], $field['fail-lines'], $field['tree'], $head)
    if ([string]$field['exit'] -ne '0') {
        Write-Output ("REFUSED: the gate exited {0}, not 0. A red gate is never packed." -f $field['exit'])
        exit 2
    }
    if ([string]$field['fail-lines'] -ne '0') {
        Write-Output ("REFUSED: the gate log holds {0} FAIL line(s). A red gate is never packed." -f $field['fail-lines'])
        exit 2
    }
    if ([string]$field['tree'] -ne 'clean') {
        Write-Output ("REFUSED: the gate ran on tree={0}, not clean, so the commit it names is not the tree it tested." -f $field['tree'])
        exit 2
    }
    if ($gateCommit -notmatch '^[0-9a-f]{7,40}$') {
        Write-Output ("REFUSED: the gate summary's commit= reads '{0}', which is not a commit id." -f $gateCommit)
        exit 2
    }
    # The version rule runs BEFORE the commit rule on purpose. A version bumped
    # after the gate always moves HEAD, so if the commit rule ran first the
    # version rule could never fire and its message would never be seen. In this
    # order a version bumped after the gate refuses with this line, and every
    # other difference refuses with the commit line below.
    & git -C $repo diff --quiet "$gateCommit..$head" -- godot/VERSION
    if ($LASTEXITCODE -ne 0) {
        Write-Output ("REFUSED: godot/VERSION differs between the gate's commit {0} and HEAD {1}. A version bumped after the gate is a different build, so bump and gate again." -f $gateCommit, $head)
        exit 2
    }
    if ($gateCommit -ne $head) {
        Write-Output ("REFUSED: the gate ran on {0} but HEAD is {1}. Export from the commit the gate saw, or gate this one." -f $gateCommit, $head)
        exit 2
    }
    Write-Output ("GATE OK  commit={0} entries={1} pass-lines={2} fail-lines=0 exit=0 tree=clean" -f $gateCommit, $field['entries'], $field['pass-lines'])
}

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
Push-Location $root
try {
    Assert-Gate $Gate $root
    if (-not $Godot) {
        if ($env:GODOT) { $Godot = $env:GODOT }
        elseif (Get-Command godot -ErrorAction SilentlyContinue) { $Godot = (Get-Command godot).Source }
        else {
            $suffix = if ($Console) { "console.exe" } else { ".exe" }
            $portable = Join-Path (Join-Path $root "../.toolchain") ("Godot_v4.7.2-stable_win64" + $suffix)
            if (Test-Path $portable) { $Godot = (Resolve-Path $portable).Path }
        }
    }
    if (-not $Godot -or -not (Test-Path $Godot)) {
        throw "Godot editor binary not found. Pass -Godot <path> or set GODOT."
    }
    $templates = Join-Path $env:APPDATA "Godot/export_templates/4.7.2.stable/windows_release_x86_64.exe"
    if (-not (Test-Path $templates)) {
        throw "Windows export templates are missing. Install 4.7.2.stable templates into $env:APPDATA\Godot\export_templates."
    }

    New-Item -ItemType Directory -Force $Out | Out-Null
    $outDir = (Resolve-Path $Out).Path
    $target = Join-Path $outDir "StarlightHollow.exe"
    # Godot can return from --export-release before the final rename lands on
    # disk (observed on Windows: the .exe appears seconds after the process
    # exits). Export to a unique staging name, wait for a stable file, then
    # move it into place. This also keeps a previous good build untouched if
    # the exporter fails.
    $staging = Join-Path $outDir ("StarlightHollow.export-{0}.exe" -f $PID)
    Remove-Item -Force -ErrorAction SilentlyContinue $staging
    Remove-Item -Force -ErrorAction SilentlyContinue "$staging.tmp"
    Write-Output "Exporting $staging"

    # Import first: a fresh checkout has no .godot/imported and every script call
    # fails until the resources exist. Do not let a failed import fall through
    # to an export that happens to reuse stale imported resources.
    & $Godot --headless --path $root --import | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Import failed with exit code $LASTEXITCODE" }
    & $Godot --headless --path $root --export-release "Windows Desktop" $staging
    if ($LASTEXITCODE -ne 0) { throw "Export failed with exit code $LASTEXITCODE" }
    # Wait for the exporter's deferred rename. Require the same size twice so a
    # partially written file is never accepted as the build.
    $deadline = (Get-Date).AddSeconds(120)
    $lastSize = -1
    $stable = 0
    while ((Get-Date) -lt $deadline) {
        if (Test-Path $staging) {
            $size = (Get-Item $staging).Length
            if ($size -gt 1MB -and $size -eq $lastSize) {
                $stable++
                if ($stable -ge 2) { break }
            } else {
                $stable = 0
            }
            $lastSize = $size
        }
        Start-Sleep -Milliseconds 500
    }
    if (-not (Test-Path $staging) -or (Get-Item $staging).Length -lt 1MB) {
        throw "Export did not produce a stable staged executable: $staging"
    }
    Move-Item -Force $staging $target
    if (-not (Test-Path $target)) { throw "Export finished but $target is missing" }

    $size = (Get-Item $target).Length
    $version = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
    $stamp = "{0}`n{1}`n{2} bytes`n{3} UTC`n" -f $version, (Split-Path $target -Leaf), $size, (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm")
    Set-Content -Path (Join-Path $Out "BUILD.txt") -Value $stamp -NoNewline
    Write-Output ("Built {0} ({1:N0} bytes) {2}" -f $target, $size, $version)
}
finally {
    Pop-Location
}
