# List every .lnk shortcut in the user's Desktop, Public Desktop, Start Menu,
# Quick Launch and TaskBar pinned folders with its target, so the Star Tree
# build turn can confirm which one the son launches.
$ErrorActionPreference = "Continue"
$dirs = @(
  (Join-Path $env:USERPROFILE "Desktop"),
  (Join-Path $env:PUBLIC "Desktop"),
  (Join-Path $env:APPDATA "Microsoft\Windows\Start Menu"),
  (Join-Path $env:ProgramData "Microsoft\Windows\Start Menu"),
  (Join-Path $env:APPDATA "Microsoft\Internet Explorer\Quick Launch"),
  (Join-Path $env:APPDATA "Microsoft\Windows\Recent")
)
$shell = New-Object -ComObject WScript.Shell
foreach ($d in $dirs) {
  if (-not (Test-Path -LiteralPath $d)) { continue }
  Get-ChildItem -LiteralPath $d -Recurse -Filter *.lnk -ErrorAction SilentlyContinue | ForEach-Object {
    try {
      $s = $shell.CreateShortcut($_.FullName)
      Write-Output ("{0} -> {1} | workdir={2} | args={3}" -f $_.FullName, $s.TargetPath, $s.WorkingDirectory, $s.Arguments)
    } catch {
      Write-Output ("{0} -> (unreadable)" -f $_.FullName)
    }
  }
}
