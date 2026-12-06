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
    [switch]$Console
)

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
Push-Location $root
try {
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
