# 412: pack guard for exported Starlight Hollow executables.
#
# Reads the embedded PCK (GDPC, format 4) in an exported EXE and compares its
# entry names with the known-clean listing `pack_allowlist.txt` beside this
# script (2,240 entries: the 2,200 from the clean sealed 11.73 pack plus the
# zone Puff atlases and allowlist rows added in pieces 454 and 456 to 2,216 and
# 2,228, and piece 460 to 2,240). It refuses any unexpected entry, any missing entry, and any entry
# matching a stray or QA path pattern:
#   - a nested `godot/` directory (res://godot/...)
#   - a `build/` folder anywhere (res://build/..., res://godot/build/...)
#   - a `qa/` or `screenshots/` folder, a `probe386` name, or a qa_40x/qa_41x
#     probe script
# The export preset excludes those folders too; this is the second lock: a
# build that packs anything outside the clean listing fails loudly instead of
# shipping.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/check_pack.ps1 -Exe <path>
#
# Exit 0 and `PACK OK ...` on a match; exit 2 and `REFUSED: ...` otherwise.
param(
    [Parameter(Mandatory = $true)][string]$Exe,
    [string]$AllowList = ""
)

$ErrorActionPreference = "Stop"
if (-not $AllowList) {
    $AllowList = Join-Path $PSScriptRoot "pack_allowlist.txt"
}
if (-not (Test-Path -LiteralPath $Exe)) {
    Write-Output "REFUSED: no EXE at $Exe"
    exit 2
}
if (-not (Test-Path -LiteralPath $AllowList)) {
    Write-Output "REFUSED: no pack allowlist at $AllowList"
    exit 2
}

$path = (Resolve-Path -LiteralPath $Exe).Path
$fs = [System.IO.File]::OpenRead($path)
try {
    $len = $fs.Length
    if ($len -lt 256) {
        Write-Output "REFUSED: $Exe is too small to hold an embedded PCK ($len bytes)"
        exit 2
    }
    # Godot 4 embeds the PCK with a 12-byte footer: u64 pck_size then "GDPC".
    $fs.Seek($len - 12, [System.IO.SeekOrigin]::Begin) | Out-Null
    $foot = New-Object byte[] 12
    $got = $fs.Read($foot, 0, 12)
    if ($got -ne 12 -or $foot[8] -ne 0x47 -or $foot[9] -ne 0x44 -or $foot[10] -ne 0x50 -or $foot[11] -ne 0x43) {
        Write-Output "REFUSED: no embedded PCK footer (u64 size + GDPC) in $Exe"
        exit 2
    }
    $pckSize = [BitConverter]::ToUInt64($foot, 0)
    $g = [long]($len - 12 - $pckSize)
    if ($g -lt 0 -or $pckSize -lt 128) {
        Write-Output "REFUSED: embedded PCK size $pckSize does not fit inside $Exe ($len bytes)"
        exit 2
    }
    $fs.Seek($g, [System.IO.SeekOrigin]::Begin) | Out-Null
    $head = New-Object byte[] 112
    $got = $fs.Read($head, 0, 112)
    if ($got -ne 112 -or $head[0] -ne 0x47 -or $head[1] -ne 0x44 -or $head[2] -ne 0x50 -or $head[3] -ne 0x43) {
        Write-Output "REFUSED: no GDPC pack header at offset $g in $Exe"
        exit 2
    }
    $fmt = [BitConverter]::ToUInt32($head, 4)
    $maj = [BitConverter]::ToUInt32($head, 8)
    $min = [BitConverter]::ToUInt32($head, 12)
    $pat = [BitConverter]::ToUInt32($head, 16)
    $flg = [BitConverter]::ToUInt32($head, 20)
    if ($fmt -ne 4 -or $maj -ne 4 -or $min -ne 7 -or $pat -ne 2 -or $flg -ne 2) {
        Write-Output "REFUSED: pack header format $fmt engine $maj.$min.$pat flags $flg is not the expected 4 / 4.7.2 / 2 format"
        exit 2
    }
    $dirRel = [BitConverter]::ToUInt64($head, 32)
    $dir = [long]($g + $dirRel)
    $dirLen = [long]($pckSize - $dirRel)
    if ($dirRel -lt 112 -or $dirLen -lt 4 -or $dirLen -gt 16MB -or ($dir + $dirLen) -gt $len) {
        Write-Output "REFUSED: pack directory offset $dirRel / length $dirLen is outside the pack"
        exit 2
    }
    $fs.Seek($dir, [System.IO.SeekOrigin]::Begin) | Out-Null
    $buf = New-Object byte[] $dirLen
    $read = 0
    while ($read -lt $dirLen) {
        $r = $fs.Read($buf, $read, [int]($dirLen - $read))
        if ($r -le 0) { break }
        $read += $r
    }
    if ($read -ne $dirLen) {
        Write-Output "REFUSED: pack directory is truncated ($read of $dirLen bytes)"
        exit 2
    }
} finally {
    $fs.Close()
}

$n = [BitConverter]::ToUInt32($buf, 0)
if ($n -le 0 -or $n -gt 200000) {
    Write-Output "REFUSED: pack directory reads entry count $n, which is not a valid pack"
    exit 2
}
$names = New-Object System.Collections.Generic.List[string]
$q = 4
for ($k = 0; $k -lt $n; $k++) {
    if (($q + 4) -gt $buf.Length) { Write-Output "REFUSED: pack directory is truncated at entry $k of $n"; exit 2 }
    $l = [BitConverter]::ToUInt32($buf, $q)
    if (($q + 4 + $l + 36) -gt $buf.Length) { Write-Output "REFUSED: pack directory is truncated at entry $k of $n"; exit 2 }
    $name = [System.Text.Encoding]::GetEncoding(28591).GetString($buf, $q + 4, $l).TrimEnd([char]0)
    $names.Add($name)
    $q += 4 + $l + 36
}

$allowed = New-Object System.Collections.Generic.HashSet[string]
foreach ($line in Get-Content -LiteralPath $AllowList) {
    $t = $line.Trim()
    if ($t) { [void]$allowed.Add($t) }
}
if ($allowed.Count -le 0) {
    Write-Output "REFUSED: the pack allowlist $AllowList is empty"
    exit 2
}

$seen = New-Object System.Collections.Generic.HashSet[string]
$unexpected = New-Object System.Collections.Generic.List[string]
$forbidden = New-Object System.Collections.Generic.List[string]
$forbiddenPattern = '(^|/)godot/|(^|/)build/|(^|/)qa/|(^|/)screenshots?/|probe386|qa_4(0[0-9]|1[0-9])'
foreach ($name in $names) {
    [void]$seen.Add($name)
    if (-not $allowed.Contains($name)) { $unexpected.Add($name) }
    if ($name -match $forbiddenPattern) { $forbidden.Add($name) }
}
$missing = @($allowed | Where-Object { -not $seen.Contains($_) } | Sort-Object)
$forbidden = @($forbidden | Sort-Object)

Write-Output ("pack  {0}`n      entries={1} allowlist={2} unexpected={3} missing={4} forbidden={5}" -f $Exe, $names.Count, $allowed.Count, $unexpected.Count, $missing.Count, $forbidden.Count)
if ($unexpected.Count -gt 0) {
    $sample = ($unexpected | Sort-Object | Select-Object -First 12) -join '; '
    Write-Output ("REFUSED: the packed PCK has {0} entry/entries outside the clean listing: {1}" -f $unexpected.Count, $sample)
}
if ($missing.Count -gt 0) {
    $sample = ($missing | Select-Object -First 12) -join '; '
    Write-Output ("REFUSED: the packed PCK is missing {0} clean-listing entry/entries: {1}" -f $missing.Count, $sample)
}
if ($forbidden.Count -gt 0) {
    $sample = ($forbidden | Select-Object -First 12) -join '; '
    Write-Output ("REFUSED: the packed PCK has {0} stray/QA entry/entries matching the forbidden path rule ({1}): {2}" -f $forbidden.Count, $forbiddenPattern, $sample)
}
if ($unexpected.Count -gt 0 -or $missing.Count -gt 0 -or $forbidden.Count -gt 0) {
    exit 2
}
Write-Output ("PACK OK  entries={0} allowlisted={1} unexpected=0 missing=0 forbidden=0" -f $names.Count, $allowed.Count)
exit 0
