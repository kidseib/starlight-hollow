# Crop a region of a PNG and optionally scale it up, to inspect a small part of a
# QA capture at full detail.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File shot-crop.ps1 \
#       -Source build/qa/x.png -Target build/qa/x-crop.png -X 0 -Y 220 -Width 1280 -Height 120 -Scale 2
param(
    [Parameter(Mandatory = $true)][string]$Source,
    [Parameter(Mandatory = $true)][string]$Target,
    [int]$X = 0,
    [int]$Y = 0,
    [int]$Width = 640,
    [int]$Height = 360,
    [double]$Scale = 1.0
)

Add-Type -AssemblyName System.Drawing

$sourcePath = (Resolve-Path $Source).Path
$image = [System.Drawing.Image]::FromFile($sourcePath)
try {
    $rect = New-Object System.Drawing.Rectangle($X, $Y, $Width, $Height)
    $outWidth = [int]([math]::Round($Width * $Scale))
    $outHeight = [int]([math]::Round($Height * $Scale))
    $bitmap = New-Object System.Drawing.Bitmap($outWidth, $outHeight)
    $canvas = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $canvas.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::NearestNeighbor
        $canvas.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::Half
        $canvas.DrawImage($image, (New-Object System.Drawing.Rectangle(0, 0, $outWidth, $outHeight)), $rect, [System.Drawing.GraphicsUnit]::Pixel)
    }
    finally {
        $canvas.Dispose()
    }
    $directory = Split-Path -Parent $Target
    if ($directory -and -not (Test-Path $directory)) { New-Item -ItemType Directory -Path $directory | Out-Null }
    $bitmap.Save($Target, [System.Drawing.Imaging.ImageFormat]::Png)
    $bitmap.Dispose()
    Write-Output "$Target ${outWidth}x${outHeight}"
}
finally {
    $image.Dispose()
}
