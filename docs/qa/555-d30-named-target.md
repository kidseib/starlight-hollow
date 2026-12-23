# Piece 555 — D30 and D31: the named `Click …` target

Branch `godot-development`, start HEAD `fa478df` (pulled, clean). Fix + guards commit `366aa58`,
stills commit `5330201`, record commit (this file). No export, no build stamp; `godot/VERSION` stays
`godot-alpha.11.75`. No art, bench, wheel, sound, wording or timing change.

## 1. The fix in three lines

1. **Front test** — the named target may only win while it is in front of the camera: the angle
   between the camera forward direction (`-camera.global_basis.z`) and the direction from the camera
   to the named target's centre is at most **30°** (`NAMED_PROMPT_COS = 0.8660254`), and the child is
   still inside the pill's own horizontal reach (seed `3.6 m`, berry `4.2 m`, quest `Click` target
   `5.0 m`, quest item `4.6 m`, measured from the explorer to the pill's own anchor point). Both are
   checked in `explorer._named_target_ok`, at naming time and again in each physics tick.
2. **Line of sight** — a second ray from the camera to the named target (`_named_line_of_sight`,
   mask 3, explorer excluded) ignores **only small scenery objects** and the named target itself.
   "Small scenery" is decided by size: a collider is ignored only when its whole collision shape
   (all shape owners, world-scaled) is at most **2.0 m across on every axis** (`BoxShape3D`,
   `SphereShape3D`, `CapsuleShape3D`, `CylinderShape3D`, convex and concave polygon bounds; any shape
   that cannot be measured, or a body with no shape, counts as big). That covers the Tree Workshop
   ornament hooks (1.09 m) and learning signs; ground, walls, the Star Tree trunk and any other big
   solid stop the line of sight. The loop skips up to 12 ignored hits and stops on the target or a
   big solid.
3. **Clearing** — `meadow._update_prompt` calls `explorer.clear_prompt_target()` at the top of every
   frame, and `_name_prompt` clears instead of naming whenever the pill is empty or names no target;
   `explorer.name_prompt_target(target, anchor, range)` only stores the target if it passes
   `_named_target_ok`, otherwise stores null; and each physics tick drops `prompt_target` to null
   when `_named_prompt_target()` returns null (used item, out of range, turned away, blocked, stale).
   `island_quest.nearby_prompt` clears `prompt_target`/anchor/range at the top and sets them with the
   exact range of each `Click …` line. No stale target survives across ticks or within one tick.

Rules 4 (545 0.30 s press tolerance, 548 no-double-zap, prompt hold) are untouched: the named target
still resolves into the same `current_target` → `zap_buffer`/`zap_reach` path and the override still
fires only when the ray hit another clickable or (third person) was stopped by scenery.

## 2. Code changed (`366aa58`)

- `godot/player/explorer.gd`: `prompt_target_anchor`, `prompt_target_range`,
  `NAMED_PROMPT_COS`, `NAMED_SMALL_PROP_MAX`; `name_prompt_target(target, anchor, range_m)`;
  `clear_prompt_target()`; `_named_target_ok`; `_named_line_of_sight`; `_is_small_scenery`;
  `_shape_extent`; `_points_extent`; physics tick clears `prompt_target` when no valid named target.
- `godot/world/meadow.gd`: `_update_prompt` clears at top and carries `named_anchor`/`named_range`
  for the Star Seed (`star_reward.position`, 3.6), the Starberry (`island.berry.position`, 4.2) and
  quest targets (`island.quest.prompt_anchor`, `prompt_range`); `_name_prompt(message, named,
  anchor, range_m)` names or clears.
- `godot/world/adventure/island_quest.gd`: `prompt_anchor`, `prompt_range`; cleared at the top of
  `nearby_prompt`; set for the five `Click …` lines: Story Stage place page (`target_node`, 5.0),
  Sun Arch place letter (`target_node`, 5.0), treasure chest place (`target_node`, 5.0), story page
  pick up (item node, 4.6), `Click  zap the letter X free` (item node, 4.6).

Guards (headless, new `+ .uid`):
`godot/tools/qa/qa_555_d30_named_front.gd`, `godot/tools/qa/qa_555_d30_falls_berry.gd`,
`godot/tools/qa/qa_555_d31_named_clear.gd`.

## 3. Guards — red then green

Red: fix stashed onto `fa478df` code (same guards, same fixtures). Logs in `godot/build/qa/555/red/`.

| guard | `fa478df` (red) | `366aa58` (green) | log (`godot/build/qa/555/...`) |
|---|---|---|---|
| `qa_555_d30_named_front` (Star Seed, third person) | **28 checks / 12 failures**, exit 1 | **28 / 0**, exit 0, 10 s | `red/...log`, `green/...log` |
| `qa_555_d30_falls_berry` (Falls Starberry, third person) | **6 / 3 failures**, exit 1 | **23 / 0**, exit 0, 11 s | `red/...log`, `green/...log` |
| `qa_555_d31_named_clear` (clearing, Star Seed) | **17 / 7 failures**, exit 1 | **17 / 0**, exit 0, 7 s | `red/...log`, `green/...log` |
| `qa_553_d29_star_seed` (553 guard, unchanged) | (red 19/7 on `8af6afa` in 553) | **19 / 0**, exit 0, 6 s | `green/...log` |

Red failures on the old code (Star Seed): the seed target resolved while facing away at 2.0 m (and a
press planted it), a press while facing away at 2.8, 3.4, 6.0 m and from the north side planted it,
the pill checks at the wall stance failed because the old rule planted/cancelled differently, and
the small-prop and hook named-target checks failed (the old code's second-frame stamp dropped the
name by the time the guard read it). Falls berry: the berry was taken on the first facing-away press
at 2.5 m, so the guard stops there (6 checks, 3 failures; the old code frees the berry). D31: turned
away did not clear `prompt_target` or the target, the same-tick 6.0 m press planted the seed and
earned the grove star, and `prompt_target` stayed non-null after the pill cleared and after the
plant.

Green checks cover: facing away at 2.0/2.8/3.4/6.0 m (south, north side, far) — no named target, no
press effect; a big solid wall (4×4×0.4, layer 1) between child and seed — pill shows, named target
null, press plants nothing; a small solid prop (1.0×1.4×0.4) in the same place — named target
resolves; the D29 hook stance — ray really meets the hook, named seed resolves, one ordinary `KEY_E`
press plants, grove star and Falls unlock. Berry: facing away at 2.5/3.2/4.0/5.5 m — nothing; big
wall — named target null, press takes nothing; small prop (0.4×1.4×1.0) under the centre ray — named
berry resolves, one press takes the Starberry and the Falls star. D31: pillow up facing seed →
`prompt_target` is the seed; turn away → `prompt_target` null and target does not resolve; face again
→ returns; instant move 2.0 → 6.0 m and press in the same tick → nothing plants, no grove star, no
named target, `prompt_target` null; pill gone → null; back in range → name returns; plant → seed
planted and `prompt_target` null at once, second press changes nothing.

## 4. Probes on the final tree (`366aa58`)

| probe | checks / failures | notes |
|---|---|---|
| `qa_553_d29_star_seed` (headless) | **19 / 0**, 6 s | unchanged 553 guard |
| `qa_545_press_tolerance` (windowed) | **32 / 0**, 25 s | unchanged |
| `qa_548_d1_double_zap` (windowed) | **13 / 0**, 22 s | unchanged |
| `qa_540_prompt_order` (windowed) | **24 / 0**, 24 s | unchanged |
| `qa_529_prompts` (windowed) | **55 / 1**, 34 s | the same D16 "away from both posts the choice prompt is empty ('✦  Share the shade')" check: it reads the prompt 2 frames after stepping away, inside the deliberate 545 0.30 s prompt hold. Probe timing item, not a game defect; probe not changed |

Logs in `godot/build/qa/555/probes/`.

## 5. Hand proof on the repo tree (`366aa58`)

Launched from the repo: `.toolchain/Godot_v4.7.2-stable_win64_console.exe --path godot --windowed
--rendering-driver d3d12 --resolution 1200x690 --position 0,0` (via `build/qa/552/launch.ps1`),
window rect 1222 × 746 at (−11, −45), real mouse and keyboard via `build/qa/552/act.ps1` /
`mouselook.ps1`, default third person; dev console only `report`. Player dev saves backed up to
`build/qa/555/hand/save-before.json` / `save-before-1.json` and restored afterwards.

**Star Seed (Meadow fixture: `star-shard`, `star-lantern-lit`, `stars=[]`, revision 100):**

| step | screen / report | what happened |
|---|---|---|
| title → Play (one click at 279,364) | card `SUNBEAM MEADOW / Plant the Star Seed at the Star Tree / Star Seed 1/1` | walked north by hand (`W`) to the Star Tree (pos (0, −0.73, 12.38)) |
| at the Star Tree, reticle on the ornament boards | pill `Click  plant the Star Seed` — still `01-star-tree-plant-pill.png` | |
| turned ~121° away from the tree (yaw 121.4, looking back at the market) | pill still shows (it is the pill's own range) — still `02-star-tree-facing-away.png` | **one ordinary `lmb`: nothing happens** — seed still on the path, card still `Plant the Star Seed…`, no plant narration (the `praise` line in the log is an earlier Honey line) — still `03-star-tree-away-click-nothing.png` |
| turned back to face the tree (yaw 0.0) | pill `Click  plant the Star Seed` | **one ordinary `lmb`: the seed planted on the first click** — seed gone, tree woke, card `Visit Tallybrook Falls / Starberries 1/5`, narration `shard-place-c4c84a54` "The Golden Star! It shines like a little sun." — still `04-star-tree-planted-first-click.png` |
| walked north through the Tallybrook Falls arch | travel veil, then Falls at (0, 0.38, 32) | card `The Counting Falls • Tallybrook Falls / Find paddle 1 / 0/3 fitted`; narration `story-falls-arrive` "Tallybrook Falls counts every drop. The numbers have tumbled…" and Honey "I fell in once. The water apologised. We're fine now." — still `05-falls-arrival.png` |

**Falls Starberry** (same repo tree, relaunched with the Falls fixture of the berry guard: zone
`falls`, wheel quest done, `stars=["grove"]`, gate `falls-mill-sluice`, revision 201/400):

| step | screen / report | what happened |
|---|---|---|
| title → Play | card `The Counting Falls • Tallybrook Falls / Find the Starberry`; pink Starberry visible by the wheel | walked by hand (strafe keys) to (17.90, 0.21, 6.50), 2.7 m east of the berry, facing north (yaw 0.0) — berry is behind-left on screen |
| facing away (pill up `Click  take the Starberry`) | still `06-falls-berry-facing-away.png` | **one ordinary `lmb`: nothing happens** — berry still there, card still `Find the Starberry` — still `07-falls-berry-away-click-nothing.png` |
| turned to face the berry (same spot, yaw ≈ 90°) | pill `Click  take the Starberry`, berry under the reticle — still `08-falls-berry-facing.png` | **one ordinary `lmb`: the Starberry was taken on the first click** — berry gone, card `Return through the meadow arch`, narration `story-falls-complete` "The falls are counting in order again! One Starberry is…" and `call-site-05b38371` "You found this island's Starberry. Walk back through the…", save `stars=["grove","falls"]` — still `09-falls-berry-taken-first-click.png` |

Stills: `docs/qa/555/stills/` (9 PNG, 1222 × 746 window captures). Note: in the first berry attempt
the walk passed within 2.3 m of the berry and the proximity pickup took it before any click; that run
was discarded, the save reset and the click test done at 2.7 m.

## 6. Suite on the final tree

Full suite on the clean committed tree `e1a017c` (`godot/tools/qa/windows/qa.ps1 -Out
build/qa/555-suite`; summary `godot/build/qa/555-suite/suite-summary.txt`), run stamped
`2026-12-23 14:32:00 UTC`:

```
commit=e1a017cdcf7173b719d356e795dc60caeb493602
tree=clean
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=98 / pass-lines=4624 / fail-lines=0 / exit=0 / tree=clean.** No tracked file was touched
while it ran (the record write came after). The suite list does not include the 552/553/555 guards;
they were run by hand (section 3 and 4). No new defect number.

## 7. New defects and observations

- No new defect number found in this piece. D30 and D31 are both closed by `366aa58`.
- Observation: the named-target override is unchanged in first person (a blank centre ray there
  still leaves the press to the 545 0.30 s window); the front and line-of-sight tests apply there
  too, because `_named_target_ok` runs for every named target.

## 8. Not done / not proven

- No export, no build stamp; `godot/VERSION` stays `godot-alpha.11.75`. The build of
  `godot-alpha.11.93` is the next piece.
- Hand proof covers the Star Seed and the Falls Starberry only. The other `Click …` lines (Story
  Stage, Sun Arch, treasure chest, story pages, `zap the letter X free`) are covered by the shared
  code path and the probes/suite only, not by hand.
- The wall case was proven headless with a synthetic big solid wall placed by the guard, not with a
  natural building wall and not by hand.
- No pad/touch/child/audio test; no frame measurement (no rendering change).
