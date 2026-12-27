# Zip a whole build folder (all files, recursive, forward-slash entries only).
#   powershell -NoProfile -ExecutionPolicy Bypass -File zip.ps1 -Folder <dir> -OutZip <zip>
param(
    [Parameter(Mandatory = $true)][string]$Folder,
    [Parameter(Mandatory = $true)][string]$OutZip
)
$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem

$folder = (Resolve-Path $Folder).Path
$names = New-Object System.Collections.Generic.List[string]
foreach ($f in (Get-ChildItem -LiteralPath $folder -Recurse -File | Sort-Object FullName)) {
    $rel = $f.FullName.Substring($folder.Length + 1).Replace('\', '/')
    $names.Add($rel)
}
if (Test-Path -LiteralPath $OutZip) { Remove-Item -LiteralPath $OutZip -Force }
$stream = [System.IO.File]::Open($OutZip, [System.IO.FileMode]::CreateNew)
$archive = New-Object System.IO.Compression.ZipArchive($stream, [System.IO.Compression.ZipArchiveMode]::Create)
try {
    foreach ($n in $names) {
        $source = Join-Path $folder ($n.Replace('/', '\'))
        [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
            $archive, $source, $n, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    }
}
finally {
    $archive.Dispose()
    $stream.Dispose()
}
Write-Output ("ZIP {0} entries={1} bytes={2}" -f $OutZip, $names.Count, (Get-Item -LiteralPath $OutZip).Length)
$names | ForEach-Object { Write-Output "  $_" }
