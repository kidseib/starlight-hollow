# Piece 529 — fix the three prompt and caption defects from the 528 hand walk (D15, D16, D20)

Date: 22 December 2026. Branch `godot-development`, start HEAD `219aa6c` (pulled, tree clean). Code commit `c61a85b`.
Text and prompt fixes only: two source files (`godot/world/meadow.gd`, `godot/world/adventure/island_quest.gd`) and one new guard probe (`godot/tools/qa/qa_529_prompts.gd`). No build, no export, no scene rebuild, no art change, no perf number, no suite list change.

## 1. Result

| id | class | fixed? | new text seen by the player |
| --- | --- | --- | --- |
| D15 | caption at the Star Seed spot with the Leafwhisk out | **fixed** | `The Star Seed needs the Starbolt. Press Q to switch.` |
| D16 | opening-choice / key prompt missing in the opening arc | **fixed** | `✦  Wear the hat` / `✦  Share the shade` (Glade posts), `✦  Turn the key of starlight` (Star Tree key) |
| D20 | Cove chest prompt silent about the Leafwhisk | **fixed, with one finding** | `Q  Stow the Leafwhisk  •  then Click: place the shell` (whisk out) · `Click  place the shell at the Tidewreck Chest` (stowed) — **simplified in piece 530 to `Click  place the shell at the Tidewreck Chest` in both states, see the note in §4** |

**Which key switches tools (confirmed in the code): Q.** `project.godot` `[input]`: `tool` = physical key `81` (`Q`), plus right mouse button and joypad button 1; `puff` = physical key `70` (`F`), plus joypad button 11. `explorer.gd` `_handle_input`: `is_action_pressed("tool")` → `_switch_tool()`; `is_action_pressed("puff")` → `pending_puff = true` (the wind puff). So F is not the switch key; the older note that said F was wrong, and the D15 caption was the only text in the game that repeated it. The HUD turns the prompt words into pad and touch words (`hud.gd:1023-1025`: `Q  ` → `B  ` on pad, `↻  ` on touch).

## 2. D15 — Star Seed whisk caption named F instead of Q

- **Where:** `godot/world/meadow.gd`, `_tick_plant_whisk()` (the reply when a Leafwhisk swing lands at the Star Seed plant spot).
- **Cause:** the caption text was hard-coded with the wrong key letter. The prompt pill above it (from `_update_prompt`) already said `Q  Stow the Leafwhisk  •  then Click: plant the Star Seed`.
- **Exact old text:** `The Star Seed needs the Starbolt. Press F to switch.`
- **Exact new text:** `The Star Seed needs the Starbolt. Press Q to switch.`
- **Other switch texts in the game:** the guard scans all `.gd` text strings in `godot/world`, `godot/ui`, `godot/player` and the three text JSON files (85 files, 10,663 strings) and reads every string that tells the player how to switch tools:
  - `The Star Seed needs the Starbolt. Press Q to switch.` (`world/meadow.gd`) — fixed.
  - `Tip: press Q to switch what you carry.` (`ui/loading_splash.gd`) — already Q.
  - Six stow prompts (`Q  Stow the Leafwhisk  •  then Click: …`): place the page, place the letter, pick up the page (`world/adventure/island_quest.gd`), place the shell (new, D20), plant the Star Seed, take the Starberry (`world/meadow.gd`) — all start with Q.
  - Ten `Q  ` tool prompts (the six stow prompts plus `Q  Leafwhisk  •  tickle the sleepy letter free`, `Q  Leafwhisk  •  swirl the buried shell free`, `Q  Leafwhisk  •  then Click: free the letter %s` and `Q  Hold ✦ on the vines`) — all start with Q.
  - The HUD control labels `Switch tool` and `Puff the wind` (`ui/hud.gd`) name no key. No other string in the game tells the player to press F to switch.

## 3. D16 — opening-choice / key prompt skipped in the opening arc

- **Where:** `godot/world/meadow.gd`, `_update_prompt()`, the `if _opening_arc():` branch.
- **Cause:** in the opening arc the branch asked only `island.quest.nearby_prompt()` (Grove and Glade) and returned; it never asked `star_finale.prompt()` (Star Tree key, Meadow) or `island.regional_ending.prompt()` (Glade hat/shade posts, and the Cove lens). The labels float on the posts and the key is zappable, so the game was playable, but no prompt pill showed.
- **Change:** the branch now asks `star_finale.prompt()` in the Meadow and `island.regional_ending.prompt()` in the Grove and Glade first, then the quest prompt — the same order as the code below the arc. The floating `Label3D`s on the posts are untouched.
- **Exact new prompt texts (existing strings, now shown in the opening arc):**
  - Glade, at the left post: `✦  Wear the hat`
  - Glade, at the right post: `✦  Share the shade`
  - Glade, after the choice: `✦  Replay the story` (same function, same state as below the arc)
  - Star Tree, key on the lock: `✦  Turn the key of starlight`
- **What the same branch still skips (checked, left unchanged):**
  - Meadow opening tutorial prompts (`Q  Hold ✦ on the vines`, `✦  Zap Mossy Puff`, `↑  Catch the sunbeam`, `✦  Zap the golden bud`) — the early return has skipped them in the Meadow since the 392/388 opening-arc guard, before 526; 528 did not report them. Not changed in 529.
  - `↻  Play again` at a solved station and `✦  Zap a sign` at a lesson in the three opening-arc lands — quiet by design since 392, not reported in 528. Not changed.
  - `island.wishing_lights` and `island.sluice` prompts are never skipped here because Hollow and Falls are not opening-arc lands.

## 4. D20 — Cove chest prompt did not name the stow step

> **Note (piece 530): the wording was simplified after this piece was done.** The stow line was dropped because the chest accepts a Leafwhisk click as well as a stowed click (the finding below), so the stow step is not needed. In both states the prompt now reads exactly `Click  place the shell at the Tidewreck Chest`. The guard `qa_529_prompts.gd` expects that one text in both states and is green (55 checks, 0 failures). The 538 wordings above are kept here as the record of what 529 shipped and why.

- **Where:** `godot/world/adventure/island_quest.gd`, `nearby_prompt()`, the carried-item prompt at the quest target (the `kind == "treasure"` chest).
- **Cause:** the treasure branch fell through to the generic `✦  Place the %s`, which names neither the button nor the Leafwhisk.
- **Exact old text (both states):** `✦  Place the shell`
- **Exact new text:**
  - Leafwhisk in hand: `Q  Stow the Leafwhisk  •  then Click: place the shell`
  - Leafwhisk stowed: `Click  place the shell at the Tidewreck Chest`
  (Same words and order as the page and letter prompts from 523/526.)
- **Finding from the guard probe (needs your decision):** `island_quest.gd` `_build_target()` sets `target_zap.set_meta("whisk", true)` for `kind == "treasure"` (since `cd77fe3`, alpha.7). The chest therefore accepts a Leafwhisk click: in the probe, with the whisk out and the reticle on the chest, `E` placed the shell (`G529 CHEST_WHISK_CLICK placed_with_whisk=true placed=3`). So the stow step is a working path, but not a required one; the 528 report of three `E` presses doing nothing did not reproduce in the probe (most likely the reticle was off the chest, as `E` acts on the reticle only — the same as the sun page in 528 and the berry in 527). The prompt was changed as briefed. If you prefer the prompt to match the code exactly (no stow line, just `Click  place the shell at the Tidewreck Chest` in both states), that is a one-line change.

## 5. Other places with the same silent block (code reading, not re-tested by hand)

With the Leafwhisk out, `explorer.gd` swings the whisk on `E` and only zaps a target that has the `whisk` meta (`explorer.gd`, the `pending_zap` block). Every other `ZapTarget` does nothing, and its prompt does not say so. By code reading, the prompts where the same silent block still exists:

- Falls counting wheel (carried paddle): `✦  Fit paddle %s to the wheel`, and paddle pickup `✦  Pick up paddle %s` — the wheel target and the paddle have no `whisk` meta.
- Glade choice posts: `✦  Wear the hat` / `✦  Share the shade` / `✦  Replay the story` (`regional_ending.gd` target, no `whisk` meta).
- Cove lens: `✦  Turn the lighthouse lens` (`regional_ending.gd`, same target).
- Star Tree key: `✦  Turn the key of starlight` (`star_finale.gd` target, no `whisk` meta).
- Falls sluice: `✦  Pull the sluice handle` (`falls_sluice.gd`, no `whisk` meta and no whisk handling).
- Lantern Hollow: `✦  Light the welcome lantern`, `✦  Send your wish to the moon`, `✦  Read the celebration book`, `✦  The wish is waiting for the lantern pattern` (`wishing_lights.gd`, targets without `whisk` meta).
- Lessons and stations: `✦  Zap a sign`, `↻  Play again` (`lesson_station.gd`, `shape_station.gd`), the Meadow sun clock and sky writer (`sun_clock.gd`, `sky_writer.gd` both ignore the zap while the whisk is out), and side toys (market jars, garden, fun-pass finds, page puffs) — not audited one by one.

Places that already handle the whisk: opening vines (range ring, hint, auto-stow when cleared), Meadow lantern and zone lanterns (the hold ignores the whisk), Grove letter rescues (`Click  zap the letter %s free` with the whisk out; the letters take the whisk), Cove mounds (`✦  Uncover the shell`, shells take the whisk), Starberry and Star Seed plant spot (stow line; the seed also answers the swing with the D15 caption), story pages, letters, Sun Arch and Story Stage (stow line, 523/526), Cove chest (stow line now; also takes the whisk, see §4).

## 6. Guard probe `godot/tools/qa/qa_529_prompts.gd`

Run: `qa.ps1 -Out build/qa/529/prompts -Scenario tools/qa/qa_529_prompts.gd` (headless, as 523/526 guards). Log: `godot/build/qa/529/prompts/qa_529_prompts.log`.
Fixture: the 525 Falls save (opening-lantern-ask set, no star-lantern-lit); each land's state is written before travel.

**Result: 58 checks, 0 failures, 30 s, exit 0.** What it proves:

- (a) Key and text: `tool` action reads `Q`, `puff` action reads `F` (different keys). The scan reads 85 files / 10,663 strings and checks the 2 switch texts, the 6 stow prompts and the 10 `Q  ` tool prompts (all name Q, none names F).
- (a) Live caption: at the Star Seed spot with the Leafwhisk out the prompt reads `Q  Stow the Leafwhisk  •  then Click: plant the Star Seed`; a whisk swing gives the caption `The Star Seed needs the Starbolt. Press Q to switch.` and does not plant the Seed.
- (b) Glade in the opening-arc state (quest finished, choice pending, `_opening_arc()` true): at the hat post `hud.prompt_text` is `✦  Wear the hat`; at the shade post `✦  Share the shade`; both start with `✦  `; the floating `Label3D` is still on each post; away from the posts the prompt is empty.
- (b) Star Tree (all five stars, Seed planted, `_opening_arc()` true, stage 3): 3.0 m from the key the prompt is `✦  Turn the key of starlight`.
- (c) Cove chest carrying the third shell: with the Leafwhisk out the prompt is `Q  Stow the Leafwhisk  •  then Click: place the shell`; stowed it is `Click  place the shell at the Tidewreck Chest`; Click places the shell (3/3).

## 7. Full existing suite on commit `c61a85b`

Command: `qa.ps1 -Out build/qa/529-suite` (all 98 entries, not `-Fast`). Logs `godot/build/qa/529-suite/`, summary `godot/build/qa/529-suite/suite-summary.txt`.

```
Suite run 2026-12-22 09:26:15 UTC (finished; started 08:54 UTC), commit=c61a85bfc43680eed66281aa3a1a877e95f16074, tree=clean, entries=98, pass-lines=4624, fail-lines=0, exit=0, verdict=SUITE PASSED.

```

The guard probe is not added to `tools/qa/run_suite.sh` (the 523 and 526 guards are run as scenarios too), so the entry count is the existing 98.

## 8. Not proven

- No build and no export: the fixes are proven by the headless probe on source, not by hand in a built game.
- Nothing by ear: captions and prompt text only; no voice line changed.
- No pad and no touch test: the HUD word mapping (`Q  ` → `B  ` / `↻  `) was read in `hud.gd`, not exercised.
- The other silent-block places in §5 were found by code reading, not by hand or by probe.
- Sentence-case, width and wrapping of the longer Cove prompt on screen were not measured by eye; the prompt line length is the same as the page and letter stow prompts already shipping.
- D17 and D18 from 528 are not touched by this piece.
