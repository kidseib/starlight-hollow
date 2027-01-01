# Starlight Hollow godot-alpha.11.129 - build notes (piece 739)

Build folder: `StarlightHollow-11.129-2027-01-01` (stamp
`C:\Users\error\freebuff\build\StarlightHollow-11.129-2027-01-01`, Desktop copy
`C:\Users\error\Desktop\StarlightHollow-11.129-2027-01-01`, ally zip
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-ally-11.129.zip`).
Date is UTC (2027-01-01).

## Source

- Start HEAD `b5d31f0` (piece 738 audit record) = `origin/godot-development`,
  tracked tree clean after pull.
- Docs fixes commit `b5fc795` (`docs(qa): 739 fixes the 738 audit record low
  items in the 735 and 737 records`): `docs/qa/735-hollow-read-fixes.md` and
  `docs/qa/737-hollow-camera-aim-fixes.md` only.
- Version bump commit `da66fe6` (`chore(release): bump version to
  godot-alpha.11.129`), pushed: `godot/VERSION` and the single `config/version`
  line of `godot/project.godot` (`godot-alpha.11.128` -> `godot-alpha.11.129`).
  Nothing else in that file. No other product file changed: no pin, bar,
  threshold, preset, allowlist or test.
- Gate head / export commit `da66fe6`: no commit between the bump, the gate
  and the export.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.129` (`core.autocrlf=false`): 2027-01-01 15:33:51
  UTC - 16:30:03 UTC (56 min 12 s).
- Version string `godot-alpha.11.129`, read back from the EXE in the packed
  boots and from inside the pack.
- `godot/tools/qa/windows/pack_allowlist.txt` unchanged.

## What is new in 11.129 since 11.128

Since the 11.128 build commit (`34164cf`) the product delta to the bump commit
(`git diff --numstat 34164cf..da66fe6 -- . ':(exclude)docs'`) is two version
lines and three code files carrying pieces 735 and 737:

| File | Lines | Change |
| --- | --- | --- |
| `godot/player/explorer.gd` | +144/-6 | 735: inside-box moon aim facing test (20 degree cone) and the moon stones join `camera_ignored_solids` for the chase arm and eye push. 737: the inside-box gate tests the visible moon face (`_inside_visible_distance`, `_ray_sphere_distance`, `INSIDE_FACE_MARGIN`), the first-person override lets the nearer visible moon/ring beat another target under the reticle, and `chase_camera_stone_fraction` stops the chase boom on the near side of a moon stone. |
| `godot/world/adventure/island_runtime.gd` | +37/-4 | 735: six court orb seats `GlowSeat0..5` and stems `GlowStem0..5` under the existing `Glow0..5`, same material and batch (no new material, batch, collider, light or shadow). 737: each `MoonSolid0..5` body has two exact shapes, `StoneShape` (visible stone radius and height) and `FootShape` (radius + 0.14 m, height 0.24 m; 6 bodies, 6 -> 12 shapes). |
| `godot/world/adventure/landmark_art.gd` | +10/-1 | 737: the moon landmark stores `wonder_face_centre`, `wonder_face_radius = 1.26` and `wonder_face_orbs` (7 ring orbs) as metadata. |
| `godot/VERSION`, `godot/project.godot` | +1/-1 each | bump to `godot-alpha.11.129`. |

No new mesh, material, light or shadow caster. Hollow-only scope: every other
zone and asset is byte-identical to 11.128. Declared cost: +6 collision shapes
(6 moon-stone bodies, now 12 shapes), Hollow only; +12 merged dress pieces
(6 seats, 6 stems, already in the 735 source and in 3 unchanged batches). Pins
measured on 11.129: Hollow bodies 198, camera occluders 122, lights 9, shadow
casters 306 (277/6/6/17), moon solids 6, dress batches 3, dress
bodies/lights/shadow 0/0/0; draws 374 / 161 / 214 / 275 / 393
(arrival / mid / observatory / wishing / path).

## Gate (full suite on the bumped commit, fresh clone)

`docs/qa/739/scripts/gate-739.sh`: clone `build/starlight-build-11.129`,
`GODOT=<toolchain console exe> QA_LOG_DIR=<clone godot/build/qa/739-gate> bash
godot/tools/qa/run_suite.sh`, no `-Fast`, `core.autocrlf=false`. Ran
2027-01-01 15:33:51 UTC - 16:30:03 UTC (56 min 12 s).

```
suite run 2027-01-01 16:30:03 UTC
commit=da66fe67e4d5d0a775561a8d1ed6fcf2fd58467d
tree=clean
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**127 entries, 5346 PASS lines, 0 FAIL lines, exit 0, `SUITE PASSED`,
tree=clean** (127 `ok` lines and 0 `FAIL` lines in the console;
`gate-status-before.txt` / `gate-status-after.txt` 0 bytes). No flake and no
rerun. Gate `roll_stand` line (`roll_stand-gate.log`): `ROLL688 mesh draws=9
tris=1460 materials=3`; `COST688 frames_seat frames=194 vsync_off=1
before_mean_ms=16.59 lit_frame_ms=16.89 after_mean_ms=16.74 p95_ms=17.09
max_ms=17.64 over_22_2=0`; `QA qa_roll_stand: 116 check(s), 0 failure(s), 193
s`.

## Export and pack (from the clean gate commit)

`bash docs/qa/739/scripts/export-739.sh`, exit 0; the clean clone exported into
`godot/build/windows-11.129-hollow`, and that folder was moved out of the
clone to `C:\Users\error\freebuff\build\StarlightHollow-11.129-2027-01-01`.
Ran 2027-01-01 16:30:31 - 16:31:51 UTC (80 s).

```
GATE OK gate=da66fe67e4d5d0a775561a8d1ed6fcf2fd58467d stamp=da66fe67e4d5d0a775561a8d1ed6fcf2fd58467d entries=127 pass-lines=5346 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built C:\Users\error\freebuff\build\starlight-build-11.129\godot\build\windows-11.129-hollow\StarlightHollow.exe (208,707,728 bytes) godot-alpha.11.129
```

- **Pack counts:** entries 2262, allowlisted 2262, unexpected 0, missing 0,
  forbidden 0 (`PACK OK` from `check_pack.ps1`, `pack-check.log`, exit 0),
  same preset and allowlist as 11.128.
- **Export layout:** 5 flat files (`StarlightHollow.exe`, `BUILD.txt`,
  `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `SHA256SUMS`) plus `licenses/`
  (7 licence texts) = 12 files; `export-flat-files.txt` has 6 entries (5 files
  plus the `licenses` folder), the same list as 11.128. `SHA256SUMS` 11 lines,
  all verified in place.
- **EXE:** **208,707,728 bytes**, SHA-256
  **`62e9468e6081e56fc1cdbff2984452c0bc702fb10dc6baefcdbab17802e6432e`**.
  `BUILD.txt` reads `godot-alpha.11.129` / `StarlightHollow.exe` /
  `208707728 bytes` / `2027-01-01 16:31 UTC`. A rebuild is not
  byte-reproducible (724); this is the hash of the shipped EXE itself.

## Packed boots on the sealed EXE

`bash docs/qa/739/scripts/boots-739.sh`, fresh copy and data root per boot,
Dummy audio, same sealed EXE sha256 `62e9468e...802e6432e`:

| Boot | Exit | Key line | Time | stderr | Version |
|---|---|---|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]` | 28 s | 0 B | `godot-alpha.11.129` |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 9 boot stills, adapter AMD Radeon Graphics | 45 s | 0 B | `godot-alpha.11.129` |
| GL fallback (`--qa-start294 --qa-tag=gl`, `opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=45426 enter_ms=45887 control_ms=52303 veil_ms=2599 frames=759 mean_dt_ms=66.07 worst_dt_ms=38092.93 lum_frames=0 near_black=0 first_lum_ms=-1 first_lit_ms=-1 first_lit_mean=-1.00` | 60 s | 0 B | no version line |

The headless and windowed D3D12 boots each report `version=godot-alpha.11.129`.
The GL fallback boot's `START294` output prints no version string; it runs the
same sealed EXE. Logs: `docs/qa/739/logs/{headless,window,gl-fallback}.log`,
`boot-console.txt`.

## Proof from inside the exported pack

`bash docs/qa/739/scripts/run-739-pack.sh`: engine
`.toolchain/Godot_v4.7.2-stable_win64_console.exe` with `--main-pack
StarlightHollow.exe` (pack SHA-256 `62e9468e...802e6432e`).

`probe_739_pack.gd` (the 733 probe with the expected pack version changed to
`godot-alpha.11.129` and 3 new 739 checks per run): **headless exit 0, 18
checks, 0 failures; windowed 1280x720 D3D12 exit 0, 30 checks, 0 failures.**
Logs `pack-probe-headless.log`, `pack-probe-windowed.log`,
`pack-probe-summary.txt`.

What the pack carries, read back from the sealed pack (windowed run):

```
QA729 pack project_binary=true project_godot=false template=false version_setting=godot-alpha.11.129 engine=4.7.2-stable (official)
QA729 hollow dress node=true draws=3 list=[HollowDressBatch0 HollowDressBatch1 HollowDressBatch2] bodies=0 lights=0 shadow_on=0
QA739 pack court seats=6 stems=6
QA739 pack moon stones ok=6 [0:2/true/true 1:2/true/true 2:2/true/true 3:2/true/true 4:2/true/true 5:2/true/true]
QA739 pack moon metadata=true face_radius=1.26 ring_orbs=7
QA729 hollow world bodies_all=198 camera_occ=122 lights=9 shadow_casters=306 moon_solids=6
QA729 hollow obs at=(10.00,-1.59,23.00) base=true base_r=2.57 base_gap=0.00 target=true tpos=(10.00,1.65,24.08) tlayer=2 wonder=true
QA729 hollow court lanterns=4 targets=2 bells=3 path=5 garland_vis=2 book=true
```

- 737 stone shapes: 6 `MoonSolid` bodies each carry `StoneShape` (visible moon
  stone radius) and `FootShape` (radius + 0.14 m, height 0.24 m).
- 735 orb seats/stems: `GlowSeat0..5` x6 and `GlowStem0..5` x6 present in the
  packed dress.
- 737 moon metadata: centre, radius 1.26, 7 ring orbs.
- Pins: bodies 198, occluders 122, lights 9, moon solids 6; windowed shadow
  casters 306 (headless reports 391 casting nodes, as in 11.128).
- The headless run reads the same lines except the visible shadow-caster count
  and skips the windowed stills.

## Still proof (`docs/qa/739-build/`, 6 PNG)

1280x720 RGB8, windowed D3D12 on the sealed EXE via `--main-pack`, HUD hidden,
from `docs/qa/739/scripts/probe_739_stills.gd` (`stills-739.sh`, exit 0, 11
PASS lines, 0 FAIL, `QA probe_739_stills: 11 check(s), 0 failure(s), 22 s`,
log `stills.log`). Day = `low-tide`, noon = `green-noon`. All 6 were viewed
(900 px JPEG previews of the sealed-EXE PNGs). Poses from the stills log:

1. `739-moon-aim-inside-day.png`, `739-moon-aim-inside-noon.png`: first person
   inside the moon target box, child `(10.00, -1.61, 26.40)`, eye
   `(10.00, -0.19, 26.40)`, aimed down at the visible moon lower rim
   `(10.00, -0.19, 23.00)`. The picture: the pale moon orb fills the top of the
   frame inside the gold ring, the observatory dome below, the tool at lower
   right, lantern posts, a Puff and the meadow behind. 737 fix 1a.
2. `739-moon-stones-day.png`, `739-moon-stones-noon.png`: third person around
   the moon stones, child `(7.35, -1.63, 30.70)`, camera `(8.89, 0.63, 34.82)`
   (4.47 m, full boom), looking at `(7.35, ground + 1.15, 27.45)`. The picture:
   the child in front of the observatory with the moon orb and ring; the six
   purple moon stones stand round it on their wider low foot collars, readable
   on the near-left and right stones; moon disc and small star shapes on the
   stone tops; the gold ring arch behind. 737 stone shapes.
3. `739-west-past-hourglass-day.png`, `739-west-past-hourglass-noon.png`:
   third person pulled back on the west side, child `(2.00, -1.57, 22.00)`,
   camera `(-2.22, 1.25, 22.50)` (4.47 m, full boom, west of the child),
   looking at the moon centre `(10.00, 1.51, 23.00)`; the Hourglass stands at
   `(5.80, 22.50)`, 3.83 m from the child, between the child and the moon. The
   picture: child at centre-left, the Hourglass stand mid-frame beyond the
   child, the moon orb and observatory behind it past the Hourglass, lantern
   posts and the path. 735 orb court and 737 camera context.

Day and noon differ slightly in light and tone. These are scripted stills from
the running game, not a human look.

## Desktop, seal and ally zip

`bash docs/qa/739/scripts/seal-739.sh`: copies the build/boot/pack/stills logs,
the release docs (`START-HERE.txt`, `DEVELOPER-CONSOLE.md`,
`PORTABLE-SAVES.md`), these notes, `CREDITS.md`, the 6 stills (`stills/`) and
the record (`logs/build-11.129-record.md`) into the stamp, writes `SHA256SUMS`,
runs `sha256sum -c` and `seal_check.ps1` on the stamp, copies the folder to the
Desktop, verifies the Desktop copy (sums, `diff -rq`, seal exit 0), moves
`StarlightHollow-11.128-2027-01-01` from the Desktop to `build/old-builds`, and
writes `StarlightHollow-ally-11.129.zip` with 7z from the Desktop copy (then
`unzip -t`). Exact byte totals, sums lines and the zip hash are in
`docs/qa/739-build-11.129.md` and `docs/qa/739/logs/seal-console.log`.

## Seat frame time - 3 runs

`docs/qa/739/scripts/cost-739.sh`: `qa_roll_stand` (windowed 1280x720 D3D12),
alone on the GPU, clean gate clone `build/starlight-build-11.129` at `da66fe6`
(version `godot-alpha.11.129`), fresh data root and out dir per run. No ceiling
or bar raised; bar 16.66 / 16.66 / 16.67 ms (from 735).

| run | `after_mean_ms` | against bar | p95 | max | `over_22_2` | frames | PASS/FAIL | sec |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| 1 | **16.68** | +0.02 | 17.13 | 17.59 | 0 | 195 | 116 / 0 | 179 |
| 2 | **16.66** | 0.00 | 17.15 | 17.54 | 0 | 195 | 116 / 0 | 185 |
| 3 | **16.68** | +0.01 | 17.14 | 17.55 | 0 | 195 | 116 / 0 | 185 |

All three runs exit 0 and read `ROLL688 mesh draws=9 tris=1460 materials=3`;
`before_mean_ms` 16.52 / 16.52 / 16.52; `lit_frame_ms` 16.85 / 16.65 / 16.50;
`add_draws` 5.75 / 5.67 / 5.75 and `add_prims` 662.8 / 626.0 / 691.8 (view-pair
sampling, not a pass bar). Logs `docs/qa/739/logs/seat-{1,2,3}.log`,
`seat-summary.txt`.

## Doc fixes carried in this piece (738 audit low list)

- `docs/qa/735-hollow-read-fixes.md` line 50: the dress-on minus dress-off draw
  delta is +3 in arrival/mid/observatory/path and +2 in wishing only (was "+2
  in mid/wishing"); a line in the top correction note records the fix.
- `docs/qa/737-hollow-camera-aim-fixes.md`: 10 corrections (ring orbs seven;
  function line cite 750, block 771-825; merge off stated with merge-on numbers 140/161 -> 146/161 beside it (the 738 first-pass log reads `third_fired=140/161` before; the 738 audit text and the brief wrote 138); away list precise; the 8 third-person fails: 7
  `current=none`, only `arc150/ring_orb4` Hourglass, visible ring orb 4.59 m /
  Hourglass box 6.20 m, 4.42/5.41 m belong to `lane_north/ring_orb4` first
  person; `lane_north` target-centre ray 3.34 m before and after (735's
after-aim.log `cam_dist=3.38`; 738 camera logs `centre_ray@3.38`), collar
  blocked the steep `moon_top` aim and the camera arm; `eye_live` 0.73/0.74 m
  explained, contact about 0.86 m, push 0.000 holds; before bad-camera-stand
  shows hat, face sliver and coat star; the §3 low note on the stone rule
  casting before the ground clamp, 700/585 samples, cut mean 0.54 m, max
  1.165 / 1.349 m); §10 third-person bullet aligned with the `current=none`
  finding.

## Not proven

- **No human play.** No child or adult played 11.129 or looked at these 6
  stills; the stills were opened by the agent only. All runs used Dummy audio;
  nobody heard any sound or voice line.
- **No physical gamepad or touch input.** Input is injected events only.
- **No ROG Ally or handheld run and no handheld frame rate.** Every number
  comes from this desktop (AMD Radeon Graphics), one screen, D3D12 and the GL
  fallback.
- **No rendered-frame-time measurement in the Hollow camera views.** `COST688`
  covers the Grove stand seat window and stand pair only; the 737 extra chase
  ray and point query and the +6 stone shapes are not timed in a rendered
  Hollow frame.
- **The 737 aim/camera fixes are carried, not re-probed in 739.** The product
  code is unchanged since `e051f47`; 737's own probe, sweep, walks, 731 aim
  16/16, focused 20/0 and 28/0, and the 738 audit's independent reruns (with
  merge on and off) stand as the evidence (record `docs/qa/737-hollow-camera-
  aim-fixes.md`, audit `docs/qa/738-audit-737.md`). In 11.129 they are covered
  by the unchanged source, the full suite, the pack probe (stone shapes, moon
  metadata) and the stills.
- **The camera sweep is 108,864 discrete samples** (6 stones x 7 radii x 12
  angles x 9 pitches x 24 yaws; the brief's "104,864" is a slip) on the probe's
  settle rule, not a continuous proof; the **259 near-surface samples** (camera
  centre within 5 cm of a stone, merge off; 246 merge on) were never viewed
  rendered.
- **Dummy audio everywhere.** Loudness, clipping and mix are unverified by ear.
- **Open items carried:** the raised hoop has no collider (700); the lit hoop at
  noon clips its red channel on the ridge (703); the Peaks crystal at
  `(-12.6, 5.6)` is blocked by an existing scatter tree (706); the Wishing
  court orb seats/stems have no collider and the outer side of the ring can
  clip the 0.19 m seat and 0.51 m stem; `qa_362_words_check` (59/1) and
  `qa_366_falls_check` (52/4) are not in `run_suite.sh`; the perch rail and
  vane have no collider; a hard kill inside the 1.5 s save delay can lose the
  seat flag (693).
