# Starlight Hollow godot-alpha.11.126 - build notes (piece 723)

Build folder: `StarlightHollow-11.126-2026-12-31` (stamp `build/StarlightHollow-11.126-2026-12-31`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.126-2026-12-31`, ally zip
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-ally-11.126.zip`).

## Source

- Start HEAD `141e98d` (piece 722 audit record, GO for building on 721) = `origin/godot-development`,
  tracked tree clean.
- Version bump commit `5a86779e20aea229da2554a8d43ae95019123889` (`godot/VERSION` and the
  single `config/version` line of `godot/project.godot`: `godot-alpha.11.125` ->
  `godot-alpha.11.126`), pushed. No other line of `project.godot`, `content.json`, exposure
  (`FP_EXPOSURE 0.96`), the save path or any check bar was touched.
- Gate head / export commit `5a86779e20aea229da2554a8d43ae95019123889`: no commit between the
  bump, the gate and the export.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.126` (`core.autocrlf=false`): 2026-12-31 12:07:52 - 13:03:04 UTC.
- Version string: `godot-alpha.11.126`, read back from the EXE in the headless and windowed
  packed boots and from inside the pack.
- `godot/tools/qa/windows/pack_allowlist.txt` unchanged (2262 entries).

## What is new in 11.126 since 11.125

Since the 11.125 build commit (`2f2cc40`) the product tree changed in the three open-up
passes that had not shipped in 11.125 (Mechanic-only edits, no bars, no test list):

- **717 Sunbeam Meadow opened up**: shared scatter `Grass` 13,610 -> 4,537 and `Flowers`
  714 -> 238 (4,775 total, every third accepted transform kept, same RNG stream so colliders
  stayed put); lane lantern posts 5 -> 0 and garden-trail lanterns 7 -> 4 (3 lit); way-in
  side poles, ropes, rope lanterns, barrel and crate stack removed; painted arrival sign
  moved from `(4.6, 27.4)` to `(9.6, 28.6)` yaw -0.85; two flower barrels moved outside the
  fence line.
- **719 Letterleaf Grove opened up**: `ZONE_FLOW["grove"]` grass 0.72 -> 0.16 and flowers
  0.55 -> 0.16 (Grove shared scatter 11,567 -> 2,944: grass 2,370, flowers 407/407, shrubs 16,
  rocks 21, trees 26, blossoms 4, clouds 56, ridges 20/24, fireflies 20); guardian moved to
  `(-7.40, 24.20)` with one new `GuardianBody` collider; keyhole moved south along the axis.
- **721 Grove keyhole back north + StopTufts**: keyhole hoop at
  `(-2.800, 2.100, 22.800)` (3D landing gap 9.861 m); `StopTufts` adds 252 fixed-offset
  tufts (36 x 7 stops) in 4.01-6.00 m rings around the Grove stops, own MultiMesh, no
  collider, own local RNG; `ClearingTufts` stays 150.
- **Falls (713) was already in 11.125** (build commit `2f2cc40` carried 713). No Falls
  product line changed between 11.125 and 11.126; the 11.126 pack probe re-reads the 713
  counts unchanged (FallsDress 259, 7 plumes, scatter 3,202, all 3,468, solids 28, perch
  22 parts / 10 dress meshes, top 6.40 m, cascade `(0.00, 11.60)`, wheel `(0.00, 14.00)`).

Nothing else changed: `git diff --name-only 2f2cc40 5a86779 -- godot/tools godot/tests
godot/data godot/export_presets.cfg` is empty; `godot/tools/qa/run_suite.sh` and
`qa_444_look_cuts_2.gd` are byte-identical to 11.125.

## Gate (full suite on the bumped commit, fresh clone)

`docs/qa/723/scripts/gate-723.sh`: clone `build/starlight-build-11.126`,
`GODOT=<toolchain console exe> QA_LOG_DIR=<clone godot/build/qa/723-gate>
bash godot/tools/qa/run_suite.sh`, no `-Fast`, `core.autocrlf=false`. Ran
**2026-12-31 12:07:52 - 13:03:04 UTC** (55 min 12 s). Tree clean before and after
(`gate-status-before.txt` / `gate-status-after.txt` 0 bytes).

```
suite run 2026-12-31 13:03:04 UTC
commit=5a86779e20aea229da2554a8d43ae95019123889
tree=clean
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**127 entries, 5346 PASS lines, 0 FAIL lines, exit 0, SUITE PASSED, tree=clean.** The two
`ERROR: FAIL` lines in `guard_fixture.log` are the expected negative test (`ok guard_fixture
(expected loud crash: exit=1 failures=2)`); no other gate log carries a `FAIL` line.
`roll_stand` in the gate:

```
ROLL688 mesh draws=9 tris=1460 materials=3
COST688 view pairs=12 add_draws=9.08 add_prims=1565.3 (stand on minus off, same camera)
COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.59 lit_frame_ms=16.97 after_mean_ms=16.73 p95_ms=17.29 max_ms=17.62 over_22_2=0
```

## Export and pack (from the clean gate commit)

`bash docs/qa/723/scripts/export-723.sh`, exit 0; `windows-11.126-stand` moved to
`build/StarlightHollow-11.126-2026-12-31`. Ran 13:03:18 - 13:04:06 UTC.

```
GATE OK gate=5a86779e20aea229da2554a8d43ae95019123889 stamp=5a86779e20aea229da2554a8d43ae95019123889 entries=127 pass-lines=5346 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.126-stand\StarlightHollow.exe (208,698,336 bytes) godot-alpha.11.126
```

- **Pack counts:** entries 2262, allowlisted 2262, unexpected 0, missing 0, forbidden 0.
  `PACK OK` comes from `check_pack.ps1` (`pack-check.log`, exit 0), as in 11.125.
- **Export layout:** 5 flat files (`StarlightHollow.exe`, `BUILD.txt`, `ASSET_CREDITS.md`,
  `RUNTIME_CREDITS.md`, `SHA256SUMS`) plus `licenses/` (7 licence texts) = 12 files.
- **EXE:** **208,698,336 bytes**, SHA-256
  **`f94171f3641ca3b49c938c700ad9dc6b36c67c52f3880b9c0f16b30a36a4af86`**. `BUILD.txt` reads
  `godot-alpha.11.126 / StarlightHollow.exe / 208698336 bytes / 2026-12-31 13:04 UTC`.

## Packed boots on the sealed EXE

`bash docs/qa/723/scripts/boots-723.sh`, fresh copy and data root per boot, Dummy audio:

| Boot | Exit | Key line |
|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 27 s, stderr 0 B, `version=godot-alpha.11.126` |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 46 s, stderr 0 B, 9 boot stills, `version=godot-alpha.11.126` |
| GL fallback (`--qa-start294 --qa-tag=gl`, `opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=39005 enter_ms=39432 control_ms=45485 veil_ms=2260 frames=898 mean_dt_ms=49.14 worst_dt_ms=32087.84 lum_frames=0 near_black=0`, 53 s, stderr 0 B |

Logs: `docs/qa/723/logs/{headless,window,gl-fallback}.log`, `boot-console.txt`.

## Proof from inside the exported pack

`bash docs/qa/723/scripts/run-723-pack.sh`: engine
`.toolchain/Godot_v4.7.2-stable_win64_console.exe` with `--main-pack StarlightHollow.exe`
(pack SHA-256 `f94171f3...af86`), probe `docs/qa/723/scripts/probe_723_pack.gd` copied beside
`qa_base.gd`. Headless: exit 0, **21 checks, 0 failures**. Windowed 1280x720 D3D12: exit 0,
**38 checks, 0 failures**. Logs `pack-probe-headless.log`, `pack-probe-windowed.log`,
`pack-probe-summary.txt`.

Lines actually read back (windowed run):

```
QA723 pack project_binary=true project_godot=false template=false version_setting=godot-alpha.11.126 engine=4.7.2-stable (official)
QA723 falls dress falls_mm=259 plumes=7 scatter=3202 all=3468 scatter_solids=28 parts={ "FallsDressGrass": 191, "FallsDressBushes": 5, "FallsDressBoulders": 7, "FallsDressFlowers": 19, "FallsWindRing": 7, "FallsWindPosts": 4, "FallsPathApron": 24, "FallsFrameShrubs": 2 } scatter_parts={ "ScatterGrass": 2336, "ScatterFlowerStems": 399, "ScatterFlowerHeads": 399, "ScatterShrubs": 7, "ScatterRocks": 21, "ScatterMushroomStems": 4, "ScatterMushroomCaps": 4, "ScatterPetals": 23, "ScatterBlossoms": 1, "ScatterFireflies": 8 }
QA723 targets cascade=(0.00,11.60) wheel=(0.00,14.00) sight_on_wheel=true stops=11 stop_min_axis=16.3(falls-add) friends=[Friend0@(-18,30)d=18.0, Friend1@(24,24)d=24.0, Friend2@(0,-32)d=50.0] friend_min_axis=18.0 perch_top=6.40 perch_meshes=22 perch_dress_meshes=10
QA723 ground checked=252 floating_gt_0.30=0 sink_lt_-1.20=0 worst_gap=0.02 at=FallsDressBushes@(6.4,17.0) lowest_gap=-0.46 at=FallsDressBoulders@(-5.4,20.2)
QA723 overlap blocks=18 overlaps=0 min_gap=1.05 pair=FallsDressBoulders@(-6.4,27.6) / FallsDressBushes@(-8.8,27.4)
QA723 stops ground_pieces=3019 nearest_stop_dist=2.63 within4m=128 within5m=292
QA723 grove dress scatter_grass=2370 scatter_flower_stems=407 scatter_flower_heads=407 scatter_shrubs=16 scatter_rocks=21 scatter_trees=26 scatter_blossoms=4 scatter_clouds=56 ridge_near=20 ridge_far=24 fireflies=20 ground_scatter=2844 scatter_total=2944 tufts=150 storycaps=11 stop_tufts=252 stop_tufts_node=true edges=false
QA723 keyhole point=(-2.800,2.100,22.800) arrive=(0.000,-0.079,32.000) spawn_def=(0.000,-0.100,32.000) gap3d=9.860 gap2d=9.617 axis=2.800 bodies=0 guardian=(-7.40,24.20) g_axis=7.40 g_bodies=1
QA723 stop_tufts count=252 stops=7 nearest=4.01 furthest=6.00 per_stop=[grove-b=36, grove-f=36, grove-sun=36, grove-m=36, grove-cat=36, grove-bramble=36, grove-sounds=36]
QA723 grove solids count=108 cats=scatter=29,prop=6,target=56,glide=14,pot=3
QA723 meadow dress grass=4537 flowers=238 scatter=4775 trail_lanterns=4 lit=3 lane_lanterns=0 lanterns=[(-3.5,-0.9,15.5), (-5.5,-1.0,13.4), (-13.4,-2.4,8.5), (-18.3,-1.9,3.4)]
QA723 meadow sign at=(9.60,-0.94,28.60) meshes=25 rot_y=-0.85 old_spot_sign=false
QA723 meadow lanterns_view in_frame=4/4 clear=4/4 screen=[(29%,50%)d=22.6m, (27%,50%)d=25.5m, (20%,53%)d=34.1m, (19%,51%)d=41.1m]
QA723 meadow sign_view in_frame=true clear=true screen=(62%,63%) d=6.9m
```

The Grove keyhole/guardian, Grove scatter counts and Grove solids are identical in the
headless run (keyhole `point=(-2.800,2.100,22.800) gap3d=9.861 body=0`); in headless the
MultiMesh instance buffer is empty, so the StopTufts ring and the Falls ground/overlap/stops
are measured only in the windowed run on the same pack, as in 715.

## Stills for the record (`docs/qa/723/stills/`)

12 PNG, 1280x720 RGB, windowed pack probe on the sealed EXE (real GPU, D3D12), HUD hidden:

- Falls, same cameras as `docs/qa/715/stills/`: `723-falls-arrival-day.png`,
  `723-falls-arrival-noon.png`, `723-falls-mid-day.png`, `723-falls-mid-noon.png`,
  `723-falls-edge-day.png`, `723-falls-edge-noon.png`, `723-falls-perch-day.png`,
  `723-falls-perch-noon.png` (day = mist, noon = green-noon; arrival `(0,30)`, mid `(0,21)`,
  edge `(18,26)` aim wheel, perch `(5,30)` aim perch).
- New Grove stop view: `723-grove-stop-tufts-day.png`, `723-grove-stop-tufts-noon.png`
  (child at `(-19, 22)` aiming at station `grove-b` at `(-24, 22)`, day = dawn, noon =
  green-noon).
- New Meadow sign view: `723-meadow-sign-lanterns-day.png`,
  `723-meadow-sign-lanterns-noon.png` (child at `(7, 31)` aiming straight south at
  `(7, 13)`, day = dawn, noon = green-noon).

These are scripted stills, not a human look.

## Not proven

- **No human play since 11.105.** No child or adult played 11.126 or looked at these 12
  stills. All runs are scripted with Dummy audio; nobody heard any sound or voice line.
- **No physical gamepad, no finger or touchscreen boot.** Input is injected events.
- **No ROG Ally run and no handheld frame rate.** Every number comes from this desktop (AMD
  Radeon Graphics), one screen, D3D12 and the GL fallback; no 4K/mobile, thermal, controller
  or handheld run. The GL boot line (`mean_dt_ms=49.14`) is a boot timing log, not a
  frame-rate proof.
- **No rendered-frame-time measurement on the Meadow, Grove or Falls camera views.**
  `COST688` covers the Grove stand seat window and stand pair only.
- **Dummy audio everywhere.** Loudness, clipping and mix are unverified by ear.
- **Open items carried:** the raised hoop has no collider and can be jumped through (700);
  the lit hoop at noon clips its red channel on the ridge (703); the Peaks crystal at
  `(-12.6, 5.6)` is blocked from the lane side by an existing scatter tree (706);
  `qa_362_words_check` still fails one pre-existing check (59/1) and `qa_366_falls_check`
  has 4 stale failures (52/4), neither in `run_suite.sh`; the perch rail and vane have no
  collider (unreachable at 6.40 m).
- **A hard kill or crash inside the 1.5 s save delay** still loses the seat flag (693).
- **The three open-up looks are judged from counts, probe lines and stills, not by a human
  playtest.** The Grove tuft rings read as sparse ground cover in the two stop stills; the
  Meadow sign still shows the sign at 6.9 m and all 4 trail lanterns in frame with clear
  sight lines. In motion, and from other angles, nobody has looked.
