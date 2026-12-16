Add-Type -AssemblyName System.Drawing
$d = 'C:\Users\error\freebuff\projects\StarlightHollow\godot\build\qa\359-cove'
$shots = @('arrival','harbour','shore','strand-east','strand-west')
$pairs = @(@('views-before','views-after356'),@('views-after356','views-after358'),@('views-before','views-after358'))
foreach ($pair in $pairs) {
  foreach ($s in $shots) {
    $pa = Join-Path $d ($pair[0] + '\356-cove-' + $s + '.png')
    $pb = Join-Path $d ($pair[1] + '\356-cove-' + $s + '.png')
    if (-not (Test-Path $pa) -or -not (Test-Path $pb)) { Write-Output "MISSING $pa or $pb"; continue }
    $a = [System.Drawing.Bitmap]::FromFile($pa)
    $b = [System.Drawing.Bitmap]::FromFile($pb)
    $n = 0; $minx = $a.Width; $miny = $a.Height; $maxx = -1; $maxy = -1; $sum = 0.0
    for ($y = 0; $y -lt $a.Height; $y++) {
      for ($x = 0; $x -lt $a.Width; $x++) {
        $ca = $a.GetPixel($x, $y); $cb = $b.GetPixel($x, $y)
        $dd = [Math]::Abs([int]$ca.R - [int]$cb.R) + [Math]::Abs([int]$ca.G - [int]$cb.G) + [Math]::Abs([int]$ca.B - [int]$cb.B)
        if ($dd -gt 24) {
          $n++; $sum += $dd
          if ($x -lt $minx) { $minx = $x }; if ($x -gt $maxx) { $maxx = $x }
          if ($y -lt $miny) { $miny = $y }; if ($y -gt $maxy) { $maxy = $y }
        }
      }
    }
    $pct = 100.0 * $n / ($a.Width * $a.Height)
    $mean = if ($n -gt 0) { $sum / $n / 3.0 } else { 0 }
    Write-Output ("{0} vs {1} {2}: changed={3} ({4:F2}%) bbox={5},{6}..{7},{8} mean_abs={9:F1}" -f $pair[0], $pair[1], $s, $n, $pct, $minx, $miny, $maxx, $maxy, $mean)
    $a.Dispose(); $b.Dispose()
  }
}
