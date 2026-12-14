param([string]$A, [string]$B)
Add-Type -AssemblyName System.Drawing
$imgA = [System.Drawing.Bitmap]::FromFile($A)
$imgB = [System.Drawing.Bitmap]::FromFile($B)
$points = @(
    @(872, 500), @(900, 520), @(940, 500), @(980, 540), @(1030, 500), @(1080, 530),
    @(900, 430), @(1000, 430)
)
foreach ($p in $points) {
    $ca = $imgA.GetPixel($p[0], $p[1])
    $cb = $imgB.GetPixel($p[0], $p[1])
    Write-Output ("px {0},{1} before=({2},{3},{4}) after=({5},{6},{7})" -f $p[0], $p[1], $ca.R, $ca.G, $ca.B, $cb.R, $cb.G, $cb.B)
}
$imgA.Dispose()
$imgB.Dispose()
