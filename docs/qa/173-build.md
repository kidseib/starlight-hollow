# 173 — the 11.43 build

A Windows build with every pass that landed after 11.42, proven from inside the
shipped pack. Stamped only after an independent audit, with the audit's fixes in
it.

## The folder

`godot/build/windows-11.43-falls/`, eight flat files, no subfolders — the same set
as `windows-11.42-pads/`. The EXE and `BUILD.txt` come from the export; the other
six are added at the stamp:

```
ASSET_CREDITS.md  BUILD.txt  LICENSE-DejaVu.txt  OFL-Fredoka.txt
OFL-Nunito.txt  SHA256SUMS  STAMP.md  StarlightHollow.exe
```

| Thing | Size | SHA-256 |
|---|---|---|
| `StarlightHollow.exe` | 207,705,512 B | `6ef098069eb0eb1d3da07b23929f2177726ce67cd942ea33535d31ee1824e43c` |
| `StarlightHollow-ally-11.43.zip` | 131,700,933 B | `b472ff9dcbca0de03aeef0432f5c26a80695acd445fdf614c0ae6ba1af9ad69d` |
| `windows-11.42-pads/` (untouched) | 207,704,952 B | `c1dbd12e…c3074a09` |

The ally zip holds the same **8 flat entries** and no folder: `ASSET_CREDITS.md`,
`BUILD.txt`, `LICENSE-DejaVu.txt`, `OFL-Fredoka.txt`, `OFL-Nunito.txt`,
`SHA256SUMS`, `STAMP.md`, `StarlightHollow.exe`. `windows-11.41-toys/` and the
11.41 zip are also untouched (`22107831…`, 131,650,989 B), as is the 11.42 zip
(`d6dcaf55…`).

The EXE is **560 bytes larger** than 11.42: the 54-flag Falls apron is one more
batched mesh, and nothing else in the pack changed size.

**The EXE comes from a commit.** Commit `918625e`, tree clean at the export.
Version string is `godot-alpha.11.43`, read back from the shipped build itself
(`BUILD170_EXPORT … version=godot-alpha.11.43`).

## Version copies

| Copy | Value | Who reads it |
|---|---|---|
| `godot/VERSION` | `godot-alpha.11.43` | `.github/workflows/godot-playtest.yml`, tags the release |
| `godot/project.godot` → `application/config/version` | `godot-alpha.11.43` | the engine and every packaged build |
| `godot/build/windows-11.43-falls/BUILD.txt` and `STAMP.md` | `godot-alpha.11.43` | the player and the playtester |

There is no third live copy. `package.json` carries the archived web track's
scheme (`0.1.5-beta.48`), `godot/export_presets.cfg` has no version key, and the
old worktree `.worktrees/165-pad/` holds its own stale checkout that this build
does not read.

## The build path is the same one

- Preset `Windows Desktop`, `export_filter="all_resources"`,
  `binary_format/embed_pck=true`; `godot/export_presets.cfg` is unchanged since
  the 11.41 build.
- Credits and licence texts are byte-identical to 11.42 (`791969d6…` credits,
  `7a083b13…` DejaVu, `5c9e7eee…` Fredoka, `580df76c…` Nunito).

## Boot

Both runs are the **exported EXE**, with a throwaway data root, so no player save
is touched.

| Boot | Command tail | Result |
|---|---|---|
| Headless | `--headless --qa-build-170` | **exit 0**, 35 checks, 0 failures |
| Window | `--qa-build-170 --resolution 1920x1080 --qa-no-focus-pause` | **exit 0**, 36 checks, 0 failures |

The boot logs are `/tmp/b173h.log` and `/tmp/b173w.log` (the window shot files are
in `godot/build/qa/173-boot-w/`). Engine line, both runs:
`Godot Engine v4.7.2.stable.official.ed1daf0bf`. The
window added
`OpenGL API 3.3.0 Core Profile Context 26.20.15.14.261022 - Compatibility - Using Device: ATI Technologies Inc. - AMD Radeon Graphics`,
window 1920x1050. The Falls builds from the shipped pack in **746 ms** (headless)
and **761 ms** (window), against 732 ms and 871 ms on 11.42.

The window run has one more check than the headless run. The 36th is the dress
bed, and a headless run cannot spend it: the dummy renderer keeps no readable
instance transforms, so the log says `beds unmeasured reason=headless` there
instead of printing a green number about nothing.

## The new content is in the pack

Every line below is printed by the exported EXE.

```
BUILD170_SHELF at=(4.20, 0.29, 24.00) top=3.191
BUILD170_PAD id=pad-shelf-south at=(7.000, 0.262, 24.000) ground=0.262 aim=(4.2, 3.190524, 24.0)
BUILD170_PAD id=pad-shelf-north at=(7.000, 0.221, 20.200) ground=0.221 aim=(4.2, 3.190524, 24.0)
BUILD170_PAD id=pad-trail at=(9.200, 0.328, 28.400) ground=0.328 aim=(inf, inf, inf)
BUILD170_DRESS id=falls nodes=8 instances=532 measured=true
BUILD170_BED id=falls radius=1.6 vertex_in_bed=0 tall_in_bed=0 closest_vertex=1.672 at=(8.30, 0.68, 21.26)
BUILD170_PAD_FLIGHT pad=south rise=3.819 peak=4.201 landed=3.211 miss=0.236 descent=-5.22 grabs=0 launches=1
BUILD170_PAD_FLIGHT pad=north rise=3.819 peak=4.160 landed=3.211 miss=0.435 descent=-5.22 grabs=0 launches=1
BUILD170_WIND column=(11.0, 0.242756, 24.0) base=0.243 cap=6.993 start=1.643 one_s=3.158 ride=4.238 climb=2.595 caught=1
BUILD170_DRESS id=words nodes=8 instances=656
```

- **The apron is in the shipped pack**: the Falls dress is **8 batches and 532
  pieces**, against 7 and 478 on 11.42. That is the 171 pass (`FallsPathApron`,
  54 worn flags) and nothing else moved.
- **The pads and the wind are unchanged to the digit**: both shelf pads stand at
  their 11.42 spots and aim at (4.2, 3.190524, 24.0), the trail pad still aims
  nowhere, a child who touches nothing still comes down at 3.211 m on the 3.191 m
  top (0.24 m and 0.44 m from the centre, one launch, no grab, -5.22 m/s), and the
  wind still lifts 2.59 m in 1.6 s to a 6.80 m peak under its 6.993 m cap.
- **The beds are still clear with the apron in**: **0 dress vertices inside 1.6 m
  of any pad bed**, closest **1.672 m** — the same numbers 11.42 printed, measured
  through the same vertex test, not a box.
- The Words dress is still 656 instances in 8 nodes.

## Stills

`docs/qa/173-build/`, 1920x1050, from this exact tree, with the HUD hidden so no
caption band covers the subject. The probe `godot/tools/qa/qa_173_stills.gd` ends
`7 check(s), 0 failure(s)`: 8 draws / 532 pieces read out of the live Falls, and
each still checked for a hidden HUD.

| File | Bytes | What it shows |
|---|---|---|
| `173-01-falls-arrival-wide.png` | 1,275,320 | the Falls arrival stand in the chase view: the paved way in, the worn way and the steps up to the wheel |
| `173-02-falls-play-distance.png` | 1,257,780 | a few steps in, at the size a child reads the flags |
| `173-03-north-pad.png` | 1,007,820 | the north leaf pad filling the middle, from a fixed camera 3.8 m away, mill wheel and kerb behind |
| `173-04-words.png` | 1,263,191 | the Words glade at dusk down the worn way |

## The suite

The export preset excludes `tests/*` and `tools/*`, so the shipped pack cannot run
the suite: the tests run in the editor **on the build commit**, and the packaged
runs above are the EXE evidence.

```
godot/build/qa/173-suite1/: 64 entries, 64 ok, 0 fail, 2,945 PASS lines, 0 FAIL
SUITE PASSED
godot/build/qa/173-suite2/: 64 entries, 63 ok, 1 fail, 2,939 PASS lines
SUITE FAILED: 1 script(s)
```

Those are the runner's own lines. Both suite commands were piped through `tail`,
so no suite exit code was read; only the pass/fail summary below is claimed. The
suite ran on the engine and game code of `918625e`; the only test-side change
after run 1 was the stills probe, which no suite entry loads.

**Run 2 is red on `north_walk`**, and this is reported, not hidden. In that run the
probe's walk in came within **1.01 m** of the south shelf pad's centre, inside its
**1.02 m** trigger, so the pad fired (`launches=1`) and the pull-up checks that
follow could not run. Alone on a quiet machine the same probe reads **16 checks,
0 failures, 6 s**, twice, with `launches=0 min_gap=2.77`. The pad did what it is
built to do, so the fault is in the probe's corridor, not the game; **what moves
her nearer inside the suite is not diagnosed**. It was not tuned away: a route
change is the owner's call.

## What is not proven

- **Nobody has played it.** No hands, no child, no pad, no touch screen. A green
  boot means the file runs and the checks pass.
- **One window run**, on this machine and its AMD adapter. Not the ROG Ally.
- **The suite is editor-side**, as above. The EXE proof covers the pack's pads,
  both landings, the wind, the Falls and Words dress counts, the bed clearance and
  the version string — not the whole game.
- **The look score is 171's number, not this build's.** 0.130 → 0.135 with 112
  colours was measured windowed on the 171 tree with `qa_look_play`; this build
  did not re-run that probe.
- **No frame timing on this EXE.** 171's cost (12.55 / 12.64 / 12.76 ms with the
  dress shown) is one desktop with vsync, not this binary.
- The apron is **flat paving with no collider**, so a child walks over it as
  grass. It was checked for bed clearance and path clearance, not for a trip.
- **The suite is green once, not twice.** `north_walk` went red in run 2 with the
  cause measured above; it passes 16/0 alone.
