# Piece 294: the per-segment numbers, computed from the probe's own CSVs.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_294_segments.ps1 -Dir build/qa/294 -Tag after
param(
    [string]$Dir = "build/qa/294",
    [string]$Tag = "after"
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$dir = if ([System.IO.Path]::IsPathRooted($Dir)) { $Dir } else { Join-Path $root $Dir }

function Stamp([string]$text, [string]$pattern, [int]$group = 1) {
    if ($text -match $pattern) { return [int]$Matches[$group] }
    return -1
}

foreach ($log in Get-ChildItem -Path $dir -Filter "$Tag-*-r1.log") {
    $text = Get-Content $log.FullName -Raw
    $first = Stamp $text "START294 first_frame_ms=(\d+)"
    $enter = Stamp $text "START294 enter_ms=(\d+)"
    $ctl = Stamp $text "START294 control_ms=(\d+)"
    $veil = Stamp $text "START294 control_ms=\d+ veil_ms=(-?\d+)"
    $warmFrom = if ($ctl -gt 0 -and $veil -gt 0) { $ctl - $veil } else { -1 }
    $base = $log.FullName -replace "\.log$", ""
    $lum = Join-Path $dir (($log.BaseName -replace "-r1$", "-r1") + "-lum.csv")
    $dt = Join-Path $dir (($log.BaseName -replace "-r1$", "-r1") + "-dt.csv")
    $lumPath = Join-Path (Join-Path $dir $log.BaseName) ("$Tag-lum.csv")
    $dtPath = Join-Path (Join-Path $dir $log.BaseName) ("$Tag-dt.csv")
    $rows = if (Test-Path $lumPath) { Import-Csv $lumPath } else { @() }
    $dts = if (Test-Path $dtPath) { Import-Csv $dtPath } else { @() }
    Write-Output ("== {0} first={1} enter={2} control={3} veil={4} warm_from={5} lum_rows={6} dt_rows={7}" -f `
        $log.BaseName, $first, $enter, $ctl, $veil, $warmFrom, $rows.Count, $dts.Count)
    if ($rows.Count -gt 0) {
        $segs = @(
            @{ n = "menu"; a = $first; b = $enter },
            @{ n = "cinematic_cover"; a = $enter; b = $enter + 2800 },
            @{ n = "cover_fade"; a = $enter + 2800; b = $enter + 4200 },
            @{ n = "pre_veil"; a = $enter + 4200; b = $warmFrom },
            @{ n = "veil_picture"; a = $warmFrom; b = $ctl }
        )
        foreach ($s in $segs) {
            if ($s.a -lt 0 -or $s.b -le $s.a) { continue }
            $sel = $rows | Where-Object { [int]$_.t_ms -ge $s.a -and [int]$_.t_ms -lt $s.b }
            if (-not $sel) { continue }
            $vals = $sel | ForEach-Object { [double]$_.mean_pct }
            $dark = @($vals | Where-Object { $_ -lt 5.0 }).Count
            Write-Output ("   LUM {0,-16} frames={1,4} mean={2,6:N2} min={3,6:N2} max={4,6:N2} near_black={5}" -f `
                $s.n, $vals.Count, ($vals | Measure-Object -Average).Average,
                ($vals | Measure-Object -Minimum).Minimum, ($vals | Measure-Object -Maximum).Maximum, $dark)
        }
    }
    if ($dts.Count -gt 0 -and $warmFrom -gt 0) {
        $sel = $dts | Where-Object { [int]$_.t_ms -ge $warmFrom -and [int]$_.t_ms -lt $ctl }
        if ($sel) {
            $vals = $sel | ForEach-Object { [double]$_.dt_ms }
            Write-Output ("   DT  veil_picture    frames={0} mean_dt={1:N2} worst_dt={2:N2}" -f `
                $vals.Count, ($vals | Measure-Object -Average).Average, ($vals | Measure-Object -Maximum).Maximum)
        }
    }
}
