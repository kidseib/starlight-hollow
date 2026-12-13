# 170 — the 11.42 build

A Windows build with every pass that landed since 11.41, proven from inside the
shipped pack. Stamped after an independent audit, with the audit's fixes in it.

## The folder

`godot/build/windows-11.42-pads/`, eight flat files, no subfolders — the same set
as `windows-11.41-toys/`:

```
ASSET_CREDITS.md  BUILD.txt  LICENSE-DejaVu.txt  OFL-Fredoka.txt
OFL-Nunito.txt  SHA256SUMS  STAMP.md  StarlightHollow.exe
```

| Thing | Size | SHA-256 |
|---|---|---|
| `StarlightHollow.exe` | 207,704,952 B | `c1dbd12e61a09fe84890feaf98b2394bf9e2b681c1c62e4c505f77f4c3074a09` |
| `StarlightHollow-ally-11.42.zip` | 131,699,639 B | `d6dcaf55e8b5623bbaea23710488ff111424b9a68831a6476fe76ef66d14a5bd` |

Ally zip: `godot/build/StarlightHollow-ally-11.42.zip`, the same eight flat names.
`windows-11.41-toys/` and `StarlightHollow-ally-11.41.zip` are untouched
(`2a4a94f4…`, 131,650,989 B). `sha256sum -c SHA256SUMS` inside the folder: all
seven files OK.

**The EXE comes from a commit.** Commit `f80a4d3`, tree clean at the export.
Version string is `godot-alpha.11.22`, the same string 11.41 shipped; the build is
called 11.42 by its folder and zip, and `STAMP.md` says so.

## The build path is the same one

- Preset `Windows Desktop`, `export_filter="all_resources"`,
  `binary_format/embed_pck=true`. `git diff 23de9ce..f80a4d3 -- godot/export_presets.cfg
  godot/project.godot` is empty, so the preset and every rendering setting are
  byte-identical to the ones that made 11.41.
- Credits and licences are byte-identical to 11.41 (`791969d6…` credits,
  `7a083b13…` DejaVu, `5c9e7eee…` Fredoka, `580df76c…` Nunito).
- 11.42 is **49,928 bytes larger** than 11.41: the three dress passes add meshes
  and materials, and the packaged route adds a script. No voice or music changed.

## Boot

Both runs are the **exported EXE**, with a throwaway data root, so no player save
is touched.

| Boot | Command tail | Result |
|---|---|---|
| Headless | `--headless --qa-build-170` | **exit 0**, 35 checks, 0 failures |
| Window | `--qa-build-170 --resolution 1920x1080 --qa-no-focus-pause` | **exit 0**, 36 checks, 0 failures |

Engine line, both runs: `Godot Engine v4.7.2.stable.official.ed1daf0bf`. The
window added
`OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics`,
window 1920x1050.

The Falls builds from the shipped pack in **732 ms** (headless) and **871 ms**
(window), measured from the travel call to the new island being in place.

The window run has one more check than the headless run. The 36th is the dress
bed, and a headless run cannot spend it: the dummy renderer keeps no readable
instance transforms, so every piece would read at the origin. The log says
`beds unmeasured reason=headless` there instead of printing a green number about
nothing.

## The new content is in the pack

Every line below is printed by the exported EXE.

```
BUILD170_SHELF at=(4.20, 0.29, 24.00) top=3.191
BUILD170_PAD id=pad-shelf-south at=(7.000, 0.262, 24.000) ground=0.262 aim=(4.2, 3.190524, 24.0)
BUILD170_PAD id=pad-shelf-north at=(7.000, 0.221, 20.200) ground=0.221 aim=(4.2, 3.190524, 24.0)
BUILD170_PAD id=pad-trail at=(9.200, 0.328, 28.400) ground=0.328 aim=(inf, inf, inf)
PASS the shipped pads stand in the tree before the Falls dress (pad 21, dress 26)
BUILD170_PAD_FLIGHT pad=south rise=3.819 peak=4.201 landed=3.211 miss=0.236 descent=-5.22 grabs=0 launches=1
BUILD170_PAD_FLIGHT pad=north rise=3.819 peak=4.160 landed=3.211 miss=0.435 descent=-5.22 grabs=0 launches=1
BUILD170_WIND column=(11.0, 0.242756, 24.0) base=0.243 cap=6.993 start=1.643 one_s=3.158 ride=4.238 climb=2.595 caught=1
BUILD170_DRESS id=falls nodes=7 instances=478 measured=true
BUILD170_BED id=falls radius=1.6 vertex_in_bed=0 tall_in_bed=0 closest_vertex=1.672 at=(8.30, 0.68, 21.26)
BUILD170_DRESS id=words nodes=8 instances=656
```

- **Both pads stand at their new spots**, 0.000 m from (7.0, 24.0) and
  (7.0, 20.2), and both aim at the shelf top's centre (4.2, 3.190524, 24.0). The
  trail pad still aims nowhere.
- **The pads are in the tree before the dress** in the shipped pack, not just in
  the editor: pad index 21, dress index 26. That is the 169 scene-order change,
  and it holds in the pack.
- **A child who touches nothing lands on the top from either pad**: feet at
  3.211 m on a 3.191 m top, **0.24 m** from the centre from the south pad and
  **0.44 m** from the north pad, one launch each, no grab, 5.22 m/s at the floor.
  3.82 m of rise, and a jump peaks 2.88 m.
- **The wind still lifts**: 2.59 m in 1.6 s, one catch, peak 6.80 m under the
  column's 6.99 m cap.
- **The Falls dress exists and keeps the beds clear**: 478 instances in 7 draws.
  Measured on the meshes' own vertices, **0 stand inside 1.6 m of any pad bed**,
  the closest at **1.672 m**. The Words dress carries 656 instances in 8 nodes.
  The Peaks dress is not counted by this route; its probe is `qa_166`.

`qa_169_pad_bed`, run windowed on this tree: **6 checks, 0 failures**, 0 vertices
near any bed on all three pads.

## Stills from the exported run

`docs/qa/170-build/`, 1920x1050, taken through the exported game's own viewport,
with the HUD hidden so no caption band covers the subject:

| File | Bytes | What it shows |
|---|---|---|
| `170-01-meadow-pads-sign.png` | 922,182 | the north pad from the real chase camera, 2.9 m away, the leaf bed clear of grass and stone, the shelf behind it |
| `170-02-meadow-sun-wheel-air.png` | 1,123,146 | the same flight frozen at its top (3.92 m): she is in the air, the leaf pad she left is below her, the shelf left and the wind column right |
| `170-03-falls-wide.png` | 1,312,642 | the Falls from the south-west: mill wheel, shelf with the child beside it, both pads, the wind ring and the stone perch |
| `170-04-words.png` | 1,161,791 | the Words glade at dusk down the worn way, straw tussocks and coral bushes on both sides |

## The suite

The export preset excludes `tests/*` and `tools/*`, so the shipped pack cannot run
the suite: the tests run in the editor **on the build commit**, and the packaged
runs above are the EXE evidence.

```
godot/build/qa/170-suite3/: 63 entries, 63 ok, 0 fail, 2,939 PASS lines, 0 FAIL
SUITE PASSED, suite3_exit=0, -Out build/qa/170-suite3 (commit f80a4d3)
```

`north_walk` 16/0, `bounce_pad` 46/0, `touch_arc` 16/0, `ledge_grip` 15/0,
`third_person` 44/0, `wind_lift` 25/0, `pad_arc` 30/0 — all inside that run.

**`north_walk` is not deterministic.** In the first suite run of this piece
(`170-suite1`) it went red with 3 failures while three windowed QA runs of mine
were using the same CPU. The audit reproduced a red under load twice, once with
a pad firing on the walk in (`1 launches`, closest 1.01 m): the dodge loop swept
her round the shelf into the south pad's trigger. On a quiet machine it passes —
16/0 alone twice, 16/0 in runs 2 and 3. So the pull-up's walk is proven on an
unloaded machine, and the probe's final leg is fragile under load. The probe was
not changed: tuning a test to pass is not a build.

## What is not proven

- **Nobody has played it.** No hands, no child, no pad, no touch screen. A green
  boot means the file runs and the checks pass.
- **One window run**, on this machine and its AMD adapter. Not the ROG Ally.
- **The suite is editor-side**, as above. The EXE proof covers the pads, the
  shelf landing, the wind, the three dress passes, the scene order and four
  stills, not the whole game.
- **`north_walk` under load**, as reported above.
- **No frame timing on this build.** The dress costs 7 draws in the Falls and 8
  in the Words; no frame time was taken on this EXE, and the Peaks draw count is
  not recorded anywhere.
- **`qa_169_pad_bed` and `qa_166`/`qa_167` window probes** have no entry in
  `run_suite.sh`; they were run by hand for this note.
