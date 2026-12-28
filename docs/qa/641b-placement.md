# 641b — Star Tree placement: move off the hub axis to (-8, -5)

28 December 2026 UTC. Branch `641-star-tree-placement` off `godot-development`
(`ddcefa6`). `godot/VERSION` stays `godot-alpha.11.75`. No export. Not pushed,
not merged: the full gate is not green. Evidence: `docs/qa/641b/` (logs,
stills, `gate/` = the 125-file gate folder of the first run).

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
