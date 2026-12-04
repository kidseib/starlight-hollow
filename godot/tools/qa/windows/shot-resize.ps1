# Resize a PNG for inspection. Windows has System.Drawing, so this needs no
# ImageMagick install.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File shot-resize.ps1 \
#       -Source build/qa/x.png -Target build/qa/x-small.png -Width 1024
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Target,
    [int]$Width = 1024
)

Add-Type -AssemblyName System.Drawing

$sourcePath = (Resolve-Path $Source).Path
$image = [System.Drawing.Image]::FromFile($sourcePath)
try {
    $ratio = $Width / $image.Width
    $height = [int]([math]::Round($image.Height * $ratio))
    $bitmap = New-Object System.Drawing.Bitmap($Width, $height)
    $canvas = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $canvas.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
        $canvas.DrawImage($image, 0, 0, $Width, $height)
    }
    finally {
        $canvas.Dispose()
    }
    $directory = Split-Path -Parent $Target
    if ($directory -and -not (Test-Path $directory)) { New-Item -ItemType Directory -Path $directory | Out-Null }
    $bitmap.Save($Target, [System.Drawing.Imaging.ImageFormat]::Png)
    $bitmap.Dispose()
    Write-Output "$Target ${Width}x${height}"
}
finally {
    $image.Dispose()
}
