# Piece 520 mouse-look driver for the packed Desktop build (godot-alpha.11.84).
# It gives the game REAL relative mouse motion from this machine. It is a QA
# tool, not game code: it only sends Windows input (SendInput / SetCursorPos)
# and leaves the game untouched.
#
# Why this works where the 519 helpers failed:
#   * in519.ps1 split steps on ':' but the 519 calls used spaces, so only the
#     `fg` branch ever ran and no motion was sent at all;
#   * this script makes itself DPI-aware (SetThreadDpiAwarenessContext -4) so
#     pixel coordinates are physical pixels on a 150 % display;
#   * a click needs a short wait between the absolute move and the button press
#     (the first move only hovers the Godot button), so `clickat` moves, waits
#     180 ms, then presses and releases;
#   * look motion is relative MOUSEEVENTF_MOVE (0x0001) with NO ABSOLUTE flag,
#     sent in small steps (dx=16 px every 16 ms) so the game sees motion over
#     several frames, not one big jump;
#   * the game window must be the foreground window first (`focus`).
#
# Recipe (scratch copy only, never the Desktop folder):
#   1. Copy the build folder to %TEMP%\sh520-walk and put a Grove save at
#      data\saves\normal\starlight-hollow-adventure-0.json.
#   2. Start %TEMP%\sh520-walk\StarlightHollow.exe with
#      --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0
#      and keep its pid.
#   3. focus, then click Play at (417, 564) (the button on the title card):
#        mouselook.ps1 -Pid_ <pid> -Action focus
#        mouselook.ps1 -Pid_ <pid> -Action clickat -X 417 -Y 564
#      If Play does not start (first press only focuses), run the clickat again.
#      After Play the window is 1800x1035 at (0,0) and the pointer is captured
#      (GetCursorPos stays at the window centre 900,534 while deltas arrive).
#   4. Third person: turn the view 320 px right in 20 steps:
#        mouselook.ps1 -Pid_ <pid> -Action move -DX 16 -DY 0 -Steps 20 -Gap 16
#   5. First person: press V (same command works for escape/w/a/s/d/e/q/f):
#        mouselook.ps1 -Pid_ <pid> -Action key -Key v
#      then turn again with move.
#   6. Pause / resume: key -Key escape, then click Keep exploring at (420, 562):
#        mouselook.ps1 -Pid_ <pid> -Action clickat -X 420 -Y 562
#      (on 11.84, before the 520 fix, the first motion after resume can be
#      eaten by the view jump; after the fix the first motion after resume is
#      dropped by the game on purpose, so send one step and look on the next.)
#   Close the game from the game window, or Stop-Process the pid.
#
# Actions: info | focus | clickat (-X -Y) | lmb | abspos (-X -Y) | move (-DX -DY -Steps -Gap) | key (-Key -Hold)
param(
  [int]$Pid_ = 0,
  [string]$Action = "info",
  [int]$X = 0,
  [int]$Y = 0,
  [int]$DX = 0,
  [int]$DY = 0,
  [int]$Steps = 1,
  [int]$Gap = 16,
  [string]$Key = "",
  [int]$Hold = 80
)
Add-Type @"
using System;
using System.Runtime.InteropServices;
public static class ML520 {
  [StructLayout(LayoutKind.Sequential)] public struct RECT { public int L,T,R,B; }
  [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X,Y; }
  [StructLayout(LayoutKind.Sequential)] public struct MOUSEINPUT { public int dx; public int dy; public uint mouseData; public uint dwFlags; public uint time; public IntPtr dwExtraInfo; }
  [StructLayout(LayoutKind.Sequential)] public struct KEYBDINPUT { public ushort wVk; public ushort wScan; public uint dwFlags; public uint time; public IntPtr dwExtraInfo; }
  [StructLayout(LayoutKind.Explicit, Size=32)] public struct INPUTUNION { [FieldOffset(0)] public MOUSEINPUT mi; [FieldOffset(0)] public KEYBDINPUT ki; }
  [StructLayout(LayoutKind.Sequential)] public struct INPUT { public uint type; public INPUTUNION u; }
  [DllImport("user32.dll", SetLastError=true)] public static extern uint SendInput(uint n, INPUT[] inputs, int size);
  [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
  [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
  [DllImport("user32.dll")] public static extern IntPtr SetThreadDpiAwarenessContext(IntPtr ctx);
  [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
  [DllImport("user32.dll")] public static extern uint MapVirtualKey(uint code, uint mapType);
  [DllImport("user32.dll")] public static extern IntPtr GetWindowThreadProcessId(IntPtr h, out uint pid);
  [DllImport("user32.dll")] public static extern bool AttachThreadInput(uint a, uint b, bool attach);
  [DllImport("kernel32.dll")] public static extern uint GetCurrentThreadId();
  [DllImport("user32.dll")] public static extern int GetSystemMetrics(int i);
  public static uint MoveRel(int dx, int dy) {
    INPUT[] a = new INPUT[1];
    a[0].type = 0;
    a[0].u.mi.dx = dx; a[0].u.mi.dy = dy; a[0].u.mi.mouseData = 0;
    a[0].u.mi.dwFlags = 0x0001; a[0].u.mi.time = 0; a[0].u.mi.dwExtraInfo = IntPtr.Zero;
    return SendInput(1, a, Marshal.SizeOf(typeof(INPUT)));
  }
  public static uint Button(uint flags) {
    INPUT[] a = new INPUT[1];
    a[0].type = 0;
    a[0].u.mi.dx = 0; a[0].u.mi.dy = 0; a[0].u.mi.mouseData = 0;
    a[0].u.mi.dwFlags = flags; a[0].u.mi.time = 0; a[0].u.mi.dwExtraInfo = IntPtr.Zero;
    return SendInput(1, a, Marshal.SizeOf(typeof(INPUT)));
  }
  public static uint ClickAt(int px, int py, int sw, int sh) {
    // Move (absolute), short pause so the hover lands, then press and release.
    INPUT[] a = new INPUT[1];
    a[0].type = 0;
    a[0].u.mi.dx = (int)((long)px * 65535 / (sw - 1));
    a[0].u.mi.dy = (int)((long)py * 65535 / (sh - 1));
    a[0].u.mi.mouseData = 0;
    a[0].u.mi.dwFlags = 0x8001;
    a[0].u.mi.time = 0; a[0].u.mi.dwExtraInfo = IntPtr.Zero;
    uint n = SendInput(1, a, Marshal.SizeOf(typeof(INPUT)));
    System.Threading.Thread.Sleep(180);
    a[0].u.mi.dx = 0; a[0].u.mi.dy = 0; a[0].u.mi.dwFlags = 0x0002;
    n += SendInput(1, a, Marshal.SizeOf(typeof(INPUT)));
    System.Threading.Thread.Sleep(90);
    a[0].u.mi.dwFlags = 0x0004;
    n += SendInput(1, a, Marshal.SizeOf(typeof(INPUT)));
    return n;
  }
  public static uint Key(ushort vk, bool down) {
    INPUT[] a = new INPUT[1];
    a[0].type = 1;
    a[0].u.ki.wVk = vk; a[0].u.ki.wScan = (ushort)MapVirtualKey(vk, 0);
    a[0].u.ki.dwFlags = (uint)(down ? 0 : 2); a[0].u.ki.time = 0; a[0].u.ki.dwExtraInfo = IntPtr.Zero;
    return SendInput(1, a, Marshal.SizeOf(typeof(INPUT)));
  }
}
"@
[ML520]::SetThreadDpiAwarenessContext([IntPtr]-4) | Out-Null
$sw = [ML520]::GetSystemMetrics(0)
$sh = [ML520]::GetSystemMetrics(1)
$p = Get-Process -Id $Pid_ -ErrorAction Stop
$h = $p.MainWindowHandle
$rect = New-Object ML520+RECT
[ML520]::GetWindowRect($h, [ref]$rect) | Out-Null

if ($Action -eq "info") {
  $c = New-Object ML520+POINT
  [ML520]::GetCursorPos([ref]$c) | Out-Null
  Write-Output ("screen={0}x{1} rect=({2},{3})-({4},{5}) fg={6} game={7} match={8} cursor=({9},{10})" -f $sw,$sh,$rect.L,$rect.T,$rect.R,$rect.B,[ML520]::GetForegroundWindow(),$h,([ML520]::GetForegroundWindow() -eq $h),$c.X,$c.Y)
} elseif ($Action -eq "focus") {
  if ([ML520]::GetForegroundWindow() -ne $h) {
    $fgPid = 0
    $fgThread = [ML520]::GetWindowThreadProcessId([ML520]::GetForegroundWindow(), [ref]$fgPid)
    $my = [ML520]::GetCurrentThreadId()
    [ML520]::AttachThreadInput($my, $fgThread, $true) | Out-Null
    [ML520]::BringWindowToTop($h) | Out-Null
    [ML520]::SetForegroundWindow($h) | Out-Null
    [ML520]::AttachThreadInput($my, $fgThread, $false) | Out-Null
    Start-Sleep -Milliseconds 250
  }
  Write-Output ("fg={0} match={1}" -f [ML520]::GetForegroundWindow(), ([ML520]::GetForegroundWindow() -eq $h))
} elseif ($Action -eq "clickat") {
  # X,Y: physical desktop pixels of the click point.
  $n = [ML520]::ClickAt($X, $Y, $sw, $sh)
  Start-Sleep -Milliseconds $Hold
  Write-Output ("clickat ({0},{1}) sent={2} err={3}" -f $X, $Y, $n, [System.Runtime.InteropServices.Marshal]::GetLastWin32Error())
} elseif ($Action -eq "lmb") {
  [ML520]::Button(0x0002) | Out-Null
  Start-Sleep -Milliseconds $Hold
  [ML520]::Button(0x0004) | Out-Null
  Write-Output "lmb"
} elseif ($Action -eq "abspos") {
  # X,Y: physical desktop pixels. Move the pointer with no button (hover test).
  [ML520]::SetCursorPos($X, $Y) | Out-Null
  Start-Sleep -Milliseconds 120
  $c = New-Object ML520+POINT
  [ML520]::GetCursorPos([ref]$c) | Out-Null
  Write-Output ("abspos wanted=({0},{1}) now=({2},{3})" -f $X, $Y, $c.X, $c.Y)
} elseif ($Action -eq "move") {
  # Relative motion in Steps small moves DX, DY each, Gap ms apart. No ABSOLUTE flag.
  for ($i = 0; $i -lt $Steps; $i++) {
    $n = [ML520]::MoveRel($DX, $DY)
    Start-Sleep -Milliseconds $Gap
    if ($i -eq 0 -and $n -ne 1) { Write-Output ("move rejected n={0} err={1}" -f $n, [System.Runtime.InteropServices.Marshal]::GetLastWin32Error()) }
  }
  Write-Output ("move {0}x({1},{2}) gap={3}" -f $Steps, $DX, $DY, $Gap)
} elseif ($Action -eq "key") {
  $vks = @{ space=0x20; escape=0x1B; return=0x0D; v=0x56; w=0x57; a=0x41; s=0x53; d=0x44; e=0x45; q=0x51; f=0x46; r=0x52; c=0x43; x=0x58 }
  $vk = $vks[$Key]
  if ($null -eq $vk) { $vk = [Convert]::ToInt32($Key, 16) }
  [ML520]::Key([uint16]$vk, $true) | Out-Null
  Start-Sleep -Milliseconds $Hold
  [ML520]::Key([uint16]$vk, $false) | Out-Null
  Write-Output ("key {0} vk=0x{1:X}" -f $Key, $vk)
}
