# Build the Windows x64 player for Starlight Hollow.
#
#   powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/build.ps1
#   ... -Godot C:\tools\Godot_v4.7.2-stable_win64_console.exe -Out build\windows
#   ... -Gate build/qa/332-suite -Out build/windows-11.63-final -Transcript build/qa/332-build.log
#
# 332: Assert-Gate now reads the `^PASS` lines in the gate folder's logs and
# requires them to equal `pass-lines=` in suite-summary.txt, not just to count
# the files. `-Transcript` keeps the build console output (GATE OK, export,
# credits, SHA256SUMS) for the seal's logs/build.log.
#
# 643: Assert-Gate also checks the log names, not only their count. The gate
# folder's `*.log` names must be exactly the entries of run_suite.sh: a renamed
# or foreign log refuses even when the count and the pass lines agree.
#
# Uses the Godot binary on PATH, $env:GODOT, or the repository-local portable
# toolchain in .toolchain/. The export preset ("Windows Desktop") keeps the
# resource pack embedded so the executable is self-contained, and writes mutable
# data beside it in data/ at runtime.
param(
    [string]$Godot = "",
    [string]$Out = "build/windows",
    [string]$Gate = "",
    [string]$Transcript = "",
    [switch]$Console
)

# 313: the build order is enforced here, at the front of the export, because in
# 309 the gate ran on `e3999dd` and the build was packed from `a2f4b25`, one
# commit later, and nothing in the tool refused it. `docs/BUILD-CHECKLIST.md`
# said the words; this function makes them a refusal.
#
# The export now needs the gate run's own folder. It refuses — non-zero exit, one
# clear REFUSED line, no output folder written — unless that folder's
# `suite-summary.txt`, written by the runner itself, reads `exit=0`,
# `fail-lines=0`, `tree=clean`, and names the gate commit: HEAD itself, or the
# 641b stamp commit on top of it whose only diff is godot/VERSION plus
# godot/project.godot. Nothing else about the pipeline is touched.
#
# 315 added three checks the 314 audit asked for: `entries=` must equal the number
# of `*.log` files in the folder, the folder must hold a `version_stamp.log` that
# reads 0 failure(s), and `git status --porcelain -- godot/` must be empty at
# export time. See `docs/qa/315-guard-holes.md`.
function Assert-Gate([string]$GatePath, [string]$ProjectRoot) {
    $repo = Split-Path $ProjectRoot -Parent
    if (-not $GatePath) {
        Write-Output "REFUSED: no -Gate folder given. Name the gate run that covers this commit, e.g. -Gate build/qa/313-suite (see docs/BUILD-CHECKLIST.md)."
        exit 2
    }
    $gateDir = if ([System.IO.Path]::IsPathRooted($GatePath)) { $GatePath } else { Join-Path $ProjectRoot $GatePath }
    $summary = Join-Path $gateDir "suite-summary.txt"
    if (-not (Test-Path -LiteralPath $summary)) {
        Write-Output "REFUSED: no suite-summary.txt in $gateDir. A gate folder is the runner's own -Out folder; without it there is no proof the suite saw this tree."
        exit 2
    }
    $head = (& git -C $repo rev-parse HEAD).Trim()
    $field = @{}
    foreach ($line in Get-Content -LiteralPath $summary) {
        if ($line -match '^([A-Za-z][A-Za-z0-9-]*)=(.*)$') { $field[$Matches[1]] = $Matches[2].Trim() }
    }
    $gateCommit = [string]$field['commit']
    Write-Output ("gate  {0}`n      commit={1} exit={2} fail-lines={3} tree={4}`n      head={5}" -f $summary, $gateCommit, $field['exit'], $field['fail-lines'], $field['tree'], $head)
    if ([string]$field['exit'] -ne '0') {
        Write-Output ("REFUSED: the gate exited {0}, not 0. A red gate is never packed." -f $field['exit'])
        exit 2
    }
    if ([string]$field['fail-lines'] -ne '0') {
        Write-Output ("REFUSED: the gate log holds {0} FAIL line(s). A red gate is never packed." -f $field['fail-lines'])
        exit 2
    }
    if ([string]$field['tree'] -ne 'clean') {
        Write-Output ("REFUSED: the gate ran on tree={0}, not clean, so the commit it names is not the tree it tested." -f $field['tree'])
        exit 2
    }
    if ($gateCommit -notmatch '^[0-9a-f]{7,40}$') {
        Write-Output ("REFUSED: the gate summary's commit= reads '{0}', which is not a commit id." -f $gateCommit)
        exit 2
    }
    # 315: three holes the 314 audit found, all in the same family - the guard
    # weighed text and never weighed the tree.
    #
    # (1) entries= was never compared with the folder. A summary typed by hand,
    # naming HEAD with entries=0 and no logs beside it, printed GATE OK. The
    # runner writes one *.log per entry, so entries= must equal that count.
    # 332: the same check now reads the pass lines in those logs. `pass-lines=`
    # must equal the real count of `^PASS` lines across the gate folder's
    # `*.log` files and must be greater than zero, so a full forged folder with a
    # made-up pass-lines number refuses instead of passing on file count alone.
    # (2) The folder was never required to hold the version test's own log, so a
    # gate that never ran version_stamp still passed. It must be present and read
    # 0 failure(s).
    # (3) tree=clean is a string the runner wrote at gate time. The working tree
    # was never re-read, so an uncommitted edit made after the gate - in any file
    # but godot/VERSION - would still be packed. That is the 309 mistake one step
    # further along, so the tree is read here, at export time.
    #
    # These run before the version and commit rules on purpose: a cutter who hits
    # one of them needs its own line, not the commit line.
    $gateLogs = @(Get-ChildItem -LiteralPath $gateDir -Filter "*.log" -File)
    $logCount = $gateLogs.Count
    if ([string]$field['entries'] -ne [string]$logCount) {
        Write-Output ("REFUSED: the gate summary says entries={0} but the folder holds {1} *.log file(s). A gate folder is the runner's own -Out folder; a summary with no logs behind it is not a gate." -f $field['entries'], $logCount)
        exit 2
    }
    # 643: the count is not the claim. A folder holding any 125 *.log files with
    # enough ^PASS lines passed before, even with logs renamed or never written
    # by the suite. The runner writes one <entry>.log per entry in run_suite.sh,
    # so the gate folder's log names must be exactly the suite's entry names:
    # none missing (a full run, not a -Fast one) and none the suite does not name.
    $suitePath = Join-Path $ProjectRoot "tools/qa/run_suite.sh"
    $suiteNames = @()
    if (Test-Path -LiteralPath $suitePath) {
        foreach ($suiteLine in Get-Content -LiteralPath $suitePath) {
            if ($suiteLine -match '^\s*"([^"|]+)\|([^|]*)\|([^"]+)"') { $suiteNames += $Matches[1] }
        }
    }
    $suiteNames = @($suiteNames | Sort-Object -Unique)
    if ($suiteNames.Count -eq 0) {
        Write-Output ("REFUSED: cannot read the entry names from {0}; the gate cannot prove which logs it must hold." -f $suitePath)
        exit 2
    }
    $logNames = @($gateLogs | ForEach-Object { $_.BaseName } | Sort-Object -Unique)
    $missingLogs = @($suiteNames | Where-Object { $logNames -notcontains $_ })
    $extraLogs = @($logNames | Where-Object { $suiteNames -notcontains $_ })
    if ($missingLogs.Count -gt 0 -or $extraLogs.Count -gt 0) {
        $missText = if ($missingLogs.Count -gt 0) { (($missingLogs | Select-Object -First 5) -join ', ') } else { 'none' }
        $extraText = if ($extraLogs.Count -gt 0) { (($extraLogs | Select-Object -First 5) -join ', ') } else { 'none' }
        Write-Output ("REFUSED: the gate folder's logs are not the suite's entries: {0} of {1} entries of run_suite.sh have no log (missing: {2}); {3} log(s) name no suite entry (not in run_suite.sh: {4}). A gate folder is the runner's own full -Out folder." -f $missingLogs.Count, $suiteNames.Count, $missText, $extraLogs.Count, $extraText)
        exit 2
    }
    $actualPass = 0
    foreach ($gateLog in $gateLogs) {
        $actualPass += @(Select-String -Path $gateLog.FullName -Pattern '^PASS' -List:$false).Count
    }
    if ([string]$field['pass-lines'] -ne [string]$actualPass -or $actualPass -le 0) {
        Write-Output ("REFUSED: the gate summary says pass-lines={0} but the folder's {1} *.log file(s) hold {2} ^PASS line(s). The guard reads the pass lines, not only the log count." -f $field['pass-lines'], $logCount, $actualPass)
        exit 2
    }
    $versionLog = Join-Path $gateDir "version_stamp.log"
    if (-not (Test-Path -LiteralPath $versionLog)) {
        Write-Output ("REFUSED: no version_stamp.log in {0}. The gate must have run the version test, or this build does not prove which version it carries." -f $gateDir)
        exit 2
    }
    $stampFails = @(Select-String -Path $versionLog -Pattern '^FAIL').Count
    $stampLine = (Select-String -Path $versionLog -Pattern 'Version stamp smoke: (\d+) failure\(s\)' | Select-Object -Last 1)
    if ($stampFails -ne 0 -or -not $stampLine -or $stampLine.Matches[0].Groups[1].Value -ne '0') {
        $stampRead = if ($stampLine) { $stampLine.Line.Trim() } else { 'no summary line' }
        Write-Output ("REFUSED: {0} does not read a clean version test (FAIL lines={1}, summary='{2}'). A gate must show version_stamp at 0 failure(s)." -f $versionLog, $stampFails, $stampRead)
        exit 2
    }
    $dirty = @(& git -C $repo status --porcelain -- godot/)
    if ($dirty.Count -gt 0) {
        $sample = ($dirty | Select-Object -First 3) -join '; '
        Write-Output ("REFUSED: godot/ has {0} uncommitted change(s) no gate saw ({1}). The tree the export would pack is not the tree the gate tested, so commit or revert them and gate that commit." -f $dirty.Count, $sample)
        exit 2
    }
    # 641b: the stamp rule. A build stamps its version in a commit of its own
    # after the gate: godot/VERSION and godot/project.godot (config/version).
    # That stamp commit is accepted only when it sits on top of the gate commit
    # (the gate commit is an ancestor of HEAD) and the whole diff from the gate
    # commit to HEAD names exactly those two files. Every other difference still
    # refuses, and a tree that does not match still refuses. The gate's
    # version_stamp test ran on the pre-stamp version; the stamp changes only
    # the two version strings, and the export and the boots read the version
    # back from the EXE. GATE OK now prints gate=<hash> stamp=<hash>.
    $stamp = $head
    if ($gateCommit -ne $head) {
        & git -C $repo merge-base --is-ancestor $gateCommit $head
        if ($LASTEXITCODE -ne 0) {
            Write-Output ("REFUSED: the gate ran on {0} but HEAD is {1}, and {0} is not an ancestor of HEAD. Export from the commit the gate saw, or gate this one." -f $gateCommit, $head)
            exit 2
        }
        $diffNames = @(& git -C $repo diff --name-only "$gateCommit..$head")
        $stampFiles = @('godot/VERSION', 'godot/project.godot')
        $extra = @($diffNames | Where-Object { $stampFiles -notcontains $_ })
        if ($extra.Count -gt 0 -or $diffNames.Count -eq 0) {
            $sample = ($extra | Select-Object -First 3) -join ', '
            $other = if ($sample) { $sample } else { 'none (empty diff)' }
            Write-Output ("REFUSED: the gate ran on {0} but HEAD is {1}, and the diff between them is not a version stamp only (godot/VERSION + godot/project.godot). Other changed file(s): {2}. Commit only the stamp on top of the gate commit, or gate this commit." -f $gateCommit, $head, $other)
            exit 2
        }
    }
    Write-Output ("GATE OK gate={0} stamp={1} entries={2} pass-lines={3} fail-lines=0 exit=0 tree=clean" -f $gateCommit, $stamp, $field['entries'], $field['pass-lines'])
}

$ErrorActionPreference = "Stop"
$root = (Resolve-Path (Join-Path $PSScriptRoot "../../..")).Path
$transcriptStarted = $false
Push-Location $root
try {
    if ($Transcript) {
        Start-Transcript -Path $Transcript -Force | Out-Null
        $transcriptStarted = $true
    }
    Assert-Gate $Gate $root
    if (-not $Godot) {
        if ($env:GODOT) { $Godot = $env:GODOT }
        elseif (Get-Command godot -ErrorAction SilentlyContinue) { $Godot = (Get-Command godot).Source }
        else {
            $suffix = if ($Console) { "console.exe" } else { ".exe" }
            $portable = Join-Path (Join-Path $root "../.toolchain") ("Godot_v4.7.2-stable_win64" + $suffix)
            if (Test-Path $portable) { $Godot = (Resolve-Path $portable).Path }
        }
    }
    if (-not $Godot -or -not (Test-Path $Godot)) {
        throw "Godot editor binary not found. Pass -Godot <path> or set GODOT."
    }
    $templates = Join-Path $env:APPDATA "Godot/export_templates/4.7.2.stable/windows_release_x86_64.exe"
    if (-not (Test-Path $templates)) {
        throw "Windows export templates are missing. Install 4.7.2.stable templates into $env:APPDATA\Godot\export_templates."
    }

    New-Item -ItemType Directory -Force $Out | Out-Null
    $outDir = (Resolve-Path $Out).Path
    $target = Join-Path $outDir "StarlightHollow.exe"
    # Godot can return from --export-release before the final rename lands on
    # disk (observed on Windows: the .exe appears seconds after the process
    # exits). Export to a unique staging name, wait for a stable file, then
    # move it into place. This also keeps a previous good build untouched if
    # the exporter fails.
    $staging = Join-Path $outDir ("StarlightHollow.export-{0}.exe" -f $PID)
    Remove-Item -Force -ErrorAction SilentlyContinue $staging
    Remove-Item -Force -ErrorAction SilentlyContinue "$staging.tmp"
    Write-Output "Exporting $staging"

    # Import first: a fresh checkout has no .godot/imported and every script call
    # fails until the resources exist. Do not let a failed import fall through
    # to an export that happens to reuse stale imported resources.
    & $Godot --headless --path $root --import | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Import failed with exit code $LASTEXITCODE" }
    & $Godot --headless --path $root --export-release "Windows Desktop" $staging
    if ($LASTEXITCODE -ne 0) { throw "Export failed with exit code $LASTEXITCODE" }
    # Wait for the exporter's deferred rename. Require the same size twice so a
    # partially written file is never accepted as the build.
    $deadline = (Get-Date).AddSeconds(120)
    $lastSize = -1
    $stable = 0
    while ((Get-Date) -lt $deadline) {
        if (Test-Path $staging) {
            $size = (Get-Item $staging).Length
            if ($size -gt 1MB -and $size -eq $lastSize) {
                $stable++
                if ($stable -ge 2) { break }
            } else {
                $stable = 0
            }
            $lastSize = $size
        }
        Start-Sleep -Milliseconds 500
    }
    if (-not (Test-Path $staging) -or (Get-Item $staging).Length -lt 1MB) {
        throw "Export did not produce a stable staged executable: $staging"
    }
    # 412: the exported pack must match the clean listing `pack_allowlist.txt`
    # beside this script. A stray nested tree (res://godot/build/... in 410) is
    # excluded by the export preset; this second lock reads the embedded PCK in
    # the staged EXE and refuses any entry outside the listing, any missing
    # entry, or any stray/QA path before the EXE can move into place.
    $packCheck = Join-Path $PSScriptRoot "check_pack.ps1"
    $packAllow = Join-Path $PSScriptRoot "pack_allowlist.txt"
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $packCheck -Exe $staging -AllowList $packAllow
    if ($LASTEXITCODE -ne 0) {
        Remove-Item -Force -ErrorAction SilentlyContinue $staging
        throw "Pack guard refused $staging (exit $LASTEXITCODE): the packed PCK has entries outside the clean listing or a stray/QA path."
    }
    Move-Item -Force $staging $target
    if (-not (Test-Path $target)) { throw "Export finished but $target is missing" }

    $size = (Get-Item $target).Length
    $version = (Get-Content (Join-Path $root "VERSION") -Raw).Trim()
    $stamp = "{0}`n{1}`n{2} bytes`n{3} UTC`n" -f $version, (Split-Path $target -Leaf), $size, (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd HH:mm")
    Set-Content -Path (Join-Path $outDir "BUILD.txt") -Value $stamp -NoNewline
    Write-Output ("Built {0} ({1:N0} bytes) {2}" -f $target, $size, $version)

    # 321: credits and licence texts ship beside the exe as plain readable files,
    # not only inside the packed resources, and SHA256SUMS covers them. A player
    # who never opens the repository can read who made what and under what
    # licence. The texts are copied verbatim; nothing in them is rewritten.
    #   ASSET_CREDITS.md     <- docs/ASSET_CREDITS.md (the repository's full credits)
    #   RUNTIME_CREDITS.md   <- ASSET_CREDITS.md in godot/ (the runtime asset credits
    #                           the first file points to at its top)
    #   licenses/            <- godot/licenses/ (the Apache-2.0 text included)
    $repoRoot = Split-Path $root -Parent
    $credits = Join-Path $repoRoot "docs/ASSET_CREDITS.md"
    if (-not (Test-Path -LiteralPath $credits)) { throw "Credits file missing: $credits" }
    Copy-Item -LiteralPath $credits -Destination (Join-Path $outDir "ASSET_CREDITS.md") -Force
    $runtimeCredits = Join-Path $root "ASSET_CREDITS.md"
    if (-not (Test-Path -LiteralPath $runtimeCredits)) { throw "Runtime credits file missing: $runtimeCredits" }
    Copy-Item -LiteralPath $runtimeCredits -Destination (Join-Path $outDir "RUNTIME_CREDITS.md") -Force
    $licSrc = Join-Path $root "licenses"
    if (-not (Test-Path -LiteralPath $licSrc)) { throw "Licence folder missing: $licSrc" }
    $licDst = Join-Path $outDir "licenses"
    New-Item -ItemType Directory -Force $licDst | Out-Null
    $licCount = 0
    foreach ($lic in Get-ChildItem -LiteralPath $licSrc -File) {
        Copy-Item -LiteralPath $lic.FullName -Destination (Join-Path $licDst $lic.Name) -Force
        $licCount++
    }
    if ($licCount -lt 1) { throw "No licence texts in $licSrc" }
    Write-Output ("Credits: ASSET_CREDITS.md ({0:N0} bytes), RUNTIME_CREDITS.md ({1:N0} bytes), licenses/ ({2} file(s))" -f (Get-Item (Join-Path $outDir "ASSET_CREDITS.md")).Length, (Get-Item (Join-Path $outDir "RUNTIME_CREDITS.md")).Length, $licCount)

    # SHA256SUMS over every shipped file except itself: plain relative paths with
    # forward slashes, one "<lowercase sha256> *<path>" line each, LF line endings,
    # so `sha256sum -c` reads it on any platform. Each hash is read back from the
    # written list and checked against the file on disk before the build returns.
    $sumPath = Join-Path $outDir "SHA256SUMS"
    $files = @(Get-ChildItem -LiteralPath $outDir -Recurse -File | Where-Object { $_.FullName -ne $sumPath })
    $rows = @()
    foreach ($file in $files) {
        $rel = $file.FullName.Substring($outDir.Length + 1).Replace('\', '/')
        $hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash.ToLower()
        $rows += [pscustomobject]@{ Path = $rel; Hash = $hash }
    }
    $rows = @($rows | Sort-Object -Property @{ Expression = { $_.Path } })
    $lines = @($rows | ForEach-Object { "{0} *{1}" -f $_.Hash, $_.Path })
    [System.IO.File]::WriteAllText($sumPath, (($lines -join "`n") + "`n"), [System.Text.Encoding]::ASCII)
    $read = @(Get-Content -LiteralPath $sumPath | Where-Object { $_ -match '^[0-9a-f]{64} \*' })
    if ($read.Count -ne $rows.Count) { throw "SHA256SUMS lists $($read.Count) file(s), expected $($rows.Count)" }
    foreach ($row in $rows) {
        $now = (Get-FileHash -LiteralPath (Join-Path $outDir $row.Path) -Algorithm SHA256).Hash.ToLower()
        if ($now -ne $row.Hash) { throw "SHA256SUMS mismatch for $($row.Path)" }
    }
    Write-Output ("SHA256SUMS {0} line(s), all verified: {1}" -f $rows.Count, (($rows | ForEach-Object { $_.Path }) -join ', '))
}
finally {
    if ($transcriptStarted) {
        try { Stop-Transcript | Out-Null } catch { }
    }
    Pop-Location
}
