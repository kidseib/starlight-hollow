param([string]$A, [string]$B)
Add-Type -AssemblyName System.Drawing
$bmpA = New-Object System.Drawing.Bitmap($A)
$bmpB = New-Object System.Drawing.Bitmap($B)
"SIZE a=$($bmpA.Width)x$($bmpA.Height) b=$($bmpB.Width)x$($bmpB.Height)"
$w = [int][Math]::Min($bmpA.Width, $bmpB.Width)
$h = [int][Math]::Min($bmpA.Height, $bmpB.Height)
$sum = 0.0
$n = 0
$over1 = 0
$over8 = 0
$max = 0.0
for ($y = 0; $y -lt $h; $y += 2) {
    for ($x = 0; $x -lt $w; $x += 2) {
        $ca = $bmpA.GetPixel($x, $y)
        $cb = $bmpB.GetPixel($x, $y)
        $d = ([double][Math]::Abs($ca.R - $cb.R) + [double][Math]::Abs($ca.G - $cb.G) + [double][Math]::Abs($ca.B - $cb.B)) / 3.0
        $sum = $sum + $d
        if ($d -gt $max) { $max = $d }
        if ($d -gt 1.0) { $over1 = $over1 + 1 }
        if ($d -gt 8.0) { $over8 = $over8 + 1 }
        $n = $n + 1
    }
}
$mean = $sum / [double][Math]::Max($n, 1)
"DIFF299 samples=$n mean_abs=$([Math]::Round($mean,2)) max=$([Math]::Round($max,1)) pct_over_1=$([Math]::Round(100.0*$over1/[double][Math]::Max($n,1),2)) pct_over_8=$([Math]::Round(100.0*$over8/[double][Math]::Max($n,1),2))"
$bmpA.Dispose()
$bmpB.Dispose()
