# 304: make 960 px copies of a still folder so they can be opened side by side.
param(
    [Parameter(Mandatory = $true)][string]$In,
    [Parameter(Mandatory = $true)][string]$Out,
    [Parameter(Mandatory = $true)][string]$Prefix
)
Add-Type -AssemblyName System.Drawing
if (-not (Test-Path $Out)) { New-Item -ItemType Directory -Path $Out | Out-Null }
Get-ChildItem -Path $In -Filter *.png | ForEach-Object {
    $src = [System.Drawing.Image]::FromFile($_.FullName)
    $h = [int][Math]::Round($src.Height * 960.0 / $src.Width)
    $dst = New-Object System.Drawing.Bitmap 960, $h
    $g = [System.Drawing.Graphics]::FromImage($dst)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($src, 0, 0, 960, $h)
    $g.Dispose()
    $dst.Save((Join-Path $Out ("{0}-{1}" -f $Prefix, $_.Name)), [System.Drawing.Imaging.ImageFormat]::Png)
    $dst.Dispose()
    $src.Dispose()
}
Write-Output "small copies written to $Out"
