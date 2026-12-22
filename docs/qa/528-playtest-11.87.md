# Piece 528 — full hand walk of `godot-alpha.11.87` (Glade → Peaks → Cove → Star Tree → Lantern Hollow)

Date: 22 December 2026. Branch `godot-development`, start HEAD `e22b504`, pull up to date, tree clean. Walk window 06:58:00 → 08:40 UTC (hard stop 08:48).
Docs + stills only. No game code, art, build, export, perf number, ceiling or suite edited.

## 1. Result

| Land | Finished? | Time | UTC window |
| --- | --- | --- | --- |
| Sunbeam Meadow (re-plant the carried Star Seed) | yes | ~4 min | 06:59–07:03 |
| Storysong Glade | **yes** — 3 pages, Story Stage, hat choice, Starberry | ~22 min | 07:04–07:26 |
| Pattern Peaks | **yes** — sun, star, leaf stones, Starberry | ~23 min | 07:31–07:55 |
| Pebblecount Cove | **yes** — 3 shells (Leafwhisk), chest, lens, Starberry | ~21 min | 07:59–08:19 |
| Star Tree finale (`ended=true`) | **yes** — Honey confession, key turned, tree awake | ~9 min | 08:21–08:30 |
| Lantern Hollow festival | **part** — welcome lantern lit, 3 bells rung (`Make the bells sing 3/3`), stopped at `Wake the lantern pattern in the west clearing` | ~10 min | 08:30–08:39 |
| Closing card (celebration book) and closing voice line | **NOT reached** | — | — |

**The ending was reached**: the Star Tree woke (`ended: true`, save revision 144) with the narration log lines
`honey-this-is-the-star-tree-…`, `honey-i-kept-one-key-s-worth-of-light-…`, `honey-you-put-the-stars-back-…`,
`event-key-turn`, `line-e236523d` ("You did it! The Star Tree is awake, and every light in t…"), `chapter94-invite`,
`honey-it-s-warm-…`. The closing card and any closing voice line after the wish were **not** reached in time.
The wish lantern (`Send your wish to the moon`) and the celebration book at (-3.9, 8.4) were not reached.

## 2. Build, seal, save and setup

- Build: `C:\Users\error\Desktop\StarlightHollow-11.87-2026-12-21`; `sha256sum -c SHA256SUMS` 62/62 OK; `seal_check.ps1 -Seal` exit 0; EXE SHA-256 `60db264728c5bba24791a7de5b9762d2507c52d1361155e6ad09279921b4d44f` — **equal** to the brief. `BUILD.txt` `godot-alpha.11.87`.
- Scratch copy only: `%TEMP%\sh528-walk` (EXE hash checked equal). Window 1200x690 at (0,0), d3d12, `mouselook.ps1` only.
- Save used: the 527 scratch save `%TEMP%\sh527-walk\data\saves\normal` copied into `/tmp/sh528-walk/data/saves` (`zone=meadow`, `stars=["falls","grove"]`, `gates=["falls-mill-sluice"]`, `quests` incl. `grove-lost-letters`, `falls-wheel-repair`, story incl. `star-shard`, `story-falls-complete`, `story-words-arrive`, no `star-planted`). Setup time ≈ 5 min (seal check + copy + launch + re-plant). Falls was skipped because `stars` already held `falls` and `grove`.
- The carried Star Seed was re-planted by hand at the Star Tree 07:03:13 UTC → card `SUNBEAM MEADOW / Visit Pattern Peaks / Starberries 3/5`. (527 launch 4 had removed `star-planted` from that scratch save.)
- Progression was normal hand play. From 07:51 UTC a `developer.enabled` file was placed in the scratch `data/` and the normal save copied to `saves/dev`; the game was relaunched into the dev profile (`pid 11636`) only to read `status` (position/yaw) and `fps` through the developer console (F10). No dev command changed progress (no teleport, no questreset, no unlockall); all progress from there was walked by hand on the copied save.

## 3. Per land — checks asked for

### Sunbeam Meadow (06:59–07:03)
- Load-in card `SUNBEAM MEADOW / Visit Pattern Peaks / Starberries 3/5` (after re-plant; before it `Plant the Star Seed at the Star Tree`-class prompt per 527). Goal clear in 30 s: yes.
- Plant spot prompt: `Q  Stow the Leafwhisk  •  then Click: plant the Star Seed` when the Leafwhisk is out (`070257`), plain `Click  plant the Star Seed` when stowed.
- **D15 (new, game text, LOW/MEDIUM):** with the Leafwhisk in hand, a whisk swing at the Star Seed spot shows the caption **"The Star Seed needs the Starbolt. Press F to switch."** — the real switch key is **Q** (`project.godot`: `tool`=Q, `puff`=F). Seen 2 whisk swings (`070117`, `070121`), repeated 2/2. The prompt pill directly above it read `Q  Stow the Leafwhisk  •  then Click: plant the Star Seed` at the same time, so the pill contradicts the caption. Source: `godot/world/meadow.gd` `_tick_plant_whisk` (text at line ~3552). Whisk answer verified: the swing gives that caption, not silence.
- No pink or full-screen colour flash seen in ~200 captures.

### Storysong Glade (07:04:26 load-in → 07:26:44 Starberry, 07:30:12 back in Meadow)
- Load-in 07:04:26: card `STORYSONG GLADE / Find 3 story pages / Pages 0/3` with edge arrow; arrival caption `chapter93-story-guide`; HUD `✦ 2`/`✦ 5`. Goal clear in 30 s: yes.
- Page steps (card changed each step): sun taken ≈07:06:50 → `Carry the sun page to the Story Stage / Pages 1/3`; sun placed 07:10:49 → `Find 3 story pages / Pages 1/3`; dog taken 07:11:42 → `Pages 2/3`; dog placed 07:19:58 (prompt `Click  place the dog page on the Story Stage`); hat taken 07:20:45 → `Pages 3/3`; hat placed 07:21:18 → caption "The sun came out. A dog found a hat. Choose the hat for the dog, or the shade for both friends." card `Explore Storysong Glade / Pages 3/3`.
- **Stuck spot (toolcraft / reading the scene, not a game defect):** the big red building with the sun face is the landmark `stage`; the real **Story Stage** target is the **wooden picture-frame stand with three slots** at (0,18). I tried to place pages at the red building for ~10 min. The E press white dot showed only when the reticle was on the stand; prompt appears within 5 m of (0,18).
- Ending choice: two posts at (-2.7,20.3) "Wear the hat" and (2.7,20.3) "Share the shade". Chose **Wear the hat** 07:25:56 → gate `words-ending-hat`, caption "The dog wore the hat. It slipped over his ears! His friend giggled and helped him fix it.", card `Find the Starberry / Pages 3/3`; berry orb (pink ring + wisp) at (0,22.5).
- Starberry taken 07:26:44: `stars` gains `words`, `story-words-complete`, caption "The glade is singing its story again! One Starberry is yours.", card `Return through the meadow arch`.
- **D16 (new, game UI, LOW/MEDIUM, repeats):** during the opening arc the HUD opening-choice prompt `✦ Wear the hat` / `✦ Share the shade` never appears in the Glade. The labels float on the posts and `E` on the post works, so it is playable. Cause (`godot/world/meadow.gd` `_update_prompt()`, `_opening_arc()` branch, lines ~3392–3400): it returns `island.quest.nearby_prompt` and skips `island.regional_ending.prompt`. `_opening_arc()` is true in this save (story has `opening-lantern-ask`, no `star-lantern-lit`). Seen the same missing prompt at the Star Tree key (below), so it is one defect, seen in 2 places, repeated on every approach.
- Arches read: Glade arch to Meadow gold ring + sign, readable. Aim/shot: `E` acts on the reticle only — 3 misses on the sun page before the reticle sat on the card.

### Pattern Peaks (07:31:44 load-in → 07:55:05 Starberry; ~23 min)
- Load-in: card `The Pattern Keeper • Pattern Peaks / Step on sun • 0/3`, hearts, `✦ 89`, `★ 3/3`; caption "Pattern Peaks remembers every step. Watch, then copy the pattern." Goal clear in 30 s: yes.
- Stones: sun stone stepped ≈07:35:46 → `Step on star • 1/3`, caption "You did it!"; star stone stepped 07:40:56 (`peaks-pad-star`) → `Step on leaf • 2/3`; leaf stone stepped 07:41:55 (`peaks-pad-leaf`, `peaks-step-pattern`) → caption "You helped the stones remember their song! Follow the little lights to the Starberry.", card `Find the Starberry`.
- Board prompt `✦  Hear the pattern here` appears within 3.4 m of the board. **The board preview was not confirmed by eye:** 4 aimed `E` presses and a click on the Pattern Board (reticle on the board's plates, `073834`, `073910`) produced no visible change of the plate lights (plates: next = gold `#fbc66b`, lit = teal `#75d6bd`, waiting = `#5a4e75`; the capture shows sun teal, star gold, leaf waiting before and after). Sound cannot be heard, the log was block-buffered. Unproven whether the preview plays; not blocking because the prompt and card carry the order. Recorded as **D17 (new, game, LOW, observation only — unproven whether it is a defect)**.
- Stuck spot: after the last stone the "little lights" were not obvious at steep camera pitch; I walked about 40 m the wrong way (south to the cliff portal) and back, and lost ~8 min finding the Starberry at (2.4, 6). On the way I saw the pink berry beam from the spawn only after the relaunch.
- Starberry taken 07:55:05: `stars` gains `peaks` (`["falls","words","grove","peaks"]`), card `Return through the meadow arch`. Caption on screen at the moment was the Mossy Puff line (`honey-…`/puff) because a critter stood next to the berry; the peaks completion line `call-site-05b38371` ("You found this island's Starberry. Walk back through the…") is in the narration log.
- **D18 (new, game camera, LOW):** when the child stands against a rock/bolts wall the chase camera clips inside the geometry and the whole frame goes flat teal (seen once in Lantern Hollow, `083336` full-screen plain colour, then recovered by stepping back). 1 occurrence, not repeated.
- **D19 (new, toolcraft, not a game defect):** mouse-look gain drifted with cursor position (cursor hits the screen edge → pitch/yaw steps lost). Fixed by `abspos` to the centre before each move. This was my toolcraft, not the game.
- Water rule in Peaks: **not checked by hand** (route stayed on paths; no water contact seen).

### Pebblecount Cove (07:58:57 load-in → 08:19:50 Starberry; ~21 min)
- Load-in: card `The Moonlit Tide • Pebblecount Cove / Find the tidewreck shells • 0/3`, hearts, `✦ 98`, `★ 3/3`; caption "Use the Leafwhisk to uncover three shells. Bring them to the tidewreck chest." Goal clear in 30 s: yes (the caption names the tool and the target).
- `Q` equipped the Leafwhisk: HUD chip `Leafwhisk • Basket 0`. Whisk with `E` **held** on a mound for 3 s uncovers and takes the shell (one `E` press at 3 s was not enough; `080042` prompt `✦ Place the shell`, card `Carry the shell to the Tidewreck Chest`). Placed at the chest: `cove-shell-three` 08:00:58 → `Find the tidewreck shells • 1/3`; shell at (-9,24) placed 08:07:32 → `2/3`; shell at (9,23) whisked 08:15:41, carried to chest 08:17:57 → all three placed, card `Turn the golden lighthouse lens`, caption "The shells opened the chest. Use its lens at the golden stand to light the lighthouse."
- **D20 (new, game prompt, LOW/MEDIUM, repeats):** the chest prompt reads `✦ Place the shell` and never says the Leafwhisk must be stowed first. With the Leafwhisk in hand, `E` swings the whisk and does nothing at the chest (3 `E` presses at the chest had no effect, `081643`–`081702`). After `Q` the HUD chip cleared and `E` placed the shell. Same class as the letter/page prompts that do say `Q  Stow the Leafwhisk  •  then Click: …`; `island_quest.gd` `nearby_prompt` has no stow line for the `treasure` chest branch.
- Lens: prompt `✦ Turn the lighthouse lens` at the golden stand; one `E` with the reticle on the lens 08:18:58 → `cove-treasure-dive` in `quests`, card `Find the Starberry`, caption "The lighthouse is shining again! Follow the little shore lights to the Starberry." The shore lights read as small pale slabs with yellow lights; the pink Starberry at (6,8.2) was reached at 08:19:50 (`stars` gains `cove`, all 5: `["falls","words","grove","peaks","cove"]`).
- Stuck spot (toolcraft): I overshot the third mound onto the east beach (35,22) by dead reckoning; `status` position fixed it. The mound was found by its cyan ring + `Uncover the shell` prompt.
- Water rule in Cove: **not checked by hand** — the child stayed on sand; no walk into sea water tried.

### Star Tree finale (08:21:20 back in Meadow → 08:28:30 tree awake)
- Meadow card on return: `SUNBEAM MEADOW / Turn the key at the Star Tree / Starberries 5/5` — the armed state reads clearly.
- Honey confession lines (captions + narration log): `honey-this-is-the-star-tree-…`, `honey-i-kept-one-key-s-worth-of-light-…` ("…I also kept a boot. It was shiny."), `honey-you-put-the-stars-back-…`. The child then saw the waking tree beam and card `Follow the moon lanterns to Lantern Hollow`. `turn()` fired at the `E` with the reticle on the floating key 08:27:42–08:27:47; `ended: true` in the save (revision 144) and `event-key-turn` + `line-e236523d` + `chapter94-invite` in the narration log.
- D16 again here: no `✦ Turn the key of starlight` prompt appeared (stage==3 prompt in `star_finale.gd`, bypassed by the opening-arc branch), and the key was hard to see against the yellow cushions at a steep top-down camera.
- Stuck spots (toolcraft): walked into the market stall/planter twice (no movement; the stall blocks); the key sits behind the cushion pile from the north-west; water/pond is on the right of the stall and I went around on the plaza side.

### Lantern Hollow (08:30:50 load-in → 08:39 stopped)
- Load-in: night scene with the big moon, card `The Wishing Lights • Lantern Hollow / Light the welcome lantern`, hearts, `✦ 107`, `★ 3/3`; caption `chapter94-arrival`. Goal clear in 30 s: yes.
- Welcome lantern: prompt `✦ Light the welcome lantern`; one `E` with the reticle on the lantern 08:32:46 → gate `hollow-welcome-light`, card `Make the bells sing • 0/3`, caption "A light for the friends you helped. Can you make the three bell stones sing? Walk over them in any order."
- Bells: stepping on the pads in any order worked: amber 08:34:25 → `1/3` (`hollow-bell-amber`); violet 08:34:43 → `2/3` (`hollow-bell-violet`); jade 08:35:45 → card `Wake the lantern pattern in the west clearing` (3/3). Card changed on each bell.
- Lantern pattern station at (-28, 8) (a "step" station: clue "The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order."): reached at 08:37–08:39, looked at the table and the answer stones, **not solved** — the three glyph stones sit around the table's north side and were not read clearly enough from the steep camera before time ran out. The wish lantern at (0, 8.7), the celebration book (-3.9, 8.4), the closing card and the closing voice line were not reached.
- Water rule in Hollow: **not checked by hand**.

### Frame rate (measured once, properly, with the engine's own counter)
Developer console `fps` at the Pattern Peaks spawn, 08:54? no — 07:54:19 UTC, console open (input paused): **`fps=60.0 process=16.68 ms physics=0.94 ms draw_calls=358 objects=755`**. This is one sample in one place; no moving-walk sample and no other land sampled, so no claim of constant frame rate anywhere else. No constant or repeatable spike seen in any capture.

### Sound
Captions and the narration log only. Nothing claimed by ear. The narration log is the only voice evidence. Note: the narration log is written in 8 KB blocks; it flushes on exit. That buffering is not counted as a defect.

### Pink / full-screen colour flash
No pink or full-screen colour flash seen in any capture. The pink sky in the Glade is the constant dusk palette. The one full-frame flat teal frame (`083336`) was the camera inside geometry (D18), not a colour flash.

## 4. Defects in this piece

| id | class | severity | what | repeats |
| --- | --- | --- | --- | --- |
| D15 | game text | MEDIUM (fix text) | Star Seed spot with Leafwhisk out: caption **"The Star Seed needs the Starbolt. Press F to switch."**; the switch key is **Q**. Caption contradicts the pill above it (`Q  Stow the Leafwhisk  •  then Click: plant the Star Seed`). | 2/2 swings |
| D16 | game UI | MEDIUM | Opening-choice/key prompt never shows in the opening arc: `✦ Wear the hat` / `✦ Share the shade` in the Glade (posts' labels only) and `✦ Turn the key of starlight` at the Star Tree (stage 3). `meadow.gd` `_update_prompt()` `_opening_arc()` branch bypasses `regional_ending.prompt` / `star_finale.prompt`. | every approach, 2 places |
| D17 | game (unproven) | LOW / observation | Pattern Board preview (`Hear the pattern here` + `E`/click on the plates): no visible plate-light change. Not confirmed by sound. Might be working; unproven. | 4 aimed zaps + 1 click |
| D20 | game prompt | LOW/MEDIUM | Cove chest prompt `✦ Place the shell` does not say the Leafwhisk must be stowed; with the whisk out `E` does nothing at the chest. | 3 presses at the chest |
| D18 | game camera | LOW | Chase camera clips inside a rock/bolt wall in Lantern Hollow → full-frame flat teal until stepping back. | once |

Not counted as defects: cursor-edge mouse-look drift and the steep pitch (my toolcraft).

## 5. Old open checks (D8, D9, whisk answer)
- **D8** (wrong prompt while a letter is carried): **not checked** — the route did not re-enter Furtherleaf Grove and the save already had all three letters placed.
- **D9** (foliage hiding the Sun Arch from the south): **not checked** — Grove not visited.
- **Whisk answer at the Star Seed spot**: **checked** — the whisk swing gives the caption in D15, not silence. The text is wrong (F instead of Q).

## 6. Proven / not proven
- Proven by hand on the scratch copy: Glade complete; Peaks complete; Cove complete; Star Tree finale (`ended=true`, tree awake, lines in the log); Lantern Hollow welcome lantern + 3 bells; cards and captions as quoted; D15, D16, D20 seen; one FPS sample 60.0.
- Not proven: closing card / celebration book / closing voice line (not reached); Lantern pattern station solve; wish lantern; Pattern Board preview; water rule in Peaks, Cove and Hollow; D8; D9; frame rate anywhere else or while walking; the 527 open items that needed the Grove.
- Not touched: game code, art, build, export, perf numbers, suite.

## 7. What I would do next
1. Fix D15 (text "Press F" → "Press Q") and D16 (let the opening-arc prompt branch also ask `regional_ending.prompt` and `star_finale.prompt`), and D20 (add the `Q  Stow the Leafwhisk  •  then Click:` line to the chest prompt).
2. Continue the walk from the Lantern Hollow save: solve the lantern pattern (step moon → star → moth on the three glyph stones), then the wish lantern, the celebration book and the closing lines.
