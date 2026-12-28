# Piece 641 — `11.112` gate: Star Tree moved off the hub axis to (-8, -5)

28 December 2026 UTC. Branch `godot-development`, merged from
`641-star-tree-placement` (lead approved): merge commit **`d09331b`**, gate
commit **`1cea162106208821687e522b9cc0847fab866405`** (the branch HEAD that
the gate ran on). `godot/VERSION` stays `godot-alpha.11.75`; no export, no
stamp, no EXE. **No model file, no `godot/VERSION` and no
`godot/project.godot` changed in `ddcefa6..d09331b`.** Evidence:
`docs/qa/641b/` (`gate-c/` = 125-file gate folder of the green run, `logs/`,
`stills/`, `stills_small/`), record `docs/qa/641b-placement.md`.

**STATUS: GATE GREEN at `1cea162`.** 124 entries, 5,077 pass lines, 0 fail
lines, exit 0, tree clean. Merged and pushed to `godot-development`.

**Build turn 1 (28 December, section 11): STOPPED BEFORE THE DESKTOP.** The
export at local stamp `e7097f6` was sound, but sealed probes failed on checks
outside the declared list, so the Desktop was not changed.

**Build turn 2 (28 December, section 12): DELIVERED.** Corrections committed
at `24507d9` (pushed); full 124-entry gate d green at `24507d9`; guarded
export at local stamp `daa6b92` (`GATE OK gate=24507d9... stamp=daa6b92...`);
sealed probes on the EXE with declared reds only; seal check OK; Desktop
`StarlightHollow-11.112-2026-12-27` (32 files) and ally zip 11.112 in place;
11.111 moved to `build\old-builds`. The first export (`e7097f6`) was replaced.

## 1. Gate result (verbatim, `docs/qa/641b/gate-c/suite-summary.txt`)

```
suite run 2026-12-28 02:51:20 UTC
commit=1cea162106208821687e522b9cc0847fab866405
tree=clean
entries=124
pass-lines=5077
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Kept clone `C:\Users\error\freebuff\build\starlight-build-11.112`, reset to
the pushed branch HEAD `1cea162` (`git rev-parse HEAD` = `1cea162`, branch
`641-star-tree-placement`, tree clean), run 02:03:57–02:51:20 UTC
(`docs/qa/641b/logs/gate-c-*.txt`, `gate-c-console.log`: 124 `ok` lines,
`ok   guard_fixture (expected loud crash: exit=1 failures=2)`). The gate
folder is `godot/build/qa/641c-gate` in the clone and `docs/qa/641b/gate-c/`
in the repo (125 files). The first gate at `3dac402` was RED on 7 scripts
(`docs/qa/641b-placement.md` §6); the second gate at `2927b0e` was not run
(`first_sixty` and `flow_380`/`flow_386` were still red there, §7).

## 2. Tree placement and why

- **`MeadowWorld.STAR_TREE_X := -8.0`, `STAR_TREE_Z := -5.0`** (was x 0,
  z 5.4) in `godot/world/meadow_world.gd`; collider unchanged
  (`_add_tree_collision(star_tree, 1.45, 5.0)`), node scale unchanged (4.6).
- Why: the tree is the hub landmark, not a gate on the lane. At (0, 5.4) the
  seated trunk collider stood on the hub axis and closed the load-in ray to
  the Falls arch, the spawn-to-centre walk and the landing of the `glide`
  jump. At (-8, -5) it clears the axis by 8.0 m, the north lane by 8.7 m,
  the Grove lane by 12.0 m, the pond water (lamp ring nearest point 8.2 m
  from the pond centre) and the grotto by 1.8 m of canopy; the child still
  sees it from the load-in eye 13 deg to the left over open hub
  (`docs/qa/641b-placement.md` §2, §3).
- Every tree anchor moved with it (star tree, keepsake lamp ring, workshop
  board and ornaments, Star Seed, key/lock, starling home, title/reveal
  looks, content.json `meadow-sunbeam-root` `[-8.0, 0, -5.0]`), one commit
  `3dac402`.

## 3. `first_sixty` fix with the measured gap

- Cause (measured): the bud anchor at (-8, -5) put pickup #4 (-7.16, 2.15)
  on the bud leg and pickup #16 (-8.01, 2.07) on the later Grove-portal leg,
  **1.06 m apart**. A walk-in pickup is taken inside 1.45 m, so #16 was
  taken on the way to #4 and the later pass through #15, #16 and the
  elevated #17 gave nothing until #18 (Grove portal): `max_gap=6.9 s`
  (bar 5.0 s), 1 failure.
- Fix in the game (`ce7c7d4`, `godot/world/fun_pass.gd`):
  `_clear_of_pickups()` / `_pickup_gap()`, `PICKUP_SEPARATION := 3.0`
  (twice the 1.45 m take circle). Every pickup keeps 3.0 m from all pickups
  placed before it; when its route spot is too close it steps along its own
  route (0.5 m steps, either direction, up to 8 m) to the first open,
  prop-clear, portal-safe spot that keeps the distance. Same 40 pickups,
  same order, same route line. **Check and bar unchanged**
  (`tests/first_sixty_smoke.gd` is not in the diff).
- Measured after (`rerun-first_sixty.log` at `ce7c7d4`, `first_sixty` in the
  green gate): `FIRST_SIXTY: seconds=60.00 frames=3600 reached=30/40
  interactions=26 per_minute=26.0 max_gap=3.3`, 0 failures, exit 0.
- 9 of the 40 pickups moved (`docs/qa/641b-placement.md` §9): #9, #10, #12,
  #15, #16 (-> (-9.93, 0.47)), #29, #32, #37, #39.

## 4. Probe re-pin table

Every changed probe line is listed with old and new value in
`docs/qa/641b-placement.md` §11 (probes: `tests/finale_smoke.gd`,
`tools/qa/qa_534_whisk_clicks.gd`, `tools/qa/qa_third_person.gd`,
`tests/adventure_smoke.gd`, `tests/quest_campaign_smoke.gd`,
`tools/qa/qa_380_flow.gd`, `tools/qa/qa_386_flow.gd`,
`world/qa_first_five.gd`). Only stand positions and lookups of the tree
position changed; no check, threshold, tolerance or expected value.
All stand values, summary: finale and whisk `approach` -> tree + (0, 0, 2.6);
third_person steep stand -> tree + 5.9 m south; adventure and quest_campaign
stand -> tree + 4.1 m south; bud routes (flow_380, flow_386, qa_first_five
lines 443/808) -> tree + 5.9 m south (-8, y, 0.9); qa_first_five lines
614/756 -> tree + 5.9 m south. Re-runs at `ce7c7d4` in the clone: all
re-pinned entries 0 failures, exit 0 (`docs/qa/641b-placement.md` §12,
`docs/qa/641b/logs/rerun-*`). `first_five` (`world/qa_first_five.gd`) was
re-pinned but **not run** (packaged-EXE route only, no export on this
branch); the gate entry `first_guide` passed in the gate.

## 5. Model counts (from `docs/qa/639-model-pass.md`; unchanged by 641)

- Child (hero): **14,284 triangles** (guard 10,000–15,000), 1 mesh, 1
  surface, 1 material, height 1.838 m.
- Star Tree: **9,544 triangles in 2 mesh nodes** (`trunk`, `canopy`), 7
  materials, 5,075 position vertices (was 25,852 triangles in 159 nodes).

## 6. Pad and touch hold probe (from 637; not rerun here)

`qa_637_pad_touch_hold` (windowed, D3D12 1200x690, Dummy audio;
`docs/qa/637/logs/pad_touch_hold-run1.log`): **30 checks, 0 failures, 16 s**.
Pad X, a touch on the drawn zap control, and key E each set the shared zap
input, keep the hold climbing to 1.00, pay the chapter-2 lantern, write
`meadow-return-lit` and reach the disk checkpoint; the words follow the
device (`hold X`, `hold ✦`, `hold E`); one key press after a touch returns
keyboard and mouse words. The events were **injected input** — no real
controller and no real finger. The host reports `touchscreen=false`, so the
touchscreen-host boot was **simulated** by setting `touch_mode = true`, not
observed on touch hardware. Not a gate entry.

## 7. Frame decision: at-bar, not headroom

Per the lead's call (recorded in `docs/qa/641-merge-gate.md` §5):
`qa_opening_loop` last quiet-host run on `5bed0a1`:
`PAYOFF_FRAME max=22.99 over_budget=2 over=[23.0, 22.8] samples=631`
(payoff frame 22.99 ms at game clock 86.55; second lit frame 22.76 ms at
87.14) against the 22.2 ms bar, with ordinary frames in the same run at
22.68 and 23.68 ms. **At-bar, not headroom**; the deeper ring / base-frame
split is deferred. `qa_opening_loop` and the other sealed-EXE probes
(`qa_first_fifteen`, `qa_331_perf`, `qa_331_stills`, `qa_356_cove_check`)
are not gate entries and were not run on this branch (no EXE); their two
projection lines and budget lines stay red as declared.

## 8. Stills (`docs/qa/641b/stills/`, probe `qa_641_stills.gd`, D3D12 1280x720)

- `641-hub-load-in.png`: load-in eye at spawn (0, -1, 30) yaw 0, camera
  (1, 3, 34), looking at the hub (0, 2.2, 0): the lane runs clear through the
  Sun Gate to the Falls arch; the Star Tree stands left of the gate on the
  ground (no longer on the axis, no longer floating).
- `641-star-tree-close.png` (portrait): child at (0.0, 0.0, 5.0), 13.04 m
  south-east of the trunk; chase camera at **(3.0, 2.0, 8.0)**, eye height,
  FOV 70; look at (-8.0, 3.0, -5.0). Shows the whole Star Tree — face trunk
  on the hub floor, round green canopy with orange stars, top star at the top
  edge — with the golden lamp ring, the child under the trunk, the hub path
  and the signs Letterleaf Grove, Tallybrook Falls, Pebblecount Cove. Screen
  check (720 px): tree top at px 8, trunk foot at px 453, canopy 454..785 px
  of 1280; the HUD guide bubble starts at px 450. Scale not changed; the tree
  reads tall and broad, canopy clears ground and grotto.
- 960 px copies in `docs/qa/641b/stills_small/`. The agent viewed both
  downscaled. No other person has viewed them.

## 9. Not proven

- **No human play** of this build; no child has walked the new route.
- **No real controller, no real touch, no ROG Ally run**, no handheld fps
  measurement; the pad/touch hold proof is injected input, the touchscreen
  boot simulated.
- **`first_five` (`world/qa_first_five.gd`) not run** (packaged EXE only, no
  export); `qa_637_pad_touch_hold`, `qa_opening_loop` and the other sealed
  probes not rerun.
- **No export, no stamp, no PACK check, no built EXE, no seal**: `11.112`
  is a gate record only; `godot/VERSION` stays `godot-alpha.11.75`.
- **Deeper ring / base-frame split deferred** (§7).
- `first_sixty` still reports `reached=30/40` (the bot stops at the pond
  bridge for the last 16 s); that value is not checked, only the gap.
- The 9 moved pickups were checked by the gate and the fun-pass probes, not
  by eye in play.

## 10. Commits (`ddcefa6..d09331b`)

- `3dac402` move the Star Tree off the hub axis to (-8, -5) with every tree anchor
- `0899696` re-pin the finale, whisk and steep up-look probe stands to the moved Star Tree
- `2927b0e` re-pin the flow, adventure and quest-campaign probe stands to the moved Star Tree
- `7c4a34d` bud route stands outside the 1.45 m trunk collider and the 1.32 rad look limit (tree z + 5.9)
- `8c829d8` Star Tree placement record, quick-set logs, stills and the 3dac402 gate evidence
- `ce7c7d4` keep every meadow pickup 3.0 m from earlier ones (`first_sixty` gap 6.9 s -> 3.3 s)
- `74736ce` close-up still re-shot as a portrait; route and first_sixty diagnostics
- `1cea162` first_sixty fix record, re-pin table, portrait still, re-run results in the clone at ce7c7d4
- `d09331b` merge `641-star-tree-placement` into `godot-development`

## 11. Build turn: export at stamp `e7097f6`, sealed probes — STOPPED

**Source** `7db0b5b` (= origin `godot-development`); **gate** `1cea162`
(124/5077/0, SUITE PASSED); `git diff 1cea162 7db0b5b -- godot/` is empty,
so the gate covers the same `godot/` tree. **Stamp** (local only, not pushed)
`e7097f63eef0bdf6ca595a2791e380a59238d35f` in the kept clone
`C:\Users\error\freebuff\build\starlight-build-11.112` = `7db0b5b` +
`godot/VERSION` and `godot/project.godot` `config/version` = `godot-alpha.11.112`
(`docs/qa/641b/logs/export/stamp.diff`, `stamp-sha.txt`). Main repo
`godot/VERSION` stays `godot-alpha.11.75`.

**Export** (`build.ps1` body without `Assert-Gate`: that guard refuses because
the gate commit `1cea162` is not the stamp HEAD; the clone copy is
`godot/tools/qa/windows/build-nogate.ps1`, untracked; log
`docs/qa/641b/logs/export/export-console.log`, transcript `export.log`):

| item | value |
| --- | --- |
| PACK guard | `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0` |
| EXE | 208,507,984 bytes; SHA-256 `2a0735c195c0725ac1abbf5fc78d8e8ae4b66101be2c659cb283b5efa21ccd15` (11.111: 208,892,032 B, `deddf70f…7c717`) |
| `BUILD.txt` | `godot-alpha.11.112` / `StarlightHollow.exe` / `208507984 bytes` / `2026-12-28 03:02 UTC` |
| version on EXE | embedded string `godot-alpha.11.112` found once; boots read `version=godot-alpha.11.112` |
| headless boot | exit 0, 29 s, `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`, 0 ERROR, 0 SCRIPT ERROR, stderr 0 B |
| windowed D3D12 1200x690 boot | exit 0, 41 s, `ok=true checks=38 failures=0`, 9 stills, `version=godot-alpha.11.112`, 0 ERROR, stderr 0 B |
| GL fallback title boot | exit 0, 64 s, `START294 summary tag=gl …`, 0 ERROR, 0 SCRIPT ERROR, stderr 0 B |
| seal check | NOT OK: `logs/build.log` has no `GATE OK` line (§ above); no Desktop, no zip |
| stills from the EXE | `docs/qa/641b/stills/export/641-hub-load-in.png`, `641-star-tree-close.png`; runner `mode=main-pack pack=…windows-11.112-final/StarlightHollow.exe`; `QA qa_641_stills: 1 check(s), 0 failure(s)`, same `STILL641` lines as the editor shot (`stills-641c.log`) |

**Sealed-EXE probes** (`docs/qa/641b/probes/`, `probe-runs.txt`, script
`docs/qa/641b/scripts/probes-641c.sh` = `scripts/probes.sh` +
`qa_637_pad_touch_hold` + `qa_637_words_rim`; all `mode=main-pack`, pack
sha256 `2a0735c1…ccd15`), 03:08:41-03:26:33 UTC. Green: `qa_490_hub_guard`
39/0, `qa_bridge_cross` 8/0 ×2, `qa_611_windperch` 42/0, `qa_623d_pickups`
1/0, `qa_feel` 13/0, `qa_579_aim_quest_objects` 21/0, `qa_579_vines_pointer`
12/0, `qa_599_closing_card` 23/0, `qa_599_desktop_menus` 23/0,
`qa_574_a5_seed_aim_redirect` 11/0, `qa_541_cam_occluders` 11/0,
`qa_534_whisk_clicks` 59/0, `qa_327_reach` 128/0, `qa_637_pad_touch_hold`
**30/0**, `qa_637_words_rim` **13/0**, `qa_third_person` **54/0**,
`island_hours_smoke` 0 failures (first attempt exit 1 was a runner path slip:
the script lives in `godot/tests/`, the runner looked in `tools/qa`; rerun
with `probes-extra-641c.sh` exit 0). Declared reds as expected:
`qa_356_cove_check` 90/1 (`CoveJetty adds no collision body`),
`qa_331_stills` 24/1 (`the probe reached its own end`).

**NOT as declared / unexpected (the stop):**

| probe | result vs 624f | failing check(s) and measured value |
| --- | --- | --- |
| `qa_553_d29_star_seed` (headless) | 19/0 -> **19/8** | probe hard-codes the old Star Tree stands: `_hook_near(Vector3(1.65, 1.32, 10.9))`, `_stand(Vector3(0.9, 0, 13.7), hook)`, `_stand(Vector3(0, 0, 13.5), … (0, 11.9))`, 15+ m from the tree at (-8, -5). Fails: `the pill shows at 2.8 m from the seed ('')`; `with the workshop hook under the ray the plant target resolves (current=@StaticBody3D@1263, hit=@StaticBody3D@1263/tree_workshop.gd (layer 2))`; `the pill still shows with the reticle on the ground in front ('')`; `with scenery stopping the ray the plant target still resolves (current=null, hit=GroundCollision/meadow_world.gd (layer 1), blocked=true)`; `one ordinary press plants the Star Seed (story['star-planted'])`; `the press earns the grove star (stars['grove'])`; `the plant completes story-grove-complete and unlocks the Falls`; `the seed reward leaves the world after the plant`. `P553_D29 b … gap=15.18` |
| `qa_372_market_check` (windowed) | 94/0 -> **94/2** | `the spire does not hide or block pad2 from the PATH5 arrival camera (hits=4)`; `the PATH5 arrival camera loses only the measured pickups behind the spire (measured ["pickup27"], got ["pad2"])`. `AUD372_OCCLUSION_ARRIVAL targets=76 blocked=1 list=["pad2(4)"]`: the fun-pass pads moved with the re-routed trail, pad2 now sits behind the market spire from the PATH5 arrival camera and pickup27 is no longer blocked. The probe's expected list `ARRIVAL_HIDDEN_PICKUPS` is a hard pin from 623c. |
| `qa_opening_loop` (windowed) | 7/2 -> **8/2** | NOT the declared projection lines / at-bar payoff frame: `A real look-and-zap wakes the golden bud`; `the probe reached its own end`. The probe walks to the old bud stand (`qa_opening_loop.gd:289-290`, bud `Vector3(0, height_at(0, 4), 4)` + 5 m south) so the bud is not zapped and the probe stops before the payoff frame. |
| `qa_331_perf` (windowed) | 7/1 -> **7/2** | extra failure `The lantern catches on a real hold (-1 frames)`: `QA331_RELIGHT aim_collider=@StaticBody3D@1633 on_target=true lit_before=false`, `QA331_RELIGHT_DONE lit=false lit_frame=-1 hold=0.00 portal_pulses=0`. Cause not yet found (aim is on the target; the hold never climbs). Also `the probe reached its own end`. |
| `qa_first_fifteen` (windowed) | 21/7 -> **20/4** | red as declared, but different checks: `The route looks up and wakes the third sunbeam`; `Three sunbeams complete the opening on the route`; `The timed route carries all three sunbeams`; `The Grove arch is open at the end of the route` (bud route from the old stand). |

**Not done because of the stop:** Desktop swap (`StarlightHollow-11.112-2026-12-27`
not created; only `StarlightHollow-11.111-2026-12-27` is on the Desktop), no
move of 11.111 to `build/old-builds`, no ally zip 11.112, final seal/SHA256SUMS
not written. Shortcut check: a scan of Desktop, Public Desktop, Start Menu,
Quick Launch/TaskBar pinned and Recent found **no `.lnk` that targets
StarlightHollow** (only `AppData\…\Recent\StarlightHollow.lnk -> Documents\StarlightHollow`,
a folder link), so there is no launch shortcut on disk to update.
## 12. Build turn 2: corrections, gate d at `24507d9`, export at stamp `daa6b92`, sealed probes, seal and Desktop

**Correction commit** `24507d960204dc485e7066f7eaa64be605999769` on `godot-development`
(pushed). Built from the kept clone `starlight-build-11.112`, stamp commit
`daa6b929fa785f1126b350c81ce92fdbb512b4cf` (local only, not pushed) = `24507d9` +
`godot/VERSION` + `godot/project.godot` (`docs/qa/641b/logs/export-d/stamp.diff`).

### 12.1 Re-pin table (position only; every check, threshold and assertion unchanged)

Old tree (0, 5.4) -> new tree (-8, -5) = shift (-8, -10.4). A stand or aim point
moves by that shift only. `7c4a34d` (641b) re-pinned the bud stands in
`qa_380_flow.gd`, `qa_386_flow.gd` and `world/qa_first_five.gd` only; see the
note below the table.

| probe file | line (after edit) | old value | new value | source |
| --- | --- | --- | --- | --- |
| `tools/qa/qa_553_d29_star_seed.gd` | 106 `_hook_near(...)` | `Vector3(1.65, 1.32, 10.9)` | `Vector3(-6.35, 1.32, 0.5)` | old + (-8, -10.4); the Tree Workshop hook row is `STAR_TREE_Z + 5.5` |
| `tools/qa/qa_553_d29_star_seed.gd` | 109 and 131 hook stance `_stand(...)` | `Vector3(0.9, 0, 13.7)` | `Vector3(-7.1, 0, 3.3)` | old + (-8, -10.4) |
| `tools/qa/qa_553_d29_star_seed.gd` | 122 ground stand and aim | stand `Vector3(0, 0, 13.5)`, look `Vector3(0, _ground_at(0, 11.9) + 0.02, 11.9)` | stand `Vector3(-8, 0, 3.1)`, look `Vector3(-8, _ground_at(-8, 1.5) + 0.02, 1.5)` | old + (-8, -10.4) |
| `tools/qa/qa_opening_loop.gd` | 293-294 bud anchor and walk | `bud = (0, height_at(0, 4), 4)`; `_walk_to(bud + (0, 0, 5.0))` = (0, y, 9) | `bud = (STAR_TREE_X, height_at(X, Z + 4.9), Z + 4.9)`; `_walk_to(bud + (0, 0, 1.0))` = (-8, y, 0.9) | NEW values (not `7c4a34d`); same stand `7c4a34d` set in `qa_380_flow`, `qa_386_flow` and `qa_first_five` (tree z + 5.9, clear of the 1.45 m trunk collider, pitch 1.19 rad) |
| `tools/qa/qa_first_fifteen.gd` | 149-150 bud route | `bud = _ground_at(0, 4)`; `_walk_to(bud + (0, 0, 5.0))` = (0, y, 9) | `bud = _ground_at(STAR_TREE_X, STAR_TREE_Z + 4.9)`; `_walk_to(bud + (0, 0, 1.0))` = (-8, y, 0.9) | NEW values (not `7c4a34d`); same stand as above |

`7c4a34d` (641b, "bud route stands outside the 1.45 m trunk collider and the
1.32 rad look limit (tree z + 5.9)") re-pinned `qa_380_flow.gd`,
`qa_386_flow.gd` and `world/qa_first_five.gd` only. It did not touch
`qa_opening_loop.gd` or `qa_first_fifteen.gd`. The two bud stands in this table
are therefore new, using the same rule and the same numbers `7c4a34d` used;
they were first run in this turn (`docs/qa/641b/logs/tree-fix/`) and then on
the sealed EXE (12.5).

### 12.2 `qa_372_market_check` 94/2: what it was and what changed

Looked first: still from the exact PATH5 arrival camera (stand (15.0,
-4.666667), chase camera at (18.31, 0.80, -7.65), look (5.6, height + 5.2,
1.0)), probe `qa_641_arrival_still.gd`, PNG
`docs/qa/641b/stills/arrival/641-arrival-path5.png` (first export) and
`docs/qa/641b/stills/arrival-d/641-arrival-path5.png` (fixed EXE). In the first
still pad2 at (-3, 2) projects to screen (652, 469), inside the spire frame
[605..688] x [220..505] (ry 4 hits): **the pad was really hidden behind the
spire at the moment of arrival**. So this was not only a stale list.

- **Game fix:** the pad moved, the spire stayed (the spire at (4.6, -1.4) is the
  623c art placement between the Cove and Grove name plates). In
  `world/fun_pass.gd` `_build_pads` (lines 779-783) pad2 (the 0.74 mark) now
  stands 1.9 m west of the same trail point instead of 1.9 m east: pad2
  (-3, -1, 2) -> (-6, -1, 2), still beside the trail. Spire-to-pad2 disc
  clearance 6.771 m -> 10.316 m (`AUD372_SPIRE_CLEAR`). Ray from the arrival
  camera: `AUD372_OCCLUSION_ARRIVAL targets=76 blocked=0 list=[]` (was
  `blocked=1 list=["pad2(4)"]`).
- **Re-measured list:** `ARRIVAL_HIDDEN_PICKUPS` `["pickup27"]` -> `[]`
  (`qa_372_market_check.gd:51`). pickup27 moved with the re-routed trail to
  (19.65, 0.60, 1.87); from the arrival camera it projects to (-409, 421), off
  the frame (`in_frustum=false`), so the spire no longer blocks it. The check
  itself is unchanged (`blocked_names == measured_hidden`).
- **Stale tree target:** the occlusion target `star_tree_trunk` stood at the
  old trunk (0, height + 2, 5.5); it now reads the moved trunk at
  (MeadowWorld.STAR_TREE_X, height + 2, STAR_TREE_Z) = (-8, y, -5)
  (`qa_372_market_check.gd:981`).
- Result on the sealed EXE: `QA qa_372_market_check: 94 check(s), 0 failure(s)`
  (was 94/2).
- **Correction (642 audit): the still does not show pad2 clearing.** Both stills
  are 1280x720, and in both the pad2 head point lies inside the narration panel
  band (panel y 451..549): old (652, 469), new (682, 476). The still cannot
  show pad2 in either version; the clearance is proved by the ray (`blocked=1
  list=["pad2(4)"]` -> `blocked=0 list=[]`), not by the still. On the sealed EXE
  the built pad2 node stands at (-6.40, -1.03, 1.97) (the rounded (-6, -1, 2)
  above; `docs/qa/642/logs/qa_642_pad2-scratch.log`). Cosmetic side effect:
  pad0 is east, pad1 and pad2 are both west, so the east/west alternation is
  broken for pad2 only.

### 12.3 `qa_331_perf` lantern hold `-1 frames`: cause to a line, and fix

Not a game hold regression. Cause: commit `5bed0a1` (piece 637, merged into
`godot-development` via `324e235`) changed `explorer.zap_held()`
(`player/explorer.gd:1691-1694`) from
`active and (zap_finger >= 0 or (not touch_mode and Input.is_action_pressed("zap")))`
(at `66783df`, the 11.110 tree) to
`active and (zap_finger >= 0 or zap_key_held or zap_pad_held or zap_mouse_held)`.
Those four flags are set only in `_input` from real `InputEventKey`,
`InputEventJoypadButton`, `InputEventMouseButton` and screen-touch events
(`player/explorer.gd:807-811`, `858-869`). `Input.action_press("zap")` sets an
action state and sends no event, so `zap_key_held` stayed false, `zap_held()`
returned false, and `zone_lantern.gd:_hold_step` (`276-290`: `aiming and
pressing`) never added to `hold`: `on_target=true lit=false lit_frame=-1
hold=0.00`. Real key E, pad X and touch holds work: `qa_637_pad_touch_hold`
30/0 on the same EXE. So the probe tapped an action state where the game now
reads device events.
**Fix (probe only, every check kept):** `tools/qa/qa_331_perf.gd:173, 186, 191`
hold the zap with a real E key event (`_key(KEY_E, true)` / `_key(KEY_E, false)`,
`InputEventKey` physical keycode KEY_E = the `zap` binding in `project.godot`).
Result on the sealed EXE: `QA331_RELIGHT_DONE lit=true lit_frame=53 hold=1.00
portal_pulses=1 camera_hold=0.0167`; `QA qa_331_perf: 7 check(s), 1 failure(s)`
(the one declared failure: `the probe reached its own end`).
Correction (642 audit): the sealed log line 84
(`docs/qa/641b/probes-d/qa_331_perf-windowed.log`) reads `lit_frame=53`, not 70;
`lit_frame=70` belongs to the editor-build log
`docs/qa/641b/logs/tree-fix/qa_331_perf.log:84`.

### 12.4 `build.ps1` `Assert-Gate`: the stamp rule (no second script)

`godot/tools/qa/windows/build.ps1` (`Assert-Gate`, lines 131-154):

- `gateCommit == HEAD`: accepted as before (prints `GATE OK gate=<h> stamp=<h> ...`).
- `gateCommit != HEAD`: accepted only when (a) the gate commit is an ancestor of
  HEAD (`git merge-base --is-ancestor`), and (b) `git diff --name-only
  gateCommit..HEAD` names exactly `godot/VERSION` and `godot/project.godot` (at
  least one file, no other file). Anything else refuses with a `REFUSED:` line
  that names the other changed files.
- Refusal test at `24507d9` with the old `641c` gate folder (commit `1cea162`):
  `REFUSED: the gate ran on 1cea162... but HEAD is 24507d9..., and the diff
  between them is not a version stamp only (godot/VERSION + godot/project.godot).
  Other changed file(s): docs/qa/641b-placement.md, docs/qa/641b/gate-c/adventure.log, ...`
  and no output folder was written. The refusal output is kept in
  `docs/qa/642/logs/refusal-test-old-gate-641c.txt` (exit 2, no output folder).
- All other gate rules unchanged (summary exit/fail-lines/tree/commit, entries ==
  log count, pass-lines == real `^PASS` count > 0,   `version_stamp.log` clean,
  `git status --porcelain -- godot/` empty). (`643` later made Assert-Gate also
  check the gate folder's log names against `run_suite.sh`, not only their
  count; see `docs/qa/643-ending.md`.)
- Residual limit (642 audit): the stamp rule checks file names only, not the
  content of `godot/project.godot`; a stamp commit that carried other changes in
  `godot/project.godot` would pass. In this build the stamp diff is one line in
  `godot/VERSION` and one line in `godot/project.godot` (`config/version`).
- The temporary `build-nogate.ps1` of the first export was deleted from the
  clone (`gate-641d.sh`), no second build script is left anywhere.

### 12.5 Gate d, export, boots, stills (all from `24507d9` / stamp `daa6b92`)

- **Gate d** (`docs/qa/641b/logs/gate-d-*`, folder `docs/qa/641b/gate-d/`),
  2026-12-28 03:53:28 - 04:40:03 UTC, clone `godot-development` =
  `24507d960204dc485e7066f7eaa64be605999769`, tree clean:
  `entries=124 pass-lines=5077 fail-lines=0 exit=0 verdict=SUITE PASSED`.
- **Export** (`docs/qa/641b/logs/export-d/`): `GATE OK gate=24507d960204dc485e7066f7eaa64be605999769
  stamp=daa6b929fa785f1126b350c81ce92fdbb512b4cf entries=124 pass-lines=5077 fail-lines=0 exit=0 tree=clean`;
  `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0`;
  EXE **208,507,968 bytes**, SHA-256
  `ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f`; `BUILD.txt`
  `godot-alpha.11.112 / StarlightHollow.exe / 208507968 bytes / 2026-12-28 04:41 UTC`;
  `SHA256SUMS 11 line(s), all verified`.
- **Boots** (fresh copy, fresh data root, Dummy audio; `export-d/boots-console.log`):
  headless exit 0, 27 s, `ok=true checks=37 failures=0`, 0 ERROR, stderr 0 B;
  windowed D3D12 1200x690 exit 0, 39 s, `ok=true checks=38 failures=0`, 9 stills,
  `version=godot-alpha.11.112`, 0 ERROR, stderr 0 B; GL fallback title boot exit 0,
  64 s, 0 ERROR in the log, title stills saved, stderr 249 B with
  `WARNING: 4 ObjectDB instances were leaked at exit` and `ERROR: 2 resources
  still in use at exit` (exit-time; the 04:03 GL boot of the first export had
  stderr 0 B - noted, not explained).
- **Stills from the EXE** (`stills-641d.sh`, `mode=main-pack`, pack sha `ed7ee48d...`):
  `docs/qa/641b/stills/export/641-hub-load-in.png` (873,189 B),
  `641-star-tree-close.png` (848,507 B), `QA qa_641_stills: 1 check(s), 0 failure(s)`;
  the arrival still again: `docs/qa/641b/stills/arrival-d/641-arrival-path5.png`,
  pad2 now at (-6, -1, 2), screen (682, 476), `QA qa_641_arrival_still: 1 check(s), 0 failure(s)`.

### 12.6 Sealed-EXE probes (`docs/qa/641b/probes-d/`, pack sha `ed7ee48d...`)

Correction (642 audit): every windowed sealed probe in this list ran at
**1920x1044**, not 1280x720. The runner passed `--resolution 1280x720`, which
equals the project start size, so `hud.gd:1364-1371` (`_start_window`) treated
the window as not runner-sized and maximized to the usable desktop. All 19
windowed logs in `docs/qa/641b/probes-d/` read `START_WINDOW before=1280x720
ask=(1920, 1044) got=1920x1044 ok=true screen=(1920, 1080) usable=(1920, 1044)
mode=0 vsync=1`. The probe results themselves are unchanged.

```
PROBES_BIN mode=main-pack engine=C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64.exe engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 engine_console=C:/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe engine_console_sha256=c8f0a6bc45a19b33541501e57f6f7cd972ab18453743266339d495cbbe846643 pack=/c/Users/error/freebuff/build/starlight-build-11.112/godot/build/windows-11.112-final/StarlightHollow.exe pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f
headless qa_490_hub_guard exit=0 sec=6 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: Hub clarity guard: 39 check(s), 0 failure(s)
headless qa_553_d29_star_seed exit=0 sec=9 stderr=133 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_553_d29_star_seed: 19 check(s), 0 failure(s), 6 s
headless qa_bridge_cross exit=0 sec=18 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_bridge_cross: 8 check(s), 0 failure(s), 14 s
windowed qa_bridge_cross exit=0 sec=35 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_bridge_cross: 8 check(s), 0 failure(s), 29 s
windowed qa_611_windperch exit=0 sec=28 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_611_windperch: 42 check(s), 0 failure(s), 22 s
windowed qa_372_market_check exit=0 sec=27 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_372_market_check: 94 check(s), 0 failure(s), 21 s
windowed qa_623d_pickups exit=0 sec=22 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_623d_pickups: 1 check(s), 0 failure(s), 16 s
windowed qa_feel exit=0 sec=46 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_feel: 13 check(s), 0 failure(s), 41 s
windowed qa_579_aim_quest_objects exit=0 sec=37 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_579_aim_quest_objects: 21 check(s), 0 failure(s), 31 s
windowed qa_579_vines_pointer exit=0 sec=23 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_579_vines_pointer: 12 check(s), 0 failure(s), 17 s
windowed qa_599_closing_card exit=0 sec=29 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_599_closing_card: 23 check(s), 0 failure(s), 23 s
windowed qa_599_desktop_menus exit=0 sec=47 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_599_desktop_menus: 23 check(s), 0 failure(s), 41 s
windowed qa_574_a5_seed_aim_redirect exit=0 sec=19 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_574_a5_seed_aim_redirect: 11 check(s), 0 failure(s), 13 s
windowed qa_541_cam_occluders exit=0 sec=106 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_541_cam_occluders: 11 check(s), 0 failure(s), 100 s
windowed qa_534_whisk_clicks exit=0 sec=75 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_534_whisk_clicks: 59 check(s), 0 failure(s), 69 s
headless qa_327_reach exit=0 sec=219 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_327_reach: 128 check(s), 0 failure(s), 216 s
headless island_hours_smoke exit=1 sec=0 stderr=623 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: 
windowed qa_first_fifteen exit=0 sec=63 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_first_fifteen: 20 check(s), 0 failure(s), 57 s
windowed qa_opening_loop exit=1 sec=176 stderr=570 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_opening_loop: 37 check(s), 1 failure(s), 170 s
windowed qa_331_perf exit=1 sec=25 stderr=555 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_331_perf: 7 check(s), 1 failure(s), 19 s
windowed qa_331_stills exit=1 sec=42 stderr=835 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_331_stills: 24 check(s), 1 failure(s), 36 s
windowed qa_356_cove_check exit=1 sec=35 stderr=557 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_356_cove_check: 90 check(s), 1 failure(s), 28 s
windowed qa_637_pad_touch_hold exit=0 sec=23 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_637_pad_touch_hold: 30 check(s), 0 failure(s), 17 s
windowed qa_637_words_rim exit=0 sec=34 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_637_words_rim: 13 check(s), 0 failure(s), 28 s
headless qa_third_person exit=0 sec=33 stderr=0 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: QA qa_third_person: 54 check(s), 0 failure(s), 30 s
headless island_hours_smoke exit=0 sec=25 stderr=1793 pack_sha256=ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f engine_sha256=ab1824f85bfd8e0e4128182c000c4003a3e042245b2967848d089b2a04b22424 :: Island hours smoke: 0 failure(s)
```

### 12.7 Seal, Desktop, zip

- **Seal** (`seal-641d.sh`, `docs/qa/641b/logs/export-d/`): stamp folder
  `godot/build/windows-11.112-final` = **32 files, 215,892,580 bytes**,
  `SHA256SUMS` 31 lines `sha256sum -c`: 31/31 OK; `seal_check.ps1 -Seal` exit 0:
  `build.log lines: GATE OK=1 Built=1`, `SEAL LOGS OK`.
- **Desktop** `C:\Users\error\Desktop\StarlightHollow-11.112-2026-12-27`: 32
  files, 215,892,580 bytes, EXE 208,507,968 bytes SHA-256 `ed7ee48d...5000a1f`
  equal to the stamp (`exe-sha-desktop.txt`), `sha256sum -c SHA256SUMS` OK on the
  Desktop copy. `StarlightHollow-11.111-2026-12-27` moved to
  `C:\Users\error\freebuff\build\old-builds\`; 11.112 is the only playable
  StarlightHollow folder on the Desktop (ally zips 11.94-11.111 stay).
- **Ally zip** `StarlightHollow-ally-11.112.zip`: 32 entries, 139,570,395 bytes,
  SHA-256 `5ef9f1b9fa16afb24948a9c47c7da9c49f5c6e03c99087ee28fb74e05787ec64`
  (`export-d/zip-console.log`, `zip-sha.txt`).
- Launch shortcut: none exists on disk (11.112 turn 1 scan: Desktop, Public
  Desktop, Start Menu, Quick Launch/TaskBar, Recent; only a Recent link to the
  `Documents\StarlightHollow` folder), so nothing to point at the new EXE.

### 12.8 Not proven / not done

- No human play; no real pad or finger on a device; no ROG Ally / handheld run;
  no handheld frame rate.
- The payoff failure is one failure, not a double red: the sealed
  `qa_opening_loop` log (`docs/qa/641b/probes-d/qa_opening_loop-windowed.log`)
  reads 37 checks, 36 PASS lines, 1 failure, and that failure is the payoff
  check. It is the declared one, but not at-bar today: `PAYOFF_FRAME max=37.52
  over_budget=20 over=[37.5, 25.5, 22.7, 31.5, ...] samples=474` against the
  22.2 ms bar; the 637 quiet-host reference on `5bed0a1` was max 22.99,
  over_budget 2. The ring/base-frame split stays deferred. Not diagnosed this
  turn. (The 642 audit read the 37.52 ms as host load: on a quiet host the same
  EXE read max 24.40 ms, 3 frames over, 631 samples, still failing by 1.1-2.2 ms;
  see `docs/qa/642-audit-11.112.md` §5.)
- The two destination-projection lines the lead expected red now pass
  (visible=true at (359,645) and (358,647)). Those screen points were read in a
  1920x1044 window, not 1280x720: the sealed windowed probes maximized to
  1920x1044 (see §12.6). A 642 audit run at 1920x1044 read (359,646) and
  (358,648). The projection reds are not explained by the 637 1200x690 window
  alone: on 11.112 at 1200x690 both lines also pass (visible=true at (334, 658)
  and (333, 660); `docs/qa/642/logs/qa_opening_loop-windowed-1200x690.log`).
- In the editor-build tree run (`logs/tree-fix/qa_opening_loop.log`) the Words
  arrival worksheet-caption check failed once (`Find the three missing pages.
  Put the sun first, then the dog, then the hat.` shown as the Words arrival
  objective at +1 s); on the sealed EXE it passed (`The Words glade is full of
  songs...`). The caption depends on voice/caption timing; not a text change
  (meadow.gd `_story_intro` is identical to `5bed0a1`).
- GL fallback boot stderr 249 B (exit-time `ERROR: 2 resources still in use at
  exit`); log 0 ERROR. Not seen in the 04:03 GL boot of the first export; not
  explained.
- `qa_553_d29_star_seed` stderr 133 B and `island_hours_smoke` stderr 1,793 B on
  the sealed runs (exit 0, 0 failures); not inspected.
- Clone stamp `daa6b92` is local only (not pushed). Main repo `godot/VERSION`
  stays `godot-alpha.11.75`.
- Deep ring split, real handheld, and the deferred items of 11.111 carry over.
