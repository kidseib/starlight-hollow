# Piece 533 — fix the lantern-pattern stone names (D21) and the covered word cards (D22), then look at the three prompt fixes by hand

Date: 22 December 2026. Branch `godot-development`, start HEAD `23c3eb5` (pulled, tree clean). Code commit `ce08d59f05de9ba61e238e301f72d5df39ee21a1`.
Source + guard + docs + stills. No build, no export, no scene, no art, no perf number, no bar, no suite list change. The fixes are in source only; the next piece exports them in 11.89.

## 1. Result

| id | what | fixed? | new text / screen |
| --- | --- | --- | --- |
| D21 | lantern-pattern stones disagree with the prompt and hint | **fixed — the labels were wrong, not the art** | prompt (unchanged) `The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order.`; hint (unchanged) `Moon first, then star, then moth. Watch the lanterns with me.`; the three stones now show the word `moon`, the gold **star** card, the word `moth`; the pattern card above the station shows moon, ★, moth in that order |
| D22 | stone word cards show `mo  n`, `m…th`, `m  ss` | **fixed** | each step-stone word card sits fully in front of its stone (`picture z 0.100` against the stone bulge `0.0756`, clear by `0.0244 m`) |

Guard `godot/tools/qa/qa_533_stone_names.gd`: **44 checks, 0 failures, 18 s, exit 0**. Full suite on `ce08d59`: **SUITE PASSED, entries=98, pass-lines=4624, fail-lines=0, exit=0**; clean-tree rerun on `4d660db`: **SUITE PASSED, entries=98, pass-lines=4624, fail-lines=0, exit=0, tree=clean** (§5).

## 2. D21 — what was wrong and on which side

**The labels were wrong. The art is honest.**

- The glyph sheets are 3 pages of 192 px tiles, 64 per page (`adventure_content.gd`: page = glyph / 64, cell = glyph % 64). Crops of the tiles read: **glyph 168 = the word "moon"** (page 2, cell 40), **glyph 169 = the word "moth"** (page 2, cell 41), **glyph 35 = the word "moss"** (page 0, cell 35), glyph 36 = "milk", glyph 37 = "mud". There is **no "star" word card** on the three sheets; the star is the picture card **glyph 70** (a gold star on a cream disc).
- Every other entry that uses these glyphs pairs them with the right word: `hollow-moon-word` (moon 168, moth 169, moss 35), `hollow-moth-word` (moth 169, moon 168, moss 35), `hollow-moon` (moon 168, moth 169, moss 35), `grove-bramble` (moss 35, milk 36, mud 37). Peaks and the shape stations use **glyph 70** for the key `star` (`peaks-lift`, `PuzzleVariety.SHAPE_GLYPHS["star"] = 70`).
- Only `hollow-lantern-pattern` called glyph 169 "star" and glyph 35 "moth" (`choices`: moon/168, star/169, moth/35; `pattern`: [168, 169, 35]). That is why the stones read moon, moth, moss and the pattern card above the table read "moon moth moss". The prompt and hint texts (and their voice clips `hollow-prompt-lanterns` / `hollow-hint-lanterns`) say "moon, star, moth" and were right.

**Change (content/data only, no art edit): `godot/world/adventure/content.json`, `hollow-lantern-pattern`:**

| field | old | new |
| --- | --- | --- |
| `choices.star.glyph` | 169 (moth word card) | **70** (star picture card) |
| `choices.moth.glyph` | 35 (moss word card) | **169** (moth word card) |
| `choices.moon.glyph` | 168 | 168 (unchanged) |
| `pattern` | [168, 169, 35] | **[168, 70, 169]** |
| `answers` | `["moon", "star", "moth"]` | unchanged |
| `prompt`, `hint` | "moon, star, moth" / "Moon first, then star, then moth" | unchanged |

The solution order is unchanged (**moon → star → moth**), the keys are unchanged, and the step that solves it is still the same key order. The three stones now show: the word **moon**, the **star** card, the word **moth**. The smallest change that makes the screen honest; no glyph art was edited.

## 3. D22 — the covered word cards

- **Cause (measured in the guard):** each step stone is a card pivot (`card` at pad + 1.10 m) carrying a stone orb (`Scenery.orb(card, 0.42, …)`, `scale.z = 0.18`) and the glyph picture at local `z = 0.07`. The orb's centre bulges to `0.42 × 0.18 = 0.0756 m`, which is **in front of** the picture at `0.07 m`, so the middle letters sat inside the stone; only the left and right ends of the word showed ("mo  n", "m…th", "m  ss"). The post was not the cause (its top ends below the card).
- **Change: `godot/world/adventure/lesson_station.gd`, `_build_step_stones()`:** the picture offset `Vector3(0, 0, 0.07)` → **`Vector3(0, 0, 0.10)`**. Nothing else moved: the pads (`at`), the stone, the post and the halo are unchanged, so the stones are not moved.
- **Measured after the change (guard, three cards):** `orb_radius=0.420 orb_scale_z=0.180 bulge=0.0756 picture_z=0.100 clear_by=0.0244` for each card; the picture is centred (`x 0.000, y 0.000`), so the whole word is in front of the stone from any yaw.

## 4. Guard `godot/tools/qa/qa_533_stone_names.gd` (+ `.uid`)

Run: `godot/tools/qa/windows/qa.ps1 -Out build/qa/533/guard -Scenario tools/qa/qa_533_stone_names.gd` (headless, as 523/526/529 guards; not added to the 98-entry suite list). Log: `godot/build/qa/533/guard/qa_533_stone_names.log`. Fixture: the 525 Falls save; the probe travels to Lantern Hollow to inspect the built station.

**Result: 44 checks, 0 failures, 18 s, exit 0.**

- **Catalogue scan:** `G533 SCAN word_choices=14 answers=108 pattern_glyphs=17 sequences=2 mismatches=0`.
  - Every choice that uses a word-card glyph (35, 36, 37, 168, 169) must be keyed by the word the card shows — 14 word-card choices across all zones, none mismatched. (A key like `moon` on a Peaks shape lesson uses the crescent picture card, so the glyph leads the rule.)
  - Every answer key (108) must exist among its station's choices.
  - For every station whose pattern glyphs are all in its choices and whose pattern length equals its answers (2 rows: `hollow-bell-sequence` and `hollow-lantern-pattern`), the pattern reads as the answers in order.
- **Lantern pattern (explicit):** prompt is `The lanterns wake in a pattern: moon, star, moth. Step the three stones in that order.`; hint is `Moon first, then star, then moth. Watch the lanterns with me.`; answers are `["moon", "star", "moth"]`; choices moon 168, star 70 (a star picture card, not a word card), moth 169; `pattern` is `[168, 70, 169]` and reads `["moon", "star", "moth"]`.
- **Built station in Hollow (live):** three step pads; three cards; each card has a stone orb and a picture; `picture z 0.100 > bulge 0.0756 + 0.01` on all three; the three glyphs on the stones are 168, 70 and 169, one each; the `PatternCard` shows the same three glyphs in order (moon, star, moth).

**Before-fix check (by the same rules, read from the 532 log):** with the old content the scan's word-card rule flags `hollow-lantern-pattern` twice (choice `star` shows glyph 169 = "moth"; choice `moth` shows glyph 35 = "moss") and the explicit pattern check reads `[168, 169, 35]` as `[moon, moth, moss]` ≠ answers. The guard was not run on the old tree (the first working run was after the fix); this is why the rules were written against the measured glyph sheet.

## 5. Full suite on `ce08d59f05de9ba61e238e301f72d5df39ee21a1`

Command: `godot/tools/qa/windows/qa.ps1 -Out build/qa/533-suite` (all 98 entries, not `-Fast`), started 12:29 UTC, finished 13:06:58 UTC. Logs `godot/build/qa/533-suite/`, summary `godot/build/qa/533-suite/suite-summary.txt`:

```
suite run 2026-12-22 13:06:58 UTC
commit=ce08d59f05de9ba61e238e301f72d5df39ee21a1
tree=dirty
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**The `tree=dirty` field is this piece's own stills folder.** The run started on the clean tree at `ce08d59` (nothing changed in the tracked files while it ran; `git diff` at the end showed no tracked file changed). The untracked folder `docs/qa/533/` (the nine stills of §6) was written while the suite was running, and `qa.ps1` reads `tree` from `git status --porcelain` at the end, which counts untracked files.

**Clean-tree rerun** (`godot/tools/qa/windows/qa.ps1 -Out build/qa/533-suite-clean`, started 13:10:20 UTC on the committed tree, finished 13:40:51 UTC; `4d660db` is the docs/stills/handoff commit, `git diff ce08d59..4d660db` = docs, stills, `HANDOFF.md`, `MISSION_STATE.md` only, no code):

```
suite run 2026-12-22 13:40:51 UTC
commit=4d660db9de242cd7deab10e14cf77309099de0b2
tree=clean
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Summary `godot/build/qa/533-suite-clean/suite-summary.txt`, 98 logs.

## 6. The four on-screen checks (by hand)

Build: scratch copy of Desktop `StarlightHollow-11.88-2026-12-22` at `%TEMP%\sh533-walk`; EXE SHA-256 `82a6762d3bd6672db47a9bafbf55a2a1892a3820986e5ff2732836b12b91c4af` (equal to the stamp); `BUILD.txt` `godot-alpha.11.88`. Window `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`; real input through `mouselook.ps1` (plus `build/qa/533/work/type.ps1` / `shot.ps1` / `close.ps1`). Stills are 1200x690 screen captures in `docs/qa/533/stills/`; captures and helpers in gitignored `build/qa/533/`.

Save: dev profile in the scratch copy, from the 532 dev saves (`%TEMP%\sh532-walk\data\saves\dev`). Base for checks 2–4: the 532 pre-reset save (revision 159, `ended:true`, stars 5/5), copied to slot 0 and set to revision 200. The 532 post-reset save (stars 4/5 after `questreset cove-treasure-dive`) was used for check 1 only.

| # | Check | Answer | What I saw (stills in `docs/qa/533/stills/`) |
| --- | --- | --- | --- |
| 1 | Cove chest prompt `Click  place the shell at the Tidewreck Chest` in both states | **YES** | `01-cove-chest-whisk-out.png`: chip `Leafwhisk • Basket 0`, card `Carry the shell to the Tidewreck Chest`, prompt pill **`Click  place the shell at the Tidewreck Chest`**. `02-cove-chest-whisk-stowed.png`: Leafwhisk stowed (Starbolt in hand), same pill **`Click  place the shell at the Tidewreck Chest`**. Path: launched into Cove in the 532 reset state (`Find the tidewreck shells • 0/3`, mounds back), walked to the mound at (-4,21), `Q`, held `E` 3.2 s → shell uncovered (`Carry the shell to the Tidewreck Chest`), walked to the chest at (0,18). After `Q` a Starbolt caption covered the pill for about 5 s, then the pill showed (still 02). |
| 2 | Glade choice prompts `✦  Wear the hat` / `✦  Share the shade` show | **YES** | `03-glade-prompt-wear-the-hat.png`: at the left post the pill reads **`✦  Wear the hat`** (card `STORYSONG GLADE / Explore Storysong Glade / Pages 3/3`, post label visible). `04-glade-prompt-share-the-shade.png`: at the right post the pill reads **`✦  Share the shade`** (post label visible). State: the scratch save had the `words-ending-hat` gate removed so the choice is pending; the opening arc is still on. The Glade story was not replayed. |
| 3 | The Star Seed prompt says `Press Q to switch` | **YES** | `05-starseed-prompt-whisk-out.png`: Leafwhisk out at the plant spot, prompt **`Q  Stow the Leafwhisk  •  then Click: plant the Star Seed`**. `06-starseed-caption-press-Q-to-switch.png`: one `E` swing gives the caption **`The Star Seed needs the Starbolt. Press Q to switch.`**; the Seed stays unplanted. State: `star-planted` removed from the scratch save (card `Plant the Star Seed at the Star Tree / Star Seed 1/1`); stood 1.28 m from the plant spot at (0, 9.6), facing it (`status`: pos (0.000, -0.627, 10.883), yaw 0.0). |
| 4 | Hollow celebration book with the Leafwhisk out: `E` does nothing | **YES — confirmed by hand; not fixed (see below)** | `07-hollow-book-whisk-out-prompt.png`: Leafwhisk out (chip `Leafwhisk • Basket 0`), reticle on the celebration book, pill **`✦  Read the celebration book`**. `08-hollow-book-whisk-out-E-nothing.png`: one `E` with the Leafwhisk out — **nothing**: no card, no caption, the pill is unchanged. `09-hollow-book-stowed-E-card.png`: `Q` (stow), `E` → the closing card `★  The Wishing Lights / Thank you for bringing the light home. / … / [ Keep exploring ]` opens. |

Notes on the walk:

- Dev console (`F10`) used on the scratch copy only: `status` reads, and one `teleport hollow` on a first Hollow try. That first try used the 532 post-reset save (stars 4/5): the save loader recomputes `ended` as `ended and stars.size() == 5` (`adventure_save.gd` line 182), so the Hollow showed the card `Explore by moonlight` and the book was hidden. The successful Hollow try (stills 07–09) used the 5/5-star save; the child walked from the Hollow spawn (0,31) to the book at (-3.9, 8.4) by hand.
- A full suite ran on the same desktop between 12:29 and 13:07 (its windowed entries opened their own test windows and took the foreground once). The game was closed while windowed suite tests ran; after any popup the game window was focused again before input. The 11.88 window paused once on focus loss during the first Hollow try (the walk was not in progress).
- Stills are screen captures, not the engine's own grabber; the pill text in each still is the prompt text read on screen.

**Check 4 decision — next piece.** The silent block is not in the prompt code this piece touches (`content.json` stone names, `lesson_station.gd` word-card offset). It is the 529 §5 class: `wishing_lights.gd` `_build_book()` makes `page_post` a `ZapTarget` without the `whisk` meta, and `explorer.gd` only zaps a `ZapTarget` that has the `whisk` meta when the Leafwhisk is out (`if current_target and current_target.has_meta("whisk")`). By code reading the same applies to the welcome lantern, the wish lantern and the "wish is waiting" prompt in the same file. Next piece options: `page_post.set_meta("whisk", true)` for the book (the Leafwhisk then opens it, as the Cove chest takes the whisk), or a `Q  Stow the Leafwhisk  •  then Click: …` prompt line for all the 529 §5 targets. Left unfixed here, as the brief asks.

## 7. What changed

- `godot/world/adventure/content.json` — `hollow-lantern-pattern`: `pattern` [168, 70, 169]; `choices` star → glyph 70, moth → glyph 169. (Answers, keys and prompt/hint texts unchanged.)
- `godot/world/adventure/lesson_station.gd` — `_build_step_stones()`: the card picture offset `z 0.07 → 0.10` (with a comment naming D22 and the 0.0756 bulge).
- `godot/tools/qa/qa_533_stone_names.gd` + `.uid` — new guard probe.
- `docs/qa/533-d21-stone-names.md`, `docs/qa/533/stills/01…09` — this record and the nine stills.

Not touched: answers, choice keys, solution order, stone pads/positions, art files, voice clips, prompt/hint texts, other stations, scenes, build, export, perf numbers, bars, ceilings, the 98-entry suite list, D17/D18 notes, D8/D9 notes.

## 8. Not proven

- **The D21 and D22 fixes are not in the Desktop `godot-alpha.11.88` build.** They are proven by the headless guard on source only. No human has looked at the new stone cards or the star card on screen; the next piece (11.89) exports them and a look by eye is still to do.
- The star on the lantern-pattern stones is the picture card (glyph 70), not a word card: the glyph sheets have no "star" word. The prompt and hint call it "star"; if the owner wants a written word card for "star", that is a new art asset, not part of this fix.
- The 7-inch screen readability was not measured on a 7-inch screen. The only size check is the 1200x690 window; the card size and position are unchanged — only the hidden middle letters are now in front of the stone.
- Nothing by ear (Dummy audio driver); captions and prompt pills only.
- Checks 2 and 3 used a scratch save with one flag removed (`words-ending-hat`, `star-planted`) instead of replaying the Glade story and the Seed pickup; check 1 used the 532 reset state and normal walking; check 4 walked from the spawn to the book.
- Not checked: the other 529 §5 silent-block places (Falls wheel/paddles, Glade posts, Cove lens, Star Tree key, sluice, Hollow welcome/wish lanterns, lesson signs, sun clock, sky writer, toys); D18; water in Peaks/Hollow.
- The first suite summary's `tree=dirty` field (see §5); the tracked tree was at `ce08d59` with no change during the run. The clean-tree rerun on `4d660db` is the clean-tree proof.
