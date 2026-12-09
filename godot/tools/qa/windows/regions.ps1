param([string]$Dir)
Add-Type -AssemblyName System.Drawing
$regions = @{
    "ground" = @(0.20, 0.88, 0.60, 0.10)
    "middle" = @(0.20, 0.40, 0.60, 0.10)
    "sky"    = @(0.20, 0.02, 0.60, 0.08)
}
Get-ChildItem -Path $Dir -Filter *.png | Sort-Object Name | ForEach-Object {
    $img = [System.Drawing.Bitmap]::FromFile($_.FullName)
    $out = "REGION $($_.BaseName)"
    foreach ($name in @("ground", "middle", "sky")) {
        $r = $regions[$name]
        $sum = 0.0; $count = 0
        for ($y = 0; $y -lt 10; $y++) {
            for ($x = 0; $x -lt 12; $x++) {
                $u = $r[0] + $r[2] * (($x + 0.5) / 12.0)
                $v = $r[1] + $r[3] * (($y + 0.5) / 10.0)
                $px = [int]($u * $img.Width) % $img.Width
                $py = [int]($v * $img.Height) % $img.Height
                $c = $img.GetPixel($px, $py)
                $sum += (0.2126 * $c.R + 0.7152 * $c.G + 0.0722 * $c.B) / 255.0
                $count++
            }
        }
        $out += " $name=$([math]::Round($sum / $count, 3))"
    }
    $out += " ratio=$([math]::Round($g / $s, 2))"
    Write-Output $out
    $img.Dispose()
}
