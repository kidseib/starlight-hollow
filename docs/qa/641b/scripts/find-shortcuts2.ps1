# Every .lnk under the user profile and Public whose target mentions StarlightHollow.
$ErrorActionPreference = "SilentlyContinue"
$shell = New-Object -ComObject WScript.Shell
foreach ($root in @($env:USERPROFILE, $env:PUBLIC)) {
  Get-ChildItem -LiteralPath $root -Recurse -Filter *.lnk -ErrorAction SilentlyContinue | ForEach-Object {
    try {
      $s = $shell.CreateShortcut($_.FullName)
      if ($s.TargetPath -match "Starlight" -or $s.Arguments -match "Starlight" -or $_.Name -match "Starlight") {
        Write-Output ("{0} -> {1} | workdir={2} | args={3}" -f $_.FullName, $s.TargetPath, $s.WorkingDirectory, $s.Arguments)
      }
    } catch { }
  }
}
