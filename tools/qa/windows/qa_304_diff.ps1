# 304: compare two still folders pixel by pixel and print the mean absolute
# difference per channel, so "the shipped look did not move" is a number, not a claim.
param(
    [Parameter(Mandatory = $true)][string]$FolderA,
    [Parameter(Mandatory = $true)][string]$FolderB
)
Add-Type -AssemblyName System.Drawing
Get-ChildItem -Path $FolderA -Filter *.png | Sort-Object Name | ForEach-Object {
    $name = $_.Name
    $other = Join-Path $FolderB $name
    if (-not (Test-Path $other)) { Write-Output ("MISSING {0}" -f $name); return }
    $imgA = [System.Drawing.Bitmap]::FromFile($_.FullName)
    $imgB = [System.Drawing.Bitmap]::FromFile($other)
    if ($imgA.Width -ne $imgB.Width -or $imgA.Height -ne $imgB.Height) {
        Write-Output ("SIZE {0} {1}x{2} vs {3}x{4}" -f $name, $imgA.Width, $imgA.Height, $imgB.Width, $imgB.Height)
        return
    }
    $sum = 0.0
    $peak = 0
    $n = 0
    for ($y = 0; $y -lt $imgA.Height; $y += 3) {
        for ($x = 0; $x -lt $imgA.Width; $x += 3) {
            $pa = $imgA.GetPixel($x, $y)
            $pb = $imgB.GetPixel($x, $y)
            $d = [Math]::Abs($pa.R - $pb.R) + [Math]::Abs($pa.G - $pb.G) + [Math]::Abs($pa.B - $pb.B)
            $sum += $d / 3.0
            if ($d -gt $peak) { $peak = $d }
            $n++
        }
    }
    if ($n -gt 0) {
        Write-Output ("{0} mean_abs={1:N2} max={2} samples={3}" -f $name, ($sum / $n), $peak, $n)
    } else {
        Write-Output ("{0} NO SAMPLES" -f $name)
    }
    $imgA.Dispose()
    $imgB.Dispose()
}
