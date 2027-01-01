# Starlight Hollow godot-alpha.11.127 - build notes (piece 729)

Build folder: `StarlightHollow-11.127-2026-12-31` (stamp `C:\Users\error\freebuff\build\StarlightHollow-11.127-2026-12-31`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.127-2026-12-31`, ally zip
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-ally-11.127.zip`).

## Source

- Start HEAD `6326d44e7bba7ead7a95c7590412de7511fec83e` (piece 728 audit record, GO for
  building 11.127 on 727 with no product must-fix) = `origin/godot-development`, tracked tree
  clean.
- Version bump commit `ffb7dbcef2e3a908ac3c8b09a9fd79e3115a94be`
  (`chore(release): bump version to godot-alpha.11.127`), pushed: `godot/VERSION` and the
  single `config/version` line of `godot/project.godot` (`godot-alpha.11.126` ->
  `godot-alpha.11.127`). No other line of `project.godot`, `content.json`, exposure, the save
  path or any check bar was touched. (The owner approved the `project.godot` line in this
  piece: `godot/tests/version_stamp_smoke.gd` requires `VERSION`, the `project.godot` text and
  the running engine to agree, and the pack carries `project.godot`'s version.)
- Gate head / export commit `ffb7dbcef2e3a908ac3c8b09a9fd79e3115a94be`: no commit between the
  bump, the gate and the export.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.127` (`core.autocrlf=false`): 2026-12-31 22:12:17 UTC - 23:07:18 UTC
  (55 min 1 s).
- Version string: `godot-alpha.11.127`, read back from the EXE in the packed boots and from
  inside the pack.
- `godot/tools/qa/windows/pack_allowlist.txt` unchanged.

## What is new in 11.127 since 11.126

Since the 11.126 build commit (`5a86779`) the product tree changed in exactly two files
(`godot/world/adventure/island_runtime.gd` +176/-3 lines, `godot/world/storybook_scenery.gd`
+15/-10 lines; `git diff --numstat 5a86779..6326d44 -- . ':(exclude)docs'`), carrying the two open-up passes that had not shipped in 11.126:

- **725 Pebblecount Cove opened up**: shared scatter 10,468 -> 2,839 (grass 9,611 -> 2,278,
  flowers 610 -> 382, shrubs 11 -> 7, rocks 20, trees 22, blossoms 5 -> 1, mushrooms 8 -> 4/4,
  petals 73 -> 21, fireflies 16 -> 8); strand line 16 -> 12 (drift 4, weed 4, shells 4 at the
  `qa_445` floor); rim rocks kept at 24 (12 shelves + 12 sea rocks, 445 pin); new
  `CoveHarbour725` vignette from existing models (path lantern with one soft `OmniLight3D`,
  harbour rock, driftwood log) with two footprint colliders (`HarbourStackFoot`,
  `HarbourLogFoot`) and cast_shadow off.
- **727 Lantern Hollow opened up**: shared scatter cut to the `qa_445_look_cuts_3` pin floors
  (grass 3,200 -> 3,011, flowers 428 -> 414, shrubs 11 -> 9, rocks 20 -> 18, mushrooms
  8 -> 7/7, petals 45 -> 43, blossoms 4 -> 3, fireflies 12 -> 11; all 3,840 -> 3,628);
  new `HollowDress727` stone circle and court kerb (8 apron slabs, 6 moon columns with orb
  caps, 3 flag slabs, 9 court kerb slabs, 6 glow orbs) merged into 3 draws, 0 colliders,
  0 lights, cast_shadow off.
- **Did not change:** no QA bar, tolerance, check, gate, test list or data; `git diff
  --name-status 5a86779..ffb7dbc -- . ':(exclude)docs'` is exactly the two files above;
  `godot/tools/qa/run_suite.sh` and `godot/export_presets.cfg` are unchanged from 11.126.
  The 11.126 zones (Falls, Grove, Meadow) are carried as shipped.

## Gate (full suite on the bumped commit, fresh clone)

`docs/qa/729/scripts/gate-729.sh`: clone `build/starlight-build-11.127`, `GODOT=<toolchain
console exe> QA_LOG_DIR=<clone godot/build/qa/729-gate> bash godot/tools/qa/run_suite.sh`, no
`-Fast`, `core.autocrlf=false`. Ran 2026-12-31 22:12:17 UTC - 23:07:18 UTC (55 min 1 s).

```
suite run 2026-12-31 23:07:18 UTC
commit=ffb7dbcef2e3a908ac3c8b09a9fd79e3115a94be
tree=clean
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**127 entries, 5346 PASS lines, 0 FAIL lines, exit 0, SUITE PASSED, tree=clean** (127 `ok`
lines and 0 `FAIL` lines in the console; the only failing lines in the gate logs are the
expected negative `guard_fixture` test). Tree clean before and after (`gate-status-before.txt` /
`gate-status-after.txt` 0 bytes). Gate `roll_stand` line (`roll_stand-gate.log`):
`ROLL688 mesh draws=9 tris=1460 materials=3`; `COST688 frames_seat frames=195 vsync_off=1
before_mean_ms=16.56 lit_frame_ms=16.62 after_mean_ms=16.72 p95_ms=17.26 max_ms=17.69
over_22_2=0`.

## Export and pack (from the clean gate commit)

`bash docs/qa/729/scripts/export-729.sh`, exit 0; `windows-11.127-stand` moved to
`C:\Users\error\freebuff\build\StarlightHollow-11.127-2026-12-31` (outside the repo). Ran 23:07:31 - 23:08:18 UTC.

```
GATE OK gate=ffb7dbcef2e3a908ac3c8b09a9fd79e3115a94be stamp=ffb7dbcef2e3a908ac3c8b09a9fd79e3115a94be entries=127 pass-lines=5346 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.127-stand\StarlightHollow.exe (208,702,832 bytes) godot-alpha.11.127
```

- **Export commit and its GATE OK stamp:** `ffb7dbcef2e3a908ac3c8b09a9fd79e3115a94be`
  (gate = stamp = clone head, entries 127, pass-lines 5346, fail-lines 0, exit 0, tree=clean).
- **Pack counts:** entries 2262, allowlisted 2262, unexpected 0, missing 0, forbidden 0.
  `PACK OK` from `check_pack.ps1` (`pack-check.log`, exit 0), same preset and allowlist as
  11.126.
- **Export layout:** 5 flat files (`StarlightHollow.exe`, `BUILD.txt`, `ASSET_CREDITS.md`,
  `RUNTIME_CREDITS.md`, `SHA256SUMS`) plus `licenses/` (7 licence texts) = 12 files.
- **EXE:** **208,702,832 bytes**, SHA-256
  **`22c30af44a4d52e57f5fcaf80327cc02d2455b936431e01f162b09fa44673dcd`**. `BUILD.txt` reads
  `godot-alpha.11.127 / StarlightHollow.exe / 208702832 bytes / 2026-12-31 23:08 UTC`.
  A rebuild is not byte-reproducible (724); this is the hash of the shipped EXE itself.

## Packed boots on the sealed EXE

`bash docs/qa/729/scripts/boots-729.sh`, fresh copy and data root per boot, Dummy audio:

| Boot | Exit | Key line |
|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 27 s, stderr 0 B, `version=godot-alpha.11.127` |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 46 s, stderr 0 B, 9 boot stills, `version=godot-alpha.11.127`, adapter `AMD Radeon Graphics` |
| GL fallback (`--qa-start294 --qa-tag=gl`, `opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=60014 enter_ms=60564 control_ms=67410 veil_ms=3051 frames=671 mean_dt_ms=90.85 worst_dt_ms=48882.12 lum_frames=0 near_black=0`, 74 s, stderr 0 B |

All three boots exit 0 with the shipped EXE sha256 `22c30af4...3dcd`. Logs:
`docs/qa/729/logs/{headless,window,gl-fallback}.log`, `boot-console.txt`.

## Proof from inside the exported pack

`bash docs/qa/729/scripts/run-729-pack.sh`: engine
`.toolchain/Godot_v4.7.2-stable_win64_console.exe` with `--main-pack StarlightHollow.exe`
(pack SHA-256 `22c30af4...3dcd`), probe `docs/qa/729/scripts/probe_729_pack.gd` copied beside
`qa_base.gd`. Headless: exit 0, **15 checks, 0 failures**. Windowed 1280x720 D3D12: exit 0,
**27 checks, 0 failures**. Logs `pack-probe-headless.log`, `pack-probe-windowed.log`,
`pack-probe-summary.txt`.

Lines read back (windowed run on the sealed pack):

```
QA729 pack project_binary=true project_godot=false template=false version_setting=godot-alpha.11.127 engine=4.7.2-stable (official)
QA729 cove dress shelves=12 sea_rocks=12 rim=24 drift=4 weed=4 shells=4 strand=12 nets=3 boat_gap=0.00
QA729 cove scatter grass=2278 stems=382 heads=382 shrubs=7 rocks=20 trees=22 blossoms=1 ground=2710 mush=4/4 petals=21 clouds=56 ridge=20/24 fireflies=8 all=2839
QA729 cove harbour node=true geoms=3 bodies=2 feet=[HarbourStackFoot,HarbourLogFoot] shadow_on=0 lamp=OmniLight3D energy=0.55 range=5.5 shadow=false lamp_ok=true
QA729 hollow scatter grass=3011 stems=414 heads=414 shrubs=9 rocks=18 trees=16 blossoms=3 ground=3471 mush=7/7 petals=43 clouds=56 ridge=20/24 fireflies=11 all=3628
QA729 hollow dress node=true draws=3 list=[HollowDressBatch0 HollowDressBatch1 HollowDressBatch2] bodies=0 lights=0 shadow_on=0
QA729 hollow world bodies_all=192 camera_occ=122 lights=9 shadow_casters=306
QA729 hollow obs at=(10.00,-1.59,23.00) base=true base_r=2.57 base_gap=0.00 target=true tpos=(10.00,1.65,24.08) tlayer=2 wonder=true
QA729 hollow court lanterns=4 targets=2 bells=3 path=5 garland_vis=2 book=true
```

Probe notes: the headless run reads the same counts except the visible shadow-caster count,
which is a different measure without a renderer. Headless reports 391 casting nodes
(`MeshInstance3D` 334, `MultiMeshInstance3D` 6, `CPUParticles3D` 10, `Sprite3D` 41); the
windowed run reads 306 (`MeshInstance3D` 277, `MultiMeshInstance3D` 6, `CPUParticles3D` 6,
`Sprite3D` 17). `MultiMeshInstance3D` is 6 in both; the 85 extra in headless are nodes the
windowed run hides. So the shadow-caster check is windowed-only as in 723 and keeps 306
exactly (equal to 727's kept windowed log). Loading order does not change the counts: both
orders (Cove-then-Hollow and Hollow-then-Cove) read 192 bodies / 122 occluders / 9 lights /
306 casters windowed (391 headless) at t0 and 4 s later, and both pass every windowed check.
An earlier version of this note claimed 184 bodies / 114 occluders / 299 casters for
Hollow-after-Cove; that does not reproduce. The pack was not changed.

## Stills for the record (`docs/qa/729/stills/`)

12 PNG, 1280x720 RGB (8-bit), windowed pack probe on the sealed EXE (real GPU, D3D12), HUD
hidden. Day = `low-tide`, noon = `green-noon`. Tags follow the 723 pattern
`729-<zone>-<view>-<day|noon>.png`; 723's own 12 stills were Falls/Grove/Meadow views, so
for 11.127 (whose new shipped content is Cove and Hollow) the 12 stills are 3 Cove views and
3 Hollow views at day and noon:

1. `729-cove-arrival-day.png`, 2. `729-cove-arrival-noon.png` (stand `(0, 30)` toward the lighthouse lane)
3. `729-cove-harbour-day.png`, 4. `729-cove-harbour-noon.png` (stand `(4.5, 27.5)` toward `(8.5, ground+1.0, 20)`)
5. `729-cove-strand-west-day.png`, 6. `729-cove-strand-west-noon.png` (stand `(-28, 14)` toward `(-44, -0.5, 16)`)
7. `729-hollow-arrival-day.png`, 8. `729-hollow-arrival-noon.png` (stand `(0, 32.5)` toward `(0, 20)`)
9. `729-hollow-observatory-day.png`, 10. `729-hollow-observatory-noon.png` (stand `(5.4, 26.2)` toward `(10, 23)`)
11. `729-hollow-path-day.png`, 12. `729-hollow-path-noon.png` (stand `(-2.2, 26.5)` toward `(-2.8, 13)`)

All 12 were viewed (downscaled previews): Cove reads open in the arrival, harbour and
strand-west views (open floor with soft scattered tufts, the harbour rock, beached log, lamps,
rowboat and net poles clear); Hollow's stone circle reads from the lane in the arrival and
observatory views (apron ring, tall purple moon stones with cream orb caps), while the court
kerb slabs and glow orbs show only at the frame edges from the path view, as 727 recorded.

These are scripted stills, not a human look.

## Not proven

- **No human play since 11.105.** No child or adult played 11.127 or looked at these 12
  stills. All runs are scripted with Dummy audio; nobody heard any sound or voice line.
- **No physical gamepad, no finger or touchscreen boot.** Input is injected events only.
- **No ROG Ally run and no handheld frame rate.** Every number comes from this desktop (AMD
  Radeon Graphics), one screen, D3D12 and the GL fallback; no 4K/mobile, thermal, controller
  or handheld run.
- **No rendered-frame-time measurement on the Cove or Hollow camera views.** `COST688` covers
  the Grove stand seat window and stand pair only; the draw and triangle cuts are draw work,
  not measured frame times.
- **Dummy audio everywhere.** Loudness, clipping and mix are unverified by ear.
- **Open items carried:** the raised hoop has no collider and can be jumped through (700);
  the lit hoop at noon clips its red channel on the ridge (703); the Peaks crystal at
  `(-12.6, 5.6)` is blocked from the lane side by an existing scatter tree (706);
  `qa_362_words_check` still fails one pre-existing check (59/1) and `qa_366_falls_check`
  has 4 stale failures (52/4), neither in `run_suite.sh`; the perch rail and vane have no
  collider; the six 2.2-3.0 m Hollow moon stones are non-solid; the observatory's 6.21 m
  target box cannot be hit from inside by the child's head-origin shot ray (728 items 10-11).
- **A hard kill or crash inside the 1.5 s save delay** still loses the seat flag (693).
- **The three open-up looks are judged from counts, probe lines and stills, not by a human
  playtest.** In motion and from other angles nobody has looked.
