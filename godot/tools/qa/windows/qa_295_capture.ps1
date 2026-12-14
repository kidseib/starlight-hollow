# Piece 295: photograph the game window from outside the engine.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa_295_capture.ps1 `
#       -Exe godot/build/windows-11.59-final/StarlightHollow.exe -Out <dir> -Ms 14000
#
# Godot draws its boot splash before any script runs, so no in-engine hook can
# capture it. This script starts the packed EXE, finds its own window, brings it
# to the front and copies its rectangle off the screen every -Interval ms until
# -Ms has passed, saving `f-<ms>.png` and one CSV row per frame with the frame's
# mean luminance. The mean is only a sorting aid: the pictures are judged by eye.
#
# The game is given its own throwaway data root, so nothing is written beside a
# sealed build.
param(
    [Parameter(Mandatory = $true)][string]$Exe,
    [Parameter(Mandatory = $true)][string]$Out,
    [int]$Ms = 14000,
    [int]$Interval = 80,
    [string]$GameArgs = "",
    [int]$WarmupSeconds = 1
)
$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$exePath = if ([System.IO.Path]::IsPathRooted($Exe)) { $Exe } else { Join-Path $root $Exe }
if (-not (Test-Path $exePath)) { throw "missing $exePath" }
$outDir = if ([System.IO.Path]::IsPathRooted($Out)) { $Out } else { Join-Path $root $Out }
New-Item -ItemType Directory -Force $outDir | Out-Null
$dataRoot = Join-Path $env:TEMP ("295data-" + [Guid]::NewGuid().ToString("N").Substring(0, 8))
New-Item -ItemType Directory -Force $dataRoot | Out-Null

Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class Win295 {
    [StructLayout(LayoutKind.Sequential)]
    public struct RECT { public int Left; public int Top; public int Right; public int Bottom; }
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr hWnd, out RECT rect);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hWnd);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr hWnd, int nCmdShow);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr hWnd, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
}
"@

# Without this the process reports scaled coordinates and the capture is a crop
# of the window: the first attempt read 1295x711 of a 1920x1050 window.
$null = [Win295]::SetProcessDPIAware()

$arguments = @("--data-root=$dataRoot", "--audio-driver", "Dummy", "--qa-no-focus-pause")
if ($GameArgs) { $arguments += $GameArgs.Split(" ", [System.StringSplitOptions]::RemoveEmptyEntries) }
$log = Join-Path $outDir "capture-run.log"
$proc = Start-Process -FilePath $exePath -ArgumentList $arguments -PassThru `
    -RedirectStandardOutput $log -RedirectStandardError "$log.err"

$rows = @()
$watch = [System.Diagnostics.Stopwatch]::StartNew()
$lastHandle = [IntPtr]::Zero
$saved = 0
while ($watch.Elapsed.TotalMilliseconds -lt $Ms) {
    $t = [int]$watch.Elapsed.TotalMilliseconds
    $proc.Refresh()
    if ($proc.HasExited) { break }
    $handle = $proc.MainWindowHandle
    if ($handle -ne [IntPtr]::Zero) {
        if ($handle -ne $lastHandle) {
            $lastHandle = $handle
            # Topmost, not foreground: bringing it to the front steals focus from
            # whatever the owner is using, and the game renders the same either way.
            $null = [Win295]::SetWindowPos($handle, [IntPtr](-1), 0, 0, 0, 0, 0x0001 -bor 0x0002 -bor 0x0040)
        }
        $rect = New-Object Win295+RECT
        if ([Win295]::GetWindowRect($handle, [ref]$rect)) {
            $w = $rect.Right - $rect.Left
            $h = $rect.Bottom - $rect.Top
            if ($w -gt 200 -and $h -gt 200) {
                $bmp = New-Object System.Drawing.Bitmap($w, $h)
                $g = [System.Drawing.Graphics]::FromImage($bmp)
                $g.CopyFromScreen($rect.Left, $rect.Top, 0, 0, (New-Object System.Drawing.Size($w, $h)))
                $g.Dispose()
                # Mean luminance of a coarse grid, a sorting aid only.
                $sum = 0.0
                $n = 0
                for ($y = 0; $y -lt $h; $y += 24) {
                    for ($x = 0; $x -lt $w; $x += 24) {
                        $c = $bmp.GetPixel($x, $y)
                        $sum += (0.2126 * $c.R + 0.7152 * $c.G + 0.0722 * $c.B) / 255.0 * 100.0
                        $n++
                    }
                }
                $mean = if ($n -gt 0) { $sum / $n } else { -1 }
                $name = ("f-{0:00000}.png" -f $t)
                $bmp.Save((Join-Path $outDir $name), [System.Drawing.Imaging.ImageFormat]::Png)
                $bmp.Dispose()
                $saved++
                $rows += ("{0},{1},{2},{3},{4:N2}" -f $t, $w, $h, $name, $mean)
            }
        }
    }
    Start-Sleep -Milliseconds $Interval
}
$rows | Set-Content -Path (Join-Path $outDir "frames.csv")
if (-not $proc.HasExited) {
    try { $proc.CloseMainWindow() | Out-Null } catch { }
    Start-Sleep -Milliseconds 800
    if (-not $proc.HasExited) { try { Stop-Process -Id $proc.Id -Force } catch { } }
}
Write-Output "CAPTURE295 frames=$saved dir=$outDir data=$dataRoot ms=$Ms interval=$Interval"
