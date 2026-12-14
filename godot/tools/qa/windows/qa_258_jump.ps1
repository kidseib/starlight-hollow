# Piece 258: run the jump probe with N busy cores on the machine, so the wall
# clock readings can be compared with the physics frame counts under load.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_258_jump.ps1 `
#       -Out build/qa/258 -Runs 3 -Load 6
param(
    [string]$Out = "build/qa/258",
    [int]$Runs = 3,
    [int]$Load = 6,
    [string]$Godot = ""
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
if (-not $Godot) {
    if ($env:GODOT) { $Godot = $env:GODOT }
    else {
        $portable = Join-Path (Join-Path $root "../.toolchain") "Godot_v4.7.2-stable_win64_console.exe"
        if (Test-Path $portable) { $Godot = (Resolve-Path $portable).Path }
    }
}
if (-not $Godot -or -not (Test-Path $Godot)) { throw "Godot binary not found. Pass -Godot or set GODOT." }
$outPath = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $root $Out }
New-Item -ItemType Directory -Force $outPath | Out-Null

$spinners = @()
for ($i = 0; $i -lt $Load; $i++) {
    $spinners += Start-Process -FilePath "powershell.exe" -ArgumentList @("-NoProfile", "-Command", "while(`$true){}") -WindowStyle Hidden -PassThru
}
Start-Sleep -Seconds 2
$lines = @()
try {
    for ($r = 1; $r -le $Runs; $r++) {
        $log = Join-Path $outPath ("jump-loaded{0}-r{1}.log" -f $Load, $r)
        & $Godot --headless --path $root --audio-driver Dummy --script "res://tools/qa/qa_258_jump.gd" 2>&1 |
            Select-String -Pattern "JUMP258" | ForEach-Object { $_.Line } | Set-Content -Path $log
        $lines += (Get-Content $log | Where-Object { $_ -match "JUMP258 jump=" })
        Write-Output "run $r -> $log"
    }
}
finally {
    foreach ($p in $spinners) { try { Stop-Process -Id $p.Id -Force -ErrorAction SilentlyContinue } catch { } }
}
$lines | Set-Content -Path (Join-Path $outPath ("jump-loaded{0}-summary.txt" -f $Load))
$lines | ForEach-Object { Write-Output $_ }
