# Starlight Hollow godot-alpha.11.130 - build notes (piece 746)

Build folder: `StarlightHollow-11.130-2027-01-01` (stamp
`C:\Users\error\freebuff\build\StarlightHollow-11.130-2027-01-01`, Desktop copy
`C:\Users\error\Desktop\StarlightHollow-11.130-2027-01-01`, ally zip
`C:\Users\error\freebuff\build\old-builds\StarlightHollow-ally-11.130.zip`).
Date is UTC (2027-01-02).

## Source

- Start HEAD `9bbecb0` (piece 745 audit record) = `origin/godot-development`,
  tracked tree clean.
- Record fixes commit `e9e1fc7` (`docs(qa): 746 fixes the 745 audit record items
  (opening angle, gate snag, inside decision, suite note)`):
  `docs/qa/742-solid-props.md`, `docs/qa/744-cage-fix.md`,
  `docs/qa/745-audit.md`, and the comment lines only of
  `godot/world/roll_stand.gd` (no code or number changed; the `solid_props742`
  probe re-run after the comment edit: 80 checks, 0 failures, 164 s, inside 3 of
  16, escape 2 of 8, best 8.945 m, walk-in gaps 1.170 / 1.185 / 1.170 / 1.193).
- Version bump commit `37c8ec6` (`chore(release): bump version to
  godot-alpha.11.130`), pushed: `godot/VERSION` and the single `config/version`
  line of `godot/project.godot` (`godot-alpha.11.129` -> `godot-alpha.11.130`).
  Nothing else in that file. No other product file changed: no pin, bar,
  threshold, preset, allowlist or test.
- Gate head / export commit `37c8ec64bc780a6430efe5eb341356d6bfb9da4a`: no commit
  between the bump, the gate and the export.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.130` (`core.autocrlf=false`): 2027-01-02 03:31:42
  UTC - 04:29:18 UTC (57 min 36 s, 3456 s).
- Version string `godot-alpha.11.130`, read back from the EXE in the packed
  boots and from inside the pack.
- `godot/tools/qa/windows/pack_allowlist.txt` unchanged.

## What is new in 11.130 since 11.129

Since the 11.129 build (`da66fe6`) the product delta to the bump commit
(`git diff --numstat da66fe6..37c8ec6 -- godot/`) is piece 742 (solid collision
for the Grove stand, the Falls perch rail and vane, and the Hollow orb seats and
stems; commit `39f5005`), piece 744 (open the west half of the Grove base band;
commit `260f5e3`), the 746 comment-line figure and the version lines:

| File | Lines | Change |
| --- | --- | --- |
| `godot/world/roll_stand.gd` | +82/-0 | 742: `StandRing` body under `Ring` (2 post shapes, a 12-box base band, 24 + 24 hoop boxes), layer 1, mask 0, in `camera_ignored_solids`. 744: `BASE_BOX_OPEN := [4, 5, 6, 7, 8]`, `_ring_boxes` takes a `skip` list, the base-band call skips boxes 4..8 (the west half toward the nook); 2 post boxes + 24 + 24 hoop boxes unchanged; visible base ring, posts and hoop unchanged. 746: 2 comment lines (opening figure 108.14..251.86 deg, 143.72 deg); no code, constant or number changed. |
| `godot/world/adventure/island_runtime.gd` | +64/-0 | 742: `HollowOrbSolids742` (6 court orb seats + 6 stems, 12 shapes, layer 1, mask 0, not in `camera_ignored_solids`); `PerchRailBody` on the Falls wind perch (4 posts, north / south / east bars and the vane pole; the west top bar has no collider so the wind ride can land). |
| `godot/tools/qa/qa_742_solid_props.gd` | +1022/-0 | 742 test (74 checks) + 744 (+98: three checks; 80 checks): 16-take-off east scan (no inside landing trapped), inside escape (2 of 8 directions out, best 8.945 m), walk-in gap. Test code only, not in the pack. |
| `godot/tools/qa/qa_roll_stand.gd` | +1/-1 | 742: expected own-collider list `[BallBody]` -> `[BallBody, StandRing]` (test line only). |
| `godot/tools/qa/run_suite.sh` | +1/-0 | 742: new suite entry `solid_props742` (127 -> 128 entries; pass lines 5346 -> 5426, +80). |
| `godot/VERSION`, `godot/project.godot` | +1/-1 each | bump to `godot-alpha.11.130`. |

No new mesh, material, light or shadow caster; no preset, bar, threshold or
allowlist change. Declared cost: 3 new layer-1 bodies: `StandRing` 57 shapes
(2 posts + 7 base + 24 hoop + 24 lit; 62 at 742 before the 744 opening),
`PerchRailBody`, and `HollowOrbSolids742` (12 shapes). Pins measured on
11.130's packed build: Hollow bodies 199, camera occluders 122, lights 9, shadow
casters 306 (277/6/6/17), moon solids 6, dress batches 3, dress bodies/lights/
shadow 0/0/0; draws 374 / 161 / 214 / 275 / 393 (arrival / mid / observatory /
wishing / path). Against 11.129's pins in the brief (199 ... 393): all equal.
Note: 11.129's own build record (739/740) read Hollow bodies 198; 742 added
`HollowOrbSolids742` (+1 body, the only pin that moved in 742), so the tree has
read 199 since 742 (745's windowed run on the 11.129+742/744 tree also read
199). No unexplained drift.

## Gate (full suite on the bumped commit, fresh clone)

`docs/qa/746/scripts/gate-746.sh`: clone `build/starlight-build-11.130`,
`GODOT=<toolchain console exe> QA_LOG_DIR=<clone godot/build/qa/746-gate> bash
godot/tools/qa/run_suite.sh`, no `-Fast`, `core.autocrlf=false`. Ran
2027-01-02 03:31:42 UTC - 04:29:18 UTC (3456 s).

```
suite run 2027-01-02 04:29:18 UTC
commit=37c8ec64bc780a6430efe5eb341356d6bfb9da4a
tree=clean
entries=128
pass-lines=5426
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**128 entries, 5426 PASS lines, 0 FAIL lines, exit 0, `SUITE PASSED`,
tree=clean** (128 `ok` lines and 0 `FAIL` lines in the console;
`gate-status-before.txt` / `gate-status-after.txt` 0 bytes). No flake and no
rerun. Gate `roll_stand` line (`roll_stand-gate.log`): `ROLL688 mesh draws=9
tris=1460 materials=3`; `COST688 frames_seat frames=195 vsync_off=1
before_mean_ms=16.54 lit_frame_ms=16.97 after_mean_ms=16.68 p95_ms=17.28
max_ms=18.46 over_22_2=0`; `QA qa_roll_stand: 116 check(s), 0 failure(s), 164
s`. Gate `solid_props742`: 80 checks, 0 failures, 163 s; gate `wind_lift`: 25
checks, 0 failures, 14 s.

## Export and pack (from the clean gate commit)

`bash docs/qa/746/scripts/export-746.sh`, exit 0; the clean clone exported into
`godot/build/windows-11.130-hollow`, and that folder was moved out of the
clone to `C:\Users\error\freebuff\build\StarlightHollow-11.130-2027-01-01`.
Ran 2027-01-02 04:29:36 - 04:30:28 UTC (52 s).

```
GATE OK gate=37c8ec64bc780a6430efe5eb341356d6bfb9da4a stamp=37c8ec64bc780a6430efe5eb341356d6bfb9da4a entries=128 pass-lines=5426 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built C:\Users\error\freebuff\build\starlight-build-11.130\godot\build\windows-11.130-hollow\StarlightHollow.exe (208,711,088 bytes) godot-alpha.11.130
```

- **Pack counts:** entries 2262, allowlisted 2262, unexpected 0, missing 0,
  forbidden 0 (`PACK OK` from `check_pack.ps1`, `pack-check.log`, exit 0),
  same preset and allowlist as 11.129.
- **Export layout:** 5 flat files (`StarlightHollow.exe`, `BUILD.txt`,
  `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `SHA256SUMS`) plus `licenses/`
  (7 licence texts) = 12 files, 208,853,859 bytes before the seal adds the
  notes, stills and logs; `export-flat-files.txt` has 6 entries. `SHA256SUMS`
  11 lines, all verified in place (11/11 OK, exit 0).
- **EXE:** **208,711,088 bytes**, SHA-256
  **`eb84dde42a4669c46a5643e17e9e7f4452389ae66690cbefc81fdae6ed891a61`**.
  `BUILD.txt` reads `godot-alpha.11.130` / `StarlightHollow.exe` /
  `208711088 bytes` / `2027-01-02 04:30 UTC`. A rebuild is not
  byte-reproducible (724); this is the hash of the shipped EXE itself.

## Packed boots on the sealed EXE

`bash docs/qa/746/scripts/boots-746.sh`, fresh copy and data root per boot,
Dummy audio, same sealed EXE sha256 `eb84dde4...ed891a61`:

| Boot | Exit | Key line | Time | stderr | Version |
|---|---|---|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]` | 27 s | 0 B | `godot-alpha.11.130` |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 9 boot stills, adapter AMD Radeon Graphics | 46 s | 0 B | `godot-alpha.11.130` |
| GL fallback (`--qa-start294 --qa-tag=gl`, `opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=45533 enter_ms=45975 control_ms=52464 veil_ms=2696 frames=726 mean_dt_ms=69.16 worst_dt_ms=38155.14 lum_frames=0 near_black=0 first_lum_ms=-1 first_lit_ms=-1 first_lit_mean=-1.00` | 60 s | 0 B | no version line in START294 |

The headless and windowed D3D12 boots each report `version=godot-alpha.11.130`.
The GL fallback boot's `START294` output prints no version string; it runs the
same sealed EXE. First-frame time of the GL fallback: **45533 ms**. Logs:
`docs/qa/746/logs/{headless,window,gl-fallback}.log`, `boot-console.txt`.

## Proof from inside the exported pack

`bash docs/qa/746/scripts/pack-746.sh`: engine
`.toolchain/Godot_v4.7.2-stable_win64_console.exe` with `--main-pack
StarlightHollow.exe` (pack SHA-256 `eb84dde4...ed891a61`).

`probe_746_pack.gd`: **headless exit 0, 12 checks, 0 failures (9 s); windowed
1280x720 D3D12 exit 0, 12 checks, 0 failures (18 s)**. Logs
`pack-probe-headless.log`, `pack-probe-windowed.log`, `pack-probe-summary.txt`.
What the pack carries, read back from the sealed pack (windowed run):

```
QA746 pack project_binary=true project_godot=false template=false version_setting=godot-alpha.11.130 engine=4.7.2-stable (official) display=Windows image=1422x800
QA746 grove stand ring_at=(34.00,0.37,-5.00) StandRing total=57 posts=2 base=7 hoop=24 lit=24 other=[]
  base=["BaseBox0", "BaseBox1", "BaseBox10", "BaseBox11", "BaseBox2", "BaseBox3", "BaseBox9"]
  enabled=33 disabled=24 layer=1 mask=0 ignored=true
QA746 hollow moon_solids=6 lights=9
```

- Grove 744 cage fix in the pack: `StandRing` has 57 shapes = 2 posts + 7 base
  (boxes 0,1,2,3,9,10,11; 4..8 absent) + 24 hoop + 24 lit; layer 1, mask 0, in
  `camera_ignored_solids`; rest state 33 enabled / 24 disabled.

Pins and draws measured on the packed build: `probe_731.gd` mode `world` via
`--main-pack`, windowed 1280x720 D3D12, state `pack`, tag `746` (exit 0, 3
PASS / 0 FAIL; `pack-world-746.log`):

```
QA731 world tag=746 state=pack display=Windows bodies_all=199 camera_occ=122 lights=9 shadow_casters=306 casters=MeshInstance3D=277,MultiMeshInstance3D=6,CPUParticles3D=6,Sprite3D=17 moon_solids=6 dress_batches=3 dress_list=[HollowDressBatch0 HollowDressBatch1 HollowDressBatch2] dress_bodies=0 dress_lights=0 dress_shadow=0
```

Draws dress-on (6-frame average): **374 / 161 / 214 / 275 / 393** (arrival /
mid / observatory / wishing / path), tris **414701 / 465915 / 414701 / 465915 /
455923**; dress-off 371 / 158 / 211 / 273 / 390. Equal to 11.129's pins in the
brief (bodies 199, occluders 122, lights 9, casters 306 (277/6/6/17), moon
solids 6, dress 3; draws 374/161/214/275/393) - no drift. 745's windowed run on
the 11.129 tree with the same probe also read 199.

## Still proof (`docs/qa/746-build/`, 3 PNG)

1280x720 RGB8, windowed D3D12 on the sealed EXE via `--main-pack`, low-tide
(day), HUD hidden, from `docs/qa/746/scripts/probe_746_stills.gd`
(`stills-746.sh`, exit 0, 10 PASS lines, 0 FAIL, `QA probe_746_stills: 10
check(s), 0 failure(s), 21 s`, log `stills.log`). All 3 were viewed by the agent
at 1280x720. Poses from the stills log:

1. `746-grove-hoop-east.png`: third person on the east approach (+x), child
   `(39.20, 0.43, -5.00)`, camera `(42.36, 4.82, -6.14)` (4.47 m boom, east and
   above), looking west at the Grove hoop stand `(34.00, 1.31, -5.00)`. Shows:
   the child on the east approach, the trough rails leading west to the stand,
   the raised pale hoop on its base ring, the nook behind it, the meadow and
   the Sunbeam Meadow sign beyond. 744 collision scope.
2. `746-stand-ring.png`: third person close, child `(34.80, 0.40, -1.80)`,
   camera `(36.51, 5.56, 0.00)` (4.47 m), looking at the stand ring
   `(34.00, 1.16, -5.00)`. Shows: the hoop ring above the base ring on the
   ground, the trough rails running through it, the nook to the left, the ball
   and the big stone to the right, the child and the bee. Same look as 11.129
   (collision only).
3. `746-hollow-observatory.png`: one Hollow view, third person, child
   `(5.40, -1.65, 26.20)`, camera `(3.00, 1.98, 29.27)` (4.47 m), looking at
   `(10.00, 0.28, 23.00)`. Shows: the Lantern Hollow moon orb inside its gold
   ring on the white observatory base, the purple moon columns, the Hourglass,
   the child and the path; low-tide day.

These are scripted stills from the running packed game, not a human look.

## Seat frame time - 3 runs

`docs/qa/746/scripts/cost-746.sh`: `qa_roll_stand` (windowed 1280x720 D3D12),
alone on the GPU, clean gate clone `build/starlight-build-11.130` at `37c8ec6`
(version `godot-alpha.11.130`), fresh data root and out dir per run. No ceiling
or bar raised; bar 16.66 / 16.66 / 16.67 ms (from 735). 11.129's seats were
16.68 / 16.66 / 16.68 ms.

| run | `after_mean_ms` | vs 11.129 | vs bar | p95 | max | `over_22_2` | frames | PASS/FAIL | sec |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | --- | ---: |
| 1 | **16.67** | -0.01 | +0.01 | 17.05 | 17.56 | 0 | 195 | 116 / 0 | 188 |
| 2 | **16.66** | 0.00 | 0.00 | 17.08 | 18.68 | 0 | 293 | 116 / 0 | 174 |
| 3 | **16.69** | +0.01 | +0.02 | 17.17 | 17.44 | 0 | 195 | 116 / 0 | 188 |

All three runs exit 0 and read `ROLL688 mesh draws=9 tris=1460 materials=3`;
`before_mean_ms` 16.53 / 9.51 / 16.53; `lit_frame_ms` 16.79 / 16.33 / 16.84;
`add_draws` 8.92 / 5.58 / 8.92 and `add_prims` 1526.2 / 658.5 / 1610.0 (view-pair
sampling, not a pass bar; same order as 11.129's 5.75 / 5.67 / 5.75 and
662.8 / 626.0 / 691.8). Logs `docs/qa/746/logs/seat-{1,2,3}.log`,
`seat-summary.txt`. Low note carried from 11.129: the seat mean is +0.01 to
+0.02 ms above the 735 bar in 2 of 3 runs; the probe passes 116 / 0 with
`over_22_2 = 0` in every run.

## What 11.130 carries for the player (742 + 744)

- Grove roll stand: the raised hoop, its two posts and the base band are solid
  (742); the west half of the base band is open since 744, so a child who lands
  inside the base ring walks or jumps out in 2 of 8 directions round the west
  post (best 8.945 m), 400-frame hold leaves, trapped 0; before 744 she could
  not get out in any direction (0 of 8, best 0.361 m).
- Falls wind perch: the rail (four posts, north, south and east bars) and the
  vane pole are solid; the west top bar stays visible decoration so the wind
  ride still lands on the perch.
- Lantern Hollow: the six court orb seats and their stems are solid
  (`HollowOrbSolids742`, 12 shapes).

## Doc fixes carried in this piece (745 audit follow-ups)

- Opening angle: 108.14 to 251.86 deg at the inner corners (143.72 deg) now in
  `docs/qa/742-solid-props.md`, `docs/qa/744-cage-fix.md` and the
  `godot/world/roll_stand.gd` comment (was 109.8 to 250.2 deg / 140.4 deg).
- `docs/qa/744-cage-fix.md` section 7 "Known findings": the accepted inside = 3
  decision (inside = 0 needs the west post collider removed, which breaks
  "keep both posts solid") and the pre-existing nook gate corner snag (1 of 7
  after 744, 0 of 6 before, never enclosed).
- `docs/qa/745-audit.md`: the 128 / 5426 / 0 / 3337 s figure is confirmed by
  count with 745's own wall time 3158 s; the 737 aim and 738 camscan probes are
  not in `run_suite.sh` and were run separately (26/0 and 5/0).

## Desktop, seal and ally zip

See `docs/qa/746-build-11.130.md` section 8 for the stamp, Desktop, seal and
ally zip numbers; this copy is the seal-time item set (release docs,
`BUILD-NOTES.md`, `CREDITS.md`, stills, logs).

## Not proven

- **No human play.** No child or adult played 11.130 or looked at these 3
  stills; the stills were opened by the agent only. All runs used Dummy audio;
  nobody heard any sound or voice line.
- **No hand-played windowed run of the hoop.** The 744 cage fix and its escape
  behaviour were measured by scripted, injected input in headless runs (the
  suite's `solid_props742` probe and the 745 audit's 196-case search); no
  person played a windowed session at the Grove hoop in 11.130.
- **No physical gamepad or touch input.** Input is injected events only.
- **No ROG Ally or handheld run and no handheld frame rate.** Every number
  comes from this desktop (AMD Radeon Graphics), one screen, D3D12 and the GL
  fallback.
- **No rendered Hollow frame time.** `COST688` covers the Grove stand seat
  window and stand pair only; no Hollow view frame time was measured rendered.
- **Carried open items (colliders corrected after audit `123cdd5`; the 746 copy from 11.129 was false on the three collider lines):**
  - the raised hoop **is solid** since 742 (`StandRing`: 24 unlit + 24 lit hoop
    boxes, kept by 744); a child can land on it from above (drop-only, 742
    record section 4);
  - the Wishing court orb seats and stems **are solid** since 742
    (`HollowOrbSolids742`: six seat cylinders + six stem cylinders, 12 shapes);
    the outer side of the ring can still clip the visible 0.19 m seat and
    0.51 m stem (visual clipping not tested);
  - the Falls perch rail and vane: `PerchRailBody` is solid (4 posts, north /
    south / east bars, vane pole = 8 shapes); only the **west top bar** and the
    **vane head above the pole** have no collider (742 record section 11);
  - still carried: the lit hoop at noon clips its red channel on the ridge (703);
    the Peaks crystal at `(-12.6, 5.6)` is blocked by an existing scatter tree
    (706); `qa_362_words_check` (59/1) and `qa_366_falls_check` (52/4) are not
    in `run_suite.sh`; a hard kill inside the 1.5 s save delay can lose the seat
    flag (693); the nook gate corner snag (745 finding: 1 of 7 run-jump attempts
    after 744, 0 of 6 before, freed along the gate, never enclosed); inside = 3
    of 16 take-offs accepted because all escape (745 audit).
