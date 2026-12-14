# Piece 294: makes the start picture from a real still of the world.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_294_title.ps1
#
# Base: the sealed 11.58 still `170-06-meadow-arrival.png` (1920x1050), the
# meadow at dusk with the Star Tree and the child on the path. Read only — the
# seal is copied, never written. On top of it: a soft dark band at the top so
# the name reads, and the name in Fredoka, the HUD's own display face.
#
# It is a PNG so it can also be the engine's boot splash, which draws before any
# scene script runs and can only be a picture.
param(
    [string]$Src = "build/windows-11.58-final/stills/170-06-meadow-arrival.png",
    [string]$Out = "assets/start_picture.png",
    [string]$Font = "assets/fonts/Fredoka.ttf"
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$srcPath = if ([System.IO.Path]::IsPathRooted($Src)) { $Src } else { Join-Path $root $Src }
$outPath = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $root $Out }
$fontPath = if ([System.IO.Path]::IsPathRooted($Font)) { $Font } else { Join-Path $root $Font }
foreach ($p in @($srcPath, $fontPath)) { if (-not (Test-Path $p)) { throw "missing $p" } }

Add-Type -AssemblyName System.Drawing
$image = [System.Drawing.Image]::FromFile($srcPath)
$w = $image.Width
$h = $image.Height
$bmp = New-Object System.Drawing.Bitmap($w, $h)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = "HighQuality"
$g.TextRenderingHint = "AntiAliasGridFit"
$g.InterpolationMode = "HighQualityBicubic"
$g.DrawImage($image, 0, 0, $w, $h)

# A soft band at the top: 96 steps from the deep sky colour down to nothing, so
# the name reads and the picture is still the picture.
$topAlpha = 150
$bandBottom = [int]($h * 0.46)
$steps = 96
for ($i = 0; $i -lt $steps; $i++) {
    $t = $i / [double]($steps - 1)
    $a = [int]($topAlpha * (1.0 - $t) * (1.0 - $t))
    if ($a -le 0) { continue }
    $y = [int]($bandBottom * $t)
    $hStep = [Math]::Ceiling($bandBottom / [double]$steps) + 1
    $brush = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb($a, 14, 17, 32))
    $g.FillRectangle($brush, 0, $y, $w, $hStep)
    $brush.Dispose()
}

$fonts = New-Object System.Drawing.Text.PrivateFontCollection
$fonts.AddFontFile($fontPath)
$family = $fonts.Families[0]
$size = [int]($h * 0.098)
$name = "Starlight Hollow"
$big = New-Object System.Drawing.Font($family, $size, [System.Drawing.FontStyle]::Regular, [System.Drawing.GraphicsUnit]::Pixel)
$fmt = New-Object System.Drawing.StringFormat
$fmt.Alignment = "Center"
$fmt.LineAlignment = "Center"
$rect = New-Object System.Drawing.RectangleF(0, ($h * 0.055), $w, ($h * 0.20))
# One soft shadow, then the name, both centred in the same rectangle.
$shadow = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(115, 8, 10, 20))
$rectShadow = New-Object System.Drawing.RectangleF(0, ($h * 0.055 + 4), $w, ($h * 0.20))
$g.DrawString($name, $big, $shadow, $rectShadow, $fmt)
$cream = New-Object System.Drawing.SolidBrush([System.Drawing.Color]::FromArgb(255, 255, 248, 234))
$g.DrawString($name, $big, $cream, $rect, $fmt)

$bmp.Save($outPath, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose(); $image.Dispose(); $big.Dispose(); $shadow.Dispose(); $cream.Dispose()
$bytes = (Get-Item $outPath).Length
$hash = (Get-FileHash -Algorithm SHA256 $outPath).Hash.ToLower()
Write-Output "TITLE294 out=$outPath size=${w}x${h} bytes=$bytes sha256=$hash"
