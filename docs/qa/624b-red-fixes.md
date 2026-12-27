# Piece 624b — the three 11.109 gate reds: cause and fix

27 December 2026. Branch `godot-development`, start HEAD `3cb2f98`, tree
clean, HEAD == origin. No version bump, no export, no build, Desktop
untouched. `godot/VERSION` stays `godot-alpha.11.75`.

**Result: all three 11.109 gate reds are fixed on this tree, and the tree is
ready for another 11.109 build try.** Each red was reproduced on this tree
before the fix and re-run after it. Two of the three were game bugs; the
third was a stale test stand. No bar was lowered, no tolerance widened, no
check removed.

| gate entry | 11.108 | 624 (11.109 gate) | before fix, this tree | after fix, this tree | cause |
|---|---|---|---|---|---|
| `first_sixty` | 23 PASS, 0 fail | 22 PASS, 1 fail (6.0/min) | exit 1, 22 PASS, 6.0/min | **exit 0, 23 PASS, 33.0/min** | game: pickup 6 slid through the market pavilion |
| `third_person` | 53 PASS, 0 fail | 52 PASS, 1 fail | exit 1, 52 PASS, look 1.3200 | **exit 0, 53 PASS, look 1.2509** | stale test stand (fixed position) |
| `quest_campaign` | 214 PASS, 0 fail | 31 PASS, 5 fail, SCRIPT ERROR abort | exit 1, 31 PASS, abort | **exit 0, 214 PASS, 0 fail** | game: the Star Seed sat behind the moved ornament board |

## 1. `quest_campaign` — the game bug (the serious one)

**Reproduced** on this tree: exit 1, 31 PASS, the five FAIL lines and
`Invalid access to property or key 'item_nodes' on a base object of type
'Nil'` at `quest_campaign_smoke.gd:56`.

**Cause.** The five failures and the abort are one cause. The first failing
step is `Planting the Grove Seed opens the next region`: the test stands on
the path 3.8 m south of the returned Star Seed and zaps it with the normal
aim. After 623b moved the Star Tree north (z 4.0 -> 5.4) the Tree Workshop
hook board moved with it (`tree_workshop.gd`: `base` z 9.5 -> 10.9, six
ornament hooks, each a `ZapTarget` on layer 2 at z 10.9, x -2.75 .. 2.75).
The Star Seed stayed at z 9.6 (`meadow.gd` `_update_star_reward`), so the
board now stood **between the path and the seed**. A ray from the child's eye
to the seed at (0, 0.71, 9.6) hits the hook body at (0.31, 0.90, 11.13)
instead of the seed's own `ZapTarget`. Measured `aim_hit` =
`@StaticBody3D@1260`, parent = the `TreeWorkshop` node; the explorer stood at
(0, -0.26, 13.4). In 11.108 the seed at z 9.6 was 0.1 m in front of the board
at 9.5; now it was 1.3 m behind it. Without the plant, `star-planted` never
sets, the Falls arch stays locked, the test walks into the locked arch, the
island does not change, `island.quest` is `Nil`, and the awaited access at
line 56 throws.

**Fix (game), `godot/world/meadow.gd`:**
- line 2889: `star_reward.position = Vector3(0, _ground_at(0, 11.0), 11.0)`
  (was `9.6`): the seed moves with the tree by +1.4 m, back to 0.1 m in front
  of the hook board, exactly its 11.108 relation to the tree and the board.
  Comment at lines 2884-2888.
- line 3871: the guide's fallback navigation for the carried seed
  `Vector3(0, 0, 9.6)` -> `Vector3(0, 0, 11.0)`.

**After:** exit 0, **214 PASS, 0 failures** (same as 11.108's 214).
The seed target still resolves through the named-click path
(`qa_574_a5_seed_aim_redirect` 11/0, `qa_553_d29_star_seed` 19/0, see
section 3), the prompt order and whisk-click probes stay green.

## 2. `first_sixty` — the game bug (pickup 6)

**Reproduced**: `FIRST_SIXTY: seconds=60.00 frames=3600 reached=6/40
interactions=6 per_minute=6.0 max_gap=1.7`, exit 1.

**Cause.** FunPass samples the pickup route every 12 m along the anchor
polyline. After the bud anchor moved (z 4.0 -> 5.4), every route point after
it on the chain slid about 2.5 m along that polyline. Route point 6 now
falls at (10.67, 8.18) — **on the market pavilion** (`VillageStall2`, the
special stall at (10.30, 7.60), hex counter + six posts). `_clear_of_props`
detects the prop (ground raycast differs from the terrain) and slides the
pickup to the first open candidate: `+tangent` at 2.4 m, i.e. **through the
pavilion to its far side**, (12.66, 6.42). From pickup 5 at (2.04, 16.12)
the trail now pointed through the pavilion; the test walker went into the
pavilion's south post at (10.15, 6.12), and at (10.0, -0.83, 5.98) it stayed
for the rest of the minute (probe run: explorer pos constant for frames
700..3600, capsule query hits `StallCollider < VillageStall2`; the stall's
oval "counter ring" and posts are solid on layer 1). The `village_stalls.gd`
header states the rule that broke: "a stall collider on any of [the pickup
chain] lines took the route from 31 to 6-11 touches a minute".

**Fix (game), `godot/world/fun_pass.gd`:** in `_clear_of_props` (line 434)
a slid candidate must now also be reachable from the route point before the
pickup without meeting a solid body: new `_approach_clear` (line 484, three
rays at ankle/waist/eye height 0.35 / 1.0 / 1.55 m on layer 1 between
`route_points[i-1]` and the candidate, terrain hits ignored). The search
tries candidates with that test first, then falls back to the old search
unchanged (loop at line 459), so behaviour only changes when the old nearest
spot was behind a solid.

**Pickup 6 position, old -> new (base = orb centre at rest):**

| | x, y, z | note |
|---|---|---|
| before the fix (624 gate, 623d table) | (12.66, -0.06, 6.42) | behind the pavilion; see = 60.0 %, reach 0.98 |
| after the fix | (12.78, -0.07, 9.81) | 2.4 m north-east of the route point, beside the pavilion in the open clearing; floor `GroundCollision`, foot gap 0.000, nearest collider > 0.65 m, reach 0.98 m, see 65.4 % |

`-tangent` 2.4 m (9.39, 9.94) is the near side but its 1 m ring touches the
pavilion post at (10.14, 9.16), and `-tangent` 4.0/3.2 m touch the scenery
block at (8.5, 9.8); so the approach-clear rule selects the open `-perp`
candidate next to the pavilion. No other pickup moves: `_clear_of_props`
only acts on pickup 6 (pickup 28 is nudged to open ground by 623d's
`ROUTE_NUDGE` before this step). `qa_623d_pickups` re-run: **40/40 rows pass
FLOOR, CLEAR, REACH, SEE**; min visibility 32.2 % (pickup 28), max reach
1.12 m (pickup 39).

**After:** `FIRST_SIXTY: seconds=60.01 frames=3600 reached=39/40
interactions=33 per_minute=33.0 max_gap=4.4`, 23 PASS, 0 failures, exit 0.
(11.108 read 27/40, 22.0/min, max_gap 4.6.)

## 3. `third_person` — stale test stand

**Reproduced**: exit 1, 52 PASS, `STEEP up look=1.3200
hit=@StaticBody3D@2051 target=@StaticBody3D@2051 stand=(0.0, -0.472263, 9.0)
at=(0.0, 15.95241, 5.4)`, FAIL `the look reaches the golden bud (1.320 rad
up)`.

**Cause (test, not game).** `qa_third_person.gd::_steep_up_look` stands at
(0.0, 9.0) and must centre the look on the bud's `ZapTarget` within 0.01 rad
through `Explorer._look`. That stand was 5.0 m south of the bud when the bud
was at z 4.0 (11.108: 1.2489 rad). 623b moved the bud to z 5.4, so the same
stand is 3.6 m from it and the bud centre is at atan2(15.951 - 0.978, 3.6) =
**1.335 rad**, above the game's `LOOK_PITCH_LIMIT` of 1.32 rad (explorer.gd
line 55, piece 253 design). The look stopped at 1.3200 rad, 0.015 rad short
of the centre tolerance. The rest of the game is fine: the check "the steep
up-look finds the golden bud first" passes (the ray at 1.32 rad still hits
the bud's 3.4 m target box from that stand), and "steep enough (> 0.95)"
passes. The pitch limit is not changed.

**Test pin changed** (`godot/tools/qa/qa_third_person.gd`, line 407, comment
lines 401-406):

| | old | new | why |
|---|---|---|---|
| up-look stand z | 9.0 | 10.4 | the bud moved z 4.0 -> 5.4; 10.4 = 5.0 m south of the bud again, the 11.108 distance (15.3 m from the head) and angle (1.249 rad) |

**After:** exit 0, **53 checks, 0 failures**, `STEEP up look=1.2509 hit=
@StaticBody3D@2051 target=@StaticBody3D@2051 stand=(0.0, -0.58939, 10.4)
at=(0.0, 15.95241, 5.4)`. Same four checks, same thresholds, same tolerance.

## 4. Extra red found and fixed: `qa_553_d29_star_seed` (test pin)

Not one of the three gate reds, but a 552/553 guard that was green in 11.108
(`docs/qa/622/probes/qa_553_d29_star_seed.log`: 19/0) and went red on this
tree after the seed move: 19 checks, 1 failure, `D29: the centre ray is
stopped by plain scenery (hit=@StaticBody3D@2289/- (layer 2))`. Part 2 of
that guard stands at (0, 0, 12.1) and aims at the ground point
(0, ground(0, 10.5) + 0.02, 10.5) — "a pace in front of the seed" when the
seed was at z 9.6. With the seed at z 11.0 that point is behind the seed, so
the ray meets the seed's own `ZapTarget` (layer 2) instead of the terrain.
The game is right; the probe's fixed stand and aim points were tied to the
old seed spot.

**Test pins changed** (`godot/tools/qa/qa_553_d29_star_seed.gd`, all +1.4 m
in z with the seed and hook row; comments at lines 98-100 and 113-114):

| | old | new | why |
|---|---|---|---|
| hook look-at point | (1.65, 1.32, 9.5) | (1.65, 1.32, 10.9) | the hook row moved with the tree (z 9.5 -> 10.9); same hook picked |
| hook stance (parts 1 and 3) | (0.9, 0, 12.3) | (0.9, 0, 13.7) | keeps the 2.8 m stand to the seed |
| part 2 stance | (0, 0, 12.1) | (0, 0, 13.5) | keeps 2.5 m to the seed |
| part 2 aim point | (0, ground(0, 10.5)+0.02, 10.5) | (0, ground(0, 11.9)+0.02, 11.9) | keeps the point 0.9 m in front of the seed, so the ray meets plain ground |

**After:** exit 0, **19 checks, 0 failures**. Part 1 hits the Tree Workshop
hook first and the plant target still resolves; part 2 hits `GroundCollision`
(plain scenery) and the plant target still resolves, `blocked=false`; one
press plants the seed, earns the grove star, unlocks the Falls. Same 19
checks.

## 5. Guards and probes run on the fixed tree

Logs: `docs/qa/624b/guards/` (`summary.txt` for the first block).

| entry | mode | result | note |
|---|---|---|---|
| `first_sixty` | headless, 72 s | 23 PASS, 0 failures, exit 0 | was red |
| `third_person` | headless, 33 s | 53 checks, 0 failures, exit 0 | was red |
| `quest_campaign` | headless `--fixed-fps 60`, 48 s | 214 PASS, 0 failures, exit 0 | was red |
| `qa_611_windperch` | headless, 14 s | 40 checks, 0 failures | |
| `qa_490_hub_guard` | headless, 6 s | 39 checks, 0 failures | |
| `island_hours_smoke` | headless, 29 s | 290 PASS / 0 FAIL, pins 407/443 | 443 stage meshes |
| `qa_327_reach` (`reach`) | headless, 224 s | 128 checks, 0 failures | |
| `qa_feel` | window, 44 s | 13 checks, 0 failures | |
| `qa_579_aim_quest_objects` | window, 43 s | 21 checks, 0 failures | |
| `qa_579_vines_pointer` | window, 21 s | 12 checks, 0 failures | |
| `qa_599_closing_card` | window, 26 s | 23 checks, 0 failures | |
| `qa_599_desktop_menus` | window, 42 s | 23 checks, 0 failures | |
| `qa_541_cam_occluders` | window, 85 s | 11 checks, 0 failures | |
| `qa_372_market_check` | window, 18 s | 94 checks, **1 failure** | the HEAD red `MarketLanternSpire adds no collider...` (`bodies=1`), unchanged; arrival blocked list `["pickup27"]`, hub blocked 0 |
| `qa_623d_pickups` | window, 19 s | 40/40 rows pass | pickup 6 (12.782, -0.072, 9.811) see 65.4 %, pickup 28 unchanged (32.2 %) |
| `qa_meadow_route` | headless, 51 s | 39 checks, 0 failures | gate entry, uses `route_points` |
| `qa_574_a5_seed_aim_redirect` | window, 15 s | 11 checks, 0 failures | gate entry, named seed aim |
| `qa_first_fifteen` | window, 61 s | 21 checks, **7 failures** | known red, same count as 11.108 (21/7); Leafwhisk-route failures, unchanged |
| `qa_opening_loop` | window, 27 s | 7 checks, **2 failures** | known red, same count as 11.108 (7/2) |
| `qa_553_d29_star_seed` | headless, 6 s | 19 checks, 0 failures | after the pin change (section 4); 11.108: 19/0 |
| `qa_568_o9_seed_pill` | window | 9 checks, 0 failures | 11.108 sealed probe near the seed |
| `qa_571_l5_seed_whisk_target` | window | 10 checks, 0 failures | 11.108 sealed probe near the seed |
| `qa_540_prompt_order` | window | 24 checks, 0 failures | gate entry |
| `qa_574_a2_gone_target` | window | 23 checks, 0 failures | gate entry |
| `qa_ground_sites` | headless | 50 checks, 0 failures | gate entry |
| `qa_534_whisk_clicks` | headless | 59 checks, 0 failures | gate entry, uses the seed target |

Every red on the fixed tree: `qa_372`'s one collider-count check (pre-existing
at HEAD, untouched) and the two known-red probes at their 11.108 counts. No
new red.

## 6. Not proven

- The full 124-entry gate was not re-run here (it takes ~46 min on a clean
  clone). The three red entries, the 13 requested guards, the two known-red
  probes and 9 extra entries/probes around the seed and the route were run.
  A gate entry not listed above could still carry a pin for the old seed spot
  (z 9.6) or the old pickup 6 spot (12.66, 6.42); the 11.109 rebuild will
  show it.
- No build, no export, no boot, no sealed-EXE probes, no stills viewed.
- No hand play, no pad, touch or Ally run.
- `qa_553_d29_star_seed` was not part of the 624 gate; it was found by
  looking for probes that name the seed spot. If any other non-gate probe has
  a seed or pickup-6 position pin, it was not searched exhaustively.
- No perf measurement.

## 7. State

- Changes: `godot/world/meadow.gd` (seed spot 9.6 -> 11.0, fallback
  navigation), `godot/world/fun_pass.gd` (`_clear_of_props` approach test +
  `_approach_clear`), `godot/tools/qa/qa_third_person.gd` (stand z 10.4),
  `godot/tools/qa/qa_553_d29_star_seed.gd` (stand/aim pins +1.4 m),
  `docs/qa/624b/guards/` (logs), this record.
- No version bump (`godot/VERSION` still `godot-alpha.11.75`), no GLB, no
  `content.json` change, no triangle change, no probe edited to pass by
  lowering a threshold.
- Next step: rebuild `godot-alpha.11.109` from this HEAD with the 11.109
  routine and watch `first_sixty`, `third_person`, `quest_campaign` on the
  stamped clone.
