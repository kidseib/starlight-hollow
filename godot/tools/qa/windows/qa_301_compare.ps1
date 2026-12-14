# Piece 301: compare two still folders zone by zone, and make 960 px copies to look at.
#   powershell -File tools/qa/windows/qa_301_compare.ps1 -A <dir> -B <dir> -Out <dir> -Tag ab
param([string]$A, [string]$B, [string]$Out, [string]$Tag = "ab")
Add-Type -AssemblyName System.Drawing
New-Item -ItemType Directory -Force $Out | Out-Null
Get-ChildItem -Path $A -Filter *.png | Sort-Object Name | ForEach-Object {
    $name = $_.Name
    $other = Join-Path $B $name
    if (-not (Test-Path $other)) { "MISSING301 $Tag $name"; return }
    $a = New-Object System.Drawing.Bitmap($_.FullName)
    $b = New-Object System.Drawing.Bitmap($other)
    $w = 480
    $h = [int]($a.Height * ($w / [double]$a.Width))
    $sa = New-Object System.Drawing.Bitmap($w, $h)
    $sb = New-Object System.Drawing.Bitmap($w, $h)
    $ga = [System.Drawing.Graphics]::FromImage($sa)
    $gb = [System.Drawing.Graphics]::FromImage($sb)
    $ga.DrawImage($a, 0, 0, $w, $h)
    $gb.DrawImage($b, 0, 0, $w, $h)
    $ga.Dispose()
    $gb.Dispose()
    $sum = 0.0
    $n = 0
    $over8 = 0
    for ($y = 0; $y -lt $h; $y++) {
        for ($x = 0; $x -lt $w; $x++) {
            $pa = $sa.GetPixel($x, $y)
            $pb = $sb.GetPixel($x, $y)
            $d = ([double][Math]::Abs($pa.R - $pb.R) + [double][Math]::Abs($pa.G - $pb.G) + [double][Math]::Abs($pa.B - $pb.B)) / 3.0
            $sum = $sum + $d
            if ($d -gt 8.0) { $over8 = $over8 + 1 }
            $n = $n + 1
        }
    }
    "CMP301 $Tag $name mean_abs=$([Math]::Round($sum / [double]$n, 2)) pct_over_8=$([Math]::Round(100.0 * $over8 / [double][Math]::Max($n, 1), 2))"
    if (-not (Test-Path (Join-Path $Out ("$Tag-a-" + $name)))) { $sa.Save((Join-Path $Out ("$Tag-a-" + $name)), [System.Drawing.Imaging.ImageFormat]::Png) }
    if (-not (Test-Path (Join-Path $Out ("$Tag-b-" + $name)))) { $sb.Save((Join-Path $Out ("$Tag-b-" + $name)), [System.Drawing.Imaging.ImageFormat]::Png) }
    $sa.Dispose()
    $sb.Dispose()
    $a.Dispose()
    $b.Dispose()
}
