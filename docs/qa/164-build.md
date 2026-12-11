# 164 — a build a child can hold

The first Windows build that carries the two new ways to move (162) and the moved
shelf pad (163), checked on the exported EXE and not just in the editor.

## The folder

`godot/build/windows-11.41-toys/`, eight flat files, no subfolders — the same set
as `windows-11.40-hold/`:

```
ASSET_CREDITS.md  BUILD.txt  LICENSE-DejaVu.txt  OFL-Fredoka.txt
OFL-Nunito.txt  SHA256SUMS  STAMP.md  StarlightHollow.exe
```

| Thing | Size | SHA-256 |
|---|---|---|
| `StarlightHollow.exe` | 207,655,024 B | `2a4a94f4bdbc0657730497bfb6a1366b9ddac4e832300f2af148c6f77aef96b8` |
| `StarlightHollow-ally-11.41.zip` | 131,650,989 B | `22107831f82c9390d7c18fed06f912547c4a1f7acaf0acd46eb988a5c7a3387c` |

Ally zip: `godot/build/StarlightHollow-ally-11.41.zip`, the same eight flat names.
`windows-11.40-hold/` and `StarlightHollow-ally-11.40.zip` are untouched
(`997659db…`, 121,974,412 B). `sha256sum -c SHA256SUMS` inside the folder: all
seven files OK.

## The build path is the same one

- Preset `Windows Desktop`, `export_filter="all_resources"`,
  `binary_format/embed_pck=true`. `git diff 3e8c424..HEAD -- godot/export_presets.cfg
  godot/project.godot` is empty, so the preset and every rendering setting are
  byte-identical to the ones that made 11.40.
- `godot/tools/qa/windows/build.ps1` wrote the EXE, unchanged.
- Quality is the default: GL Compatibility, MSAA 1, debanding on, no shadow maps,
  no screen-space effects. Same as 11.40.
- Credits and licences are copied from `godot/ASSET_CREDITS.md` and
  `godot/assets/fonts/`; their hashes match the 11.40 folder exactly
  (`791969d6…` credits, `7a083b13…` DejaVu, `5c9e7eee…` Fredoka, `580df76c…`
  Nunito).

**11.41 is 9.38 MB larger than 11.40 and the toys are not the reason.** The
loudness pass (161, commit `6065a93`) re-encoded all **833** voice Oggs, and it
landed after the 11.40 build. 11.41 carries 161 as well as 162 and 163.

## Audit, before stamping

One independent pass read the build, the preset and the probes first. It found
three real things, all fixed before the stamp:

1. **The packaged proof was red.** It shot the wind still 3.2 s into the ride,
   after she had already topped out (`ride=6.77` against `cap-0.3=6.69`), so
   `in_wind` was false by design. The driver now shoots inside the column at
   1.6 s and then samples the whole rest of the hold to prove the cap.
2. **The windowed run photographed the veil.** In a window the cold open finishes
   behind its cover, so the pad never fired (`rise 0.00, launches 0`) and the pad
   still was the cover. The driver now waits for real control, with a 60 s
   guard, before it measures or shoots.
3. **The pad still framed the open field.** It now uses a fixed camera 3.8 m east
   and 3.2 m south of the pad at 1.9 m, looking at the leaf bed.

It also noted, and this build does not fix: `qa.ps1 -Fast` no longer finds the
slow entries, because the guard line in `run_suite.sh` is now quoted
(`if [ "$FAST" -eq 0 ]`) and the parser looks for `FAST -eq 0`. Full runs are
unaffected — all 62 entries still run — but `-Fast` would now run the three slow
campaigns too. Recorded as a harness gap.

## Boot

Both runs are the **exported EXE**, with a throwaway data root, so no player save
is touched.

| Boot | Command tail | Result |
|---|---|---|
| Headless | `--headless --qa-move-toys` | **exit 0**, 14 checks, 0 failures |
| Window | `--qa-move-toys --resolution 1920x1080 --qa-no-focus-pause` | **exit 0**, 14 checks, 0 failures |

First line of the engine, both runs:

```
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org
```

The window added the real adapter line:

```
OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics
```

World build: the Falls is built from the shipped pack in **`falls_build_ms=914`**
(window) and **`818`** (headless), measured from the travel call to the new island
being in place.

## The toys are in the shipped build

Every line below is printed by the exported EXE.

```
PASS the exported build hands the child control (active=true)
PASS the exported build reaches the Meadow
PASS the exported build reaches Tallybrook Falls
PASS the shipped Falls carries three leaf pads (3)
PASS the shipped Falls carries the wind column
TOYS_PAD_EXPORT pad=(7.0, 0.261894, 24.0) ground=0.26 before=0.38 peak=5.22 rise=4.84 launches=1
PASS the shipped pad fires once on one landing
PASS the shipped pad throws her far above a jump (4.84 m)
TOYS_WIND_EXPORT column=(11.0, 0.242756, 24.0) base=0.24 cap=6.99 start=1.64 one_s=3.19 ride=4.30 climb=2.66 caught=1 lift=1.80
PASS the shipped wind holds her inside the column
PASS the shipped wind lifts her (2.66 m in 1.6 s)
PASS the shipped wind stops at its cap (peak 6.80, cap 6.99)
PASS the shipped wind lets go cleanly (1 releases)
```

The **pad** throws her **4.84 m** (0.38 → 5.22 m) with one launch, in the
shipped build, against the 2.88 m apex of a jump. The **wind** climbs her
**2.66 m in 1.6 s** and stops at its cap; the peak in the whole ride is
**6.80 m** against the column's **6.99 m**, so the work keeps her inside the
world. She catches once and is released once.

## The pad and touch bindings in the exported binary

Read from `InputMap` inside the running EXE, not from the source file:

```
INPUT action=jump  keys=["Space"]          pad=["0"]        (A)
INPUT action=view  keys=["V"]              pad=["10"]       (RB)
INPUT action=zap   keys=["E","mouse1"]     pad=["2"]        (X)
INPUT action=tool  keys=["Q","mouse2"]     pad=["1"]        (B)
INPUT action=pause keys=["Escape"]         pad=["6"]
INPUT action=start keys=["Enter"]          pad=["0"]
PASS the exported binary binds jump to the pad's A button (the wind needs the hold)
PASS the exported binary binds the view toggle to a pad button
```

The pad needs no button of its own: she lands on it. The wind needs the jump
hold, and that is A on the pad and Space on the keyboard, both in the binary.
Touch is code, not an action map (`qa_touch_arc` taps the real buttons), and no
touch file is filtered by the preset.

## Stills from the exported run

`docs/qa/164-build/`, 1920x1050, taken through the exported game's own viewport:

| File | Bytes | What it shows |
|---|---|---|
| `164-01-shelf-pad-exported.png` | 1,003,525 | the leaf pad where it stands, seen from a fixed camera 3.8 m east and 3.2 m south of it at 1.9 m up |
| `164-02-wind-ride-exported.png` | 810,744 | the child riding the wind from behind, in the column, with the stone perch on the right |

## The suite

The export preset excludes `tests/*` and `tools/*`, so the shipped pack cannot
run the suite: the tests run in the editor **on this commit**, and the packaged
run above is the EXE evidence. Both are reported.

```
godot/build/qa/164-suite/: 62 entries, 62 ok, 0 fail, 2,908 PASS lines, 0 FAIL
SUITE PASSED, suite_exit=0, -Out build/qa/164-suite (commit 23de9ce)
```
`qa_bounce_pad` 31 checks 0 failures, `qa_wind_lift` 25 checks 0 failures,
`ledge_grip`, `third_person`, `pad_arc`, `touch_arc` all ok in the same run.

## Perf

`qa_162_cost` measured the two toys at **0.12 ms** a frame in the editor
(12.20 ms with them, 12.08 ms without, 82 fps on that stand), against the
22.22 ms 45 fps floor. The windowed run here is a boot and capture, not a frame
sample, so this build adds no new frame number.

## What is not proven

- **Nobody has played it.** No hands, no child, no pad, no touch screen. A green
  boot means the file runs and the checks pass; it does not say the pad feels
  springy or the wind feels gentle.
- **One window run**, on this machine, with its own AMD adapter. Not the ROG
  Ally, not Windows on a handheld's screen or its sticks.
- **The suite is editor-side** (see above). The EXE proof covers the toys, the
  input map, the Meadow, the Falls and two stills, not the whole game.
- **The pad still is a staged camera**, not a child's view, and shows no child.
- **No frame pacing on this build.** The 0.12 ms cost is from 162's editor probe.
