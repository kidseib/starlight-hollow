# Starlight Hollow godot-alpha.11.124 - build notes (piece 711)

Build folder: `StarlightHollow-11.124-2026-12-30` (stamp `build/StarlightHollow-11.124-2026-12-30`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.124-2026-12-30`, ally zip
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-ally-11.124.zip`).

## Source

- Start HEAD `422163d` (piece 710 docs) = `origin/godot-development`, tracked tree clean;
  product tree equal to `161cca0` (piece 709).
- Version bump commit `67c73064946154b022cd75e986198ce7b213f1a4` (`godot/VERSION` and the
  single `config/version` line of `godot/project.godot`: `godot-alpha.11.123` ->
  `godot-alpha.11.124`), pushed. The gate's `version_stamp` test requires `VERSION`,
  `project.godot` `config/version` and the running engine to agree, and the packed boot reads
  the version from `project.godot`; no other line of `project.godot`, `content.json`,
  exposure (`FP_EXPOSURE 0.96`), the save path or any check bar was touched.
- Gate head / export commit `67c73064946154b022cd75e986198ce7b213f1a4`: no commit between the
  bump, the gate and the export.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.124` (`core.autocrlf=false`): 2026-12-31 01:06:37 - 02:02:14 UTC.
- Version string: `godot-alpha.11.124` (`godot/VERSION`, `godot/project.godot`), read back
  from the EXE in the headless and windowed packed boots and from inside the pack.
- `godot/tools/qa/windows/pack_allowlist.txt` unchanged at 2262 entries (no new packed
  script file; the 711 probe lives under `docs/qa/711/scripts/`).

## What changed since 11.123

No game code changed in this turn; 11.124 is 11.123 plus three pieces already merged and
audited GO after 11.123:

| Piece | Commit | Change |
|---|---|---|
| 703 | `f716cbb` | Grove stand lit hoop at night: warm `#ab8d59` emission at energy 1.376 with the multiply operator, hoop-only `ring_lit_mat` with the 1x64 tube-UV shade gradient (inner 0.62 / ridge 1.00 / outer 0.70 / under 0.34), dim stone base ring (inner 0.68 / outer 0.84, 16x4, 128 faces, y 0.22) and two stone posts, lit scale 1.22; lit stand 9 draws / 1,460 tris / 4 materials / 1 light. `godot/world/roll_stand.gd` only. |
| 706 | `17c295e` | Pattern Peaks opened up: shared scatter cut 10,779 -> 3,245, `PeaksDress` 281 -> 277 (shards 20, boulders 8, grass 211, blooms 30, snow 6, posts 2), 8 star crystals bigger at 1.30..1.60 and off the spawn, outer-flank shards and boulders, widened scatter route corridor. `godot/world/storybook_scenery.gd`, `godot/world/adventure/island_runtime.gd`. |
| 709 | `161cca0` | The Whispering Words opened up: `WordsDress`/`WordsTrail`/bunting pieces 817 -> 463, shared scatter 11,443 -> 3,128, all counted pieces 12,260 -> 3,591; glade boulders deleted, straw 263 -> 99, bushes 12 -> 6, blooms 96 -> 56, hue stones 10 -> 4, orb lanterns 6 -> 4, trail straw 222 -> 101, trail lantern moved to fraction 0.80, wider stop clearings (ground pieces within 4 m of a stop 497 -> 103, nearest 1.77 -> 3.03 m). `godot/world/storybook_scenery.gd`, `godot/world/adventure/island_runtime.gd`. |

Open items carried from the audits and accepted remain as recorded in the 703/706/709
records (no new item in 11.124).

## Gate (full suite on the bumped commit, fresh clone)

`docs/qa/711/scripts/gate-711.sh`: fresh clone `build/starlight-build-11.124` from the pushed
branch, `GODOT=<toolchain console exe> QA_LOG_DIR=<clone godot/build/qa/711-gate>
bash godot/tools/qa/run_suite.sh`, no `-Fast`, `core.autocrlf=false`. Ran
**2026-12-31 01:06:37 - 02:02:14 UTC** (55 min 37 s; `gate-start-utc.txt`,
`gate-end-utc.txt`). Tree clean before and after (`gate-status-before.txt` /
`gate-status-after.txt` 0 bytes; clone `git status --porcelain` 0 lines). First attempt
green; no repeat.

```
suite run 2026-12-31 02:02:14 UTC
commit=67c73064946154b022cd75e986198ce7b213f1a4
tree=clean
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**127 entries, 5346 PASS lines, 0 FAIL lines, exit 0, SUITE PASSED, tree=clean.** The two
`ERROR: FAIL` lines in `guard_fixture.log` are the expected negative test. `roll_stand` in
the gate (116 checks, 0 failures, 163 s):

```
ROLL688 mesh draws=9 tris=1460 materials=3
COST688 view pairs=12 add_draws=8.75 add_prims=1443.3 (stand on minus off, same camera)
COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.54 lit_frame_ms=17.06 after_mean_ms=16.73 p95_ms=17.13 max_ms=17.37 over_22_2=0
```

Bars unchanged: p95 <= 22.2 ms, 0 frames over; pairs +<= 10.5 draws / +<= 2000 prims.
All four `ROLL693 close_path` lines pass. Logs: `docs/qa/711/logs/gate-summary.txt`,
`gate-console.log`, `gate-head.txt`, `gate-clone.txt`, `gate-exit.txt`,
`gate-status-*.txt`, `roll_stand-gate.log`; per-entry logs in the clone
`build/qa/711-gate/` (127 logs).

## Export and pack (from the clean gate commit)

`bash docs/qa/711/scripts/export-711.sh`, exit 0; out `godot/build/windows-11.124-stand` in
the clone, moved to `build/StarlightHollow-11.124-2026-12-30`. Ran 02:02:36 - 02:03:27 UTC
(`export-start.txt`, `export-end.txt`, `export-exit.txt`).

```
GATE OK gate=67c73064946154b022cd75e986198ce7b213f1a4 stamp=67c73064946154b022cd75e986198ce7b213f1a4 entries=127 pass-lines=5346 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.124-stand\StarlightHollow.exe (208,695,424 bytes) godot-alpha.11.124
```

- Export layout: 6 top-level entries (5 files: `StarlightHollow.exe`, `BUILD.txt`,
  `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `SHA256SUMS`; plus `licenses/` with 7 licence
  texts) = **12 files**, same layout as 11.123.
- **EXE:** **208,695,424 bytes**, SHA-256
  **`396a160652de3c056b160035841ba90cb6227dd9f18a29bb250fc42a59426e63`** (same hash on the
  stamp, on the Desktop, and in every packed boot `pack_sha256=`).
- Pack allowlist check on the exported EXE (`pack-check.log`): `PACK OK  entries=2262
  allowlisted=2262 unexpected=0 missing=0 forbidden=0`, exit 0.

## Proof from inside the exported pack

`bash docs/qa/711/scripts/run-711-pack.sh`: engine
`.toolchain/Godot_v4.7.2-stable_win64_console.exe` with `--main-pack StarlightHollow.exe`,
probe `docs/qa/711/scripts/probe_711_pack.gd` copied beside `qa_base.gd`.

- Headless: exit 0, **17 checks, 0 failures** (24 s). Windowed 1280x720 D3D12: exit 0,
  **30 checks, 0 failures** (38 s). Logs `pack-probe-headless.log`,
  `pack-probe-windowed.log`, `pack-probe-summary.txt`.
- `QA711 pack project_binary=true project_godot=false template=false
  version_setting=godot-alpha.11.124 engine=4.7.2-stable (official)`.
- 703 in the pack: `ring_at=(34.000,0.3679,-5.000)`, constants `RING_R 0.92`,
  `RING_TUBE 0.28`, `RING_Y 1.74`, `HOLD_EXTRA 0.28`; torus inner 0.640 / outer 0.920,
  rings 24, segments 8, mesh position (0, 1.74, 0), 384 faces; base ring
  `pos=(0.0, 0.22, 0.0) inner=0.680 outer=0.840 rings=16 seg=4 faces=128 mat=shared_stone`;
  real W push seats the stone and lights the hoop (3595 ms headless, 3618 ms windowed),
  `s=9.000 homed=true lit=true scale=1.220 emission=ab8d59 energy=1.376 operator=1
  albedo=ffd997 em_tex=yes draws=9 tris=1460 materials=4 lights=1`; ring shade `1x64
  stops=[0.0, 0.25, 0.5, 0.75, 1.0] inner=0.62 ridge=1.00 outer=0.70 under=0.34`.
  Windowed lit night hoop side core (1280x720, 3.50 m): `core_px=55375 max_lum=195.6
  p90_lum=165.1 mean_lum=129.0 max_ch=224 clip_px=0 rgb=(147,127,93)`.
- 706 in the pack (windowed run on the same pack has the real MultiMesh buffers; headless
  skips instance-dependent overlap/ground checks because the instance buffer is empty
  there, as in 701): `peaks_dress=277 crystals=8 scatter=3245 all=3530 scatter_solids=28`,
  parts Snow 6, Shards 20, Boulders 8, Grass 211, Blooms 30, Posts 2; scatter Grass 2342,
  Stems/Heads 416/416, Shrubs 8, Rocks 17, Mushrooms 5/5, Petals 26, Blossoms 2,
  Fireflies 8; overlap blocks 18, overlaps 0, min gap 0.46 m; ground checked 285,
  floating 0, sink 0, worst 0.01 m, lowest -0.74 m; injected-W lane walk
  `frames=105 start=(0.00,-0.97,31.20) end=(-0.11,-0.67,19.39) walked=11.81 end_clear=0.02
  max_drop=0.00 holes=0 below=0 max_stall=0 floor=true` (same in headless).
- 709 in the pack: `words_mm=463 trail_lanterns=3 trail_lights=3 scatter=3128 all=3591
  scatter_solids=26`; parts Grass 99, Bushes 6, Pebbles 30, Blooms 56, Posts 4,
  LanternPosts 4, LanternOrbs 4, HueStones 4, TrailStraw 101, TrailPebbles 88,
  TrailBoulders 10, TrailPosts 6, BuntingPoles 2, Knobs 2, Ropes 24, Flags 23; scatter
  Grass 2265, Flowers 398/398, Shrubs 7, Rocks 19, Mushrooms 4/4, Petals 25,
  Blossoms 0, Fireflies 8; stops room `ground_pieces=3101 nearest_stop_dist=3.03
  within4m=103 within5m=287`; overlap blocks 36, overlaps 0, min gap 0.73 m.

## Packed boots (`docs/qa/711/scripts/boots-711.sh`, fresh copy and data root, Dummy audio)

| Boot | Exit | Result |
|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 28 s, stderr 0 B, `version=godot-alpha.11.124` |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 48 s, stderr 0 B, 9 boot stills written, `version=godot-alpha.11.124` |
| GL fallback (`--qa-start294 --qa-tag=gl`, `opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=39777 enter_ms=40205 control_ms=46479 veil_ms=2483 frames=737 mean_dt_ms=61.28 worst_dt_ms=33120.68 lum_frames=0 near_black=0`, 54 s, stderr 0 B (no version line, as in 11.123) |

Logs: `docs/qa/711/logs/headless.log`, `window.log`, `gl-fallback.log`, `boot-console.txt`.

## Stills from the exported build (`docs/qa/711/stills/`)

9 PNG, 1280x720, windowed pack probe above (same EXE, real GPU, D3D12), HUD hidden:

- `711-words-{arrival,mid,edge}-{day,noon}.png` (6): Words arrival (child `(0,30)`), mid
  `(0,21)`, edge `(18,26)`, aim `(0, ground+2.6, 14)`; day = dusk, noon = green-noon.
- `711-peaks-lane-day.png`: Peaks arrival lane, child `(0,30)` aiming the spire
  `(0, ground+3.4, 14)` at golden.
- `711-grove-hoop-lit-night.png`: side view of the lit hoop at night after the real W seat
  (cam 3.50 m from the ring).
- `711-grove-hoop-chase-night.png`: hold chase view of the lit hoop at night.

Stills are not in the sealed folder; they live only in `docs/qa/711/stills/`.

## Credits

Same third-party content as 11.123; no new model, texture, sound, voice clip, font or
library in 11.124. `CREDITS.md`, `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `licenses/` are
in the folder.

## Not proven

- **No human play or look.** No child or adult played 11.124 or looked at the stills; all
  runs are scripted, Dummy audio. Nobody heard any sound or voice line.
- **No physical gamepad, no touch hardware, no phone/tablet.** Input is injected events.
- **No ROG Ally or low-end run; no handheld frame rate.** Every number comes from this
  desktop (AMD Radeon Graphics), one screen, D3D12 and the GL fallback; no 4K/mobile,
  thermal or handheld run.
- **No rendered-frame-time measurement on Words or Peaks cameras.** The `COST688` lines
  are the Grove stand seat and stand-pair readouts. GL fallback boot numbers
  (`mean_dt_ms=61.28`) are a boot timing log, not a frame-rate proof.
- **Dummy audio everywhere.** Loudness, clipping and mix are unverified by ear.
- **Open items carried:** the raised hoop can be jumped through (no collider, accepted in
  700), the lit hoop at noon clips its red channel on the ridge (703), the Peaks crystal at
  `(-12.6, 5.6)` is blocked from the lane side by an existing scatter tree (706), and
  `qa_362_words_check` still fails one pre-existing check on the 541 camera occluder and is
  not in `run_suite.sh` (709); the 709 bar limits on pebbles/bunting remain.
- **A hard kill or crash inside the 1.5 s save delay** still loses the seat flag; only
  graceful close paths flush (693).
