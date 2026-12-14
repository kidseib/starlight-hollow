# Piece 296: when does the game put its own picture on the screen?
#
# Independent of every in-engine stamp. The script starts a packed EXE, finds
# its own window, keeps it topmost, copies the window rectangle off the screen
# at a fixed interval and writes one CSV row per sample: elapsed ms from process
# start, window size, mean luminance of a 32 px grid.
#
# The boot picture (engine splash or clear colour) is steady; the first sample
# whose mean leaves that steady value is the first moment the game's own frame
# is on screen.  The caller decides which picture is which by eye from the
# saved PNGs.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_296_firstframe.ps1 `
#       -Exe godot/build/windows-11.59-final/StarlightHollow.exe -Out <dir> -Ms 40000
param(
    [Parameter(Mandatory = $true)][string]$Exe,
    [Parameter(Mandatory = $true)][string]$Out,
    [int]$Ms = 40000,
    [int]$Interval = 60,
    [string]$GameArgs = "",
    [string]$DataRoot = ""
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$exePath = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
if (-not (Test-Path $exePath)) { throw "missing $exePath" }
$outDir = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $root $Out }
New-Item -ItemType Directory -Force $outDir | Out-Null
if (-not $DataRoot) { $DataRoot = Join-Path $env:TEMP ("296data-" + [Guid]::NewGuid().ToString("N").Substring(0, 8)) }
New-Item -ItemType Directory -Force $DataRoot | Out-Null

Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win296 {
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr hWnd, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@
# Without this the reported rectangle is the scaled one and the capture is a crop.
$null = [Win296]::SetProcessDPIAware()

$arguments = @("--data-root=$DataRoot", "--audio-driver", "Dummy", "--qa-no-focus-pause")
if ($GameArgs) { $arguments += $GameArgs.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries) }
$log = Join-Path $outDir "run.log"
$proc = Start-Process -FilePath $exePath -ArgumentList $arguments -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"
$watch = [System.Diagnostics.Stopwatch]::StartNew()

$rows = @()
$lastHandle = [IntPtr]::Zero
$windowAt = -1
$saved = 0
while ($watch.Elapsed.TotalMilliseconds -lt $Ms) {
    $t0 = [int]$watch.Elapsed.TotalMilliseconds
    $proc.Refresh()
    if ($proc.HasExited) { break }
    $handle = $proc.MainWindowHandle
    if ($handle -ne [IntPtr]::Zero) {
        if ($lastHandle -eq [IntPtr]::Zero) { $windowAt = $t0 }
        if ($handle -ne $lastHandle) {
            $lastHandle = $handle
            $null = [Win296]::SetWindowPos($handle, [IntPtr](-1), 0, 0, 0, 0, 0x0001 -bor 0x0002 -bor 0x0040)
        }
        $rect = New-Object Win296+RECT
        if ([Win296]::GetWindowRect($handle, [ref]$rect)) {
            $w = $rect.Right - $rect.Left
            $h = $rect.Bottom - $rect.Top
            if ($w -gt 200 -and $h -gt 200) {
                $bmp = New-Object System.Drawing.Bitmap($w, $h)
                $g = [System.Drawing.Graphics]::FromImage($bmp)
                $g.CopyFromScreen($rect.Left, $rect.Top, 0, 0, (New-Object System.Drawing.Size($w, $h)))
                $g.Dispose()
                $sum = 0.0; $n = 0
                for ($y = 0; $y -lt $h; $y += 32) {
                    for ($x = 0; $x -lt $w; $x += 32) {
                        $c = $bmp.GetPixel($x, $y)
                        $sum += (0.2126 * $c.R + 0.7152 * $c.G + 0.0722 * $c.B) / 255.0 * 100.0
                        $n++
                    }
                }
                $mean = if ($n -gt 0) { $sum / $n } else { -1 }
                # Keep a picture every ~500 ms; the CSV carries every sample.
                $keep = ($saved -eq 0) -or ((($t0 % 500) -lt $Interval))
                $name = ""
                if ($keep) {
                    $name = ("f-{0:00000}.png" -f $t0)
                    $bmp.Save((Join-Path $outDir $name), [System.Drawing.Imaging.ImageFormat]::Png)
                    $saved++
                }
                $bmp.Dispose()
                $rows += ("{0},{1},{2},{3},{4:N3}" -f $t0, $w, $h, $name, $mean)
            }
        }
    }
    Start-Sleep -Milliseconds $Interval
}
$rows | Set-Content -Path (Join-Path $outDir "samples.csv")
if (-not $proc.HasExited) {
    try { $proc.CloseMainWindow() | Out-Null } catch { }
    Start-Sleep -Milliseconds 800
    if (-not $proc.HasExited) { try { Stop-Process -Id $proc.Id -Force } catch { } }
}
Write-Output ("FIRSTFRAME exe={0} samples={1} images={2} window_at_ms={3} dir={4} data={5}" -f `
    (Split-Path $exePath -Leaf), $rows.Count, $saved, $windowAt, $outDir, $DataRoot)
