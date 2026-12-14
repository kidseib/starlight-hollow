# Piece 296: is a file really inside a packed Godot EXE?
#
# The record's method counts the path string in the binary. This script does
# more: it locates the pack footer, finds the index entry for a path, reads the
# entry's own size and MD5, and compares them with a file on disk. If the entry's
# MD5 equals the file's MD5, the file's bytes are in the pack, not just its name.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa_296_entry.ps1 `
#       -Exe <exe> -Path licenses/Apache-2.0.txt -File <file>
param(
    [Parameter(Mandatory = $true)][string]$Exe,
    [Parameter(Mandatory = $true)][string]$Path,
    [string]$File = ""
)
$ErrorActionPreference = "Stop"
$exeFull = (Resolve-Path $Exe).Path
$bytes = [System.IO.File]::ReadAllBytes($exeFull)
$len = $bytes.Length

$magic = [Text.Encoding]::ASCII.GetString($bytes, $len - 4, 4)
$packLen = [int]([BitConverter]::ToUInt64($bytes, $len - 12))
$packStart = $len - 12 - $packLen
$headMagic = [Text.Encoding]::ASCII.GetString($bytes, $packStart, 4)
Write-Output ("PACK exe={0} bytes={1} footer={2} pack_start={3} header={4}" -f `
    (Split-Path $exeFull -Leaf), $len, $magic, $packStart, $headMagic)

# The index sits inside the pack; take the last occurrence of the path bytes.
$needle = [Text.Encoding]::UTF8.GetBytes($Path)
$hit = -1
for ($i = $len - $needle.Length; $i -ge $packStart; $i--) {
    if ($bytes[$i] -eq $needle[0]) {
        $ok = $true
        for ($j = 1; $j -lt $needle.Length; $j++) {
            if ($bytes[$i + $j] -ne $needle[$j]) { $ok = $false; break }
        }
        if ($ok) { $hit = $i; break }
    }
}
if ($hit -lt 0) {
    Write-Output ("ENTRY path='{0}' IN_PACK=NO (no occurrence between {1} and {2})" -f $Path, $packStart, $len)
    exit 2
}
$plen = [BitConverter]::ToUInt32($bytes, $hit - 4) -band 0x7FFFFFFF
$o = $hit + $plen
$o += (4 - ($plen % 4)) % 4
$off = [BitConverter]::ToUInt64($bytes, $o); $o += 8
$size = [BitConverter]::ToUInt64($bytes, $o); $o += 8
$md5 = [BitConverter]::ToString($bytes, $o, 16).Replace("-", "").ToLower()
Write-Output ("ENTRY path='{0}' path_len={1} at={2} offset={3} size={4} md5={5}" -f $Path, $plen, $hit, $off, $size, $md5)

if ($File) {
    $f = (Resolve-Path $File).Path
    $fmd5 = (Get-FileHash -Path $f -Algorithm MD5).Hash.ToLower()
    $fsize = (Get-Item $f).Length
    $same = ($fmd5 -eq $md5) -and ([int64]$fsize -eq [int64]$size)
    Write-Output ("COMPARE file={0} bytes={1} md5={2} size_equal={3} md5_equal={4}" -f `
        (Split-Path $f -Leaf), $fsize, $fmd5, ([int64]$fsize -eq [int64]$size), ($fmd5 -eq $md5))
    if ($same) { Write-Output ("VERDICT path='{0}' BYTES_IN_PACK=YES" -f $Path) }
    else { Write-Output ("VERDICT path='{0}' BYTES_IN_PACK=NO" -f $Path) }
}
