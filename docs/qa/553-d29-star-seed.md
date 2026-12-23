# Piece 553 — D29: the Star Seed plant at the Star Tree

Branch `godot-development`. Start HEAD = `8af6afa` (the 552 numbers follow-up, pushed in step 1 of
this piece; it was on `cc8b3dd` + one commit). Fix commit `43f138c`, stills commit `b914a62`,
record commit (this file). No export, no build stamp; `godot/VERSION` stays `godot-alpha.11.75`.

## 1. Step 1 — 552 suite numbers closed

Read `godot/build/qa/552-suite/suite-summary.txt`: **SUITE PASSED, entries=98, pass-lines=4624,
fail-lines=0, exit=0, tree=clean, commit=cc8b3dd8983014d22c5b2e9b22cabefeeadcd2d5**, run stamped
`2026-12-23 10:47:40 UTC`. `tree=clean` was true for `cc8b3dd` (the summary's own `tree=clean`
line). The numbers **match** what 552 reported (SUITE PASSED, 98/98 entries ok, exit 0, 4,624 pass
lines, 0 fail lines); 552 had only left them unwritten. Replaced the placeholders in
`docs/qa/552-grove-prompts.md` §7, `HANDOFF.md` and `MISSION_STATE.md` (commit `8af6afa`).

## 2. Cause of D29 (one line)

The row of five round boards in front of the Star Tree is the **Tree Workshop's ornament hooks**
(`tree_workshop.gd`: five `ZapTarget` boxes 1.09 × 1.09 × 0.64 at `(0, 9.5) + ((i − 2.5)·1.10, 1.32, 0)`,
turned to face the camera each frame), and the third-person centre ray meets a hook before the
Star Seed's own target box (1.5 × 2.4 × 1.5 at `(0, 9.6)`): `current_target` became the hook, the
press called `hang(item)` (no ornament carried → nothing) and never reached `_plant_star`. When the
ray passed just over the seed box, the ground behind stopped it (`aim_blocked`) and the press was
dropped. Headless diagnosis on `8af6afa` (`godot/build/qa/553-work/diag*.gd`, ignored build folder):
at `(0, 12.3)` pitch −0.30 the ray hits hook `@StaticBody3D@1260`/`…@1265` (`tree_workshop.gd`);
at `(0, 11.0)` pitch −0.30 the ray hits `GroundCollision` beyond the seed with `blocked=true`,
`current_target=null`. With the ray aimed exactly at the seed, one `KEY_E` tap planted the seed on
the old code too (`planted=true stars_grove=true falls_unlocked=true`), so the click handler and
`_plant_star` were never the problem — the aim resolution was.

## 3. The fix (`43f138c`)

Like 545 (press tolerance) and 548 (double zap), the fix is in the click path only:

- `godot/player/explorer.gd`: new `prompt_target` (+ frame stamp), `name_prompt_target(target)`,
  `_named_prompt_target()`. In `_process`, after the aim ray and `aim_blocked` are computed: if the
  pill names a target and that target is not what the ray gave, and the ray either hit another
  clickable (`target != null`) or is stopped by scenery in third person (`third_person and
  aim_blocked`), the aim resolves to the named target (`target = named`, `aim_blocked = false`).
  A blank ray in first person is unchanged: the 545 kept-press window still applies there.
- `godot/world/meadow.gd` `_update_prompt`: when the pill is a `Click …` line it hands the named
  target to the explorer — `Click  plant the Star Seed` → `star_target`; `Click  take the
  Starberry` → the berry's `ZapTarget` (new `_berry_target()`); quest `Click …` prompts →
  `island.quest.prompt_target`.
- `godot/world/adventure/island_quest.gd`: `nearby_prompt` records `prompt_target` for its
  `Click …` lines (place page on the Story Stage, place letter in the Sun Arch, place piece at the
  treasure chest, pick up a story page, `Click  zap the letter X free` with the Leafwhisk) and
  clears it for every other line (new `_item_target(id)` helper).

Scope: only lines that literally name the click (`Click …`) hand over a target, so
`Q  Stow the Leafwhisk  •  then Click: …` and all `✦` lines are untouched. No wording, no timing,
no sign, art, bench, wheel, sound, version change. The hooks still hang ornaments as before when
their own prompt/aim is what the child uses; the Star Seed simply wins while its pill is up.

## 4. Guard (headless)

`godot/tools/qa/qa_553_d29_star_seed.gd` (+ `.gd.uid`): fixture = Meadow save with `star-shard`,
`stars=[]`, grove story done; third person at the Star Tree.

1. Pill `Click  plant the Star Seed` shows at 1.9–2.8 m from the seed; the reward and target exist;
   Falls locked.
2. Reticle on the second workshop hook from the middle (from `(0.9, 0, 12.3)`): the centre ray
   really meets the hook (`aim.get_collider() == hook`), and `current_target` is the seed target.
3. Reticle on the ground a pace in front of the seed: the centre ray is stopped by
   `GroundCollision`, and `current_target` is the seed target with `aim_blocked == false`.
4. One ordinary `KEY_E` tap at the hook stance: `story["star-planted"]`, `stars["grove"]`,
   `island_unlocked("falls")`; the seed target no longer resolves; the reward hides; the pill
   clears after the prompt hold.

| tree | checks / failures | log |
|---|---|---|
| `8af6afa` (fix stashed) | **19 / 7** (red, exit 1) — hook under the ray, ground stop gives null, press plants nothing | `godot/build/qa/553/d29-red.log` |
| `43f138c` (fix) | **19 / 0** (green, exit 0, 6 s) | `godot/build/qa/553/d29-green.log` |

Red failures on the old tree: `with the workshop hook under the ray the plant target resolves`;
`with scenery stopping the ray the plant target still resolves`; `one ordinary press plants the
Star Seed`; `the press earns the grove star`; `the plant completes story-grove-complete and unlocks
the Falls`; `the seed reward leaves the world after the plant`; `the plant pill clears after the
prompt hold`.

## 5. Probes on the fixed tree (windowed, one at a time)

`godot/tools/qa/windows/qa.ps1 -Out build/qa/553/final/<name> -Scenario tools/qa/<name>.gd`,
logs `godot/build/qa/553/final/<name>/<name>.log` (ignored build folder), tree clean at `b914a62`
(same code as `43f138c`):

| probe | checks / failures | notes |
|---|---|---|
| `qa_545_press_tolerance` | 32 / 0, 26 s | unchanged from 552 |
| `qa_529_prompts` | 55 / 1, 34 s | the same D16 "away from both posts the choice prompt is empty ('✦  Share the shade')" check: it reads the prompt 2 frames after stepping away, inside the deliberate 545 0.30 s prompt hold. Probe timing item, not a game defect; probe not changed |
| `qa_540_prompt_order` | 24 / 0, 24 s | |
| `qa_526_clarity` | 81 / 0, 69 s | |

Fast headless smoke on the same code the same day: `qa_552_d8_third_person_prompt` 11/0,
`qa_552_d28_grove_carry_s` 26/0, `qa_548_d1_double_zap` 13/0.

## 6. Hand proof on the repo tree

- Launch: from the repo, `.toolchain/Godot_v4.7.2-stable_win64_console.exe --path godot
  --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0` (via the 552 QA
  launcher/helper scripts, `build/qa/552/*.ps1`; never the Desktop 11.92 folder). Window rect
  1222 × 746 at (−11, −45), real mouse and keyboard (`mouselook.ps1`), default third-person view;
  dev console only `report`.
- Fixture: `starlight-hollow-adventure-dev-0.json` rewritten to the Grove-end Meadow state (zone
  `meadow`, `star-shard` in story, `stars=[]`, grove story done, opening done). The previous dev
  save was backed up and restored afterwards.
- Stills: `docs/qa/553/stills/` (8 PNG, 1222 × 746 window captures).

| step | card / pill on screen | what happened |
|---|---|---|
| load | title | clicked Play (one ordinary click at the button) |
| Meadow start | `Plant the Star Seed at the Star Tree / Star Seed 1/1`, guide arrow up the path | walked north by hand (`W`) to the Star Tree |
| at the Star Tree | pill `Click  plant the Star Seed` (row of five round ornament boards in front, gold seed glowing) — still `01-star-tree-plant-pill.png` | **one ordinary left click** at the reticle (cursor captured at centre, no pointer fine-aiming): **the seed planted on the first click.** Seed gone, tree woke into leaf puffs, card `Visit Tallybrook Falls / Starberries 1/5`, pill cleared; narration `shard-place-c4c84a54` "The Golden Star! It shines like a little sun." — still `02-star-tree-planted-first-click.png` |
| `report` | `falls=open` (`grove=open falls=open peaks=open words=open cove=open`), pos (0.0003, −0.59, 10.45) | Falls unlocked |
| walk north to the Falls arch | sign `Tallybrook Falls` ahead; walked through the arch | travelled to the Falls at (0, 32); card `The Counting Falls • Tallybrook Falls / Find paddle 1 / 0/3 fitted` — still `03-falls-arrival.png` |
| walk south down the Falls path | pill `✦  Pick up paddle 3` from the path; narration `wick-first` "Welcome! Do not touch the lever…", `landmark-falls` "This wheel once counted every drop of the falls…", `wick-mill` "I built the mill to grind clouds. It grinds water instead.", Honey quips "Every waterfall is a river showing off.", "These stones are warm…", "The mill is very old and very proud of it." — stills `04-falls-walk.png` | the game greeted, named the wheel and Wick's mill |
| Wick's bench (the `ALMOST WORKS*` desk left of the counting wheel, ≈ (−2.6, 19.4)), reticle on it — still `05-wick-bench-before.png` | no pill (the bench is a look-and-click prop) | **one ordinary left click: the bench activated on the first press.** Narration `story-wick-bench` "It works! … For a given value of works." at 599.4 s, crank turned and the bird/gear moved — still `06-wick-bench-first-press.png` |
| counting wheel (0, 18), reticle on the wheel with the `1 2 3` tiles, empty hands — still `07-falls-wheel-before-press.png` | pill `✦  Find paddle 1` (carrying nothing) | **one ordinary left click: the wheel answered on the first press.** Narration `chapter92-wheel-hint` "Look at the wheel. The glowing number shows which paddle…" and Honey "Almost! Try once more."; the `1` tile kicked — still `08-falls-wheel-pressed.png` |

An earlier press at the wheel's decorative dial (before the reticle was on the counting wheel
itself) did nothing and queued no line; it was not on the wheel target, so it is not counted as
the wheel press. Not tried by hand: picking up a paddle and fitting it (the paddle walks and the
three fits were left for a normal play test), the sluice, the rest of the Falls beyond the mill
and the pool, and anything past the Falls.

## 7. Suite on the final tree

Full suite on clean tree `b914a62` (`godot/tools/qa/windows/qa.ps1 -Out build/qa/553-suite`, summary
`godot/build/qa/553-suite/suite-summary.txt`): **SUITE PASSED, entries=98, pass-lines=4624,
fail-lines=0, exit=0, commit=b914a62ee0ffadd57bb89c65bf838bcb1ac7435f**, run stamped
`2026-12-23 12:02:26 UTC`. The summary line read `tree=dirty` because this record, `HANDOFF.md` and
`MISSION_STATE.md` were being written in the working tree while the run was in progress (no suite
script reads markdown; all 98 entries run from the committed `b914a62` engine scripts). To have
`tree=clean` in a summary, the suite was run again, unchanged, on the committed tree:

**SUITE PASSED, entries=98, pass-lines=4624, fail-lines=0, exit=0, tree=clean, commit=6de07abd213d9479338ddabc3e62880400991d8d**, run stamped `2026-12-23 12:36:50 UTC` (summary `godot/build/qa/553-suite2/suite-summary.txt`): the same numbers as run 1, with `tree=clean`.

## 8. New defects and observations

- No new defect number found in this piece.
- Observation (not a defect): the five round boards in front of the Star Tree, read in 552 as
  "learning signs", are the Tree Workshop's ornament hooks (they are `ZapTarget`s and still take a
  press when an ornament is carried and the child aims at a hook with no Click pill up).
- Observation: pressing the counting wheel with empty hands only gives the hint line and Honey's
  "Almost! Try once more." — the wheel's prompt then is `✦  Find paddle 1` (a "what next" line,
  not a `Click …` line), so the named-target rule does not apply there and does not need to.

## 9. Not done / not proven

- No export, no build stamp; `godot/VERSION` stays `godot-alpha.11.75`.
- The fix was hand-proven only for the Star Seed plant, Wick's bench and the counting wheel; the
  other `Click …` targets (Sun Arch, Story Stage, treasure chest, story pages) have no new hand
  proof here — their rules are covered by `qa_545_press_tolerance`, `qa_540_prompt_order`,
  `qa_526_clarity`, `qa_548_d1_double_zap` and the full suite only.
- No pad/touch/child/audio test; no frame measurement (not requested, no rendering change).
- Falls was walked only from the entrance to the mill (pool, Wick, bench, counting wheel).
