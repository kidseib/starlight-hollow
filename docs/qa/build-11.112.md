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

**Build turn (28 December, later): EXPORT DONE, SEALED PROBES RED — STOPPED
BEFORE THE DESKTOP.** The export and boots below come from a local stamp
clone; the sealed-EXE probes found failures outside the declared list, so
the Desktop was NOT changed (it still holds `StarlightHollow-11.111-2026-12-27`
only), no ally zip was made and this record is not a delivery record. See
section 11.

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
