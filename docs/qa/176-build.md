# Build 11.44 — the hand-over build

Cut from `07ef297` on `godot-development` with a clean tree, on 2026-12-11.
Version `godot-alpha.11.44` (`godot/VERSION` and `godot/project.godot`), engine
Godot 4.7.2-stable official, `gl_compatibility`.

## Numbers

| Item | Value |
| --- | --- |
| Folder | `godot/build/windows-11.44-story/` (8 flat files) |
| `StarlightHollow.exe` | 208,472,880 bytes |
| EXE sha256 | `80248d8102cd631b5843949c4f8b813f4f35fc3b9162904e7cbe0c964250ec95` |
| `SHA256SUMS` | 7 entries: EXE, `BUILD.txt`, `ASSET_CREDITS.md`, three licences, `STAMP.md` |
| `sha256sum -c SHA256SUMS` | **7 of 7 OK** |
| Ally zip | `godot/build/StarlightHollow-ally-11.44.zip`, 132,395,415 bytes |
| Zip sha256 | `47cc8ecd6db77a1f4a8222c655d5541fa294e67f21777eaf2e696a22787a184e` |
| Zip entries | 8, all flat, no folder prefix |
| `sha256sum -c` inside the unzipped copy | **7 of 7 OK** |

## Boots from the exported folder

- Headless:
  `StarlightHollow.exe --headless --qa-build-170 --data-root=<tmp> --qa-out=<tmp>`
  → exit **0**; `BUILD170_EXPORT engine=4.7.2-stable (official)
  version=godot-alpha.11.44`; `ok=true checks=35 failures=0`; `falls_build_ms=810`.
  Two shutdown complaints only (`2 resources still in use at exit`,
  `10 ObjectDB instances were leaked`), both present in 11.43.
- Windowed 1920x1080:
  `--audio-driver Dummy --resolution 1920x1080 --qa-no-focus-pause --qa-build-170`
  → exit **0**; `ok=true checks=36 failures=0`; four stills written
  (north pad, pad ride, falls wide, Words), 1920x1050 at 1.16 MB each.

Nothing under `godot/build/` from 11.40 to 11.43 was touched: their folders and
zips keep the dates they had.

## Stills (`docs/qa/176-build/`)

| File | Bytes | sha256 |
| --- | --- | --- |
| `176-01-black-cover.png` | 55,137 | `820833b8…045b35155` |
| `176-02-star-over-cover.png` | 43,008 | `6be78b15…15d947d` |
| `176-03-first-control.png` | 1,269,204 | `44114ebf…1184f1e` |
| `176-04-lantern-dark.png` | 1,254,970 | `cb86b54c…b77d53147` |
| `176-05-lantern-lit.png` | 1,263,845 | `2b030483…ae79ff25` |

Shot by `godot/tools/qa/qa_176_stills.gd` (11 checks, 0 failures). The first shot
is black with the star and the first spoken line's caption; the second is the
cover fading onto the meadow with the same line still up.

## What the sweep cost, measured

`PERF warm` stage times from `build/qa/176-run1.log`, before and after:

| Stage | Before (ms) | After (ms) |
| --- | --- | --- |
| audio | 859 | 670 |
| unhide + first draw | 9 → 11,036–12,118 in the ring poses | 9 (8 of 905 nodes, 8 m) |
| ring views | 12,118 (90 poses) | 2,028 (8 poses: 2 close + 2 warm points) |
| labels | 291 | 216 |
| lessons | 167 | removed |
| path | 170 | removed |
| hud | 194 | 136 |
| previews | 808 | 667 |
| **total** | **14,620** | **3,730** |

The unhide step is where the time was: with no unhide at all the ring fell to
85 ms, and 18 poses cost 11,036 ms against 6 poses at 10,719 ms, so the pose
count was never the cost. The cover now lifts at 2.8–4.2 s while the sweep
finishes behind it, and the pre-control beat is 4.8 s instead of 7.0 s.

## Control arrival, three runs

Same probe (`qa_175_story`), three runs, `build/qa/176-final1..3.log`:

| Run | Control (ms) | Cover veil (ms) | Probe |
| --- | --- | --- | --- |
| 1 | **7,524** | 3,730 | 20 checks, 0 failures |
| 2 | **7,652** | 3,862 | 20 checks, 0 failures |
| 3 | **7,605** | 3,810 | 20 checks, 0 failures |

The stills probe, run four more times for the images, reported control at 7,168,
7,429, 7,607 and 7,618 ms. The target was under 10 s.

## Still not proven

- **No full suite on this tree.** The last full runs are `175-suite1`/`-suite2`:
  64 entries each, 3,012 PASS lines each, and **`Opening smoke: 4 failure(s)`** in
  both — red on the old cold open. That test is fixed and reports
  `Opening smoke: 0 failure(s)` here, but the other 63 entries were not re-run.
- The night's pull-back is measured, not visible: the lit and dark stills differ
  by the lantern's glow, not by fog or ambient.
- Moss is still `af_heart`, the narrator's voice, so the "cast of four" is three
  voices and a nickname.
