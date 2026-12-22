# Piece 532 — hand walk of `godot-alpha.11.88` from the Lantern Hollow save to the closing card

Date: 22 December 2026. Branch `godot-development`, start HEAD `72161ae` (pulled, tree clean). Walk window 11:19:46 → 12:19 UTC (game closed 12:18), hard stop 13:09.
Docs + stills only. No game code, art, scene, build, export or perf number edited. Defects are written down, not fixed.

## 1. Result

| Step | Done? | UTC | Notes |
| --- | --- | --- | --- |
| Load Lantern Hollow (save copy, dev profile) | yes | 11:20 | card `The Wishing Lights • Lantern Hollow / Wake the lantern pattern in the west clearing`, ✦116 |
| Solve the lantern pattern (west clearing) | **yes** | 11:46:28 | ~27 min; `solved:["hollow-lantern-pattern"]`; caption "You did it!" (`praise-47aa2927`); card → `Send your wish to the moon` |
| Make the wish at the wish lantern | **yes** | 11:48:00 | prompt `✦  Send your wish to the moon`; gate `hollow-wishing-light` |
| Read the celebration book → closing card | **yes** | 11:49:06 | prompt `✦  Read the celebration book`, `E`; still `14-CLOSING-CARD-wishing-lights.png` |
| Close the card (`[ Keep exploring ]`) | yes | 11:50:52 | card closed; back to play |
| D17 Pattern Board preview retest (Peaks) | **yes — preview works** | 12:01–12:02 | stills 21–26; D17 closed as not a defect |
| Water rule, Pebblecount Cove | checked | 12:04–12:07 | **no walking on water** — the child stops at the sand rim before the sea (stills 28, 29) |
| Cove chest prompt `Click  place the shell at the Tidewreck Chest` (529/530) | **not re-checked** | — | reset + reload done (still 30), the 3-shell run was stopped for time |
| D18 camera clip / flat teal | **not reproduced** | — | 0 frames in ~60 captures; pitch reached −72°; not a conclusive no |

**The closing card was reached.** Card text on screen: `★   The Wishing Lights` / `Thank you for bringing the light home.` / `5 Starberries · 8 discoveries · 0 return lanterns` / `Created by kidseib and the Starlight Hollow team` / `Godot Engine · Kokoro voice synthesis` / `See the download for full asset credits.` / `[ Keep exploring ]`.

## 2. Build, seal, save and setup

- Build: scratch copy of Desktop `StarlightHollow-11.88-2026-12-22` in `%TEMP%\sh532-walk`. EXE SHA-256 `82a6762d3bd6672db47a9bafbf55a2a1892a3820986e5ff2732836b12b91c4af`, equal to the stamp; `BUILD.txt` `godot-alpha.11.88`. Window 1200x690 at (0,0), d3d12.
- Save: copy of the 528 dev save (`%TEMP%\sh528-walk\data\saves\dev\*.json`) into `/tmp/sh532-walk/data/saves/dev/`; `developer.enabled` in the scratch `data/`. State: `zone=hollow`, `stars` 5/5, `ended:true`, `solved:[]`, gates incl. `hollow-welcome-light`, `hollow-bell-amber/violet/jade`, `story` incl. `story-*-complete`, `star-planted`.
- Dev console (F10 = key `79`, typing with `mouselook.ps1` keys) used only to read `status` / `audio` and for these toolcraft steps: **`teleport peaks`** (11:57, travel), **`teleport cove`** (12:02, travel), **`questreset cove-treasure-dive`** (12:09) + **`reload`** (12:13, back to the title screen → Play) to try the Cove chest prompt. No other dev command; all progress was walked by hand. The save's `quests` now holds no `cove-treasure-dive` and no cove shells in `quest_items` because of the reset on the scratch copy only.
- Note on toolcraft: `teleport` calls `game._travel(zone)`; F10 was ignored until a click into the game window; `-` in the console needs VK `BD` (the first `type` sent Insert instead — `120723`).

## 3. Steps and what was seen

### Lantern pattern station, Lantern Hollow (−28, 8) — 11:20–11:46
- Arrival caption `hollow-prompt-lanterns` (log): "The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order." Hint `hollow-hint-lanterns`: "Moon first, then star, then moth. Watch the lanterns with me."
- First approach: `puzzle-instruction-93bfde78` "A word is carved on the moonstone: mmm... ooo... nnn. Mo…" (log 122 s).
- **The three answer stones do not show "moon, star, moth".** They read **moon**, **moth** and **moss** (glyph ids 168 = moon, 169 = moth, 35 = moss; stills 05–07). There is no "star" card anywhere. Solved order by what the stones show: **moon → moth → moss** (keys `moon` → `star` → `moth` in `content.json`). Solved 11:46:28 → caption "You did it!", card → `Send your wish to the moon`.
- **D21 (new, game content, HIGH for a reading child):** the prompt and the hint say "moon, star, moth"; the stones say moon, moth, moss. A child who reads "star" looks for a star stone that does not exist. `content.json` `zones.hollow.stations` `hollow-lantern-pattern`: `prompt` `hollow-prompt-lanterns`, `hint` `hollow-hint-lanterns`, `pattern [168,169,35]`, `choices` moon/168, star/169, moth/35, `answers [moon,star,moth]`. Cost about 25 min in this walk (I trusted the words in the caption).
- **D22 (new, game readability, LOW/MEDIUM):** the word cards on the answer stones are partly hidden by the dark stone post: left reads "m  ss" (moss), middle "mo  n" (moon), right "m…th" (moth) — stills 05–07 (crops of `04-hollow-station-survey.png`).
- Note: the answer pads are remixed per visit (`lesson_station.gd` `setup()`: `PuzzleVariety.remix(...)` → `_shuffled` for `kind == "step"`), so the stone positions change; only the labels can be trusted.
- Observation (not counted as a defect — cause unverified): `hollow-hint-lanterns` never appears in the narration log for this session, though the station was stepped in the wrong order. By code (`lesson_station.gd` `_tick_step`) a wrong stone counts only when the child **stops** on a wrong stone (speed below 1.2 m/s); most passes here were on the move (and in an opening-diegetic state a picture cue is shown instead of the voiced hint). Not verified by stopping on a wrong stone.

### Wish lantern, Lantern Hollow (0, 8.7) — 11:47–11:48
- Prompt `✦  Send your wish to the moon` with the reticle on the purple dome; one `E` 11:48:00 → gate `hollow-wishing-light` in the save, caption `chapter94-ending.ogg` "Your wish is shining! You helped the whole Hollow find its light. Play the bells or explore the Hollow." (console `audio` still 33, log 1648.9 s). 20 s later `story-lantern.ogg` "A return lantern! Light it, and the hollow will remember your kindness." (log 1668.9 s). Card after the wish: `The Wishing Lights • Lantern Hollow / Play the bells or explore the Hollow` → then `Read the celebration book`. Still 11.
- The narration log also holds `chapter94-home` "The wishing lights are yours to visit anytime. Play the …" (log 2061.7 s).

### Celebration book (−3.9, 8.4) → closing card — 11:49:06
- Prompt `✦  Read the celebration book` (still 13), one `E` → closing card (still 14). **No narration cue was queued for the card** (log: nothing between `story-lantern` at 1668.9 s and `call-site-648cb2db` at 1853.6 s). Not counted as a defect: the card is read on screen.
- `[ Keep exploring ]` clicked at (600,470) 11:50:52 closed the card (still 15). The `return` key did not close the card (observation; the button is big and visible).
- **Silent whisk block at the book confirmed by hand (529 §5, Lantern Hollow list):** with the Leafwhisk out (`Q`, chip `Leafwhisk • Basket 0`) the pill still reads `✦  Read the celebration book`; `E` does nothing — no card, no caption (stills 16, 17). After `Q` (stowed) `E` opened the card. The prompt does not say the whisk must be stowed.

### D17 retest — Pattern Board, Pattern Peaks (0, 18) — 12:01–12:02
- Teleport to Peaks, walk to the board (reticle on the board face, prompt `✦  Listen to the stones`, stills 20–22; this save has `peaks-step-pattern` complete).
- Test script `build/qa/532/work/zaptest2.ps1` (SendInput `E`, 7 captures every ~140 ms). **The preview works** (stills 23–26, crops of the board plates, region X=430 Y=290 W=250 H=120 at 2×):
  - 156 ms: sun plate **gold**, star and leaf waiting;
  - 421 ms / 654 ms: star plate **gold**;
  - 887 ms: leaf plate **gold**;
  - 1353 ms / 1574 ms: all three plates back to the all-lit (green) complete state.
- So the plates turn gold in turn sun → star → leaf (~0.38 s each) and the all-lit state returns. **D17 (528) is closed — working; the 528 miss was the aim (toolcraft), not the game.**

### Water rule — Pebblecount Cove, 12:04–12:07
- From the Cove spawn, walked to the north-west rim. The child **stops at the sand edge** at (−34.43, 29.60) (radius 45.4 against the zone radius 58), about 2–3 m before the waterline; the sea is in view ahead (still 28). Two more `W` holds of 1500 ms did not move the child at all (status `st32`: position unchanged, still 29). **No walking on water seen.**
- Hollow: the teal patch near the moth-word clearing is walkable **ground** (stills 18, 19), not water; the Hollow's water bodies were not reached.
- Peaks water: **not tested**.

### Cove reset for the chest prompt — 12:09–12:17
- `questreset cove-treasure-dive` in the dev profile ("Reset quest cove-treasure-dive in the dev profile.", still 34) then console `reload` → title screen → Play → card `The Moonlit Tide • Pebblecount Cove / Find the tidewreck shells • 0/3`, hearts ♥♥♥♥♡, ✦112, the three cyan-ringed mounds back (still 30); `chapter93-cove-guide` "Use the Leafwhisk to uncover three shells. Bring them to the tidewreck chest." (log 3192 s). The chest sits at the lighthouse foot (0, 18). One fresh mound was whisked with the Leafwhisk (still 32). **The 3-shell run to the chest was not finished** (time), so the prompt wording was **not seen on screen**.

## 4. The 529 / 530 checks asked for

| # | Check | Answer | What I saw |
| --- | --- | --- | --- |
| 1a | Cove chest prompt `Click  place the shell at the Tidewreck Chest` in both states | **not re-checked** | save had the chest done; after a reset + reload the run was not finished. Not seen, not disproved. |
| 1b | Glade choice prompts `✦  Wear the hat` / `✦  Share the shade` show | **not re-checkable on this save** | the choice is already made (`words-ending-hat`); no Glade choice seen. Not disproved. |
| 1c | Star Seed caption `The Star Seed needs the Starbolt. Press Q to switch.` | **not re-checkable on this save** | seed already planted (`star-planted`); caption not seen. Not disproved. |
| 2 | D17 Pattern Board preview shows a visible plate change | **YES** | sun → star → leaf gold in turn at 156 / 421 / 887 ms, all lit again by 1353 ms (stills 23–26). Working. |
| 3 | D18 chase camera clip / flat teal | **not reproduced** | 0 flat-teal frames in ~60 captures; pitch −72° in Hollow; no wall press in this window. Not a conclusive no. |
| 4 | 529 §5 silent whisk blocks | **one spot confirmed by hand, rest by code reading only** | Hollow celebration book: pill shown, `E` with whisk out does nothing (stills 16, 17); stowed `E` works. Falls wheel/paddles, Glade posts, Cove lens, Star Tree key, sluice, welcome lantern, wish, "wish is waiting", lesson signs, sun clock, sky writer, toys: **not tested by hand in this window**. |
| 5 | Water rule in Peaks, Cove, Hollow | **Cove: no water walk (rim stops at the sand)** | Hollow: only walkable teal ground seen; Peaks: not tested. |

## 5. Defects in this piece

| id | class | severity | what | repeats |
| --- | --- | --- | --- | --- |
| D21 | game content (caption/hint vs. on-screen words) | **HIGH** for a reading child — blocks the puzzle | Lantern pattern prompt says "moon, **star**, moth" and the hint "Moon first, then **star**, then moth"; the three stones read **moon, moth, moss** and no star card exists. Correct order by label: moon → moth → moss (keys moon → star → moth). `content.json` `hollow-lantern-pattern` (`prompt`, `hint`, `choices`, `answers`). | every visit, 2 texts |
| D22 | game readability | LOW/MEDIUM | answer-stone word cards partly covered by the stone post: "mo  n" (moon), "m…th" (moth), "m  ss" (moss). | every visit, 3 stones |

Closed: D17 (528) — the Pattern Board preview works (section 3); the 528 miss was aim, not the game.

Observations not counted as defects: no voice cue for the celebration-book card; the `return` key does not close the card (the `[ Keep exploring ]` button does); `hollow-hint-lanterns` never in the log (wrong-step hint needs the child to stop on a wrong stone — not verified).

## 6. Proven / not proven

- Proven by hand on the scratch copy of the shipped 11.88 build: lantern pattern solved 11:46:28; wish made 11:48:00 (`hollow-wishing-light`); celebration book read 11:49:06 → **closing card** on screen; card closed with `[ Keep exploring ]`; D17 (preview sun→star→leaf gold, then all lit) works at the Peaks board; Cove rim stops the child before the sea; silent whisk block at the celebration book; a Cove quest reset + reload restores `0/3` with the mounds back.
- Not proven / not checked: Cove chest prompt wording in both states; Glade choice prompts and Star Seed caption on this save; D18; water in Peaks and Hollow water bodies; the other 529 §5 spots; frame rate; anything by ear (captions and the narration log only).
- Not touched: game code, art, scenes, build, export, perf numbers, suite.

## 7. What I would do next

1. Fix **D21**: make the lantern-pattern prompt, hint and answer keys agree with the glyph words the child sees. Either change the lesson text to "moon, moth, moss" (`hollow-prompt-lanterns`, `hollow-hint-lanterns` and the `puzzle-instruction-…` moonstone line) or change the cards to a real star glyph; and check the whole catalogue for the same key-versus-card mismatch class (other `step` stations with `choices`/`answers`/`pattern`).
2. Fix **D22**: lift or offset the word cards on the step stones so all letters show at the game camera.
3. Re-check by hand with a suitable save (or toolcraft): Cove chest prompt in both states (`questreset cove-treasure-dive` run), Glade choice prompts and the Star Seed `Press Q to switch` caption; then the remaining 529 §5 spots, the water rule in Peaks and Hollow water, and D18.
4. Consider whether the celebration-book card should carry a voice line, and whether the silent whisk block at the Hollow targets (welcome lantern, wish, celebration book, "wish is waiting") should get the `Q  Stow the Leafwhisk  •  then Click:` line or take the whisk like the chest does.
