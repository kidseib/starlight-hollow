# Piece 535 — hand walk and hand click of `godot-alpha.11.89`

Date: 22 December 2026. Branch `godot-development`, start HEAD `979c3b7` (pulled, tree clean). Walk window 15:20 → 16:16 UTC, target 16:35, hard stop 16:55.
Docs + stills only. No game code, art, scene, build, export or perf number edited. Defects are written down, not fixed.

## 1. Result

| # | Check (Leafwhisk out, stowed where noted) | Result | Stills |
| --- | --- | --- | --- |
| 1 | Falls counting wheel, three paddles, sluice | **NOT COMPLETED** — no failure seen, no whisk click completed | `28` |
| 2 | Glade posts, "Replay the story", Cove lens | **PASS** (whisk out) | `06`–`09` |
| 3 | Page Puff cards and the retell step | **PASS** | `03`–`05` |
| 4 | Star Tree key | **PASS** | `20`, `21` |
| 5 | Hollow wish lanterns and the celebration book | **PASS** — the 11.88 silent block opens the book now | `10`–`13` |
| 6 | Meadow sun clock and Star key | **PASS** (clock: round started and hold accepted; key: turned) | `18`–`21` |
| 7 | Peaks board and sky writer hold | **PASS** (preview and hold with whisk out; letter not traced to the end) | `22`–`27` |
| 8 | Lantern-pattern station from the front, all three stones readable | **FAIL — D23** | `14`–`17` |
| 9 | Prompt text looks right; Leafwhisk pickup feels normal | **PASS with notes** | all |

**8 checks passed, 1 failed (check 8, new defect D23), 1 not completed (check 1).**

## 2. Build, saves and tools

- Build: scratch copy of Desktop `StarlightHollow-11.89-2026-12-22` in `%TEMP%\sh535-walk` (Desktop folder not changed). EXE SHA-256 `28e09bb2dde3f476e9718d76d5ff98f0303019ff5c5d41b7167011fef6ef928e`, equal to the stamp in `docs/qa/534-whisk-clicks.md`; `BUILD.txt` `godot-alpha.11.89`. Window `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`.
- Saves: dev profile in the scratch copy (`data/developer.enabled`). Six scratch fixtures written by `build/qa/535/work/fixtures.js` from the 528 and 532 dev saves (`%TEMP%\sh528-walk`, `%TEMP%\sh532-walk`). Only save edits made, on the scratch copy: zone set; for words the gate `words-ending-hat` removed and `story_pages`/`pages` cleared (Page Puff cards up, choice pending); for cove the gate `cove-beacon-lit` removed; for meadow `ended:false` (Star Tree key armed, 5/5 stars); for peaks `solved:[]`; for hollow `solved:["hollow-lantern-pattern"]` (wish lantern active); for falls quest `falls-wheel-repair`, paddles, `falls-mill-sluice`, `wick-honey`, `story-falls-complete` removed. A fresh no-save launch was used for the Meadow opening.
- Input: `godot/tools/qa/windows/mouselook.ps1` (keys, relative mouse move, click). Dev console F10 (`report` only, which prints zone, position, yaw/pitch, `fps=` and the narration list) on the scratch copy. No progress command was typed; all progress below is by hand.

## 3. The nine checks

### Check 1 — Falls wheel, paddles, sluice: NOT COMPLETED
- Fixture `falls`: zone Falls, card `The Counting Falls • Tallybrook Falls / Find paddle 1 • 0/3 fitted`, hearts 4/5, ✦101.
- Walked to paddle 1 at (-9, 24), `Q` (Leafwhisk out, chip `Leafwhisk • Basket 0`), pill **`✦  Pick up paddle 1`** (still `28`, also `161154-falls-paddle1-e.jpg` in `build/qa/535/work/`).
- The paddle sits on the cream-tower dish well above the walk-up. Aiming at it from the tower base did not reach it in two tries (E swung at sky/tower); the run stopped at 16:13 UTC for the clock. **No paddle was picked up, no paddle fitted, the wheel and the sluice were not reached, with the whisk out or stowed.** The 534 guard proved all five live in a headless probe; this is not a hand result.

### Check 2 — Glade posts, Replay the story, Cove lens: PASS (whisk out)
- Glade (`words` fixture, choice pending, whisk out): at the left post the pill read **`✦  Wear the hat`** (`06`). One `E` whisk click chose it: log `chapter93-story-hat` "The dog wore the hat. It slipped over his ears! His fri…" (664 939 ms), the post label changed to `Replay the story` and the Starberry appeared (`07`; the pill at that instant showed the Starberry prompt because the berry is nearer, the post label reads `Replay the story`). A second `E` whisk click on the post replayed the line: `chapter93-story-hat` again (699 293 ms). Save gate `words-ending-hat` written by the game.
- Right post (`Share the shade`): prompt not re-seen by hand in this piece (same target class, 534 guard).
- Cove lens (`cove` fixture, `cove-beacon-lit` removed, whisk out): card `Turn the golden lighthouse lens`, pill read at the post (`08`); one `E` whisk click turned it: `chapter93-cove-lit` "The lighthouse is shining again! Follow the little shore…" (133 556 ms), gate `cove-beacon-lit` saved (`09`).
- Stowed clicks at these three places were not re-clicked in this piece (they worked in 528/529/533 and in the 534 guard).

### Check 3 — Page Puff cards and retell step: PASS
- Glade Page Puff stand, whisk out: both cards up (`03`, `MOSSY` / `STARRY`). One `E` whisk click on the Starry card chose it: log `story-page-starry` "A daring ending! The kite gets the moon. Obviously." (272 665 ms), save `story_pages` gained `grove-story-starry` (`04`).
- The open page's retell target answered the whisk: a second `E` whisk click gave `story-page-starry` again (295 447 ms) with the caption on screen (`05`).

### Check 4 — Star Tree key: PASS
- `meadow` fixture (`ended:false`, 5/5 stars). Walked to the Star Tree; Honey's confession played (log `honey-this-is-the-star-tree-i-have-bee…`, `…i-kept-one-key-s-worth-of-light…`, `…you-put-the-stars-back…`). Pill **`✦  Turn the key of starlight`** with the Leafwhisk out (`20`).
- One `E` whisk click turned the key: `event-key-turn` "The key turns in the air. It has been waiting for someone small enough to notice it." (466 906 ms), then `chapter94-invite` (477 102 ms) (`21`).

### Check 5 — Hollow wish lanterns and the celebration book: PASS (the 11.88 silent block)
- `hollow5` fixture (5/5 stars, `ended`, bells + welcome lit, lantern pattern solved, wish not made). Card `The Wishing Lights • Lantern Hollow / Send your wish to the moon`. With the Leafwhisk out the moon lantern gave the pill **`✦  Send your wish to the moon`** (`10`). One `E` whisk click sent the wish: `chapter94-ending` "Your wish is shining! You helped the whole Hollow find its…" (77 102 ms), gate `hollow-wishing-light` saved, wish celebration ran (`11`).
- At the celebration book with the Leafwhisk still out the pill read **`✦  Read the celebration book`** (`12`). One `E` whisk click **opened the closing card** `★  The Wishing Lights / Thank you for bringing the light home. / … / [ Keep exploring ]` (`13`). This is the place that did nothing in 11.88 (532 stills 16, 17) — fixed by hand.
- The welcome lantern and the "wish is waiting for the lantern pattern" state were not clicked in this piece; the welcome lantern was already lit in the fixture.

### Check 6 — Meadow sun clock and Star key: PASS
- Sun Clock (-26, 32), whisk out: E held 2.5 s on the dial's handle started the clock round: `puzzle-instruction-5feddfa0` then `puzzle-round-5a24fd2e` "Sunrise. The sun is low and the world is waking up. Turn…" (112 258 ms) — the hold was taken with the whisk out (`18`, `19`). The shadow was not swept to a full solve.
- Star Tree key: see check 4 (`20`, `21`).

### Check 7 — Peaks board and sky writer hold: PASS
- Pattern Board (`peaks` fixture, board solved): pill `✦  Listen to the stones` with the Leafwhisk out (`22`). One `E` whisk click played the preview: captured at 182 ms sun plate gold, 460 ms star gold, 712 ms leaf gold, then all lit again (`23`–`25`). Same visible preview as 532's stowed result.
- Sky Writer (-20, -10), whisk out: with the reticle on the pink panel, `E` held 4.2 s grabbed the writer: `puzzle-instruction-3146f3b1` "This is the Sky Writer. Watch the star draw a capital L…" (304 207 ms) and the round line `puzzle-round-1aeb2a89` "Your turn. Start at the star at the top. Straight down…" (328 450 ms). The view was turned 224 px with the mouse while `E` stayed down (`27`); the turn applied and the round stayed up — the writing did not drop when moving with the whisk out. The full L/T trace was not completed.

### Check 8 — Lantern-pattern station from the front: FAIL (D23)
- Walked to the station at (-28, 8) from the front (booth/stone fan side) and around the fan, first and third person, whisk out and stowed, 1200x690:
  - The pattern card above the booth reads **`moon` ★ `moth`** — fully readable (`14`, `15`).
  - The middle stone's gold star card is readable (a small crop of one view has the booth post across its rim).
  - **The two word-card stones still lose letters.** Seen by hand: `moth` shows as `…th` / `oth`; `moon` shows as `mo…n` / `mo…`; the flat word card sits behind the dark stone orb at the middle of the word (`16`, `17` are crops of `14` and `15`; `build/qa/535/work/front7-crop.png` shows `oth` at 7.6 m, `fan2-crop.png` is the 4 m close view).
- No position found where all three stones read fully at 1200x690 without something over the letters. **D23** below.
- The 534 probe still (`docs/534/stills/534-lantern-stones.png`) reported "edge-on stone orbs partly cross the two word stones' cards" from its side spot; by hand the words are also cut from the front.

### Check 9 — Prompt text and Leafwhisk feel: PASS with notes
- Prompts read as designed with the whisk out: `✦  Pick up paddle 1`, `✦  Wear the hat`, `Replay the story` (label), `✦  Turn the golden lighthouse lens`, `✦  Send your wish to the moon`, `✦  Read the celebration book`, `✦  Turn the key of starlight`, `✦  Listen to the stones`. No wrong key letter or stale prompt text seen. The stowed `Click  place the shell at the Tidewreck Chest` text was not re-seen in this piece.
- Leafwhisk: `Q` put it out and stowed it each time with no delay; the chip `Leafwhisk • Basket 0` and the pill followed; the swing worked on cards, posts, the key, lantern, book, board and sky writer; movement and look kept working while it was out and during a held `E`; no stuck wheel, prompt or console. First person: the whisk/hand model fills the lower-right corner (same as earlier builds) and hid the right-hand stone in the close station views. Not compared side by side with 11.88 for "feel".

## 4. Quick walk for breakage

- Fresh no-save launch: title → Play → Sunbeam Meadow opening load-in card `SUNBEAM MEADOW / Free Mossy Puff from the sleepy vines / ☀ 0 of 3 sunbeams lit`, arrival caption "The first lantern is dark. Its wick hides in the Grove storybook.", `Q` → Leafwhisk out, chip, ring and hint `WASD Move • Mouse Look • Q: Leafwhisk tickles vines`, walked 4.8 m (`00`–`02`). Not walked further than the opening steps.
- The five later zones (Falls, Words, Cove, Peaks, Meadow, Hollow) each loaded through the normal Play path and were walked, looked at, switched tools and clicked in the checks above. No crash, hang, lost save or stuck input seen. A full Meadow → Grove → Falls → Words → Peaks → Cove playthrough was **not** done; the Grove story, the letter rescues, the Cove shells/chest and the Falls paddle run were not re-walked.
- A background shell session was left off after each check; game closed 16:16 UTC.

## 5. New defect

| id | class | severity | what | repeats |
| --- | --- | --- | --- | --- |
| D23 | game readability (art/geometry) — **D22's fix does not show on screen** | MEDIUM/HIGH for a reading child | In 11.89 the two word cards on the lantern-pattern stones still lose their middle letters behind the dark stone orb: `moth` reads `th`/`oth`, `moon` reads `mo…n`/`mo…` (stills `14`–`17`). 533 moved the picture from z 0.07 to 0.10 against a measured orb bulge of 0.0756 m and the 11.89 guard passed, but the built game still hides the letters; the gold star card (a filled picture) reads fine. Cause not diagnosed here (not fixed). | every visit, both word stones, from the front and the side |

No other new defect. Not a defect: the first attempts on the Peaks board and the Puzzle fell on the reticle being slightly off the target (hand aim, the same class as 532's D17 miss).

## 6. Frame rate seen

Report `fps=` from the dev `report` command (windowed D3D12 1200x690, (0,0)):

| Zone / state | fps | process ms | draw calls | objects |
| --- | --- | --- | --- | --- |
| Words, at Page Puff stand | 60.0 | 16.87 | 110 | 429 |
| Hollow, at the celebration book (wish made) | 60.0 | 16.71 | 208 | 523 |
| Hollow, closing card open | 60.0 | 16.56 | 302 | 876 |
| Peaks, at the Pattern Board | 60.0 | 16.62 | 206 | 459 |
| Meadow, fresh opening load-in | 60.0 | 16.67 | 855 | 1245 |

No frame rate was measured on the 7-inch screen or on a low-power handheld.

## 7. Not proven

- No gamepad and no touch by eye (keyboard/mouse only).
- Nothing heard by ear: captions, the prompt pill and the narration report only.
- The 7-inch screen was not tested.
- Check 1 (Falls paddle/wheel/sluice with the Leafwhisk) not clicked by hand; headless guard only (534).
- Check 2 `Share the shade` post, the stowed clicks, and the 529/530 texts (Cove chest prompt, Glade opening-arc prompts, Star Seed `Press Q` caption) were not re-seen in this piece.
- The sun clock was not solved; the sky writer letter was not traced to the end; the Grove opening, Falls paddle run and Cove shell/chest run were not re-walked.
- D17 (pattern preview), D18 (camera clip) and the water rule were not retested; D23's cause was not diagnosed.

## 8. What I would do next

1. Fix **D23** with an on-screen check in the built game (not only a geometry probe): inspect the built step stone in 11.89 at the front view and find what still draws the orb over the word card; then prove the three words `moon`, ★, `moth` read fully in a 1200x690 still.
2. Finish check 1 by hand (Falls paddle pickup, wheel fit, sluice handle with the Leafwhisk out) with a save at the wheel and a plan for the dish height.
3. Re-check the pieces not re-seen here: `Share the shade`, stowed clicks, 529/530 texts, the rest of the game from the Meadow opening to the Cove.

## 9. Stills and state

- `docs/qa/535/stills/`: 29 PNGs, `00`–`28` (the 1200x690 screen captures; `16`, `17`, `23`–`25` are crops of the named capture). Work captures and helpers in gitignored `build/qa/535/work/`.
- Committed on `godot-development` with the record, stills, `HANDOFF.md` and `MISSION_STATE.md`; no code change.
