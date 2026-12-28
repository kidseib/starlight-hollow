# 641b — Star Tree placement: move off the hub axis to (-8, -5)

28 December 2026 UTC. Branch `641-star-tree-placement` off `godot-development`
(`ddcefa6`). `godot/VERSION` stays `godot-alpha.11.75`. No export.

**Part A (sections 1-8)** is the first turn: move, first gate (RED), first
fixes. **Part B (sections 9-13)** is the second turn: the `first_sixty` game
fix, the portrait still, the probe re-pin table, the re-runs and the second
gate. Evidence: `docs/qa/641b/` (logs, stills, `gate/` = the 125-file gate
folder of the first run, `scripts/` are in `docs/qa/641/scripts/`).

## 1. Diagnosis (confirmed from source)

- Old `star_tree_alpha8` trunk AABB: local y -1.110..1.110, node y
  (after `_rebase_tree_parts`): +1.101 -> collider (child of the scaled node)
  floated 5.1..10.1 m above the hub floor at (0, 5.4).
- New `star_tree_alpha8` trunk: local y 0..2.039, node y 0 ->
  `_rebase_tree_parts` (meadow_world.gd:741-766) seats the node on the trunk
  AABB bottom; the wheel collider `_add_tree_collision(star_tree, 1.45, 5.0)`
  now stands ground+0.02..ground+5.02 **on the hub axis** at (0, 5.4).
- At (0, 5.4) the trunk closed the load-in ray to the Falls arch (ray hit at
  23.2 m, `hub_clarity`) and the spawn-to-centre walk (first blocker 23.1 m,
  `zone_flow`), and took the landing of the `glide` jump (`from_apex` 0.00 m).

## 2. Where the Star Tree belongs (art intent)

The tree is the hub landmark, not a gate on the lane. The lanes converge on a
hub heart near (0, 5)-(0, 0): the arrival lane ends at (0, 5) and the north
lane leaves it asking for (1.5, 0) -> (0.5, -7) -> (0, -16) - a junction, not
a stop. The load-in eye sits at (0, 0, 30) yaw 0 with the Falls arch dead
ahead on the axis (bearing 0.0 deg), and `qa_493_zone_flow` measures the
meadow spawn-to-activity line as the open axis. The ring (keepsake lamps,
radius 7.1 m, `tree_workshop.gd`), the workshop board and ornaments (5.5 m
and 1.69 m north of the trunk), the Star Seed (5.6 m south), the key/lock
(2.05 m / 1.05 m south) and the key tree's old spot at (0, 5.4) are all
relative to the trunk. Nothing in the intent puts the trunk on the axis; at
(0, 5.4) it was a floating collider that nobody could feel.

**Correct placement: the hub's north-west shoulder, x -8.0, z -5.0**
(`MeadowWorld.STAR_TREE_X`, `STAR_TREE_Z` in `meadow_world.gd`, 641). It
clears the axis by 8.0 m (trunk edge 6.55 m from x = 0), the north lane by
8.7 m, the Grove lane by 12.0 m, the pond water (lamp ring nearest point
15.3 - 7.1 = 8.2 m from the pond centre (-16, 8), r 7) and the grotto at
(-18, -13) by 1.8 m of canopy; no `PATHS` line or arch ray is touched. The
child still sees it from the load-in eye 13 deg to the left over open hub.

## 3. What moved (one constant pair, `meadow_world.gd`)

`const STAR_TREE_X := -8.0` / `const STAR_TREE_Z := -5.0` (was `STAR_TREE_Z
:= 5.4`, x hardcoded 0). Commit `3dac402`:

- `meadow_world.gd`: `_build_star_tree` (node, moss patches, glow, rune,
  vines, leaf clusters, stars, base light), `_rebase_tree_parts` (seat and
  six root limbs), `_shape_star_tree` (limbs), `_dress_star_tree` (flare,
  strips, roots), `_fit_tree_face` (face height). Collider untouched:
  `_add_tree_collision(star_tree, 1.45, 5.0)`.
- `meadow.gd`: warm view target (847), `gate_bloom` (1977), wake distance
  (2253), star reward flight end (2406), Star Seed (3021, now tree + 5.6 m),
  motes (3133), nav fallbacks (4016/4019), guide target "Turn the key"
  (4243), grove trail start (4436), honey nest (4468, tree + (2.8, 1.6)),
  sockets (4649, tree + 1.4 m), tree light (4659), crown (4667), ending bloom
  (4846), festival lights (5062).
- `adventure/tree_workshop.gd`: board base (tree + 5.5 m), hung ornaments
  (tree + 1.69 m), keepsake lamp ring (centre = tree, r 7.1).
- `adventure/star_finale.gd`: `KEY_REST` / `LOCK_AT` tree + (0.55, 2.05) /
  (0.55, 1.05).
- `adventure/opening_quest.gd`: current-position fallback (670), starling
  home (815, tree + (0, 5.4, -1.2)).
- `intro_cinematic.gd`: `TITLE_LOOK`, `REVEAL_LOOK` (look at the tree),
  `tree_glow`, "z z z" label, falling leaf start/end.
- `storybook_scenery.gd`: meadow fireflies (838).
- `adventure/content.json`: `meadow-sunbeam-root` `"at": [-8.0, 0, -5.0]`
  (rise 16.2 unchanged).
- Probes re-pinned only where they pinned the old tree stand: `qa_third_person`
  (steep up-look stand), `qa_first_five` (route bud stand, 4 lines),
  `qa_641_stills.gd` (new capture probe).

## 4. Quick set on the working tree at `3dac402` (`docs/qa/641b/logs/`)

- `glide` (`glide.log`): **53 checks, 0 failures, 22 s**, exit 0.
  `APEX237 glide=false apex_y=1.26 start_y=-0.49 rise=1.75 from_apex=4.06 m
  frames=60 end_y=-0.28`; `glide=true apex_y=1.46 start_y=-0.29 rise=1.75
  from_apex=10.89 m frames=112 end_y=-0.26`; `EXTRA237 plain=4.06 m
  glide=10.89 m extra=6.84 m`; `GLIDE237 sink=1.37/1.33/1.33 m/s vy=-1.35
  air=7.80 m/s glide_ms=296/303/303`; steer gain 5.20 / 5.65 m
  (78.0 / 84.7 m/s^2).
- `hub_clarity` (`hub_clarity.log`): **39 checks, 0 failures**, exit 0.
  `spawn=(0.0,-1.0,30.0) eye=(0.0,0.0,30.0) yaw_deg=0.0 fps_ok=true`. Rays
  from the load-in eye: grove 54.9 m clear (bearing 33.1), **falls 72.0 m
  clear (bearing -0.0, gaze -0.0 deg)**, peaks 54.9 m clear (-33.1),
  words 38.2 m clear (-42.9), cove 40.2 m clear (46.2), hollow 67.7 m clear
  (-19.0); all six 15/15 meshes, plates visible, within 55 deg.
- `zone_flow` (`zone_flow.log`): **7 checks, 0 failures**, exit 0.
  `FLOWGUARD zone=meadow line=30.0 m checked=26.6 m samples=54 blocked=0`
  (first blocker was 23.1 m, the tree collider); grove 31.4 / 28.0 / 57 /
  0; falls, peaks, words, cove 14.6 m / 30 samples / 0 each; hollow 12.8 /
  9.4 / 19 / 0.
- `qa_637_words_rim`: **13 checks, 0 failures, 21 s**, exit 0.
- Headless boot (`headless-boot.log`): exit 0, 0 ERROR lines,
  `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`.

## 5. Stills (`docs/qa/641b/stills/`, probe `qa_641_stills.gd`, windowed D3D12 1280x720)

- `641-hub-load-in.png`: load-in eye at spawn (0, -1, 30) yaw 0 looking at
  the hub (0, 2.2, 0). The lane runs clear through the Sun Gate to the Falls
  arch; the Star Tree stands left of the gate on the ground (trunk, label
  ring, canopy; 13 deg left, 36 m away), not on the path, not floating.
- `641-star-tree-close.png`: **not a proper portrait** - the look height used
  `game.island._ground_at` at the trunk, which hits the trunk collider (look
  y 8.0), so the frame is a steep upward view of the canopy and trunk.
  Needs a re-shoot (stand ~10 m south-east, look at tree.y + 4.6). Not done.

## 6. Full 124-entry gate in the kept clone at `3dac402` — RED

Clone `C:\Users\error\freebuff\build\starlight-build-11.112` reset to
`3dac4021311ae745f3ab3c0ee3049b17ff6934be`, tree clean, run
00:25:00-01:12:24 UTC. `docs/qa/641b/gate/suite-summary.txt` (verbatim):

```
suite run 2026-12-28 01:12:24 UTC
commit=3dac4021311ae745f3ab3c0ee3049b17ff6934be
tree=clean
entries=124
pass-lines=5008
fail-lines=9
exit=1
verdict=SUITE FAILED: 7 script(s)
```

`glide` 53/0, `hub_clarity` 39/0, `zone_flow` 7/0, `look_cuts` (`qa_441`)
and `whisk_clicks` (`qa_534`) passed in the gate. Failing scripts (7;
`guard_fixture` is the expected loud crash, reported `ok`):

| entry | failures | cause |
| --- | --- | --- |
| `finale` (`tests/finale_smoke.gd`) | 9 / 63 | probe called `approach(Vector3(0,0,8))`, 12.8 m from the moved key (out of reach) |
| `third_person` | 1 / 54 | probe stand 5.0 m south: chase camera settled inside `FunPass/FunPickup4` at (-7,-1,3), 8 m south of the trunk on the re-routed trail; aim hit the pickup |
| `flow_380` (`qa_380_flow.gd`) | 2 / 13 | route walked to the old bud stand `_ground_at(0, 4) + (0, 0, 5.0)`; bud now 22 m away, third sunbeam not woken |
| `flow_386` (`qa_386_flow.gd`) | 2 | same route stand |
| `adventure` (`tests/adventure_smoke.gd`) | 5 | stood at `Vector3(0, 0, 9.5)`, key out of reach |
| `quest_campaign` (`tests/quest_campaign_smoke.gd`) | 5 + script error | stood at `Vector3(0, 0, 9.5)`; `_finish_finale` stopped at stage 1, later nil `book` |
| `first_sixty` (`tests/first_sixty_smoke.gd`) | 1 | **game route**: `max_gap=6.9 s` (bar 5.0), `reached=30/40 interactions=26 per_minute=26.0`; `SLOW_GAP: 6.9 s at route index 18 ((-26.87, -0.14, -13.34) after (8.54, -1.02, 17.98))` — 4 fun-pass pickups on the leg after the moved bud anchor were walked past, not gained |

## 7. Fixes after the gate (commits `0899696`, `2927b0e`; HEAD `2927b0e`)

Probe stands re-pinned to the moved tree (no check or threshold weakened):
`finale_smoke` `approach` -> tree + (0, 0, 2.6); `qa_534` `approach` ->
tree + 2.6; `qa_third_person` steep stand -> tree + 5.9 m south (pitch
1.192 rad, camera (-7.15, 2.10, 4.9), aim ray hits the bud target first);
`qa_380_flow` / `qa_386_flow` bud stand -> tree - 1.0 m z, walk to +1.0 m;
`adventure_smoke` / `quest_campaign_smoke` stand -> tree + 4.1 m south.

Checked after the fixes:
- `finale_smoke` on the main tree at `2927b0e`: 63 checks, 0 failures, exit 0
  (`docs/qa/641b/logs/finale-smoke-main.log`).
- `qa_third_person` on the main tree at `2927b0e` (while the gate was still
  running): STEEP up-look passes (`look=1.1922 hit=bud target`), but 2
  aim-assist checks failed (Grove, 0.12 vs 0.96 m band) - passed in the gate
  run at `3dac402`, suspected CPU-contention flake, re-run pending.
- Clone reset to `2927b0e` (`fixcheck-head.txt`), the 8 suspect entries rerun at
  the gate's flags (`docs/qa/641b/logs/fix-early-*.log`, `fixcheck-exit.txt`):
  - `third_person` exit 0: **54 checks, 0 failures, 35 s** (STEEP hit = bud
    target; the two aim-assist fails in the main-tree run were CPU-contention
    flakes from running beside the gate)
  - `finale` exit 0: **63 checks, 0 failures**
  - `whisk_clicks` exit 0: **59 checks, 0 failures, 39 s**
  - `adventure` exit 0: **0 failures**
  - `quest_campaign` exit 0: **0 failures**
  - `first_sixty` exit 1: **1 failure**, `max_gap=6.9 s`, `reached=30/40
    interactions=26 per_minute=26.0`, `SLOW_GAP 6.9 s at route index 18`
  - `flow_380` exit 1: 13 checks, 2 failures - `route=bud arrived=false
    pos=(-3.68, 0.12, -3.58)`: the first re-pin stood 1.0 m from the trunk
    axis, inside the 1.45 m trunk collider (and the up-look limit is 1.32
    rad, needing >= 3.85 m from the axis)
  - `flow_386` exit 1: 26 checks, 2 failures - same bud stand
- After that: `7c4a34d` moves the `qa_380_flow`, `qa_386_flow` and
  `qa_first_five` bud stands to **tree z + 5.9 m south** (pitch 1.19 rad,
  outside the collider; the qa_380_flow / qa_386_flow / qa_first_five logs
  were NOT rerun after this commit).
- `first_sixty` **not fixed**: the fun-pass trail loses 4 pickups on the leg
  after the bud anchor (now (-8, -5)); needs a route/anchor fix or an
  authored nudge, not a probe change.

## 8. State when this turn stopped

- Branch `641-star-tree-placement` in the main repo: commits `3dac402`,
  `0899696`, `2927b0e`, `7c4a34d` (+ this record and evidence). **Not pushed,
  not merged**; `godot-development` unchanged at `ddcefa6`.
- No second full gate was run: gate #1 finished at minute 64 of the turn and a
  full gate takes ~47 min; there was no time left inside the 85-minute stop
  mark.
- `docs/qa/build-11.112.md` not written: the gate is not green.
- Clone `C:\Users\error\freebuff\build\starlight-build-11.112` is at
  `2927b0e` on branch `641-star-tree-placement`; its `build/qa/641b-gate`
  folder is the `3dac402` run.
- Not proven: no human play, no real controller or touch, no ROG Ally run,
  no handheld fps, deeper ring split deferred; no full green gate at any
  HEAD; close-up still not a proper portrait; `first_sixty` gap open.

# Part B — 641c: `first_sixty` fix, portrait still, re-pin table, re-runs

## 9. `first_sixty` gap fixed in the game (`ce7c7d4`, `godot/world/fun_pass.gd`)

Measured cause (`qa_641_route.gd`, `qa_641_sixty_diag.gd`; logs
`route-diag.log`, `route-diag2.log`, `sixty-diag.log`):

- The bud anchor at (-8, -5) put the bud-leg pickups #3 (-5.62, -1.16) and
  #4 (-7.16, 2.15) on the way of the later diagonal leg to the Grove portal.
  Pickup #16 landed at (-8.01, 2.07), **1.06 m from #4**.
- A walk-in pickup is taken anywhere inside 1.45 m, so pickups closer than
  2.9 m are one pickup to the child: #16 was taken at t=5.75 s on the way to
  #4, and on the later pass the route targets #15, #15, #17 (elevated) gave
  nothing; the next gain was #18 at (-26.87, -13.34) 6.15 s later (the test
  measured 6.9 s: `SLOW_GAP 6.9 s at route index 18 after (8.54, -1.02, 17.98)`,
  the gain of #14). #15 (0.34, 9.45) was also taken early (t=3.58 s).
- Fix: `_clear_of_pickups()` + `_pickup_gap()` in `fun_pass.gd`,
  `PICKUP_SEPARATION := 3.0` (twice the 1.45 m take circle). Every pickup keeps
  3.0 m from all pickups placed before it; when its own route spot is too
  close it steps along its own route (0.5 m steps, either direction, up to
  8 m) to the first spot that is open ground, clear of props (with approach),
  portal-safe and >= 3.0 m from earlier pickups. Same 40 pickups, same order,
  same route line; `tests/first_sixty_smoke.gd` and its 5.0 s bar are
  unchanged (not in the diff).
- Pickups that moved (before -> after, x, z): #9 (12.40, 4.63) -> (10.89,
  10.97); #10 (2.40, 11.07) -> (5.83, 9.01); #12 (-6.19, 20.16) -> (-2.19,
  20.05); #15 (0.34, 9.45) -> (-0.82, 8.50); **#16 (-8.01, 2.07) -> (-9.93,
  0.47)**; #29 (-4.85, 1.97) -> (-3.85, 1.99); #32 (-19.70, -4.13) ->
  (-20.49, -3.52); #37 (13.18, -32.20) -> (15.68, -32.08); #39 (-1.32, -18.66)
  -> (-0.62, -21.06). The other 31 pickups are unchanged (`route-diag2.log`).
- Measured (`first-sixty-641c.log` on the main tree, `rerun-first_sixty.log`
  in the clone at `ce7c7d4`): `FIRST_SIXTY: seconds=60.00 frames=3600
  reached=30/40 interactions=26 per_minute=26.0 max_gap=3.3`, 0 failures,
  exit 0. Before the fix: max_gap 6.9 s, 1 failure. `reached=30/40` is
  unchanged from the failed run (the bot then stands at the pond bridge for
  the last 16 s; that is not a checked value).

## 10. Stills after the re-shoot (`74736ce`, `docs/qa/641b/stills/`)

Probe `qa_641_stills.gd`, windowed D3D12 1280x720, FOV 70, log
`stills-641c.log`. The lookup bug: `game.island._ground_at` at the trunk is a
ray that hits the trunk collider (y 8.0). The look height now comes from
`MeadowWorld.height_at` (terrain).

- `641-star-tree-close.png` (portrait): child at (0.0, 0.0, 5.0), **13.04 m
  south-east of the trunk**; chase camera at **(3.0, 2.0, 8.0)**, eye height;
  look at (-8.0, 3.0, -5.0). Shows: the whole Star Tree centred — the face
  trunk rising from the hub floor, the round green canopy with the orange
  stars, the top star at the top edge; the golden lamp ring, the child under
  the trunk, the hub path and the signs Letterleaf Grove, Tallybrook Falls,
  Pebblecount Cove behind. Screen check (720 px high): tree top (y 16.25,
  star) at px 8, trunk foot (base -1.07) at px 453, canopy left/right at
  px 454 / 785 of 1280. The HUD guide bubble covers y 450.. and the trunk
  foot sits right at its top edge. Tree box: y -1.08..16.25 (17.3 m), x
  -15.76..-0.34 (15.4 m). Scale not changed (node scale 4.6 as before): the
  tree reads tall and broad, not thin; canopy clears the ground and the
  grotto as recorded in section 2.
- `641-hub-load-in.png`: re-shot in the same run, same reading as section 5
  (hub clear through the Sun Gate to the Falls arch, tree left of the gate on
  the ground).
- 960 px copies: `docs/qa/641b/stills_small/641-star-tree-close.jpg`,
  `641-hub-load-in.jpg`. Both PNGs were viewed (downscaled) by the agent.

## 11. Probe re-pin table (old -> new; every changed line)

Only stand positions and lookups of the tree position changed. No check,
threshold, tolerance or expected value changed in any file
(`git diff ddcefa6 ce7c7d4 -- godot/tests godot/tools/qa/qa_*.gd
godot/world/qa_first_five.gd` reviewed line by line).

| probe file | line | commit | old | new |
| --- | --- | --- | --- | --- |
| `tests/finale_smoke.gd` | 94, 97 `finale.approach(...)` | `0899696` | `approach(Vector3(0, 0, 8), false)` | `approach(near_key, false)`, `near_key := Vector3(STAR_TREE_X, 0, STAR_TREE_Z + 2.6)` = (-8, 0, -2.4) |
| `tools/qa/qa_534_whisk_clicks.gd` | 397 `approach` | `0899696` | `approach(Vector3(0, 0, 8.0), false)` | `approach(Vector3(STAR_TREE_X, 0, STAR_TREE_Z + 2.6), false)` = (-8, 0, -2.4) |
| `tools/qa/qa_third_person.gd` | 453 steep up-look stand | `0899696` | `_stand_at(0.0, 10.4)` | `_stand_at(STAR_TREE_X, STAR_TREE_Z + 5.9)` = (-8, 0.9) |
| `tests/adventure_smoke.gd` | 65 `explorer.position` | `2927b0e` | `Vector3(0, 0, 9.5)` | `Vector3(STAR_TREE_X, 0, STAR_TREE_Z + 4.1)` = (-8, 0, -0.9) |
| `tests/quest_campaign_smoke.gd` | 116 `explorer.position` | `2927b0e` | `Vector3(0, 0, 9.5)` | `Vector3(STAR_TREE_X, 0, STAR_TREE_Z + 4.1)` = (-8, 0, -0.9) |
| `tools/qa/qa_380_flow.gd` | 345, 346 bud stand | `2927b0e` then `7c4a34d` | `bud := _ground_at(0.0, 4.0)`; `_walk_to(bud + Vector3(0, 0, 5.0), 1.6, 40.0)` | `bud := _ground_at(STAR_TREE_X, STAR_TREE_Z + 4.9)`; `_walk_to(bud + Vector3(0, 0, 1.0), 1.6, 40.0)` = (-8, y, 0.9); first re-pin was tree - 1.0 m z (`2927b0e`), moved to +5.9 m south in `7c4a34d` |
| `tools/qa/qa_386_flow.gd` | 482, 483 bud stand | `2927b0e` then `7c4a34d` | same as qa_380_flow | same as qa_380_flow = (-8, y, 0.9) |
| `world/qa_first_five.gd` | 443 bud walk | `3dac402`, `7c4a34d` | `_ground_at(0.0, 4.0)` + `(0, 0, 5.0)` | `_ground_at(STAR_TREE_X, STAR_TREE_Z + 4.9)` + `(0, 0, 1.0)` = (-8, y, 0.9) |
| `world/qa_first_five.gd` | 614 second bud visited | `3dac402`, `7c4a34d` | `_walk_to(_ground_at(0.0, 4.0) + Vector3(0, 0, 5.4), 2.2, 45.0)` | `_walk_to(_ground_at(STAR_TREE_X, STAR_TREE_Z + 4.5) + Vector3(0, 0, 1.4), 2.2, 45.0)` = (-8, y, 0.9) |
| `world/qa_first_five.gd` | 756 bud look probe stand | `3dac402`, `7c4a34d` | `explorer.global_position = _ground_at(0.0, 4.0) + Vector3(0, 0.05, 5.4)` | `= _ground_at(STAR_TREE_X, STAR_TREE_Z + 4.5) + Vector3(0, 0.05, 1.4)` = (-8, y, 0.9) |
| `world/qa_first_five.gd` | 808 bud approach probe | `3dac402`, `7c4a34d` | `_walk_to(_ground_at(0.0, 4.0) + Vector3(0, 0, 5.0), 1.6, 40.0)` | `_walk_to(_ground_at(STAR_TREE_X, STAR_TREE_Z + 4.9) + Vector3(0, 0, 1.0), 1.6, 40.0)` = (-8, y, 0.9) |

`tools/qa/qa_641_stills.gd` is a new probe (not a re-pin). `fake`/nudge
constants in `fun_pass.gd` (`ROUTE_NUDGE` #28) are unchanged.

## 12. Re-runs at `ce7c7d4` in the kept clone (`docs/qa/641b/logs/rerun-*`)

Clone reset `2927b0e` -> `ce7c7d4` (`rerun-head.txt`), import done, same flags
as the gate. Script `docs/qa/641/scripts/rerun-641c.sh`, exit codes in
`rerun-exit.txt`:

| entry | result | exit |
| --- | --- | --- |
| `third_person` | 54 checks, 0 failures, 31 s | 0 |
| `finale` | 63 checks, 0 failures | 0 |
| `whisk_clicks` | 59 checks, 0 failures, 39 s | 0 |
| `flow_380` (window) | 13 checks, 0 failures, 47 s | 0 |
| `flow_386` (window) | 26 checks, 0 failures, 109 s | 0 |
| `adventure` | 0 failures | 0 |
| `quest_campaign` | 0 failures | 0 |
| `first_sixty` | `reached=30/40 interactions=26 per_minute=26.0 max_gap=3.3`, 0 failures | 0 |
| `game_feel` | 0 failures | 0 |
| `reachability` (`qa_327_reach`) | 128 checks, 0 failures, 219 s | 0 |
| `close_clean` (`qa_234`) | 15 checks, 0 failures, 15 s | 0 |
| `hint_prompt` (`qa_429`) | 19 checks, 0 failures, 5 s | 0 |
| `look_cuts` (`qa_441`) | 37 checks, 0 failures, 14 s | 0 |
| `mossy_puff` (`qa_453`) | 46 checks, 0 failures, 3 s | 0 |
| `aim_491` (window) | 41 checks, 0 failures, 12 s | 0 |
| `look_flicker` (window) | 15 checks, 0 failures, 55 s | 0 |
| `audit579_aim` (window) | 21 checks, 0 failures, 21 s | 0 |

The 10 entries from `game_feel` to `audit579_aim` were added because the
3.0 m pickup separation changes where 9 of the 40 meadow pickups stand and
those entries read the fun pass. `first_guide` (`qa_495`) was started in the
wrong mode (headless; it is a windowed entry) and hung, so it was killed
(exit 1, log `rerun-first_five_guide.log`); it is not a re-pinned probe and
passed in the first gate.

**`first_five` (`world/qa_first_five.gd`) was NOT run**: its only entry point
is the packaged EXE flag `--qa-first-five` (`meadow.gd:476`) and this branch
makes no export. Its 4 bud-stand lines use the same stand (-8, y, 0.9) that
`flow_380`, `flow_386` and `third_person` pass on.

## 13. Second full 124-entry gate at `1cea162` — GREEN, merged

Clone reset to `1cea162106208821687e522b9cc0847fab866405` (branch
`641-star-tree-placement`, tree clean; `gate-c-clone.txt`, `gate-c-head.txt`),
run 02:03:57-02:51:20 UTC (`gate-c-start-utc.txt`, `gate-c-end-utc.txt`,
`gate-c-console.log`, `gate-c-exit.txt` = 0). Gate folder copied to
`docs/qa/641b/gate-c/` (125 files). `suite-summary.txt` verbatim:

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

124 `ok` lines; `ok   guard_fixture (expected loud crash: exit=1 failures=2)`.
No other failure. Merged into `godot-development` with merge commit
`d09331b` (parents `1cea162` and `ddcefa6`), pushed. Build record:
`docs/qa/build-11.112.md`.

