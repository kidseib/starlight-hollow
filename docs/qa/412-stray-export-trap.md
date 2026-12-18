# 412 — close the stray-tree export trap

Piece 412, medium job. Branch `godot-development`; start HEAD = origin
`5e23830`, tree clean; version stays **`godot-alpha.11.73`**; no build cut, no
VERSION change, no game, art or runtime code change, no sealed build or zip
touched.

Result: the export presets now exclude nested `godot/` and nested `build/`
paths, a stray nested `godot/godot/` tree is ignored by git, and `build.ps1`
runs a post-export PCK guard (`check_pack.ps1` + 2,200-entry clean allowlist)
that refuses any pack outside the clean listing or matching a stray/QA path
rule. Old preset with the 410-like stray tree packed 2,264 entries (64 extra)
and the guard refused it; the new preset with the same stray tree packed
exactly 2,200 entries, and a clean export from this repository is
byte-identical to the sealed 11.73 EXE.

## 1. Cause, named from the files

1. `godot/export_presets.cfg`, both `[preset.0]` (Windows Desktop) and
   `[preset.1]` (Android), has `export_filter="all_resources"` and the old
   `exclude_filter="tests/*,docs/*,tools/*,releases/*,build/*"`. Godot matches
   each exclude pattern from the `res://` root, so `build/*` excludes
   `res://build/...` only, not `res://godot/build/...`. Nothing excluded a
   nested `godot/` directory or a `build/` folder below the root. In 410 the
   ignored nested tree `godot/godot/build/qa/{406,408}-work/regress/probe386-rerun`
   (66 files: 32 probe PNGs + 32 `.png.import` + 2 logs) was therefore scanned
   and packed as `res://godot/build/...`.
2. `godot/.gitignore` line 2 is `build/`, which matches any directory named
   `build` at any depth. That ignored `godot/godot/build/...`, so the stray
   files were invisible to `git status` and to `Assert-Gate`'s
   `git status --porcelain -- godot/` check. Root `.gitignore` had
   `godot/build/qa/` for the real QA folder only and no nested `godot/godot`
   rule. Ignoring is not protection from Godot: `--import` still scanned the
   32 PNGs, created 32 `.ctex` files under `.godot/imported/` and 32
   `.png.import` files, and `--export-release "Windows Desktop"` packed both
   sets = 64 extra entries (2,200 -> 2,264).

## 2. Change

Smallest change that works; existing nine `Assert-Gate` checks untouched.

- `godot/export_presets.cfg` (both presets): `exclude_filter` is now
  `tests/*,docs/*,tools/*,releases/*,build/*,godot/*,*/godot/*,*/build/*`.
  `godot/*` excludes every path under a root `godot/` folder (so
  `res://godot/build/...` and `res://godot/godot/...`), `*/godot/*` excludes a
  nested `godot/` folder at any depth, and `*/build/*` excludes a `build/`
  folder at any depth. `export_filter` and `include_filter` are unchanged.
- `.gitignore`: root adds `godot/godot/`; `godot/.gitignore` adds `/godot/`
  (exact top-level nested `godot/` folder). Existing `build/` and
  `godot/build/qa/` rules stay. `git check-ignore -v` now reports
  `godot/.gitignore:4:/godot/` for `godot/godot/foo.gd` and
  `godot/godot/build/qa/x/foo.png`; `godot/build/qa/foo.png` still matches
  `godot/.gitignore:2:build/`.
- New `godot/tools/qa/windows/check_pack.ps1` (153 lines, sha256
  `b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`): reads
  an exported EXE's embedded PCK and checks its entry names.
- New `godot/tools/qa/windows/pack_allowlist.txt` (2,200 lines, sha256
  `7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`): the
  exact entry-name list of the clean sealed 11.73 pack (from 411 audit
  `names-11.73.txt`), including the same 22 `world/qa_*.gd.remap/.gdc` entries.
- `godot/tools/qa/windows/build.ps1` (+12 lines, sha256
  `29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`): after
  the staged EXE exists and its size is stable, and before `Move-Item` to the
  final path, it runs `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
  check_pack.ps1 -Exe <staging> -AllowList pack_allowlist.txt`. On non-zero
  exit it removes the staged EXE and throws. `Assert-Gate` is not edited.
- No file under `godot/world`, `godot/assets`, `godot/player`, `godot/ui`,
  tests or probes changed. `godot/VERSION` and `godot/project.godot` unchanged
  (`godot-alpha.11.73`).

## 3. What the guard does and cannot catch

`check_pack.ps1`:

1. Finds the embedded PCK footer at the end of the EXE (u64 `pck_size` + `GDPC`)
   and checks the pack header at that start (format 4, engine 4.7.2, flags 2)
   and the directory bounds; missing/corrupt footer, header or directory is
   refused (`exit 2`), not passed.
2. Reads the directory entry names (not file contents).
3. Refuses any entry not in `pack_allowlist.txt` (unexpected), any
   `pack_allowlist.txt` entry not in the pack (missing), and any entry matching
   the independent forbidden path rule
   `(^|/)godot/|(^|/)build/|(^|/)qa/|(^|/)screenshots?/|probe386|qa_4(0[0-9]|1[0-9])`.
4. Prints `pack  <exe>` with counts and `PACK OK  entries=2200 allowlisted=2200
   unexpected=0 missing=0 forbidden=0`, exit 0, or one `REFUSED: ...` line per
   failing class, exit 2.

What it cannot catch:

- Entry contents are not read or verified (no per-entry MD5 check); it checks
  names only. A corrupted byte inside a correctly named entry passes here.
- A forged or edited allowlist can whitelist a new name; the forbidden path
  rule still catches nested `godot/`, `build/`, `qa/`, `screenshots/`,
  `probe386` and `qa_40x/41x` names, but not a rogue root-level image added to
  the allowlist by hand.
- A forged EXE carrying a synthetic PCK whose entry names equal the clean
  listing passes (it checks names, not authentic export). Trailing bytes in
  the directory region after the last entry are not checked. The header
  format 4 / engine 4.7.2 / flags 2 are hard-coded, so a future Godot upgrade
  needs a `check_pack.ps1` edit as well as an allowlist update.
- The GitHub workflow `.github/workflows/godot-playtest.yml` exports with
  `--export-release` directly and does not call `build.ps1` or
  `check_pack.ps1`: the preset exclusion still applies there, the name
  allowlist guard does not run in CI.
- A legitimate new game file needs its name added to `pack_allowlist.txt`; the
  guard will refuse the build until it is (this is the exact clean-listing
  requirement, not a silent pass).
- It does not stop `--import` from turning a stray ignored tree into
  `.godot/imported` cache entries or `.png.import` sidecars on disk; it only
  keeps them out of the pack (and the new preset excludes them).
- It does not boot the EXE or test gameplay; a clean 412 EXE equals the sealed
  11.73 EXE hash, but 412 did not boot it.
- Android preset was changed identically but no Android export was run.

## 4. Proof: old vs new export, the guard, and the clean export

All scratch work was in gitignored `godot/build/qa/412-work/`; the throwaway
scratch project (`wt`, copied with `git archive HEAD godot`, 66 stray files
copied from the kept `410-work/stray-godot-tree/build` to `godot/godot/build`)
was removed afterwards (`rm -rf`). The kept `410-work/stray-godot-tree` was not
modified.

1. **Old preset packs the stray tree (live reproduction).** Fresh `--import`
   then the unmodified old preset exported `old/old-stray.exe`: 254,374,520 B,
   sha256 `f0119ce3c148fa6fdd36601c29b89b2fb54d7e6487b27d704f775a727b1650e4`,
   **2,264 entries** = allowlist + 64 (32 `386-*.ctex` under
   `.godot/imported/` + 32 `godot/build/qa/.../386-*.png.import`). Guard on it:
   `unexpected=64 missing=0 forbidden=32`, `REFUSED ...`, exit 2. (Delta vs
   clean sealed EXE: +42,609,488 B.) `old/run.log` also shows one earlier
   old-preset export attempt at 18:17:37 UTC that exited 1; its error text
   was overwritten by the successful 18:17:53 run, which produced the
   artifact measured here.
2. **Guard on the archived 410 first export.**
   `410-work/first-export-with-stray/StarlightHollow.exe`: 2,264 entries,
   `unexpected=64 missing=0 forbidden=32`, `REFUSED ...`, exit 2.
3. **New preset with the same stray tree still on disk.**
   `new/new-stray.exe`: 211,771,496 B, sha256
   `dcbd17e14c0ecc4fe9b7d60bee7583b23a6f9a457f1789ebee9e096c514d07e4`,
   **2,200 entries**, `diff` of names against the allowlist = **0 lines**;
   guard `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0
   forbidden=0`, exit 0. (Scratch came from a fresh `git archive` import, so
   its EXE size is 6,464 B above the sealed EXE even though all 2,200 names
   match; the real-repo clean export in item 6 is byte-identical.)
4. **Guard negative branches.** Sealed 11.73 EXE: `entries=2200 allowlist=2200
   unexpected=0 missing=0 forbidden=0`, exit 0. Allowlist plus one fake line
   (`world/fake_412_missing.gdc`): `entries=2200 allowlist=2201 missing=1`,
   `REFUSED: the packed PCK is missing 1 clean-listing entry/entries:
   world/fake_412_missing.gdc`, exit 2. Allowlist cut by one line (2,199):
   `entries=2200 allowlist=2199 unexpected=1`, `REFUSED ...:
   world/zap_target.gdc`, exit 2.
5. **`build.ps1` integration in a scratch git repo** (synthetic one-log gate
   folder, scratch only, not a real gate):
   - Test A, 66-file stray tree present and git-ignored, new preset + guard:
     `GATE OK`, `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0
     forbidden=0`, `Built ...StarlightHollow.exe (211,771,496 bytes)
     godot-alpha.11.73`, `SHA256SUMS 11 line(s), all verified`, exit 0. The
     produced EXE sha256 `dcbd17e1...` equals item 3's new-preset export.
   - Test B, committed `qa/412-rogue.png` (copy of a 386 probe PNG) so the
     export packs it: 2,202 entries, `unexpected=2 missing=0 forbidden=1`,
     `REFUSED ...: .godot/imported/412-rogue.png-419f80e85846d8394cfd685a89ff2aa8.ctex;
     qa/412-rogue.png.import` and `forbidden` `qa/412-rogue.png.import`;
     guard exit 2, `build.ps1` exit 1, staged EXE removed, output folder empty
     (no final EXE moved into place).
6. **Clean real-repo export once after scratch removal.**
   `--headless --path godot --import` exit 0, then `--export-release
   "Windows Desktop" godot/build/qa/412-work/clean/StarlightHollow.exe` exit 0:
   **211,765,032 B**, sha256
   `455866503cc4804f1795a4404ac67893b6d607487d770ded5777f41cdd2590e2` —
   **byte-identical to the sealed 11.73 EXE**; **2,200 entries**, `diff` of
   names against `pack_allowlist.txt` and against the 11.73 clean listing =
   **0 lines** (0 extra, 0 missing); same 22 `world/qa_*` entries; guard
   `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0`,
   exit 0.

## 5. Pack listing counts

| EXE | entries | vs clean listing | guard | guard exit |
| --- | --- | --- | --- | --- |
| 410 archived first export | 2,264 | +64 (`32 .ctex` + `32 .png.import`) | REFUSED (64 unexpected, 32 forbidden) | 2 |
| 412 scratch old preset + 66 stray files | 2,264 | +64 (same split) | REFUSED (64 unexpected, 32 forbidden) | 2 |
| 412 scratch new preset + 66 stray files | 2,200 | 0 extra, 0 missing | PACK OK | 0 |
| 412 scratch build.ps1 test B + rogue `qa/` PNG | 2,202 | +2 (1 `.ctex`, 1 `.png.import`) | REFUSED (2 unexpected, 1 forbidden) | 2 |
| 412 clean real-repo export | 2,200 | 0 extra, 0 missing; names identical to 11.73; EXE sha256 = sealed | PACK OK | 0 |
| Sealed 11.73 EXE | 2,200 | 0 extra, 0 missing | PACK OK | 0 |

Entry classes in the clean 2,200: 999 `.godot`, 996 `assets`, 7 `licenses`,
7 `player`, 1 `project.binary`, 8 `ui`, 182 `world`; 22 `world/qa_*` (11
harness scripts); 0 `godot/` paths; 0 `build/` paths; 0 probe screenshots.

## 6. Seals, zips, version

- `godot/build/StarlightHollow-ally-11.72.zip` sha256
  `12bd72e85825b48fdeada388bc0e33f2eeb9798ac9cf267d98ab3322eb1a7dba` (same
  before and after).
- `godot/build/StarlightHollow-ally-11.73.zip` sha256
  `2c750eb0bc0ec8bebf3daa7f642f4742584a1c85a27c67b55fcc85cc36bcad9b` (same
  before and after).
- Sealed 11.73 EXE sha256 `45586650...`, `SHA256SUMS` sha256 `5dfaee14...`
  (like the 411 record); `sha256sum -c SHA256SUMS` in
  `godot/build/windows-11.73-final`: 19/19 OK, exit 0.
- `git status --porcelain` shows no tracked seal or zip file changed; sealed
  folders 11.68..11.73 and ally zips were not touched. Kept stray tree
  `godot/build/qa/410-work/stray-godot-tree/` still holds its 66 files.
- `godot/VERSION` still `godot-alpha.11.73`; `godot/project.godot` not changed.

## 7. Checks run and not run

Run on 412 code (`80afa0c`):

- PowerShell parser check on `build.ps1` and `check_pack.ps1`: 0 parse errors
  each.
- `build.ps1` with no `-Gate`: `REFUSED: no -Gate folder given...`, exit 2
  (existing Assert-Gate behaviour unchanged).
- `version_stamp_smoke.gd` headless Dummy: exit 0, 9 `PASS` lines, 0 FAIL,
  `Version stamp smoke: 0 failure(s)`, all at `godot-alpha.11.73`.
- Full `build.ps1` export path in the scratch git repo (item 5 above):
  success with the stray tree present and refusal with a rogue image.
- Clean real-repo export and all pack comparisons (items 1-6 above).

Not run in 412:

- No full suite/gate: it takes about 22 minutes, HEAD has no real gate folder,
  and this piece cuts no build. All suite entries (`run_suite.sh`) are
  unchanged by 412; no new suite entry was added.
- No real release export, no stamp/version bump, no seal, no zip rebuild.
- No Android export (preset changed identically, untested).
- The clean 412 EXE was not booted (its sha256 equals the sealed 11.73 EXE
  that 411 booted: headless 37/0, window 38/0, GL fallback pass).
- No human/child playtest, controller or audio hardware test.

Closed by the 413 audit on `c690cb5`: the full suite ran and passed (76
entries / 3,461 PASS / 0 FAIL / exit 0 / tree=clean) and a real `build.ps1
-Gate build/qa/413` export succeeded with `PACK OK` 2,200 entries and the
sealed EXE sha256 `45586650…` (byte-identical). See `docs/qa/413-audit.md`.

## 8. Files, logs, commits

- Code commit `80afa0cf725d84d9a00bc805754c5b369db0304f` (`412: exclude nested
  stray trees from the export and guard the packed PCK`): 6 files, 2,372+/2−:
  `.gitignore` 3+, `godot/.gitignore` 2+,
  `godot/export_presets.cfg` 2/2,
  `godot/tools/qa/windows/build.ps1` 12+,
  `godot/tools/qa/windows/check_pack.ps1` 153+,
  `godot/tools/qa/windows/pack_allowlist.txt` 2,200+.
- Record commit (docs only: this file, `HANDOFF.md`, `MISSION_STATE.md`).
- Ignored logs/proof in `godot/build/qa/412-work/`: `old/` (old-stray.exe,
  names.txt, export logs), `new/` (new-stray.exe, names.txt, export logs),
  `clean/` (clean StarlightHollow.exe, names.txt, import/export logs),
  `bs-a/` + `bs-b/` (build.ps1 integration out/err/run logs), `bs-out-a/`
  (test A build output), `bs-out-b/` (empty after refusal),
  `checks/version_stamp.log`, `checks/seal-1173-sha.txt`,
  `tools/names.ts`, `long-allowlist.txt`, `short-allowlist.txt`.
  Scratch `wt/` removed.
- Open follow-up: when the next game asset/script is added, add its pack entry
  name to `pack_allowlist.txt` in the same commit that adds it, or the guard
  will stop the export loudly. A Godot engine upgrade also needs the
  hard-coded 4.7.2 header check in `check_pack.ps1` updated. The GitHub
  workflow exports directly and does not run the guard (preset exclusions
  still apply there); adding the guard to CI is a separate open item.
