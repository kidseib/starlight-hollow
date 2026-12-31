# Starlight Hollow godot-alpha.11.125 - build notes (piece 715)

Build folder: `StarlightHollow-11.125-2026-12-30` (stamp `build/StarlightHollow-11.125-2026-12-30`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.125-2026-12-30`, ally zip
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-ally-11.125.zip`).

## Source

- Start HEAD `2987858` (piece 713 Falls open-up) = `origin/godot-development`, tracked tree clean.
- Version bump commit `2f2cc4030330565199b48a74cb0d9a9d33bcd638` (`godot/VERSION` and the
  single `config/version` line of `godot/project.godot`: `godot-alpha.11.124` ->
  `godot-alpha.11.125`), pushed. No other line of `project.godot`, `content.json`,
  exposure (`FP_EXPOSURE 0.96`), the save path or any check bar was touched.
- Gate head / export commit `2f2cc4030330565199b48a74cb0d9a9d33bcd638`: no commit between the
  bump, the gate and the export.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.125` (`core.autocrlf=false`): 2026-12-31 04:15:58 - 05:09:27 UTC.
- Version string: `godot-alpha.11.125`, read back from the EXE in the headless and windowed
  packed boots and from inside the pack.
- `godot/tools/qa/windows/pack_allowlist.txt` unchanged (2262 entries).

## What is new in 11.125 since 11.124

Piece 713 (`2987858`): The Singing Falls opened up - shared scatter cut 11,965 -> 3,202
(all counted pieces 12,231 -> 3,468), `FallsDress` kept at 259 with two lane-side grass
drifts, the lane-mouth boulder and three bushes moved off the lane and off each other, the
two frame shrubs re-seated on the ground (2 floating -> 0, 3 overlaps -> 0), and the pinned
22-part wind perch dressed with a landing rail (posts 0.12 m, rails 0.10-0.12 m), timber X
braces, a teal weather vane with two streamers and a warmer stone tone (10 `PerchDress`
meshes). 11.124 already carried 703, 706 and 709; nothing else changed.

## Gate (full suite on the bumped commit, fresh clone)

`docs/qa/715/scripts/gate-715b.sh`: clone `build/starlight-build-11.125`,
`GODOT=<toolchain console exe> QA_LOG_DIR=<clone godot/build/qa/715-gate>
bash godot/tools/qa/run_suite.sh`, no `-Fast`, `core.autocrlf=false`. Ran
**2026-12-31 04:15:58 - 05:09:27 UTC** (53 min 29 s). Tree clean before and after
(`gate-status-before.txt` / `gate-status-after.txt` 0 bytes).

```
suite run 2026-12-31 05:09:27 UTC
commit=2f2cc4030330565199b48a74cb0d9a9d33bcd638
tree=clean
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**127 entries, 5346 PASS lines, 0 FAIL lines, exit 0, SUITE PASSED, tree=clean.** The two
`ERROR: FAIL` lines in `guard_fixture.log` are the expected negative test. A first gate
attempt was stopped early when `roll_stand` took one 114 ms hitch frame while host read
commands were running (`failed-gate1-*.log`); the re-run above on the same clean clone and
an untouched machine passed `roll_stand` 116/0. `roll_stand` in the gate:

```
ROLL688 mesh draws=9 tris=1460 materials=3
COST688 view pairs=12 add_draws=7.92 add_prims=1134.5 (stand on minus off, same camera)
COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.53 lit_frame_ms=16.74 after_mean_ms=16.69 p95_ms=17.11 max_ms=17.47 over_22_2=0
```

## Export and pack (from the clean gate commit)

`bash docs/qa/715/scripts/export-715.sh`, exit 0; `windows-11.125-stand` moved to
`build/StarlightHollow-11.125-2026-12-30`.

```
GATE OK gate=2f2cc4030330565199b48a74cb0d9a9d33bcd638 stamp=2f2cc4030330565199b48a74cb0d9a9d33bcd638 entries=127 pass-lines=5346 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.125-stand\StarlightHollow.exe (208,697,504 bytes) godot-alpha.11.125
```

- **EXE:** 208,697,504 bytes, SHA-256 in `SHA256SUMS` and the repo record.
- **Pack counts:** entries 2262, allowlisted 2262, unexpected 0, missing 0, forbidden 0.

## Packed boots and pack proof

Fresh copy and data root per boot, Dummy audio:

| Boot | Exit | Key line |
|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 28 s, stderr 0 B, `version=godot-alpha.11.125` |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 48 s, stderr 0 B, 9 boot stills, `version=godot-alpha.11.125` |
| GL fallback (`--qa-start294 --qa-tag=gl`, `opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=58115 enter_ms=58672 control_ms=65802 veil_ms=3325 frames=574 mean_dt_ms=103.01 worst_dt_ms=47046.55 lum_frames=0 near_black=0`, 72 s, stderr 0 B (no version line) |

Pack probe (`--main-pack StarlightHollow.exe`, pack SHA-256 `b7572ed5...0c31`): headless
exit 0, 10 checks / 0 failures; windowed 1280x720 D3D12 exit 0, 21 checks / 0 failures.
`QA715 pack project_binary=true project_godot=false template=false
version_setting=godot-alpha.11.125 engine=4.7.2-stable (official)`. Falls in the pack:
`falls_mm=259 plumes=7 scatter=3202 all=3468 scatter_solids=28`; `FallsDress` families
grass 191, bushes 5, boulders 7, flowers 19, wind ring 7, wind posts 4, apron 24, frame
shrubs 2; scatter grass 2336, flower stems/heads 399/399, shrubs 7, rocks 21, mushroom
stems/caps 4/4, petals 23, blossoms 1, fireflies 8; cascade `(0.00, 11.60)`, wheel
`(0.00, 14.00)`, `sight_on_wheel=true`, nearest stop to entry axis 16.3 m, friend 18.0 m;
`perch_top=6.40 perch_meshes=22 perch_dress_meshes=10`; ground checked 252, floating 0,
sink 0, worst 0.02 m at `FallsDressBushes@(6.4,17.0)`, lowest -0.46 m at
`FallsDressBoulders@(-5.4,20.2)`; overlap blocks 18, overlaps 0, min gap 1.05 m; stops
`ground_pieces=3019 nearest_stop_dist=2.63 within4m=128 within5m=292`.

Stills in `docs/qa/715/stills/` (8 PNG, 1280x720, windowed pack probe on the sealed EXE):
`715-falls-{arrival,mid,edge,perch}-{day,noon}.png`.

Shipped logs: `logs/headless.log`, `logs/window.log`, `logs/gl-fallback.log`,
`logs/packed-checks.txt`, `logs/build.log`, `logs/suite-summary.txt`,
`logs/roll_stand-gate.log`. The repo record `docs/qa/715-build-11.125.md` has the full
numbers.

Not proven: no human play or look, no physical gamepad/touch/handheld, no ROG Ally frame
rate, Dummy audio only, no rendered-frame-time measurement on the Falls cameras.
