# Piece 571 — the six low observations of the 569 audit (L1–L6)

24 December 2026. Branch `godot-development`, start HEAD `691cd6b` (the 11.95
build record; code `29ffc47`; tree clean). Code + guards commit **`1167cdd`**;
this record and its logs/stills are the follow-up commit. `godot/VERSION` stays
`godot-alpha.11.75`; no export, no build stamp, Desktop untouched.

**STATUS: all six items are real gaps and all six are fixed.** Eight new guards
(`qa_571_*`), each red on the code before the fix and green after it; one
existing 568 guard (`qa_568_o3_berry_line`) changed its wait loop only and now
passes windowed and headless; `qa_556_d32_back_turn` was updated **on purpose**
(two back-turned pill checks now expect the turn wording). No aim, reach or
line-of-sight rule changed: `NAMED_CHILD_FACING_COS`, `NAMED_PROMPT_COS`, the
ranges and `_named_line_of_sight` are the same numbers, and
`_named_target_ok` is now one line that asks `named_click_block` (same checks,
same order). No perf number touched.

## 1. The six items

### L1 — the lying Click pills (FIXED; player-visible, Story Stage first)

- **Was:** `island_quest.nearby_prompt` and `meadow._update_prompt` showed
  `Click  …` from distance only. A click lands only when the named test passes
  (child facing within 60°, camera within 30°, range, line of sight), so with
  the back turned the child was told to click and nothing happened.
- **Pills changed (7):**
  - Story Stage place: `island_quest.gd:177` (`kind == "story"`).
  - Story page pickup: `island_quest.gd:274` (`_item_prompt`, `kind == "story"`).
  - Leafwhisk letter free: `island_quest.gd:310` (`_authored_rescue_prompt`,
    whisk-out branch; the stowed `Q Leafwhisk • then Click: free …` pill is
    unchanged).
  - Treasure chest place: `island_quest.gd:213` (`kind == "treasure"`).
  - Meadow plant spot: `meadow.gd:3514` (`_update_prompt`).
  - Starberry (Falls, Cove, Peaks): `meadow.gd:3532`.
  - Grove Star Seed: `meadow.gd:3557` (with L5).
- **Fix:** `explorer.gd:1638` `named_click_block(target, anchor, range_m)` is the
  named test split by cause; `named_click_lands` (`explorer.gd:1628`) is
  `block.is_empty()`; `_named_target_ok` (`explorer.gd:1705`) calls it, so
  there is still one test. `IslandQuest._click_pill` (`island_quest.gd:236`)
  sets the named target and returns `Click  <action>` only when the block is
  empty (or the target is gone); otherwise it returns
  `turn_pill(block, what, action)` (`island_quest.gd:252`) and the named target
  stays null. The whisk-out pills
  (`Q  Stow the Leafwhisk  •  then Click: …`) still come first and are
  unchanged. Facing wording is unchanged, so `qa_526_clarity`,
  `qa_545_press_tolerance`, `qa_553_d29_star_seed`, `qa_555_d30_named_front`,
  `qa_555_d31_named_clear`, `qa_555_d30_falls_berry`, `qa_560_d34_cove_pill`
  stay green.
- **`qa_556_d32_back_turn` changed on purpose:** its two back-turned pill checks
  now expect the turn pill (`pill.begins_with("↻")`, `contains("Turn to the
  Star Seed")` / `contains("Turn to the Starberry")`) instead of any plant /
  berry pill. The 557 press, scan, aim and `prompt_target` checks are
  unchanged; 41/0 both times.
- **Guards:** `qa_571_l1_words_pills` (Story Stage + story page, with stills),
  `qa_571_l1_grove_pills` (Leafwhisk letter free), `qa_571_l1_cove_chest`
  (treasure chest), `qa_571_l1_meadow_pills` (Meadow plant + Falls Starberry).

### L2 — the 568 guards' real mode; `qa_568_o3_berry_line` headless (FIXED)

- **Was:** the 568 record called its five guards "headless"; they were run
  through `qa.ps1 -Scenario`, which starts a windowed game (569 §2). The O3
  guard failed headless 9/2 because its `while game.voice.playing` wait missed
  the replay: headless, the berry clip, the replayed cut clip and the next
  queued line all finish inside the wait.
- **Fix (guard only):** `qa_568_o3_berry_line.gd` now waits on `NarrationLog`
  events: the berry clip's `playing` event, then the first voice `playing`
  event after it. It asserts the same two things as before: that first line is
  the cut clip (`story-peaks-arrive.ogg`), and its caption is the original one
  (`caption.left(56)`, which is what the log stores). No game code for O3 was
  changed by 571; the red for the loop is the old loop headless on the fixed
  code (`red-o3-old-wait-headless.log`, 9/2, kept from this session before the
  edit) and 569's own headless run (9/2).
- **Modes stated:** `docs/qa/568-prompts.md` sections 2, 3, 4 and 6 corrected
  (windowed runs for the 568 guards and the 568 re-runs). `docs/qa/570-build-11.95.md`
  §8 corrected: `qa_568_o3_berry_line` was windowed then, and now passes
  windowed 9/0 and headless 9/0. 570's probe table already had the right mode
  per probe.

### L3 — cut chirp captions and paused clips (FIXED)

- **Was:** 568 O3 kept only a *playing* voice clip that the forced berry line
  cut. A cut Honey chirp caption (no clip) was lost, and a paused clip
  (`voice.stream_paused`, e.g. the pause menu) was cut and never resumed.
- **Fix (`meadow.gd`):** the O3 fields became general ones (`CUT_CHIRP`,
  `cut_line`, `cut_clip`, `cut_resume`, `_voice_caption`, `_chirp_until_msec`,
  `meadow.gd:105-115`). `_capture_cut` (`meadow.gd:1483`) runs in `_speak`
  before a clip or a forced chirp takes the channel and keeps: a playing clip,
  a paused clip with its playback position (a paused clip reports
  `playing == false`, so `stream_paused` is checked too), or the caption of a
  Honey chirp whose hold is running. `_finish_recording` (`meadow.gd:1505`)
  replays the cut line whole (`_record`), or resumes a paused clip at its saved
  position through `_resume_recording` (`meadow.gd:1539`, narration-log source
  `resumed`), before anything parked or queued. `_say_berry_line`
  (`meadow.gd:3345`) now just calls `_speak(..., true)`; the berry caption at
  pickup (560 D36) is unchanged. `_cancel_narration` (`meadow.gd:1467`) drops
  the kept line and the chirp hold.
- **Guard:** `qa_571_l3_cut_speech` (Peaks fixture): paused clip cut by the
  real Starberry pickup → resumed at 0.74 s with its caption; chirp caption cut
  by a forced voice line → chirp plays again with its words.

### L4 — "Turn to the Sun Arch" for every failed named test (FIXED)

- **Was:** one wording for every cause.
- **Fix:** `named_click_block` returns `"far"`, `"turn"`, `"blocked"` or
  `"gone"`; `IslandQuest.turn_pill` (`island_quest.gd:252`) gives each cause
  its words:
  - back turned: `↻  Turn to the <target>  •  then Click: <action>` — the Sun
    Arch string is exactly the 568 text `↻  Turn to the Sun Arch  •  then
    Click: place the letter S` (O8 guard and L4 guard both check it);
  - out of reach: `↻  Move closer to the <target>  •  then Click: <action>`;
  - line of sight blocked: `↻  Find a clear view of the <target>  •  then
    Click: <action>`.
- **Note:** no live pill can show the "too far" words today, because every
  Click pill only shows inside its own reach; the cause is proven at
  `named_click_block(target, anchor, 1.0)` == `"far"` and at the wording table.
  The guard says this plainly (`L4 far: at 6.0 m the plant pill is gone`).
- **Guard:** `qa_571_l4_block_wording` (Meadow seed): wall → blocked pill, press
  plants nothing; wall gone → Click pill; back turned → 568 wording.

### L5 — O9 named target only with the Leafwhisk stowed (FIXED)

- **Was:** `meadow.gd` set `named = star_target` only in the stowed branch; with
  the Leafwhisk out the pill had no named target behind it (`prompt_target`
  null).
- **Fix:** `meadow.gd:3549` sets `named`, `named_anchor`, `named_range` before
  the whisk check, so both the stowed and the whisk-out pill set the seed's own
  target. The whisk-out pill text is unchanged.
- **Guard:** `qa_571_l5_seed_whisk_target`: Leafwhisk out, facing the seed:
  `explorer.prompt_target == story.star_target` and
  `_named_prompt_target() == story.star_target` (old: both null).

### L6 — the runtime hold field stayed on the save after it expired (FIXED)

- **Was:** `AdventureSave.bell_hint_hold_until_msec` stayed non-zero after the
  2.5 s hold had passed.
- **Fix:** `wishing_lights.gd:44` (`build`) clears it when the end is already
  past; `wishing_lights.gd:381` (`tick`) clears it the first tick after the end
  passes. `write()` is untouched and still writes only its named keys; the
  field is never put into a save file (guard checks the written slot file).
- **Guard:** `qa_571_l6_bell_field`: ring three bells → field > 0; hold runs
  out → field 0 (old: stays); an expired end on a rebuild → field 0 (old:
  stays); written file has no `bell_hint` / `until_msec`.

## 2. Code changed (`1167cdd`)

`git diff --numstat 691cd6b..1167cdd` (game code): `explorer.gd 39/26`,
`island_quest.gd 45/24`, `meadow.gd 112/34`, `wishing_lights.gd 10/1`.
Guards: `qa_568_o3_berry_line.gd 33/6`, `qa_556_d32_back_turn.gd 5/2`, and the
eight new `qa_571_*.gd` + `.uid`. No save format change, no new save key, no
range or aim constant, no perf ceiling, no scene or content change.

## 3. Guards — red then green

Red: the game fix stashed (`git stash push -- godot/world godot/player`) onto
`691cd6b`, same guards, `qa.ps1 -Scenario` (windowed, 1280x720). Green: the
fixed tree (`1167cdd`). Logs in `docs/qa/571/logs/{red,green}-*.log`.

| guard | red `691cd6b` | green `1167cdd` | runtime (green) |
|---|---|---|---|
| `qa_571_l1_words_pills` (Story Stage + page) | **15 / 2**, exit 1 | **15 / 0**, exit 0 | 23 s |
| `qa_571_l1_grove_pills` (Leafwhisk free) | **11 / 1**, exit 1 | **11 / 0**, exit 0 | 17 s |
| `qa_571_l1_cove_chest` (chest place) | **11 / 1**, exit 1 | **11 / 0**, exit 0 | 15 s |
| `qa_571_l1_meadow_pills` (plant + Starberry) | **17 / 2**, exit 1 | **17 / 0**, exit 0 | 22 s |
| `qa_571_l3_cut_speech` | **15 / 5**, exit 1 | **15 / 0**, exit 0 | 20 s |
| `qa_571_l4_block_wording` | **9 / 3**, exit 1 | **15 / 0**, exit 0 | 12 s |
| `qa_571_l5_seed_whisk_target` | **10 / 2**, exit 1 | **10 / 0**, exit 0 | 11 s |
| `qa_571_l6_bell_field` | **10 / 2**, exit 1 | **10 / 0**, exit 0 | 15 s |

Red failures, in short:

- **L1 words (2):** back to the page old pill `Click  pick up the sun page`;
  back to the Stage old pill `Click  place the sun page on the Story Stage`.
  Green: back-turned pills `↻  Turn to the sun page  •  then Click: pick up the
  sun page` and `↻  Turn to the Story Stage  •  then Click: place the sun page
  on the Story Stage`, a press places nothing; facing `Click  …`, named target
  resolves, one press takes the page / places it on the Stage.
- **L1 grove (1):** back to the S with the Leafwhisk out old pill `Click  zap
  the letter S free`; new `↻  Turn to the letter S  •  then Click: zap the
  letter S free`, named null, a held press frees nothing; facing frees S.
- **L1 cove (1):** back to the chest old pill `Click  place the shell at the
  Tidewreck Chest`; new `↻  Turn to the Tidewreck Chest  •  then Click: place
  the shell`, named null, a press places nothing; facing places it.
- **L1 meadow (2):** back to the seed old `Click  plant the Star Seed`, back to
  the berry old `Click  take the Starberry`; new turn pills, presses do
  nothing; facing plants / takes and earns the Falls star.
- **L3 (5):** paused clip never resumed (4 checks: no `resumed` event, no
  caption, position 0.00 vs paused 0.74 s), cut chirp lost (1 check). Green:
  `resumed=true vid=story-peaks-arrive pos=0.75` with its caption; chirp again
  `id='chirp' source='captioned'`.
- **L4 (3 + 6 checks skipped on old code because the old code has no
  `named_click_block` / `turn_pill`):** behind the wall old pill `Click  plant
  the Star Seed` (2 checks); back turned old `Click  plant the Star Seed` (1).
  Green: blocked pill `↻  Find a clear view of the Star Seed  •  then Click:
  plant the Star Seed`, turn pill `↻  Turn to the Star Seed  •  then Click:
  plant the Star Seed`, block causes `blocked` / `turn` / `far`, the far and
  Sun Arch wording strings.
- **L5 (2):** with the Leafwhisk out old `prompt_target` null and no named
  target; new both are `story.star_target`.
- **L6 (2):** after the hold ran out old field still non-zero; rebuilt with an
  expired end old field stayed; new 0 in both, file has no hold field in both.

## 4. Other guards re-run on `1167cdd` (windowed, `qa.ps1 -Scenario`)

| guard | result |
|---|---|
| `qa_568_o8_arch_pill` | 12 / 0 |
| `qa_568_o9_seed_pill` | 9 / 0 |
| `qa_568_o3_berry_line` (new wait loop, windowed) | 9 / 0 |
| `qa_568_o3_berry_line` (new wait loop, `--headless --audio-driver Dummy`) | 9 / 0 |
| `qa_568_o4_greet_cd` | 9 / 0 |
| `qa_568_o5_bell_hold` | 13 / 0 |
| `qa_556_d32_back_turn` (updated on purpose, L1) | 41 / 0 |
| `qa_555_d30_named_front` | 28 / 0 |
| `qa_555_d30_falls_berry` | 23 / 0 |
| `qa_555_d31_named_clear` | 17 / 0 |
| `qa_560_d34_cove_pill` | 16 / 0 |
| `qa_560_d35_hourglass_hint` | 20 / 0 |
| `qa_560_d36_berry_caption` | 18 / 0 |
| `qa_540_prompt_order` | 24 / 0 |
| `qa_523_grove_clarity` | 67 / 0 |
| `qa_553_d29_star_seed` | 19 / 0 |
| `qa_545_press_tolerance` | 32 / 0 |
| `qa_526_clarity` | 81 / 0 |
| `qa_voice_channel` | 8 / 0 |

Three guards failed in my standalone `-Scenario` re-runs the same way on `1167cdd` **and** on the old code
(`691cd6b`, fix stashed), so they are not caused by this piece:
`qa_529_prompts` 57/1 (D16 choice prompt), `qa_434_speech_gaps` 12/5 (fresh
save does not enter the armed arc), `qa_321_speech` 18/3 (Step 3 caption
card). My re-run logs are `docs/qa/571/logs/reg-{reg3,base*}.log`. Corrected by 574
(A4): the full suite on `1167cdd` (below) passes all 98 entries with 0 failures,
but it contains only one of these three guards — `qa_434_speech_gaps` is the
suite entry `speech_gaps` (12/0 in the suite). `qa_529_prompts` and
`qa_321_speech` are standalone and not in `run_suite.sh`; their standalone
failures on both trees stay unexplained by this piece (they fail the same on
`691cd6b`).

## 5. Suite on `1167cdd`

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/571-suite2` on a quiet machine,
24 Dec 2026 11:26–11:58 UTC. `suite-summary.txt` (`docs/qa/571/logs/`):

```
suite run 2026-12-24 11:58:05 UTC
commit=1167cddc224675d74768a1d8a38a981d77d5012a
tree=clean
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

98 entries, **4,624 pass lines, 0 fail lines, exit 0**. Same totals as the 568
suite (98 / 4,624 / 0). The eight new `qa_571_*` guards are standalone and not
in `run_suite.sh`, as with the 553/555/556/557/560/568 guards. Corrected by 574
(A4): neither `qa_556_d32_back_turn` nor `qa_568_o3_berry_line` is a suite
entry either — both are standalone, and their green in §3/§4 came from the
standalone windowed runs there. The run printed no `FAIL` line. Full run log: `docs/qa/571/logs/suite-run.log`. No guard was
re-run for a race.

## 6. Stills (`docs/qa/571/stills/`)

Engine grabs (1280x720, windowed run of `qa_571_l1_words_pills`, taken while the
asserted pill is on screen; `game.hud.clear_hint()` was called first because a
transient glide hint covers the pill band). These are stills from the guard's
windowed run of the repo tree, not a hand walk and not the sealed 11.95 build.

| still | shows |
|---|---|
| `571-stage-back-turned.png` | Story Stage behind the child, sun page carried: pill `↻  Turn to the Story Stage  •  then Click: place the sun page on the Story Stage`, card `Carry the sun page to the Story Stage / Pages 1/3` |
| `571-stage-facing.png` | facing and aiming at the Stage: pill `Click  place the sun page on the Story Stage` |
| `571-story-page-back-turned.png` | back to the sun page: pill `↻  Turn to the sun page  •  then Click: pick up the sun page`, card `Find 3 story pages / Pages 0/3` |
| `571-story-page-facing.png` | facing the sun page: pill `Click  pick up the sun page` |

## 7. What could not be proven

- **Hand walk:** none. The stills come from the guard's windowed run, driven by
  injected input; no human, child, gamepad, touch or other resolution was
  tested.
- **Sound:** L3 was checked on captions and narration-log events with the Dummy
  audio driver; nothing was heard.
- **L4 too-far pill in play:** not reachable today (a Click pill only shows
  inside its own reach). Proven at the block function and the wording table.
- **L3 paused clip by real pause menu:** the guard pauses the voice stream
  directly (`voice.stream_paused = true`), which is what the pause menu does,
  and then takes the real Starberry line; the pause menu itself was not opened.
- **L6 by real travel:** the field is proven cleared on the live Hollow's tick
  and on a rebuilt `WishingLights.build()`; a real away-and-back trip is still
  longer than the 2.5 s hold (568, 570), so the window is correctness only.
- **No sealed build:** none of this is in `godot-alpha.11.95`; it is in the main
  tree at `1167cdd` only.
- **Known suite races** (`finds`, `third_person`) are not edited by this piece.
