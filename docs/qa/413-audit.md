# 413 — full independent audit of piece 412 (stray-tree export trap fix)

**Verdict: PASS WITH CORRECTIONS.** Every number, hash, file and behaviour
claimed in `docs/qa/412-stray-export-trap.md` was re-measured from the files
and matches. No numeric or behavioural claim is false. Four docs-only
corrections were applied to the 412 record (§8): a note about an earlier
failed old-preset export attempt in its log, and three scope/limit notes the
"what it cannot catch" list omitted (a synthetic names-only PCK passes, the
directory tail is not checked, the engine header version is hard-coded, and
the GitHub workflow exports directly without running the guard). This audit
also ran the full gate and a real `build.ps1 -Gate build/qa/413` export on
clean HEAD `c690cb5`: suite PASSED (76 entries / 3,461 PASS / 0 FAIL), guard
`PACK OK` 2,200 entries, and the EXE is byte-identical to the sealed 11.73 EXE
(sha256 `45586650…`), closing the two gaps 412 listed as not run.

Audit only: no runtime, test, probe, smoke, version, export preset, build
script, guard, allowlist, seal or zip file changed. Own logs and tools are in
the gitignored `godot/build/qa/413-audit/`, gate `build/qa/413/`, build output
`build/qa/413-work/`.

## 1. Scope and history `5e23830..HEAD`

- Start/end HEAD = `origin/godot-development` =
  `c690cb5b111030de19732cdafd69a4b210b49c56`, tree clean, version
  `godot-alpha.11.73`.
- `git log --oneline 5e23830..HEAD` has exactly **2 commits**:

| commit | time (PST, UTC−8) | change |
| --- | --- | --- |
| `80afa0cf725d84d9a00bc805754c5b369db0304f` | 18 Dec 10:22:40 | `412: exclude nested stray trees from the export and guard the packed PCK` — 6 files, **2,372+/2−**: `.gitignore` 3+, `godot/.gitignore` 2+, `godot/export_presets.cfg` 2/2, `godot/tools/qa/windows/build.ps1` 12+, new `godot/tools/qa/windows/check_pack.ps1` 153+, new `godot/tools/qa/windows/pack_allowlist.txt` 2,200+ |
| `c690cb5b111030de19732cdafd69a4b210b49c56` | 18 Dec 10:23:52 | `412: record the stray-tree export trap fix, guard and proofs` — docs only: `HANDOFF.md` 2+, `MISSION_STATE.md` 3+/1−, new `docs/qa/412-stray-export-trap.md` 239+ (244+/1−) |

- No game, art, runtime, test, probe or smoke file changed; `godot/VERSION`
  and `godot/project.godot` are unchanged from `5e23830`; `git diff
  80afa0c..c690cb5 -- godot/` is empty; 0 seal or zip paths are tracked
  (`git ls-files`), and `git status --porcelain` is empty.
- File hashes on HEAD: `check_pack.ps1`
  `b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`,
  `build.ps1`
  `29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`,
  `pack_allowlist.txt`
  `7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`
  (all equal to the record).

## 2. Preset and ignore rules read

`godot/export_presets.cfg` diff: both `[preset.0]` (Windows Desktop) and
`[preset.1]` (Android) change only `exclude_filter`, from
`tests/*,docs/*,tools/*,releases/*,build/*` to
`tests/*,docs/*,tools/*,releases/*,build/*,godot/*,*/godot/*,*/build/*`.
`export_filter="all_resources"`, `include_filter` and the embedded-PCK
options are unchanged. The three new patterns are `*` wildcard patterns used
by Godot's export filter; the live exports in §5 show `godot/*` drops
`res://godot/...` and `*/build/*` drops a nested build tree.

Does any legitimate resource get dropped?

- 2,200-entry allowlist: **0** names match `^godot/`, `/godot/` or `/build/`.
- Tracked `godot/` tree (paths relative to `godot/`): **0** tracked files
  match `^godot/`, `/godot/` or `/build/`. There are no tracked files under
  `godot/tools/build` either; the only nested `build` directories on disk are
  untracked ignored QA output (`godot/build/qa/...`, `godot/tools/build/qa/280`)
  and `godot/tools/build` is already under the old `tools/*` exclude.
- Live proof: with a 66-file nested `godot/godot/build` tree on disk, the new
  preset exported exactly the 2,200 clean names (0 added, 0 missing, §5), and
  the real-repo clean build is byte-identical to the sealed 11.73 EXE.
- Conclusion: no legitimate resource is now excluded. `*/build/*` would drop
  any folder named `build` at any depth if one ever existed with game
  content; today none does and the allowlist/guard would make such an
  addition fail loudly in the pack check.

Ignore rules:

- Root `.gitignore` adds a comment and `godot/godot/`; `godot/.gitignore` adds
  a comment and the anchored `/godot/`. Existing `build/` and
  `godot/build/qa/` stay.
- Own `git check-ignore -v`: `godot/godot/foo.gd` and
  `godot/godot/build/qa/x/foo.png` → `godot/.gitignore:4:/godot/`;
  `godot/build/qa/foo.png` still → `godot/.gitignore:2:build/`;
  `godot/world/godot/foo.gd` is not ignored.
- `git ls-files -i -c --exclude-standard` lists the same 8 pre-existing
  tracked-but-ignored files (`godot/build/qa/343/*` matched by the old
  `godot/build/qa/` rule, `godot/docs/qa/alpha85/*.png.import` matched by the
  old `godot/docs/qa/**/*.import` rule); 412's diff adds only ignore lines,
  so no tracked file was newly hidden. The ignore rules hide the stray tree
  from `git status`/Assert-Gate by design; the preset + pack guard are the
  protection, not the ignore rules.

## 3. `check_pack.ps1` read line by line

153 lines; a real embedded-PCK parser, not a zip reader and not a summary
check.

1. Refuses (exit 2) a missing EXE, a missing allowlist, a file < 256 bytes,
   a file whose last 12 bytes are not `u64 pck_size + "GDPC"`, a
   `pck_size < 128` or one that does not fit the file, a missing `GDPC` header
   at `len-12-pck_size`, a header other than format 4 / engine 4.7.2 / flags 2,
   a directory offset < 112 or length outside 4..16 MB or past EOF, a
   truncated directory, an entry count outside 1..200,000, and any entry
   record that runs past the directory buffer.
2. It reads only the directory entry names (Latin-1, trailing NULs trimmed,
   36-byte record skipped).
3. The allowlist is read from `-AllowList` or `pack_allowlist.txt` beside the
   script; each line is `Trim()`ed, non-empty lines go into a
   `HashSet[string]` (ordinal, case-sensitive); an empty allowlist is refused.
4. Three independent refusals: unexpected entries (in pack, not allowlist),
   missing entries (in allowlist, not pack), and any name matching the regex
   `(^|/)godot/|(^|/)build/|(^|/)qa/|(^|/)screenshots?/|probe386|qa_4(0[0-9]|1[0-9])`
   compared with `-match` (case-insensitive). 0 allowlist names match this
   regex (checked with PowerShell); sample checks confirm `qa/…`,
   `screenshot/…`, `screenshots/…`, `GODOT/…`, `qa_400..419` match and
   `qa_420` does not.
5. Prints `entries= allowlist= unexpected= missing= forbidden=` and
   `PACK OK …`, exit 0; otherwise one `REFUSED: …` line per failing class,
   exit 2.

Allowlist facts: 2,200 lines, LF in the committed blob (sha256
`7595d5f0…`), sorted, unique; `diff` against 411's clean `names-11.73.txt`
is empty; 22 `world/qa_*` entries = 11 `.gd.remap` + 11 `.gdc`; 0 `godot/`,
`build/`, probe or screenshot names.

Own guard runs (`413-audit/` logs):

| input | result | exit |
| --- | --- | ---: |
| sealed 11.73 EXE | `entries=2200 allowlist=2200 unexpected=0 missing=0 forbidden=0` PACK OK | 0 |
| 412 clean real-repo export / 412 `new/new-stray.exe` / own scratch new-preset | PACK OK 2,200 | 0 |
| archived 410 first export; 412 `old/old-stray.exe`; own scratch old-preset | 2,264 entries, `unexpected=64 missing=0 forbidden=32`, REFUSED | 2 |
| allowlist + fake line `world/fake_412_missing.gdc` | `allowlist=2201 missing=1`, REFUSED | 2 |
| allowlist minus last line (`world/zap_target.gdc`) | `allowlist=2199 unexpected=1`, REFUSED | 2 |
| allowlist one line upper-cased | `unexpected=1 missing=1`, REFUSED | 2 |
| missing allowlist / empty allowlist / missing EXE | REFUSED | 2 |
| truncated EXE (1 MB), random 500 B, 300 KB zeros | `no embedded PCK footer`, REFUSED | 2 |
| footer `pck_size` − 1000 (`forged-pcksize.exe`, deleted after hashing) | REFUSED: no GDPC header at offset … | 2 |
| header flags changed to 3 (`forged-badflags.exe`, deleted after hashing) | REFUSED: format 4 engine 4.7.2 flags 3 … | 2 |
| **forged 235,373 B EXE with a synthetic PCK of the 2,200 allowlisted names, zero data** (`forged-fake-pck.exe`, sha256 `0bb58ea625b857bb07add4e93a0e8686f485f9d9c327a651983f1f48d33b0a50`, kept) | **PACK OK 2,200** | **0** |
| **real sealed EXE with one data byte flipped at `g+112+1000`** (`forged-content.exe`, sha256 `e573def8…`, deleted after hashing) | **PACK OK 2,200** | **0** |

All unforeseen inputs tested are refused with exit 2 while allowlist/parse
problems are refused before passing; the two bold rows are the real limit.

Stated limits (plainly):

- **Names only.** Entry data offsets, sizes, content and stored MD5s are not
  read or checked. Any EXE with a parseable PCK whose entry names equal the
  allowlist passes, including a hand-built synthetic PCK and an EXE with
  corrupted data bytes. Authenticity and content integrity come from the
  Godot export plus `SHA256SUMS`/seal, not from this guard.
- The directory tail is not checked: after the last entry the parser ignores
  any leftover bytes inside the directory region (own scratch rogue export
  showed 4 trailing directory bytes; the real clean export showed 0).
- The allowlist is a file in the repo and can be edited; adding a rogue
  root-level name to the allowlist would pass (the forbidden regex would
  still catch nested `godot/`, `build/`, `qa/`, `screenshots?/`, `probe386`
  and `qa_40x/41x`).
- Header format 4, engine 4.7.2 and flags 2 are hard-coded: a future Godot
  upgrade must update `check_pack.ps1` as well as the allowlist.
- It does not remove `.godot/imported` cache entries or `.png.import`
  sidecars from disk; it only keeps them out of the pack (and the preset
  excludes their source paths).
- It was exercised on the Windows EXE only; the Android preset was changed
  identically but no Android export/guard run exists.
- It does not boot the EXE or playtest.

## 4. `build.ps1` diff, placement and exit code

- The only diff is +12 lines after the staged EXE's stable-size wait and
  before `Move-Item`: set `$packCheck`/`$packAllow` beside the script, run
  `& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $packCheck -Exe
  $staging -AllowList $packAllow`; if `$LASTEXITCODE -ne 0`, run
  `Remove-Item -Force -ErrorAction SilentlyContinue $staging` and `throw
  "Pack guard refused …"`.
- `Move-Item -Force $staging $target`, `BUILD.txt`, credits and `SHA256SUMS`
  all run after the guard, so a refusal leaves no final EXE and no
  `BUILD.txt` in the output folder (only the empty folder if it was created
  before export).
- `Assert-Gate` is untouched (diff is 12 added lines later in the export
  block); PowerShell parser: 0 errors on both scripts. No-gate refusal still
  prints `REFUSED: no -Gate folder given. …` and exits 2.
- Own scratch git-repo test (temp, removed) with a one-log synthetic gate:
  - Test A, clean tree + new preset: exit 0, `GATE OK`, `PACK OK 2,200`,
    `Built … (211,771,576 bytes) godot-alpha.11.73`, `SHA256SUMS 11 line(s),
    all verified`, 12 files in the output folder.
  - Test B, committed `qa/412-rogue.png` (2,202 entries): guard printed
    `unexpected=2 missing=0 forbidden=1` and both `REFUSED` lines;
    `build.ps1` exit **1**; output folder empty (0 files, no `.export-*.exe`
    staging left); scratch tree clean. (412's `bs-b` logs show the same.)
- Own real-repo run on clean HEAD `c690cb5` with the real gate
  `build/qa/413` (`413-work/real-out/`, `413-work/real-build.log`): exit 0,
  `GATE OK commit=c690cb5… entries=76 pass-lines=3461 fail-lines=0 exit=0
  tree=clean`, `pack` `entries=2200 allowlist=2200 unexpected=0 missing=0
  forbidden=0`, `PACK OK`, `Built …StarlightHollow.exe (211,765,032 bytes)
  godot-alpha.11.73`, `SHA256SUMS 11 line(s), all verified`; EXE sha256
  **`455866503cc4804f1795a4404ac67893b6d607487d770ded5777f41cdd2590e2`**,
  identical to the sealed 11.73 EXE; own parser: 2,200 entries, 0 stored-MD5
  mismatches, 0 name diff against the allowlist; `git status` still empty.
- Scope gap: the GitHub workflow `.github/workflows/godot-playtest.yml`
  exports with `--export-release 'Windows Desktop'` directly and does not
  call `build.ps1` or `check_pack.ps1`. The preset fix still excludes stray
  trees there, but the name-allowlist guard runs only through `build.ps1`.
  412's record did not claim otherwise; recorded as an open follow-up.

## 5. Own reproductions in scratch

Temp folder `…/Temp/sh413-scratch` (outside the repo, deleted after): project
from `git archive HEAD godot docs/ASSET_CREDITS.md`; 66 stray files copied
from `410-work/stray-godot-tree/build` to `godot/godot/build`; old preset
from `git show 5e23830:godot/export_presets.cfg`; Godot
4.7.2-stable console.

| test | result |
| --- | --- |
| old preset + 66-file stray tree: `--import` exit 0, `--export-release` exit 0 | 254,374,568 B, sha256 `2da6b4559c9186b494af41690d9b86819414c87a7aa6c2fd3a21488134304128`; **2,264 entries**, 0 bad MD5, +64 vs allowlist (32 `.godot/imported/386-*.ctex` + 32 `godot/build/qa/.../386-*.png.import`); guard `unexpected=64 missing=0 forbidden=32`, REFUSED exit 2 |
| new preset, same stray tree still on disk, export exit 0 | 211,771,544 B, sha256 `ead49e9cd05915a073e7c689f38256baf24b6ebdac87e27c086cf15f6087dfb2`; **2,200 entries**, 0 bad MD5, 0 name diff; guard PACK OK exit 0 |
| new preset, stray tree removed, `qa/412-rogue.png` (1,713,780 B probe PNG) added, import exit 0, export exit 0 | 213,206,920 B, sha256 `d1715d8e1c9e4bbf0f00ebf5c91e5125906aa01732ee8d9f73ec505dba3048af`; **2,202 entries**, 0 bad MD5, 4 trailing directory bytes; added `.godot/imported/412-rogue.png-419f80e85846d8394cfd685a89ff2aa8.ctex` + `qa/412-rogue.png.import`; guard `unexpected=2 missing=0 forbidden=1`, REFUSED exit 2 |

Scratch EXE sizes differ slightly from 412's scratch EXEs (e.g. old
254,374,568 vs 254,374,520 B; new 211,771,544 vs 211,771,496 B) because the
scratch paths/import state differ; the entry counts, name diffs and guard
decisions match. The large scratch EXEs and forged copies were deleted after
hashing; logs stay in `413-audit/`.

412's own artifacts re-checked: `412-work/old/old-stray.exe` 254,374,520 B
sha `f0119ce3…`; `new/new-stray.exe` and `bs-out-a/StarlightHollow.exe` both
211,771,496 B sha `dcbd17e1…` (Test A equals item 3, as claimed);
`clean/StarlightHollow.exe` 211,765,032 B sha `45586650…`; `bs-out-b/`
empty; old/new/clean name lists match the record (2,264 / 2,200 / 2,200;
diff 0 for new and clean); `412-work/tools/names.ts`, `checks/`, long/short
allowlists present; no `wt/` folder.

## 6. Seals, zips, stray copy

- `StarlightHollow-ally-11.72.zip` sha256
  `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba`;
  `StarlightHollow-ally-11.73.zip` sha256
  `2c750eb0bc0ec8bebf3daa7f642f4742584a1c85a27c67b55fcc85cc36bcad9b` —
  unchanged from 411.
- Sealed 11.73 EXE 211,765,032 B sha `45586650…`; `SHA256SUMS` sha
  `5dfaee14…`; `sha256sum -c SHA256SUMS` in `windows-11.73-final`: **19/19
  OK**, exit 0.
- `410-work/stray-godot-tree` still 66 files; `godot/godot` absent; 0 tracked
  seal/zip files; `git status --porcelain` empty.

## 7. Quick checks and full suite

Run on HEAD `c690cb5`:

- PowerShell parser on `build.ps1` and `check_pack.ps1`: **0 parse errors**
  each.
- `build.ps1` with no `-Gate`: `REFUSED: no -Gate folder given…`, **exit 2**.
- `version_stamp_smoke.gd` headless Dummy: exit 0, **9 PASS / 0 FAIL**,
  stderr 0 B, `Version stamp smoke: 0 failure(s)`, both checks at
  `godot-alpha.11.73`.
- Full suite `qa.ps1 -Out build/qa/413` on clean `c690cb5`: `suite-summary.txt`
  = `suite run 2026-12-18 18:47:17 UTC`, `commit=c690cb5b…`, `tree=clean`,
  `entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`; console ends `SUITE PASSED`, `SUITE_EXIT=0`; own
  recount 76 `*.log`, 3,461 `^PASS`, 0 `^FAIL`, `version_stamp.log` 0
  failures; no hang in `quest_campaign`.
- Real guarded export: §4 (exit 0, `GATE OK`, `PACK OK`, byte-identical to
  the seal).

Did 412's "full suite not run" matter? Not for correctness of the fix: 412
changed no game/runtime/test/suite file, the suite does not exercise the
export preset or `check_pack.ps1`, and the guard/build path was proven by the
scratch and real export tests. It was still an unclosed gate gap; this audit
closes it on `c690cb5` (76/3461/0, exit 0). Android export, boot of the 412
EXE (it equals the sealed 11.73 EXE that 411 booted headless 37/0, window
38/0, GL fallback pass), and human/hardware playtest remain not run.

## 8. Honesty of `docs/qa/412-stray-export-trap.md`; corrections

Every number in the record matches disk:

- commits, file counts, insertions/deletions, script/allowlist hashes, line
  counts, preset diff, ignore rules and check-ignore output;
- guard outputs and exit codes, allowlist sizes and fake/missing tests,
  old/new/clean entry counts, name diffs, 22 `world/qa_*` entries, entry
  classes (999 `.godot`, 996 `assets`, 7 `licenses`, 7 `player`, 1
  `project.binary`, 8 `ui`, 182 `world`), old/new/clean EXE sizes and hashes,
  `bs-out-a`/`bs-out-b` results;
- seal/zip hashes, 19/19 `sha256sum -c`, 66-file stray copy, `VERSION`
  `godot-alpha.11.73`, quick-check results;
- the allowlist-maintenance trade-off is recorded in 412 §3 and §8, and was
  re-verified by refusing a +1-line allowlist (missing=1) and a −1-line
  allowlist (unexpected=1).

Not independently checkable from disk: 412's removed scratch `wt/` (its
process is only evidenced by the kept artifacts, logs and the independent
reproduction in §5, which gives the same outcomes); the cause of the one
earlier failed old-preset export attempt (next paragraph).

Docs-only corrections applied to `docs/qa/412-stray-export-trap.md`:

1. §3 "What it cannot catch": added that a synthetic/forged EXE carrying the
   clean allowlist names passes (names-only; own 235 KB fake PCK), that
   trailing bytes in the directory region are not checked, that the header
   format/engine 4.7.2/flags 2 are hard-coded (a Godot upgrade needs a guard
   edit), and that the GitHub workflow exports directly and does not run the
   guard.
2. §4 item 1: noted that `412-work/old/run.log` also shows one earlier
   old-preset export attempt at 18:17:37 UTC that exited 1 (its error text
   was overwritten); the artifact measured comes from the 18:17:53 run
   (exit 0).
3. §7: added that the 413 audit ran the full suite and a real `build.ps1`
   export with a real gate on `c690cb5` (PASS; EXE equals the seal), so the
   "suite/gate not run" gap is closed.
4. §8: extended the open follow-up to include the CI workflow guard gap and
   the engine-header maintenance note.

No number in the 412 record was wrong.

## 9. Proven, claimed, false, open

**Proven by this audit (own commands, hashes, parses, exports, suite):**

- History, scope, hashes, diff sizes, clean tree, HEAD = origin, no game /
  art / runtime / test / `VERSION` / `project.godot` change, no tracked
  seal/zip.
- Both presets' `exclude_filter` change only; no legitimate resource matches
  the new patterns; ignore rules verified and no newly hidden tracked file.
- `check_pack.ps1` parses the real embedded PCK footer/header/directory;
  refuses unexpected, missing, forbidden, malformed and missing/empty
  allowlist inputs with exit 2; PACK OK on the clean, new-preset and sealed
  EXEs. Names-only limit proven by a synthetic PCK passing and a
  content-flipped sealed EXE passing.
- `build.ps1` guard placement before `Move-Item`; refusal deletes the staged
  EXE and exits 1; no final EXE or `BUILD.txt` written; Assert-Gate unchanged
  (no-gate exit 2; real gate `GATE OK`).
- Scratch old preset packs +64 entries (2,264), new preset packs 2,200, rogue
  `qa/` PNG packs +2 (2,202), guard refuses old and rogue; clean real-repo
  `build.ps1` export on `c690cb5` is byte-identical to the sealed 11.73 EXE
  (sha `45586650…`), 2,200 entries, 0 extra / 0 missing, 11 verified
  `SHA256SUMS` lines.
- Full suite on `c690cb5`: 76 entries / 3,461 PASS / 0 FAIL / exit 0 /
  tree=clean.
- Seals and zips unchanged, 19/19 OK, stray copy 66 files, `godot/godot`
  absent.

**Claimed by 412 and confirmed:** every numeric/artifact claim in the record,
plus its list of what was not run (suite, real guarded export, Android,
boot, playtest) was accurate for 412; suite and real guarded export are now
run in this audit.

**False:** none found. Corrections are wording/scope additions only.

**Still open (none fixed here):**

- `pack_allowlist.txt` must be updated whenever a game asset or script is
  added (the guard stops the build loudly; known trade-off recorded). The
  same maintenance applies to the hard-coded engine 4.7.2 header in
  `check_pack.ps1`.
- GitHub workflow `.github/workflows/godot-playtest.yml` exports directly and
  does not run `check_pack.ps1` (preset exclusion still applies).
- Guard checks entry names only (no content/MD5 or export authenticity).
- No Android export test; no boot of a fresh 412 EXE (hash equals the sealed
  11.73 EXE booted in 411); no human/hardware playtest.
- Carried unchanged: intermittent exit teardown leak; 402–408 trade-offs and
  `qa_386`/`quest_campaign_smoke` timing sensitivity from 409/411; no
  performance claim.

## 10. Files changed by this audit

- `docs/qa/413-audit.md` (new) — this audit.
- `docs/qa/412-stray-export-trap.md` — docs-only corrections (§3, §4, §7,
  §8).
- `HANDOFF.md`, `MISSION_STATE.md` — 413 audit checkpoint entries.
- Ignored output only: `godot/build/qa/413-audit/` (own tools
  `packlist413.ts`, `forge413.ts`; `forged-fake-pck.exe`; guard/allowlist
  logs, parse/no-gate/version-stamp logs, scratch test logs),
  `godot/build/qa/413/` (own full-suite gate), `godot/build/qa/413-work/`
  (real `build.ps1` output, transcript, console log). Scratch temp folder and
  the large scratch/forged EXEs were deleted. No runtime, test, probe, smoke,
  version, export preset, script, seal or zip file was changed.
