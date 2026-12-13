# Build 11.51 — what was checked, 12 December 2026

Piece 205. Packaging only: no game file, screen, line, sound, control or save
changed since build 11.50. Two test probes went in before this piece
(`godot/tools/qa/qa_base.gd`, `godot/tools/qa/qa_ledge_beat.gd`, piece 204) and
they do not ship to a player. The one product change in the tree is the version
string: `godot/VERSION` and `project.godot` read `godot-alpha.11.51`.

## The pack

Folder `godot/build/windows-11.51-turn/`, cut from commit `79b3273` with the tree
clean. All 17 summed files in `godot/build/windows-11.50-turn/` and in every older
pack are unchanged, and no older Ally zip changed. Nine `*.png.import` sidecars did
appear in the 11.50 folder at 21:25; piece 206 measured them
(`docs/qa/206-audit-build-11.51.md`).

The pack ships `godot/ASSET_CREDITS.md`, the runtime credits: 16,246 B, sha256
`821e95d1…bfa72`, with `## The market bell (193)` at line 270. The first cut of
this pack held the wrong file — a copy of `docs/ASSET_CREDITS.md`, the
development-skills record, 13,315 B, with no bell row — and piece 206 failed build
11.51 on it. Piece 207 copied the right file in whole (`cmp` against the source:
identical), recomputed `SHA256SUMS` over the same 17 files and rebuilt the zip. The
EXE, the run logs, the suite summary and the nine stills were not touched, and
`SHA256SUMS` proves it.

| Item | Value | Where the number comes from |
|---|---|---|
| EXE | 208,418,504 bytes | `Build ... (208,418,504 bytes)` in the export output |
| EXE sha256 | `5d6977a60a8c5c4f72d1b2a5edf419399933a352760980f2bdf303f3d44014af` | `sha256sum StarlightHollow.exe` |
| Version in the EXE | one `alpha.11.51`, zero `alpha.11.50` | `grep -a -o` over the binary |
| Credits file shipped | `godot/ASSET_CREDITS.md`, 16,246 B, sha256 `821e95d181a1729ffc10c272f7bed66842e63559b04ec56fef97736db20bfa72` | `sha256sum`, `cmp` against the source |
| `SHA256SUMS` | 1,540 B, 17 files, `sha256sum -c` 17 of 17 OK | the check output |
| `SHA256SUMS` sha256 | `c41c1d343388d5bf3999183230d5ce5c4532501b1360dc9fe2ad04fc870051dd` | `sha256sum SHA256SUMS` |
| Files in the folder | 19: 17 summed, `SHA256SUMS`, `BUILD.txt` | `find -type f` |
| Ally zip | `godot/build/StarlightHollow-ally-11.51.zip`, 142,415,364 bytes | `stat -c%s` |
| Ally zip sha256 | `958998ed3f80a7a3fcb632409920990022411172b12416e723280fb81d6adda5` | `sha256sum` |
| Inside the unzipped copy | 18 entries, 18 files, all 18 byte-identical to the folder, `sha256sum -c SHA256SUMS` 17 of 17 OK | the check output in a temp folder |

`BUILD.txt` is not in `SHA256SUMS` and not in the zip, because it records the
`SHA256SUMS` hash and the zip's own hash. It was rewritten for the re-seal with the
numbers above.

The first cut, before piece 207, read: credits 13,315 B (`docs/ASSET_CREDITS.md`),
`SHA256SUMS` 1,540 B with sha256 `4af9c8a1…e95433f7`, zip 142,412,590 B with sha256
`d785be9f…56e7f5`. Those numbers belong to the failed pack. The zip was deleted and
rebuilt from the corrected folder; the old one is gone.

## The two boots, from the shipped EXE

Both ran with a data root in the temp folder, so nothing was written beside the
EXE and no player's save was read.

| Run | Result in its own log |
|---|---|
| headless | `BUILD170_EXPORT ok=true checks=37 failures=0`, `falls_build_ms=733`, `version=godot-alpha.11.51` |
| window 1920x1050 | `BUILD170_EXPORT ok=true checks=38 failures=0`, `falls_build_ms=772`, nine stills, `window=(1920, 1050)`, adapter `AMD Radeon Graphics` |

Neither log writes an exit code, so no exit code is quoted. The shell did return
0 for both, and that is not the same claim.

Nine stills are in the pack's `stills/`: each reads 1920x1050 in the PNG header
(1920 x 1050 = `0x780` x `0x41a`). Three are copied beside this note:
`170-01-meadow-pads-sign.png`, `170-03-falls-wide.png`, `170-07-market-path.png`. They
are the same nine camera stops 11.50 shipped; this build adds no new screen, so
there is nothing new to photograph.

## The suite

`godot/build/qa/205-suite2` on `79b3273`:

```
commit=79b327313306214520065b7531ee24fce4c02bb1
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

The runner's own `suite-summary.txt` is copied unedited into the pack as
`logs/suite-summary.txt`; the two files hash the same
(`f6fd799d14e714ac164f55871f428fb8105aabd9353ae3e5c6b2061ac8367d6b`).

**The first full run was not clean, and not because of the game.** `build/qa/205-suite`
on the same commit said `tree=dirty` with the same 68 entries, 3,094 pass-lines,
0 fail-lines, `exit=0` and `SUITE PASSED`. The dirt was this piece's own scratch
script, left in the project root while the run was going. It was moved out of the
tree and the suite was run again; the run above is the second one. No entry failed
in either run.

## What this note does not prove

- Nobody has played this build, with hands, a child, a pad, a touch screen or a
  speaker. The pack proves that the EXE boots and that 38 of its own checks pass.
- No frame timing was measured on the EXE. `falls_build_ms` is the one build time
  the log records, not a frame rate.
- One window run, one adapter (AMD Radeon Graphics), one machine, one day.
- The nine stills are the same nine camera stops as 11.50. The grown-up corner
  and the keys screen are not among them; the suite covers those two screens with
  `settings_pad_touch` (21 PASS lines) and `keys_pad_b_cancel_and_close` (23 PASS
  lines) on the same tree.
- The pack's 38 checks do not open the grown-up corner, so a green boot says the
  game runs, not that every screen was walked.
- The re-seal did not re-export the EXE, boot it again or re-run the suite. The two
  boots above are read from the logs of the first cut, which are unchanged and are
  covered by `SHA256SUMS`. I checked the credits file, the three font licences, the
  sums and the zip myself; I did not boot anything.
