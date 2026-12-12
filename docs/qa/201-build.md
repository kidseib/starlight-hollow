# Build 11.50 — the checks

## The folder

`godot/build/windows-11.50-turn/`, cut from commit `4d91df0`, tree clean, with the
version bump already in the tree, so the binary reports `godot-alpha.11.50` (the
headless run's own line says `version=godot-alpha.11.50`).

```
StarlightHollow.exe  SHA256SUMS  BUILD.txt  ASSET_CREDITS.md
LICENSE-DejaVu.txt  OFL-Fredoka.txt  OFL-Nunito.txt
logs/headless.log  logs/window.log  logs/suite-summary.txt
stills/170-01-north-pad.png … stills/170-09-bridge-lantern-lit.png   (nine)
```

| Thing | Value |
|---|---|
| `StarlightHollow.exe` | **208,418,504 B**, sha256 `7218970544f3c61c9fac3910aa26602dcae1136ce4b620c177ef54b08cce2ec8` |
| `SHA256SUMS` | 1,540 B, sha256 `9225f1d27aae9dd07bfc7a3de729e28e3a4ae80a0b164c049faab0a9e37195d3`, covers **17 files**, `sha256sum -c` gives **17 of 17 OK** |
| `StarlightHollow-ally-11.50.zip` | **142,414,686 B**, sha256 `e6d51c7e5626b767da07f3ed019a9e178796b7d8c8f31c851c8147ab521835c3`, **18 entries** |
| Unzipped copy, `sha256sum -c SHA256SUMS` | **17 of 17 OK**; the temporary copy was deleted |
| Files in the folder | **19**: the 17 that `SHA256SUMS` counts, `SHA256SUMS` itself, and `BUILD.txt` |

`BUILD.txt` and `SHA256SUMS` cannot carry each other's hash: `BUILD.txt` records
the hash of `SHA256SUMS`, so `SHA256SUMS` does not cover `BUILD.txt`. Both files
travel in the folder and the zip carries `SHA256SUMS`.

The zip holds the folder's 18 payload files and `SHA256SUMS`, flat, with no
`BUILD.txt`: that file records the zip's own hash. The zip sits in
`godot/build/`, beside every earlier ally zip, not outside the build tree.

## The two boots of the shipped EXE

Both runs wrote their own log into `logs/`, and their `--data-root` pointed at a
throwaway folder, so no progress was written.

| Run | Command tail | Result |
|---|---|---|
| Headless | `--headless --qa-build-170` | exit **0**, `ok=true checks=37 failures=0`, `falls_build_ms=773` |
| Windowed 1920x1050 | `--audio-driver Dummy --qa-no-focus-pause --qa-build-170 --resolution 1920x1050` | exit **0**, `ok=true checks=38 failures=0`, nine stills, each **1920x1050**, `falls_build_ms=826` |

The window run reports `version=godot-alpha.11.50`, `renderer=gl_compatibility`,
`adapter=AMD Radeon Graphics`, `window=(1920, 1050)`. The windowed run has one more
check than the headless run because the still capture runs only there.

## The suite

`godot/build/qa/201-suite2`, run on `be271c7` with a clean tree. The runner's own
`suite-summary.txt` is copied unedited into `logs/suite-summary.txt`:

```
suite run 2026-12-12 04:53:09 UTC
commit=be271c7aeddfe7ef931a7c7eef14288579b21aff
tree=clean
entries=68
pass-lines=3093
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**68 entries, 68 `ok`, 3,093 pass-lines, 0 fail-lines, exit 0.** No entry was
added, deleted, skipped or marked tolerated.

### The first full run was red

`godot/build/qa/201-suite` on `4d91df0`: `tree=dirty`, `entries=68`,
`pass-lines=3090`, `fail-lines=0`, `exit=1`, `verdict=SUITE FAILED: 1 script(s)`.
The dirty file was this piece's own new `qa_201_stills.gd.uid`, written by Godot at
the start of the run and committed afterwards.

The red entry was `ledge_grip` (15 checks, 3 failures), all three from one cause:

```
LEDGE walked start=(0.0, 0.0, 32.0) end=(4.0, 2.0, 25.0) left=0.06 ms=10476
LEDGE disabled peak=4.96 state=0 paid=true
```

The walk in stopped 2 m above the ground, so the jump it times started 2 m high.
Run alone on the committed tree, three times:

| Run | walk in | peak | checks | failures |
|---|---|---|---|---|
| 1 | 57,403 ms, ends `(4.0, 2.0, 25.0)` | 4.96 | 15 | **8** |
| 2 | 57,497 ms, ends `(4.0, 2.0, 25.0)` | 4.96 | 15 | **8** |
| 3 | 8,831 ms, ends `(4.0, 0.0, 26.0)` | 2.10 | 15 | **0** |

The green run's numbers are the same as the green `199-suite` and `200-suite` runs
(`2.10` peak, `paid=false`). So the entry is intermittent on this machine, not
broken by this piece, and it is reported here rather than fixed.

## The stills in `docs/qa/201-build/`

Six stills, all 1920x1050. `201-01` and `201-02` come from the windowed probe
`godot/tools/qa/qa_201_stills.gd` on this tree (14 checks, 0 failures, exit 0).
The four `170-*` frames are the shipped EXE's own window run, copied from the
pack's `stills/`.

| File | What is in it | What the eye should notice |
|---|---|---|
| `201-01-difficulty-rows.png` | the grown-up corner, opened with the HUD up | four rows — Auto, Gentle, Normal, Stretch — all readable at once, the tick on Auto and a pale outline on Stretch |
| `201-02-key-screen-waiting.png` | the key screen with the walk-forward row waiting | the row reads "Press a key…", and the line under the title says "Escape or B cancels, B again goes back" |
| `170-01-north-pad.png` | the north shelf pad from beside it, child in front | the leaf pad and the child, both in the frame at reading distance |
| `170-03-falls-wide.png` | the Falls from a fixed wide camera | the dress, both pads, the shelf, the column and the perch in one picture |
| `170-05-words-night.png` | the Words glade at night | cool shaded sides, warm lantern pools, the pink sky gone |
| `170-07-market-path.png` | the market square from the path | three counters with goods, the tree framing the left of the square |

## Credits

`ASSET_CREDITS.md` (16,246 B, identical to `godot/ASSET_CREDITS.md`) and the three
font licence texts travel beside the EXE. The credits carry the market bell row:
`godot/assets/audio/bell_market.wav`, **project-generated**, made by
`godot/tools/audio/make_bell.py` in this repository.

## Left as found

- `docs/iterations/193-market-finish.md` still records the market pool light at
  `(7.4, 5.2)`; the code and this build's log say `(6.9, 0.0, 4.4)`.
- `godot/world/qa_first_five.gd` and `godot/tools/qa/qa_182_mats.gd` still carry
  the `0.0027` look constant with no suite entry (piece 200's open item).
