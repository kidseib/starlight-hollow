# Piece 294: reads the probe's own CSVs and prints the numbers the note quotes.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_294_analyse.ps1 -Dir build/qa/294 -Tag after
param(
    [string]$Dir = "build/qa/294",
    [string]$Tag = "after",
    [int]$FirstFrameMs = 0,
    [int]$ControlMs = 0,
    [int]$VeilMs = 0
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$dir = if ([System.IO.Path]::IsPathRooted($Dir)) { $Dir } else { Join-Path $root $Dir }

function Read-Csv([string]$path) {
    if (-not (Test-Path $path)) { return @() }
    $rows = Import-Csv -Path $path
    return $rows
}

foreach ($file in Get-ChildItem -Path $dir -Filter "$Tag-timing-r*-dt.csv") {
    $rows = Read-Csv $file.FullName
    if ($rows.Count -eq 0) { continue }
    $log = $file.FullName -replace "-dt\.csv$", ".log"
    $text = if (Test-Path $log) { Get-Content $log -Raw } else { "" }
    $first = if ($text -match "START294 first_frame_ms=(\d+)") { [int]$Matches[1] } else { 0 }
    $ctl = if ($text -match "START294 control_ms=(\d+) veil_ms=(-?\d+)") { [int]$Matches[1] } else { 0 }
    $veil = if ($text -match "START294 control_ms=(\d+) veil_ms=(-?\d+)") { [int]$Matches[2] } else { 0 }
    $warmFrom = $ctl - $veil
    $all = $rows | ForEach-Object { [double]$_.dt_ms }
    $inWarm = $rows | Where-Object { [int]$_.t_ms -ge $warmFrom -and [int]$_.t_ms -le $ctl } | ForEach-Object { [double]$_.dt_ms }
    $warmMean = if ($inWarm.Count) { ($inWarm | Measure-Object -Average).Average } else { -1 }
    $warmWorst = if ($inWarm.Count) { ($inWarm | Measure-Object -Maximum).Maximum } else { -1 }
    $first3 = $rows | Where-Object { [int]$_.t_ms -le ($first + 3000) }
    Write-Output ("DT {0} frames={1} first_frame_ms={2} control_ms={3} veil_ms={4} frames_in_veil={5} veil_mean_dt_ms={6:N2} veil_worst_dt_ms={7:N2} frames_first_3s={8} whole_mean_dt_ms={9:N2} whole_worst_dt_ms={10:N2}" -f `
        $file.Name, $rows.Count, $first, $ctl, $veil, $inWarm.Count, $warmMean, $warmWorst, $first3.Count,
        ($all | Measure-Object -Average).Average, ($all | Measure-Object -Maximum).Maximum)
}

foreach ($file in Get-ChildItem -Path $dir -Filter "$Tag-lum-r*-lum.csv") {
    $rows = Read-Csv $file.FullName
    if ($rows.Count -eq 0) { continue }
    $log = $file.FullName -replace "-lum\.csv$", ".log"
    $text = if (Test-Path $log) { Get-Content $log -Raw } else { "" }
    $first = if ($text -match "START294 first_frame_ms=(\d+)") { [int]$Matches[1] } else { 0 }
    $all = $rows
    $dark = $all | Where-Object { [double]$_.mean_pct -lt 5.0 }
    $first3 = $all | Where-Object { [int]$_.t_ms -le ($first + 3000) }
    $first3Dark = $first3 | Where-Object { [double]$_.mean_pct -lt 5.0 }
    $lit = $all | Where-Object { [double]$_.mean_pct -ge 5.0 } | Select-Object -First 1
    $minRow = $all | Sort-Object { [double]$_.mean_pct } | Select-Object -First 1
    Write-Output ("LUM {0} frames={1} first_frame_ms={2} near_black_all={3} near_black_first_3s={4} frames_first_3s={5} first_lit_ms={6} first_lit_mean={7} min_mean={8} at_ms={9}" -f `
        $file.Name, $all.Count, $first, $dark.Count, $first3Dark.Count, $first3.Count,
        $(if ($lit) { $lit.t_ms } else { -1 }), $(if ($lit) { $lit.mean_pct } else { -1 }),
        $(if ($minRow) { $minRow.mean_pct } else { -1 }), $(if ($minRow) { $minRow.t_ms } else { -1 }))
}
