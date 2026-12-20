# Piece 494: writes the engine boot picture for the loading splash.
#
# It is only the night sky (gradient, warm horizon glow, 68 stars) that
# `ui/loading_splash.gd` draws first; the tree, motes, title and progress fade in
# over it. Because it is a sky and a star field, stretching it to any window
# aspect looks right: no text, no face, nothing to distort.
#
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_494_splash_sky.ps1
param(
    [string]$Out = "assets/loading_splash_sky.png"
)
Add-Type -AssemblyName System.Drawing
$W = 960
$H = 540
$bmp = New-Object System.Drawing.Bitmap $W, $H, ([System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.Clear([System.Drawing.Color]::FromArgb(255, 13, 17, 36))

function Lerp([System.Drawing.Color]$a, [System.Drawing.Color]$b, [double]$t) {
    $r = [int]([math]::Round($a.R + ($b.R - $a.R) * $t))
    $gg = [int]([math]::Round($a.G + ($b.G - $a.G) * $t))
    $bb = [int]([math]::Round($a.B + ($b.B - $a.B) * $t))
    return [System.Drawing.Color]::FromArgb(255, $r, $gg, $bb)
}

$top = [System.Drawing.Color]::FromArgb(255, 13, 17, 36)    # #0d1124
$mid = [System.Drawing.Color]::FromArgb(255, 27, 33, 64)    # #1b2140
$low = [System.Drawing.Color]::FromArgb(255, 44, 47, 82)    # #2c2f52
$base = [System.Drawing.Color]::FromArgb(255, 56, 54, 85)   # #383655
# Same 24 bands as the splash's `_draw_sky`, each filled with a solid brush.
$strips = 24
for ($i = 0; $i -lt $strips; $i++) {
    $t = $i / ($strips - 1.0)
    if ($t -lt 0.60) { $c = Lerp $top $mid ($t / 0.60) }
    elseif ($t -lt 0.86) { $c = Lerp $mid $low (($t - 0.60) / 0.26) }
    else { $c = Lerp $low $base (($t - 0.86) / 0.14) }
    $y0 = [int][math]::Floor($H * $t)
    $y1 = [int][math]::Floor($H * ($i + 1) / $strips) + 1
    $brush = New-Object System.Drawing.SolidBrush $c
    $g.FillRectangle($brush, 0, $y0, $W, $y1 - $y0)
    $brush.Dispose()
}

# Warm horizon glow, alpha 0.045 over rows 0.60..0.82 h.
$glow = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb([int](255 * 0.045), 255, 212, 137))
$g.FillRectangle($glow, 0, [int]($H * 0.60), $W, [int]($H * 0.22))
$glow.Dispose()

# 68 stars from a fixed LCG so the file is reproducible.
$u = $H / 648.0
$state = [double]49401
for ($i = 0; $i -lt 68; $i++) {
    $state = ($state * 1103515245.0 + 12345.0) % 2147483648.0
    $x = ($state / 2147483648.0) * $W
    $state = ($state * 1103515245.0 + 12345.0) % 2147483648.0
    $y = ($state / 2147483648.0) * 0.82 * $H
    $state = ($state * 1103515245.0 + 12345.0) % 2147483648.0
    $r = (0.85 + ($state / 2147483648.0) * 1.45) * $u
    $state = ($state * 1103515245.0 + 12345.0) % 2147483648.0
    $base_a = 0.28 + ($state / 2147483648.0) * 0.34
    $state = ($state * 1103515245.0 + 12345.0) % 2147483648.0
    $warm = (($state / 2147483648.0) -lt 0.3)
    if ($warm) { $c = @(255, 237, 204) } else { $c = @(255, 250, 240) }
    $a = $base_a + 0.16
    $halo = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb([int](255 * $a * 0.16), $c[0], $c[1], $c[2]))
    $g.FillEllipse($halo, $x - $r * 2.6, $y - $r * 2.6, $r * 5.2, $r * 5.2)
    $halo.Dispose()
    $dot = New-Object System.Drawing.SolidBrush ([System.Drawing.Color]::FromArgb([int](255 * [math]::Min(1.0, $a)), $c[0], $c[1], $c[2]))
    $g.FillEllipse($dot, $x - $r, $y - $r, $r * 2.0, $r * 2.0)
    $dot.Dispose()
}

$g.Dispose()
$full = Join-Path (Get-Location) $Out
$bmp.Save($full, [System.Drawing.Imaging.ImageFormat]::Png)
$bmp.Dispose()
$info = Get-Item $full
Write-Output ("WROTE {0} {1} bytes" -f $info.FullName, $info.Length)
