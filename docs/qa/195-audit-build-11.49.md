# 195 — audit of build 11.49

Independent check of the claims made for `godot/build/windows-11.49-turn/` and
`godot/build/StarlightHollow-ally-11.49.zip`, at `HEAD = origin = 2648201` on
`godot-development`. Nothing in the game, the build or the suite was changed.
Every row below was measured on this machine on 12 Dec 2026.

Commands used: `sha256sum` on the EXE, the zip and `SHA256SUMS`;
`sha256sum -c SHA256SUMS` in the folder and in the unzipped copy; `unzip -l` and
`unzip -p`; a fresh headless boot of the shipped EXE with its own temp data root;
`git diff`/`git log` for the tree and the suite; `od` for the PNG headers; the
logs and the nine stills read by eye.

## Claim / measured / verdict

| Claim | Measured here | Verdict |
|---|---|---|
| Folder `godot/build/windows-11.49-turn/` | Exists; `logs/` and `stills/` | true |
| 17 files in the folder | **18** regular files: 6 top-level notes/hash files, the EXE, 2 logs, 9 stills | **false** |
| `StarlightHollow.exe` 208,417,768 B | 208,417,768 B | true |
| EXE sha256 `6f449baa…1daed5` | `6f449baacf2041e9f25a85086e893aeeaa2c8e5610733c5cc98a73087a1daed5` | true |
| `SHA256SUMS` 16 of 16 OK | 1,451 B, sha256 `49eef213…3f12a`, `sha256sum -c` = 16 OK, exit 0 | true |
| Zip 142,412,722 B | 142,412,722 B | true |
| Zip sha256 `409aa77f…939a58f` | `409aa77fe1c91affb8817205ac2b9e8faa42d60525720569a838a17e4939a58f` | true |
| Unzipped copy 16 of 16 OK | 17 entries extracted, `sha256sum -c` = 16 OK, exit 0 | true |
| Zip carries the 16 files and `SHA256SUMS`, not `BUILD.txt` | 17 entries, no `BUILD.txt` | true |
| Headless boot: exit 0, `ok=true checks=37 failures=0` | Re-ran the shipped EXE: exit 0, `ok=true checks=37 failures=0`; its log agrees | true |
| Headless `falls_build_ms=1057` | The folder's `logs/headless.log` says **775**; the window log says 866; 1057 is in no log | **false** |
| Windowed 1920x1050: exit 0, `checks=38 failures=0`, nine stills | Log: `window=(1920,1050)`, `checks=38 failures=0`, nine stills listed. The log stores no exit code | true, exit code claimed only |
| Version in `godot/VERSION` and `project.godot` | Both read `godot-alpha.11.49` | true |
| The binary's boot line says the same | `BUILD170_EXPORT … version=godot-alpha.11.49`, twice | true |
| No other version string left in visible files | The EXE holds one `alpha.11.49` and zero `11.48`; the only `11.48` text in the folder is BUILD.txt's own history line | true |
| Nine stills, 1920x1050, in `docs/qa/194-build/` | Nine files, each 1920x1050, byte-identical (same sha256) to the folder's `stills/170-0*.png` | true |
| The 12 m market still shows what is claimed | Awnings red, ochre and blue with counters and goods; the Star Tree frames the left edge | true, camera caveat below |
| The far-bank lantern still shows the lit lantern | Amber globe in its cage on the post, deck and pond below, child in the middle of the frame | true, framing caveat below |
| Suite 66 entries, all ok, exit 0 | 66 entries in `run_suite.sh`; 66 logs, names match one for one; every log has `0 failure(s)`; no `FAIL` line | true, exit 0 claimed only |
| No suite entry added or changed in this piece | `run_suite.sh` untouched by `63d24b4` and `2648201` | true |
| Suite ran on the tree at `2648201` | Logs written 17:32–17:46; commits at 17:47 and 17:48; game code identical between `5ca3fa0` and HEAD except the version strings and the QA harness | true in effect, see note |
| `windows-11.48-turn` still 14 of 14 OK | 14 entries, `sha256sum -c` = 14 OK | true |
| `windows-11.47-turn` still 7 of 7 OK | 7 entries, `sha256sum -c` = 7 OK | true |
| Both older folders were not modified | EXE mtimes 15:04 and 12:54 PST; both hashes verify | true |
| Folder holds no leftover from a thrown-away export | No stray file; the nine stills carry the byte counts the window log lists; one EXE, its log and its stills form one run | true |
| `CHANGELOG.md` names the market move, the lantern flag, the bell, the shared builder, the 12 m sightline | All four are named, the flag as `meadow-bridge-lit`; no string `12 m` appears ("from the path you see three counters") | true, distance not named |
| `meadow-bridge-lit` whitelisted once and only once | One occurrence, `godot/world/adventure/adventure_save.gd:91` | true |
| An old save without the flag still loads | `bridge_lantern_save_smoke` (in this suite, 0 failures) loads a pre-key save, flag absent, own flags kept | true |
| No other save key changed in this build | The only change to `adventure_save.gd` since `8d8c7ef` is that one key | true |
| 193 note: pool light at `(7.4, 5.2)` | Code `MARKET_LAMP := Vector3(6.9, 0.0, 4.4)` at `godot/world/meadow_world.gd:770`; the boot prints `(6.9, 0.0, 4.4)` | true that the note is wrong; cosmetic |
| Two exports were thrown away before this one | No artifact exists; only the notes say so | claimed only |

## Proven by measurement

- Both hashes. The EXE and the zip hash to the claimed values, and the folder is
  16 of 16 OK. So is the unzipped copy, reproduced here.
- The EXE starts on this machine: a fresh headless run exits 0 with 37 checks and
  0 failures, and reads the version back as `godot-alpha.11.49`.
- The version is in both source files, in the binary, and nowhere stale in the
  binary.
- The nine stills exist, are 1920x1050, and are the same bytes as the ones the
  window log records writing.
- The 11.48 and 11.47 folders are intact and untouched.
- The save flag is whitelisted once, the old-save and lantern-save tests pass,
  and no other save key moved.
- No leftover file from an earlier export sits in the 11.49 folder.

## Only claimed, no artifact behind it

- **The suite's `SUITE PASSED` line and its exit 0.** The folder holds 66 per-test
  logs, all with `0 failure(s)`, and the names match the current 66 entries. But
  the runner's summary and exit code are printed to a terminal and saved nowhere.
  I did not re-run the suite; it takes about 14 minutes and the page says not to
  start one beside a running suite.
- **The windowed run's exit 0.** The log stops at `ok=true checks=38
  failures=0`; the exit code is not in it.
- **The two thrown-away exports.** Nothing survives to check.
- **"Ran on `2648201`".** The logs were written before the two commits that
  record this piece, on the working tree that became them. The game code is the
  same, so the result carries, but no log names a commit.

## False

1. **`BUILD.txt`: "FILES 17 in this folder".** The folder holds 18 regular files.
   The line counts 16 covered files plus `BUILD.txt` and forgets `SHA256SUMS`
   itself, so it contradicts its own parts: 16 + 1 + 1 = 18. Proof:
   `find godot/build/windows-11.49-turn -type f | wc -l` = 18.
2. **`BUILD.txt`: headless `falls_build_ms=1057`.** The folder's own
   `logs/headless.log` line 18 says `BUILD170_EXPORT falls_build_ms=775`. The
   window log says 866. 1057 appears in no log of this build, and nowhere else
   but the notes: `docs/qa/194-build.md` repeats it in its headless row. This is a
   build-time number with nothing behind it, and it is the kind of number a reader
   would quote as the speed of this build.

Both faults are in text. No game file, no hash, no still and no save file is
affected. Neither needs a new export: `BUILD.txt` is not in the zip and is not
covered by `SHA256SUMS`, so correcting it changes no hash.

## Smaller notes, not blockers

- **No `STAMP.md`.** 11.47 and 11.48 both carried one. `BUILD.txt` holds the
  version, the date, the hashes and the not-proven list, so the information is
  there, but the folder no longer matches the shape of the two before it.
- **The "12 m" market still is not a measured 12 m.** The harness stands the child
  at `(1.2, 12.0)` aiming at `(7.6, 5.2)`, about 9.3 m away, and shoots through the
  third-person camera behind her. `BUILD.txt` says this. The name comes from 193.
- **The far-bank still reads, but the child fills the centre** and covers part of
  the lantern post. The amber globe and its cage are clear above her head.
- **The 193 pool-light line** says `(7.4, 5.2)`; the code says `(6.9, 0.0, 4.4)`.
  A stale doc line, already declared. Not a blocker.

## What must happen before this build goes out

1. Change `FILES 17` to `FILES 18` in `BUILD.txt`, and say what the 18 are
   (16 covered, `SHA256SUMS`, `BUILD.txt`).
2. Change `falls_build_ms=1057` to `falls_build_ms=775` in `BUILD.txt`, and the
   same number in the headless row of `docs/qa/194-build.md`.
3. Then re-read both files against the two logs. Nothing else needs to move.

VERDICT: BLOCKED
