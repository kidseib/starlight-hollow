# Piece 534 — the Leafwhisk click works at every 529 §5 place and the Hollow book; `godot-alpha.11.89` build

Date: 22 December 2026. Branch `godot-development`, start HEAD `780c3e9` (pulled, tree clean). Code commit `9c8341f`. Record, handoff and stills in later commits on the same branch.

## 1. Result

- **25 target sites in 13 files** now carry `set_meta("whisk", true)`, so a Leafwhisk click does the same work a stowed click does at every place from `docs/qa/529-fix-prompts.md` §5 and at the Hollow celebration book (533 check 4). One more line: the Peaks sky writer no longer drops the hold while the Leafwhisk is out.
- **No prompt text changed. No stow line added. No answer order changed. No art, scene, data or perf bar changed.** Stowed clicks behave exactly as before (the explorer's blaster swing zaps the same targets it always did).
- Guard `godot/tools/qa/qa_534_whisk_clicks.gd`: **59 checks, 0 failures, 52 s, exit 0**.
- Full suite on `9c8341f` (main repo, clean tree): see §4.
- `godot-alpha.11.89` build: see §5.

## 2. Step 1 — the fix

**The rule (unchanged, `godot/player/explorer.gd`):** on an `E` / click press with the Leafwhisk out, the whisk swings and zaps `current_target` **only if it has the `whisk` meta** (`if current_target and current_target.has_meta("whisk"): current_target.zap()`). A target without the meta did nothing and said nothing. The Tidewreck Chest has had the meta since alpha.7 (`island_quest.gd`, `kind == "treasure"`). The fix uses the same pattern everywhere.

**Targets fixed (what each did before → after):**

| Place (529 §5 / 533) | File and site | Leafwhisk click before | after |
| --- | --- | --- | --- |
| Falls counting wheel (carried paddle) | `island_quest.gd` `_build_target` (now `kind == "treasure" or kind == "wheel"`) | nothing | fits the paddle, same as a stowed click |
| Falls paddles ×3 (`✦  Pick up paddle %s`) | `island_quest.gd` `_build_item` (`kind == "wheel"`) | nothing | picks the paddle up (prompt unchanged) |
| Peaks pattern board (same class, not named) | `island_quest.gd` `_build_pattern_board` preview | nothing | plays the pattern |
| Glade choice posts `✦  Wear the hat` / `✦  Share the shade`, `✦  Replay the story`, Cove lens `✦  Turn the lighthouse lens` | `regional_ending.gd` choice target | nothing | chooses the ending / turns the lens |
| Page Puff choice cards ×2 and retell target (Glade) | `page_puff_story.gd` | nothing | chooses / retells |
| Star Tree key `✦  Turn the key of starlight` | `star_finale.gd` target | nothing | turns the key |
| Falls sluice `✦  Pull the sluice handle` | `falls_sluice.gd` target | nothing | pulls the handle (when the wheel is done) |
| Hollow `✦  Light the welcome lantern`, `✦  Send your wish to the moon` | `wishing_lights.gd` `_lantern` action targets | nothing | lights / sends the wish |
| Hollow `✦  Read the celebration book` (533 check 4) | `wishing_lights.gd` `page_post` | nothing (confirmed by hand in 533) | opens the closing card (`credits_requested`) |
| Lesson stations, all zones: `✦  Zap a sign`, `↻  Play again`, answer cards, loose stones | `lesson_station.gd` center target, choice targets, item targets | nothing | reads the sign / replays / picks the card or stone |
| Meadow shape station pads and sign | `shape_station.gd` `pad_nodes`, `signpost` | nothing | picks the shape / reads the sign |
| Meadow sun clock handle | `sun_clock.gd` handle | nothing | grabs the handle; the sweep works while the click is held |
| Peaks sky writer panel | `sky_writer.gd` target + `tick()` (dropped `or explorer.using_whisk`) | nothing | grabs the panel and writes while the click is held |
| Market jars ×4 and coins ×3 | `moon_market.gd` | nothing | picks the jar / adds the coin |
| Garden marks ×3 and arbor arch | `meadow_garden.gd` | nothing | gives a gift / offers a wish |
| Fun-pass pickups, pots, squeak puffs, bonk buddy | `fun_pass.gd` | nothing | collects / breaks / squeaks / bonks |

Notes:
- `quests.json` was not touched: the paddles have no `whisk` key (that flag is the blaster-rescue flag for letters and shells and would have changed their prompts), so the wheel items take the meta in `island_quest.gd` only.
- The Star Seed plant spot (`meadow.gd`) was not touched: it already answers a whisk swing with the D15 caption `The Star Seed needs the Starbolt. Press Q to switch.` and keeps its stow prompt, as designed.
- Meadow and zone lanterns (hold to light, `_hold_step`) are hold-only targets without `zapped`; a click does nothing there in either tool state, by design. Not changed.
- The prompt `✦  The wish is waiting for the lantern pattern` is the wish lantern while the pattern is not yet done; the lantern is inactive then with either tool. Not changed.

## 3. Guard `godot/tools/qa/qa_534_whisk_clicks.gd` (+ `.uid`)

Run: `godot/tools/qa/windows/qa.ps1 -Out build/qa/534/guard6 -Scenario tools/qa/qa_534_whisk_clicks.gd` (headless; not added to the 98-entry suite list, like the 523/526/529/533 guards). Log `godot/build/qa/534/guard6/qa_534_whisk_clicks.log`.

**Result: 59 checks, 0 failures, 52 s, exit 0.** Fixture: the 525 save shape (opening arc, Grove letters done) with the Falls wheel quest, its paddles and the sluice gate removed so the Falls targets are live; each later zone's state is written before travel (Glade story done with the choice pending; Cove shells done; all five stars + `ended` for the Hollow; the Star Tree key offered).

- **Built targets carry the `whisk` meta (missing = 0 in every row):** Falls wheel 1, paddles 3, sluice 1, Falls lessons 53; Glade posts 2, page puffs 3, Glade lessons 34; Cove chest 1 (the reference pattern), lens 1, Cove lessons 29; Peaks lessons 20, sky writer panel 1; Hollow lanterns 2, book 1, Hollow lessons 19; Meadow shape pads 3, garden 4, market 7, Meadow lessons 4; Star Tree key 1. (Lessons include the sign target, choice/card targets and loose-stone targets built in that zone.)
- **Live whisk clicks** (Leafwhisk out with `Q`, reticle on the target, `E` through the real input path): Falls paddle 1 picked up, fitted on the wheel, paddles 2 and 3 fitted, sluice opened (`is_open`, gate `falls-mill-sluice`); Glade hat post chosen (`words-ending-hat`, choice no longer pending); Cove lens turned (`cove-beacon-lit`); Peaks board preview played (`pattern_preview >= 0`); Peaks sky writer `holding=true` while the click is held with the whisk out; Hollow welcome lantern lit (`hollow-welcome-light`), wish sent (`hollow-wishing-light`), celebration book emitted `credits_requested`; Meadow sun clock `held=true` while held; Star Tree key turned (`stage` 3 → 4).
- **Whole-zone sweep (printed, not asserted):** `zone=falls targets=71 whisk=58 no_whisk=13`, `zone=words 98/85/13`, `zone=cove 45/31/14`, `zone=peaks 37/22/15`, `zone=hollow 34/22/12`, `zone=meadow 56/50/6`. The targets still without the meta are outside this piece's list: curios (3–4 per zone), friends (2–4), the island-hour hourglass, the zone lantern, island oddities, Wick's bench (`WickBenchTarget`), the Peaks character beat, and unnamed story/opening/keepsake targets (opening beams, Grove story star, island keepsake sign, story/letter pages that show their own stow line). They are the same class and are the next candidate list; not changed here.

## 4. Full suite on `9c8341f` (main repo, clean tree)

`qa.ps1 -Out build/qa/534-suite` (all 98 entries, not `-Fast`), started 13:59 UTC, logs `godot/build/qa/534-suite/`:

```
suite run 2026-12-22 14:30:22 UTC
commit=9c8341f69a98b27f5cc38a7d27bd4b1624928c11
tree=clean
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

## 5. Step 2 — `godot-alpha.11.89` build and Desktop delivery

BUILD_PLACEHOLDER

## 6. Still of the rebuilt lantern station

STILL_PLACEHOLDER

## 7. What changed since 11.88

- 533 (`ce08d59`): D21 lantern-pattern stones read `moon`, the gold star card, `moth` (`content.json` glyphs 168/70/169); D22 step-stone word cards sit in front of the stone bulge (`lesson_station.gd` picture z 0.10).
- 534 (`9c8341f`): a Leafwhisk click does the work at every 529 §5 place and the Hollow celebration book (25 target sites in 13 files; sky writer hold line).
- No other game change. `git diff --name-status 780c3e9..9c8341f`: 13 modified `.gd` files under `godot/world/`, plus the guard `godot/tools/qa/qa_534_whisk_clicks.gd` (+ `.uid`, tools, excluded from the pack). No packed `res://` file added, renamed or removed; `pack_allowlist.txt` stays 2,250 rows. No art, scene, data or perf bar changed. D17, D18, D8/D9 and water notes untouched.

## 8. What is proven and what is not proven

Proven (machine runs, 22 December 2026): the guard (59 checks, 0 failures); the full suite on `9c8341f`; 98 entries, 4,624 pass lines, 0 fail lines, `tree=clean` on `9c8341f`, and the stamped clone `79aab28` gate (see §5); BUILD_PROVEN_PLACEHOLDER.

Not proven: no pad or touch by eye (keyboard-driven probes only); nothing heard by ear (audio driver Dummy in every run); no new frame rate measurement; the 7-inch screen was not tested; no hand walk of 11.89 (the still of the lantern station is a probe capture, viewed as a file, not a walk); the remaining no-whisk targets listed in §3 were not changed or tested by click; no human has clicked the fixed places in the 11.89 build with a mouse by hand.

## 9. Commits and state

- Main repo `godot-development`, pushed: `9c8341f` (fix + guard), then the record / handoff commit (this file).
- Clone only (not pushed, deleted): `79aab28925913d3534d51e0da3b0f477b6022d3f` (stamp: `godot/VERSION` and `godot/project.godot` = `godot-alpha.11.89`).
- Main repo `godot/VERSION` stays `godot-alpha.11.75`.
