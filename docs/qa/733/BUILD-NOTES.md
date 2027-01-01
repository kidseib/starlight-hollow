# Starlight Hollow godot-alpha.11.128 - build notes (piece 733)

Build folder: `StarlightHollow-11.128-2027-01-01` (stamp `C:\Users\error\freebuff\build\StarlightHollow-11.128-2027-01-01`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.128-2027-01-01`, ally zip
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-ally-11.128.zip`). Date is UTC
(2027-01-01; local time at the seal was 2026-12-31 evening PST).

## Source

- Start HEAD `dab60b6eb96a1611ac4adfd4fcd4c6f664cbb133` (piece 732 audit record) = `origin/godot-development`,
  tracked tree clean.
- Version bump commit `62533b53b0638c6978a448dc85acbb207ef81814`
  (`chore(release): bump version to godot-alpha.11.128`), pushed: `godot/VERSION` and the
  single `config/version` line of `godot/project.godot` (`godot-alpha.11.127` ->
  `godot-alpha.11.128`). No other line of `project.godot`, `content.json`, exposure, the save
  path or any check bar was touched. (The owner approved the `project.godot` line in this
  piece: `godot/tests/version_stamp_smoke.gd` requires `VERSION`, the `project.godot` text and
  the running engine to agree, and the pack carries `project.godot`'s version.)
- Pack probe fix commit `34164cf153debb0e68e945d49d7da9d76ed22227`
  (`733: update the 729 pack probe Hollow body count for the 731 moon solids`), pushed:
  `docs/qa/729/scripts/probe_729_pack.gd` only.
- Gate head / export commit `34164cf153debb0e68e945d49d7da9d76ed22227`: no commit between the
  probe fix, the gate and the export.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.128` (`core.autocrlf=false`): 2027-01-01 04:48:13 UTC - 05:43:20 UTC
  (55 min 7 s).
- Version string: `godot-alpha.11.128`, read back from the EXE in the packed boots and from
  inside the pack.
- `godot/tools/qa/windows/pack_allowlist.txt` unchanged.

## What is new in 11.128 since 11.127

Since the 11.127 build commit (`ffb7dbcef2e3a908ac3c8b09a9fd79e3115a94be`) the product tree
changed in exactly three files, carrying the 731 Lantern Hollow polish
(`git diff --numstat ffb7dbc..dab60b6 -- . ':(exclude)docs'`):

- `godot/player/explorer.gd` +58/-0: inside-box aim for the moon target (normal aim ray still
  runs first; if it finds no target and the target has `inside_reachable`, third person uses
  the unblocked camera-ray collider or a head point query, first person a camera-eye point
  query; only the moon opts in).
- `godot/world/adventure/island_runtime.gd` +37/-3:
  - six moon stones solid with feet: a low 7-sided collar foot `MoonFoot0..5` (radius
    `moon_r + 0.14`, height 0.24 m, merged into the existing base batch so draws and
    materials do not change) and a layer-1 `StaticBody3D` `MoonSolid0..5` with a
    `CylinderShape3D` (radius `moon_r + 0.16`, height = stone height) in a sibling group
    `HollowMoonSolids731` under the island (`HollowDress727` keeps bodies 0);
  - three lane flags `Flag0..2` 2 cm thick with the top +0.004 m above the ground at the
    centre (was +0.085 m), same position and yaw;
  - six court glow orbs `Glow0..5` raised from ground + 0.40 m to ground + 0.80 m (bottom
    +0.540 m above the kerb top), same material, size, count, lights (0) and shadow (0);
- `godot/world/zap_target.gd` +5/-0: `inside_reachable` flag, set only for `kind == "moon"`
  (the 6.21 m target box is not shrunk, reach stays 16.00 m, outside behaviour unchanged).

Declared cost (731, confirmed by audit `dab60b6`): Hollow bodies 192 -> 198 (+6), shapes
195 -> 201 (+6), camera occluders 122 (unchanged), lights 9 (unchanged), windowed shadow
casters 306 (277/6/6/17, unchanged), dress batches 3, +504 triangles in every Hollow view and
+504 primitives in 4 of 5 views (0 in the wishing view). Hollow scatter, materials and
draws unchanged. `qa_445_look_cuts_3` 28/0, `slice` 20/0 on 731.

**Did not change:** no QA bar, tolerance, check, gate, test list or data; `godot/tools/qa/run_suite.sh`
and `godot/export_presets.cfg` are unchanged from 11.127. The 11.127 content (Cove open-up
725, Hollow open-up 727) and all earlier zones are carried as shipped.

## Pack probe change (before the seal)

`docs/qa/729/scripts/probe_729_pack.gd` still asserted `bodies_all == 192` in both the
headless and the windowed Hollow check (with 192 in both labels). On this tree the 731 six
`MoonSolid0..5` bodies make 198. Measured on this tree before editing, headless, version
`godot-alpha.11.128`, display=headless: `bodies_all=198 camera_occ=122 lights=9
shadow_casters=391 moon_solids=6` (`docs/qa/733/logs/body-count.log`, script
`docs/qa/733/scripts/measure_body_count.gd`: 3 checks, 0 failures). The two assertions and
their labels were changed 192 -> 198 and one comment line was added
(`# 733: 731 added the six declared moon-stone solids (MoonSolid0..5); audit dab60b6 confirmed 198.`).
Nothing else in that probe changed.

## Gate (full suite on the bumped commit, fresh clone)

`docs/qa/733/scripts/gate-733.sh`: clone `build/starlight-build-11.128`, `GODOT=<toolchain
console exe> QA_LOG_DIR=<clone godot/build/qa/733-gate> bash godot/tools/qa/run_suite.sh`, no
`-Fast`, `core.autocrlf=false`. Ran 2027-01-01 04:48:13 UTC - 05:43:20 UTC (55 min 7 s).

```
suite run 2027-01-01 05:43:20 UTC
commit=34164cf153debb0e68e945d49d7da9d76ed22227
tree=clean
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**127 entries, 5346 PASS lines, 0 FAIL lines, exit 0, `SUITE PASSED`, tree=clean** (127 `ok`
lines and 0 `FAIL` lines in the console; `gate-status-before.txt` / `gate-status-after.txt`
0 bytes). No flake and no rerun: the suite ran once and passed. Gate `roll_stand` line
(`roll_stand-gate.log`): `ROLL688 mesh draws=9 tris=1460 materials=3`; `COST688 frames_seat
frames=195 vsync_off=1 before_mean_ms=16.56 lit_frame_ms=16.16 after_mean_ms=16.67
p95_ms=17.18 max_ms=17.63 over_22_2=0`.

## Export and pack (from the clean gate commit)

`bash docs/qa/733/scripts/export-733.sh`, exit 0; `windows-11.128-stand` moved to
`C:\Users\error\freebuff\build\StarlightHollow-11.128-2027-01-01` (outside the repo). Ran
2027-01-01 05:43:31 - 05:44:23 UTC (52 s).

```
GATE OK gate=34164cf153debb0e68e945d49d7da9d76ed22227 stamp=34164cf153debb0e68e945d49d7da9d76ed22227 entries=127 pass-lines=5346 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built C:\Users\error\freebuff\build\starlight-build-11.128\godot\build\windows-11.128-stand\StarlightHollow.exe (208,704,560 bytes) godot-alpha.11.128
```

- **Export commit and its GATE OK stamp:** `34164cf153debb0e68e945d49d7da9d76ed22227`
  (gate = stamp = clone head, entries 127, pass-lines 5346, fail-lines 0, exit 0, tree=clean).
- **Pack counts:** entries 2262, allowlisted 2262, unexpected 0, missing 0, forbidden 0.
  `PACK OK` from `check_pack.ps1` (`pack-check.log`, exit 0), same preset and allowlist as
  11.127.
- **Export layout:** 5 flat files (`StarlightHollow.exe`, `BUILD.txt`, `ASSET_CREDITS.md`,
  `RUNTIME_CREDITS.md`, `SHA256SUMS`) plus `licenses/` (7 licence texts) = 12 files. The file
  list (`export-flat-files.txt`: 6 entries = 5 files + the `licenses` folder) is identical to
  11.127 (sorted `diff` vs `docs/qa/729/logs/export-flat-files.txt` = 0 lines).
- **EXE:** **208,704,560 bytes**, SHA-256
  **`8b82148d138adaf3478253296f32efdc133e4810810b928d68737a4edbaa2786`**. `BUILD.txt` reads ``godot-alpha.11.128` / `StarlightHollow.exe` / `208704560 bytes` / `2027-01-01 05:44 UTC`
  (four lines)`.
  A rebuild is not byte-reproducible (724); this is the hash of the shipped EXE itself.

## Packed boots on the sealed EXE

`bash docs/qa/733/scripts/boots-733.sh`, fresh copy and data root per boot, Dummy audio:

| Boot | Exit | Key line |
|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.128 renderer=forward_plus adapter= window=(0, 0)`; `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[] out=...`, 28 s, stderr 0 B |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.128 renderer=forward_plus adapter=AMD Radeon Graphics window=(1200, 690)`; `BUILD170_EXPORT ok=true checks=38 failures=0`, 9 boot stills, 46 s, stderr 0 B |
| GL fallback (`--qa-start294 --qa-tag=gl`, `opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=46716 enter_ms=47156 control_ms=53564 veil_ms=2618 frames=728 mean_dt_ms=70.38 worst_dt_ms=39180.05 lum_frames=0 near_black=0 first_lum_ms=-1 first_lit_ms=-1 first_lit_mean=-1.00`, 62 s, stderr 0 B, OpenGL API 3.3.0, AMD Radeon Graphics |

The headless and windowed D3D12 boots each report `version=godot-alpha.11.128`. The GL
fallback boot's `START294` output prints no version string; it runs the same sealed EXE
(sha256 `8b82148d...4edbaa2786`), and the version read from inside that pack is
`godot-alpha.11.128`.

All three boots exit 0 with the shipped EXE sha256 `8b82148d...4edbaa2786`. Logs:
`docs/qa/733/logs/{headless,window,gl-fallback}.log`, `boot-console.txt`.

## Proof from inside the exported pack

`bash docs/qa/733/scripts/run-733-pack.sh`: engine
`.toolchain/Godot_v4.7.2-stable_win64_console.exe` with `--main-pack StarlightHollow.exe`
(pack SHA-256 `8b82148d...4edbaa2786`).

Probe `docs/qa/733/scripts/probe_733_pack.gd` (the fixed 729 probe with only the expected
pack version string changed to `godot-alpha.11.128` in the header comment and the version
check; every other check identical) copied beside `qa_base.gd`. Headless: exit 0, **15
checks, 0 failures**. Windowed 1280x720 D3D12: exit 0, **27 checks, 0 failures**. Logs
`pack-probe-headless.log`, `pack-probe-windowed.log`, `pack-probe-summary.txt`.

Lines read back (windowed run on the sealed pack):

```
QA729 pack project_binary=true project_godot=false template=false version_setting=godot-alpha.11.128 engine=4.7.2-stable (official)
QA729 cove dress shelves=12 sea_rocks=12 rim=24 drift=4 weed=4 shells=4 strand=12 nets=3 boat_gap=0.00
QA729 cove scatter grass=2278 stems=382 heads=382 shrubs=7 rocks=20 trees=22 blossoms=1 ground=2710 mush=4/4 petals=21 clouds=56 ridge=20/24 fireflies=8 all=2839
QA729 cove harbour node=true geoms=3 bodies=2 feet=[HarbourStackFoot,HarbourLogFoot] shadow_on=0 lamp=OmniLight3D energy=0.55 range=5.5 shadow=false lamp_ok=true
QA729 hollow scatter grass=3011 stems=414 heads=414 shrubs=9 rocks=18 trees=16 blossoms=3 ground=3471 mush=7/7 petals=43 clouds=56 ridge=20/24 fireflies=11 all=3628
QA729 hollow dress node=true draws=3 list=[HollowDressBatch0 HollowDressBatch1 HollowDressBatch2] bodies=0 lights=0 shadow_on=0
QA729 hollow world bodies_all=198 camera_occ=122 lights=9 shadow_casters=306
QA729 hollow obs at=(10.00,-1.59,23.00) base=true base_r=2.57 base_gap=0.00 target=true tpos=(10.00,1.65,24.08) tlayer=2 wonder=true
QA729 hollow court lanterns=4 targets=2 bells=3 path=5 garland_vis=2 book=true
```

The headless run reads the same counts except the visible shadow-caster count (391 casting
nodes headless, 306 windowed, as in 11.127) and skips the 12 windowed stills.

The fixed `probe_729_pack.gd` was also run unchanged on the same EXE for the record
(`pack-probe-729-*.log`, `pack-probe-729-summary.txt`): headless 14 PASS / 1 FAIL, windowed
26 PASS / 1 FAIL. The one failure in both runs is its own 729 snapshot pack-version check,
`Pack project version string is godot-alpha.11.127 (godot-alpha.11.128)`; every other check
passes, including Hollow `bodies_all=198`, occluders 122, lights 9 and shadow casters 306.
This is not a product failure: the 729 probe pins the 729 build's version string by design
and was left unchanged as asked.

## Still proof (`docs/qa/733/stills/`)

12 PNG, 1280x720 `rgb24`, windowed D3D12 on the sealed EXE via `--main-pack`, HUD hidden,
from `docs/qa/733/scripts/probe_733_stills.gd` (`stills-733.sh`, exit 0, 19 checks, 0
failures, log `stills.log`). Day = `low-tide`, noon = `green-noon`. Names
`733-<view>-<day|noon>.png`:

1. `733-hollow-moonstone-day.png`, 2. `733-hollow-moonstone-noon.png`: stand `(7.35, 30.7)`
   toward `(7.35, ground+1.15, 27.45)`, the north moon stone at `(7.35, 27.59)`. The tall
   purple stones stand on their wider low collar feet; the collar base shows on the left and
   right foreground stones in both hours.
3. `733-hollow-court-orbs-day.png`, 4. `733-hollow-court-orbs-noon.png`: stand `(3.1, 16.0)`
   toward `(5.59, ground+0.45, 13.39)`. The Wishing court kerb ring; three pale-yellow
   `Glow` orbs hover over their pink-grey kerb slabs at 0.80 m (0.54 m above the kerb top) in
   both hours.
5. `733-hollow-arrival-day.png`, 6. `733-hollow-arrival-noon.png`: stand `(0, 32.5)` toward
   `(0, 20)`. The lane to the observatory: flush pale flags down the lane, the observatory
   dome with its moon and orbit rings, the moon stones with feet, the lantern post and the
   "Sunbeam Meadow" sign in the distance.
7. `733-hollow-observatory-day.png`, 8. `733-hollow-observatory-noon.png`: stand `(5.4, 26.2)`
   toward `(10, 23)`. The observatory dome at close range with the foreground moon stones on
   their collar feet (nearest foot at the bottom centre) and the gold orbit rings.
9. `733-cove-arrival-day.png`, 10. `733-cove-arrival-noon.png`: stand `(0, 30)` toward
   `(0, 14)`. Pebblecount Cove arrival: lighthouse lane, open sand, harbour rock on the
   right, frame stalls and signs.
11. `733-meadow-arrival-day.png`, 12. `733-meadow-arrival-noon.png`: stand `(0, 28)` toward
   `(0, 14)`. The meadow hub: the six zone signs, the sun arch, the wishing well, the beacon.

All 12 were viewed (900 px wide JPEG previews of the sealed-EXE PNGs). The moon-stone collar
feet read in the moonstone, arrival and observatory views; the raised court orbs read as
pale-yellow balls above their kerb slabs in both court views. Day and noon differ in sky,
tone and shadow direction as expected. These are scripted stills from the running game, not
a human look.

## Desktop, seal and ally zip

`bash docs/qa/733/scripts/seal-733.sh`: copies the build/boot/pack logs, the release docs
(`START-HERE.txt`, `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`), these notes, `CREDITS.md`
and the pre-final copy of the record (`logs/build-11.128-record.md`) into the stamp, writes
`SHA256SUMS` (24 lines for 25 files), runs `sha256sum -c` and `seal_check.ps1` on the stamp,
copies the folder to the Desktop, runs `sha256sum -c` and `diff -rq` on the Desktop copy,
moves `StarlightHollow-11.127-2026-12-31` from the Desktop to `build/old-builds`, and writes
`StarlightHollow-ally-11.128.zip` with 7z from the Desktop copy (then `unzip -t` in the
record). Exact byte totals, sums lines and the zip hash are in `docs/qa/733-build-11.128.md`
and `docs/qa/733/logs/seal-console.log` (not repeated here because this file is itself inside
the hashed folder).

## Seat frame time - 3 runs

`docs/qa/733/scripts/cost-733.sh`: `qa_roll_stand` (windowed 1280x720 D3D12), alone on the
GPU, clean gate clone `build/starlight-build-11.128` at `34164cf` (version
`godot-alpha.11.128`), fresh data root and out dir per run. No ceiling or bar raised.

| run | `after_mean_ms` | against 16.66 / 16.66 / 16.67 | p95 | max | `over_22_2` | frames | PASS/FAIL | sec |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| 1 | **16.67** | +0.01 | 17.16 | 17.65 | 0 | 195 | 116 / 0 | 194 |
| 2 | **16.67** | +0.01 | 17.18 | 17.72 | 0 | 194 | 116 / 0 | 194 |
| 3 | **16.66** | -0.01 | 16.95 | 18.75 | 0 | 286 | 116 / 0 | 203 |

All three runs read `ROLL688 mesh draws=9 tris=1460 materials=3`; `COST688 view pairs` lines
read `add_draws` 7.50 / 6.92 / 5.58 and `add_prims` 1276.3 / 880.7 / 658.5 (view-pair
sampling, not a pass bar). Runs 1 and 2 sampled `before_mean_ms` 16.54 / 16.52; run 3
sampled 286 frames with `before_mean_ms` 9.72 and `lit_frame_ms` 16.71, `after_mean_ms`
16.66. No ceiling or bar was raised. Logs `docs/qa/733/logs/seat-{1,2,3}.log`,
`seat-summary.txt`.

## Doc fixes carried in this piece (732 audit low list)

- `docs/qa/731-hollow-polish.md` intro: `island_runtime.gd` +37/-3 (not +40/-3),
  `explorer.gd` +58/-0, `zap_target.gd` +5 (not +6).
- `docs/qa/731-hollow-polish.md` section 3: the dress-on minus dress-off draw difference holds
  in the ON counts only (dress-on draws 374/161/214/275/393 and batch count 3); off-frame
  averages can jitter (the 732 audit read 210.2 vs 211.0 at observatory from sampling noise).
- `docs/qa/727-hollow-open-up.md` line 242: `crown_density` `compile_ms` pair is 8 and 11
  (4 was `hull_ms`).
- `docs/qa/729-build-11.127.md`: the line that read "this final record 249 lines" now reads
  the real committed count (263 lines).

## Not proven

- **No human play since 11.105.** No child or adult played 11.128 or looked at these 12
  stills. All runs are scripted with Dummy audio; nobody heard any sound or voice line.
- **No physical gamepad, no finger or touchscreen boot.** Input is injected events only.
- **No ROG Ally run and no handheld frame rate.** Every number comes from this desktop (AMD
  Radeon Graphics), one screen, D3D12 and the GL fallback; no 4K/mobile, thermal, controller
  or handheld run.
- **No rendered-frame-time measurement on the Hollow camera views.** `COST688` covers the
  Grove stand seat window and stand pair only; the 731 +504 triangle / primitive cost is draw
  work, not a measured frame time in Hollow.
- **Dummy audio everywhere.** Loudness, clipping and mix are unverified by ear.
- **The 731 aim fix is verified by the 731 probe and the suite, not by a human fight.** The
  moon zap from inside the observatory box was checked by scripted aim/pending_zap checks in
  piece 731; that probe (`docs/qa/731/scripts/probe_731.gd`) is not part of the 127-entry
  suite and was not rerun in this piece.
- **Open items carried:** the raised hoop has no collider and can be jumped through (700);
  the lit hoop at noon clips its red channel on the ridge (703); the Peaks crystal at
  `(-12.6, 5.6)` is blocked from the lane side by an existing scatter tree (706);
  `qa_362_words_check` still fails one pre-existing check (59/1) and `qa_366_falls_check`
  has 4 stale failures (52/4), neither in `run_suite.sh`; the perch rail and vane have no
  collider; a hard kill or crash inside the 1.5 s save delay still loses the seat flag (693).
- **The Hollow polish looks are judged from counts, probe lines and stills, not by a human
  playtest.** In motion and from other angles nobody has looked.
