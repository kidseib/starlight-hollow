# Piece 557 — D32 and D33: child-facing test for the named `Click …` target, explicit small-scenery mark

Branch `godot-development`, start HEAD `7eafbde` (pulled, clean). Fix + guards commit `b47946b`;
stills and this record commit (this file; suite numbers added in the follow-up commit). No export, no
build stamp; `godot/VERSION` stays `godot-alpha.11.75`. No art, bench, wheel, sound, wording, timing
(545 0.30 s press tolerance, 548 no-double-zap, prompt hold) change. No new system.

## 1. The fix in three lines

1. **Child-facing test** — the named target now also has to sit in front of the child: the
   horizontal direction from the child to the pill's own anchor (the target centre when no anchor
   was given) must be within **60°** of the child's own horizontal forward (`NAMED_CHILD_FACING_COS
   = 0.5`, `Basis(Vector3.UP, rotation.y) * Vector3(0, 0, -1)`). This is in addition to the 555
   rule, unchanged: inside the pill's own range, within 30° of the camera forward
   (`NAMED_PROMPT_COS = 0.8660254`) and in line of sight. Checked in
   `explorer._named_target_ok`, at naming time and again every physics tick; a target under the
   child's own feet (horizontal gap ≤ 0.05 m) is not refused by this test.
2. **Line of sight rule** — the 2.0 m size rule is gone (`NAMED_SMALL_PROP_MAX`, `_shape_extent`,
   `_points_extent` removed). The camera-to-target ray now ignores only bodies that are explicitly
   marked: members of the group `named_small_scenery` (`NAMED_SMALL_GROUP`, the Tree Workshop
   ornament hooks carry it in `tree_workshop.gd`) and plain clickable targets (`ZapTarget`: the
   learning and story signs, the D29 hooks). Every unmarked solid stops the line of sight, whatever
   its size — a 1.0 m cube blocks just like a 1.9 m cube or a wall. The loop is unchanged otherwise
   (mask 3, explorer excluded, up to 12 ignored hits, stops on the target or a blocker).
3. **Clearing unchanged** — the 555 clearing is untouched: `meadow._update_prompt` clears at the
   top of every frame, `_name_prompt` clears when the pill names no target, `name_prompt_target`
   stores null if the target fails `_named_target_ok`, and each physics tick drops `prompt_target`
   to null when `_named_prompt_target()` returns null.

**Why the explicit mark and not a smaller size limit (D33):** a size limit always lets an unmarked
solid of that size or below through (that is D33 itself); lowering it below the hook (1.09 m) would
break D29. An explicit group on the known small scenery cannot let an unmarked solid through, and
the hooks keep working because they are marked (they are also `ZapTarget`s). The two 555 guards'
synthetic small prop (1.4 m box) is now given the same group in the guard fixture so it still
stands for "a small prop"; their assertions are unchanged.

## 2. Code changed (`b47946b`)

- `godot/player/explorer.gd`: `NAMED_CHILD_FACING_COS = 0.5`, `NAMED_SMALL_GROUP =
  "named_small_scenery"`; `_named_target_ok` adds the child-facing test; `_is_small_scenery` is
  `body is ZapTarget or body.is_in_group(NAMED_SMALL_GROUP)`; size helpers removed.
- `godot/world/adventure/tree_workshop.gd`: the ornament hooks `add_to_group("named_small_scenery")`.
- `godot/tools/qa/qa_555_d30_named_front.gd`, `qa_555_d30_falls_berry.gd`: the guard's synthetic
  small prop is marked with the group (fixture only).
- New headless guards (+ `.uid`): `godot/tools/qa/qa_556_d32_back_turn.gd` (`uid://b557d32backtrn`),
  `godot/tools/qa/qa_556_d33_small_solid.gd` (`uid://d557d33smallsd`).

## 3. Guards — red then green

Red: fix stashed onto `ff11f24` code (same guards, same fixtures). Logs in `godot/build/qa/557/red/`
and `godot/build/qa/557/green/` (gitignored).

| guard | `ff11f24` (red) | `b47946b` (green) | log (`godot/build/qa/557/...`) |
|---|---|---|---|
| `qa_556_d32_back_turn` | **41 checks / 15 failures**, exit 1, 54 s | **41 / 0**, exit 0, 54 s | `red/...log`, `green/...log` |
| `qa_556_d33_small_solid` | **20 / 8**, exit 1, 14 s | **20 / 0**, exit 0, 15 s | `red/...log`, `green/...log` |
| `qa_553_d29_star_seed` (unchanged) | (red 19/7 on `8af6afa` in 553) | **19 / 0**, exit 0, 6 s | `green/...log` |
| `qa_555_d30_named_front` | — | **28 / 0**, exit 0, 11 s | `green/...log` |
| `qa_555_d30_falls_berry` | — | **23 / 0**, exit 0, 11 s | `green/...log` |
| `qa_555_d31_named_clear` | — | **17 / 0**, exit 0, 7 s | `green/...log` |

`qa_556_d32_back_turn` (headless, third person, pill up):

- **The audit scan** (`behind_scan` grid: both sides, `dx` 0 / 0.6 / 1.2 m, `dz` 0.6 … 3.2 m, pitch
  −0.05 … −0.40 rad = 294 stances): red **47 hits** (exactly the audit's 47), green **0 hits**.
- **The press cases** (exact audit case first): `south-dz0.8-exact` (child 0.8 m south of the seed
  facing south, pitch −0.15), `south-dz0.6`, `south-dz1.0`, `south-dx0.6`, `south-dx1.2`,
  `north-dz0.6`: in every one the pill `Click  plant the Star Seed` shows, the named target and the
  seed target do not resolve, and one `KEY_E` tap plants nothing. Red: the exact case resolved and
  one press **planted the seed** (grove star earned), and the later cases failed on pill/plant.
- **D29 case** (facing the seed from the normal stand at (0.9, 12.3) with the ornament hook under
  the ray): the centre ray meets the hook, the named seed target resolves, one ordinary press
  plants the seed and earns the grove star, the Falls unlock. Red: fails because the seed was
  already planted by the back-to press.
- **Falls Starberry**: back to it at 2.5 / 3.2 / 4.0 m east, pill `Click  take the Starberry` up,
  named target and berry target do not resolve and one press takes nothing; facing it at 3.0 m, the
  named berry target resolves and one ordinary press takes the Starberry and the Falls star.

`qa_556_d33_small_solid` (headless, third person, pill up, seed then Falls berry):

- Unmarked 1.9 m cube 0.8 m in front of the seed (on the camera-to-seed line): named target null,
  target does not resolve, one press plants nothing. Same for the berry: nothing taken.
- Unmarked 1.0 m cube in the same place: blocks too (named null, press does nothing).
- A 1.4 m prop marked with `named_small_scenery`: ignored, the named target resolves and one
  press plants the seed / takes the berry. (The 1.09 m ornament hooks are marked the same way; D29
  guard green.)
- Red (`ff11f24`): the 1.9 m cubes were ignored (named resolved, press planted/took); the 1.0 m
  seed cube's press planted the seed, and the marked prop checks then failed because the seed was
  already planted.

## 4. Probes on the final tree (`b47946b`)

All eight probes run on the committed tree (`5d8dbde`; code identical to `b47946b`). Logs in
`godot/build/qa/557/probes/` (gitignored). Headless = console build, `--headless --audio-driver Dummy`;
windowed = `tools/qa/windows/qa.ps1 -Out build/qa/557/probes/<name> -Scenario tools/qa/<name>.gd`.

| probe | checks | failures | exit | time | via | note |
|---|---|---|---|---|---|---|
| `qa_553_d29_star_seed` | 19 | 0 | 0 | 6 s | headless | D29 stance: hooks lose, one press plants |
| `qa_555_d30_named_front` | 28 | 0 | 0 | 10 s | headless | named pill in front (Meadow) |
| `qa_555_d30_falls_berry` | 23 | 0 | 0 | 10 s | headless | named pill in front (Falls berry) |
| `qa_555_d31_named_clear` | 17 | 0 | 0 | 6 s | headless | prompt clearing |
| `qa_545_press_tolerance` | 32 | 0 | 0 | 23 s | windowed | 0.30 s press tolerance unchanged |
| `qa_548_d1_double_zap` | 13 | 0 | 0 | 21 s | windowed | no-double-zap unchanged |
| `qa_540_prompt_order` | 24 | 0 | 0 | 23 s | windowed | prompt order unchanged |
| `qa_529_prompts` | 55 | **1** | 1 | 33 s | windowed | the known D16 "away" failure: `D16: away from both posts the choice prompt is empty ('✦  Share the shade')` — the 0.30 s prompt hold; probe left alone as instructed |

## 5. Hand proof on the repo tree (`b47946b`)

Launched from the repo: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --path godot --windowed
--rendering-driver d3d12 --resolution 1200x690 --position 0,0`; window 1204 × 737 outer, 1200 × 690
client, third person; real mouse (SendInput) and real keys (scan-code key events); stills are
window captures 1202 × 735. Dev saves backed up to `build/qa/557/hand/save-before-dev-{0,1}.json`
and restored afterwards. Stills in `docs/qa/557/stills/` (9 PNG).

**Star Seed (Meadow fixture: `star-shard`, `star-lantern-lit`, `stars=[]`, revision 100; walked
north by hand to the Star Tree):**

| step | screen / report | what happened |
|---|---|---|
| walked north (`W`) to pos (0, 9.89), 0.3 m south of the seed, yaw 0; turned 180° to yaw 178.2° (back to the seed, looking south) | pill `Click  plant the Star Seed` still shows (range only) — still `01-star-tree-back-to-pill.png` | **one ordinary `lmb`: nothing happens** — card still `SUNBEAM MEADOW / Plant the Star Seed at the Star Tree / Star Seed 1/1`, no narration, save `story` still has no `star-planted` — still `02-star-tree-back-to-press-nothing.png` |
| turned back to face the seed (yaw 5.9°) | pill `Click  plant the Star Seed`, seed under the reticle — still `03-star-tree-facing-pill.png` | **one ordinary `lmb`: the seed planted on the first press** — seed gone, sparkle, card `Visit Tallybrook Falls / Starberries 1/5`, save `story` gets `star-planted` and `stars` = `["grove"]` — still `04-star-tree-planted-first-press.png` |

**Falls Starberry (same repo tree, relaunched with the Falls fixture of the berry guard: zone
`falls`, wheel quest done, gate `falls-mill-sluice`, `stars=["grove"]`, revision 600):**

| step | screen / report | what happened |
|---|---|---|
| title → Play; walked by hand (`W`, `D`, `W`, `S`, `D`, `W`, `A`) around the north side of the berry to (17.89, 6.32), 2.7 m east of it, turned to yaw −89.1° (facing east, back to the berry) | pill `Click  take the Starberry` up — still `06-berry-back-to-pill.png` | **one ordinary press: nothing happens** — card still `Find the Starberry`, save `stars` still `["grove"]` — still `07-berry-back-to-press-nothing.png` |
| turned round to face the berry (yaw 91.6°, berry under the reticle) | pill `Click  take the Starberry` — still `08-berry-facing-pill.png` | **one ordinary press: the Starberry was taken on the first press** — berry gone, card `Return through the meadow arch`, save `stars` = `["grove","falls"]` — still `09-berry-taken-first-press.png` |

Note: one earlier Falls walk crossed within 2.3 m of the berry and the proximity pickup took it
before any press; that run was discarded and the fixture reset.

**Behind-the-post press (the natural `0.6 × 2.2 × 0.6` post at (−2.2, −0.62, 10.2), 2.2 m NW of the
seed): NOT blocked by hand — the press planted the seed.** Two stances were tried with real keys and
mouse on fresh Meadow fixtures:

- Child at (−2.82, 10.72), 3.04 m from the seed, facing it (yaw −74.8°), post 0.8 m ahead of the
  child between child and seed; pill `Click  plant the Star Seed` up — still `05-behind-post-pill.png`.
  One press **planted the seed** (card `Visit Tallybrook Falls / Starberries 1/5`, save
  `star-planted` + `stars=["grove"]`).
- Child at (−1.75, 9.75) with the post 0.65 m behind-left: the chase camera pulls in front of the
  post (boom collision), line of sight clear, one press planted too.

Why: the rule is a line of sight from the chase camera, and from these stances the camera can
genuinely see the seed. The chase camera sits 4 m behind and 0.85 m to the side, and the post top
is only at y ≈ 0.48 m (1.24 m above the ground); from the camera (≈ y 2.85) the ray to the seed
(≈ y −0.59) passes just over the post (≈ y 0.51 at the post's x) and beside it because of the side
offset. The audit's O2 sentence ("counts as big and will block the line of sight from the narrow
NW line right beside it") was a prediction, not a measured hit; the post does count as big and
would block a ray that actually crossed it. Not counted as a defect: the line of sight is clear,
so a press is legitimate. Recorded as an observation.

## 6. Suite on the final tree

Full suite on the clean tree, run through `tools/qa/windows/qa.ps1 -Out build/qa/557-suite`
(`godot/build/qa/557-suite/suite-summary.txt`, ignored), run `2026-12-23 16:44:50 UTC`:
**SUITE PASSED — `entries=98`, `pass-lines=4624`, `fail-lines=0`, `exit=0`, `tree=clean`**,
`commit=44f75c2a04258ad2c634eccf0107f57f23d27592` (the docs/handoff commit with the same code as
`b47946b`; 98 `ok` entry lines, 0 `FAIL` entry lines). The run started 16:13 UTC on `5d8dbde` →
`2764194` → `44f75c2`; no game file changed after `b47946b`.

## 7. New defects and observations

- **No new defect number.**
- Observation O1 (hand proof): the natural 2.2 m post at (−2.2, −0.62, 10.2) did not block the
  camera-to-seed line of sight from any pill-range stance we could stand in (see §5); a press from
  behind it planted the seed. That is the rule working on a genuinely clear camera line of sight,
  not a bypass.
- Observation O2: the two 555 guards' fixture now marks its synthetic small prop with
  `named_small_scenery` (assertions unchanged) because small scenery is an explicit mark since 557.
- D32 and D33 are closed by `b47946b`.

## 8. Not done / not proven

- No export, no build stamp; `godot/VERSION` stays `godot-alpha.11.75`. The build of
  `godot-alpha.11.93` is the next piece.
- Hand proof covers the Star Seed, the Falls Starberry and the behind-post stance. The other
  `Click …` lines (Story Stage, Sun Arch, treasure chest, story pages, `zap the letter X free`)
  are covered by the shared code path and the probes/suite only, not by hand.
- The Falls berry hand test used the Falls fixture save (not a hand-played wheel quest), as in 555.
- No pad/touch/child/audio test; no frame measurement (no rendering change).
