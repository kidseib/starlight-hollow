# Piece 495 — First-puzzle guide: the hub tells the child what to do next

Tester context (kidseib2): the hub had so much clutter that a new child could not work out the goal or what to do first. Piece 490 made the six land arches visible from load-in; this piece keeps that and adds a small guide for the first puzzle (the three sunbeams) only. Unlocking is unchanged: three sunbeams wake the opening and open the land arches through the existing `refresh_portals()` rule; nothing else moved.

## What a new child sees, step by step

| Moment | Objective card (top-left) | Counter | Small prompt (bottom centre / under card on handheld) | World marker + edge arrow | One-time line |
|---|---|---|---|---|---|
| Load-in (fresh save) | **SUNBEAM MEADOW** / "Free Mossy Puff from the sleepy vines" | `☀ 0 of 3 sunbeams lit` | `WASD Move • Mouse Look • Q Hold: vines` | Floating marker + soft gold halo and shaft over the first sunbeam at (-7.8, 15.2), lifted to y 7.8 so it clears the hub signs; edge arrow points at it (shown because the beam is 21.4 m away, far rule 11 m). | Existing cold-open/lantern speech plays first. After it is quiet (~12 s), the controls line shows once: "Move with WASD, look with the mouse, and click to fire at the sunbeam!" |
| Vines cleared, Mossy Puff free | "Zap Mossy Puff to wake the sunbeam" | `☀ 0 of 3 sunbeams lit` | `WASD Move • Mouse Look • Click: zap Mossy` | Marker/arrow stay on Mossy Puff's sunbeam. Existing line "Mossy Puff is free! Zap your round friend to wake the first sunbeam." still plays. | The controls line does not repeat; the small prompt stays readable. |
| First sunbeam lit | "Catch the floating sunbeam" | `☀ 1 of 3 sunbeams lit` | `WASD Move • Mouse Look • Space: jump` | Marker moves to the floating trail sunbeam (5.6, 13.2); arrow turns to it. Existing line "One sunbeam! Mossy Puff sneezed it out. Two more to find!" plays. | — |
| Second sunbeam lit | "Look up and zap the golden bud" | `☀ 2 of 3 sunbeams lit` | `WASD Move • Mouse Look • Click: zap bud` | Marker moves to the golden bud above the Star Tree (0, 4, rise 16.2); arrow points up to it. Existing line "Two sunbeams! One more, explorer!" plays. | — |
| Third sunbeam lit | "The lands are open! Follow an arch" | `☀ 3 of 3 sunbeams lit` | `Walk through the Grove arch` | Marker hides as before; arrow turns to the first land arch, Letterleaf Grove at (-30, -16), 58.8 m away. Arches open exactly as before (Grove and Storysong Glade unlock at three sunbeams; other lands keep their later rules). | Existing "Three sunbeams!…" and "The Grove Arch is awake! Walk through when you are ready." still play in that order. After they are quiet, one line shows: "The lands are open! Follow an arch to a new land." |
| Walking near the Grove arch | Card stays for 30 s after the third sunbeam, then hides | `☀ 3 of 3 sunbeams lit` | Still `Walk through the Grove arch` while the card is up; near the arch the arrow hides under the 11 m far rule. | Arrow points at the Grove arch and disappears when within 11 m. | — |

The lantern speech ("story-open-three/four/five" and `opening.intro_line()`) and the existing Moss/Leafwhisk rescue hint are untouched. The new controls line and the lands-open line are HUD hints that wait in `_tick_first_guide()` until `voice.playing`, both speech queues and the caption card are clear, so they never cut or talk over the existing lines. The first controls line is recorded in `progress.story["first-guide-intro"]` so it shows once per save.

## Wording added

All new wording lives in `OpeningQuest` (`opening_quest.gd`) and the HUD; no audio clip was added and no existing clip or caption text was changed.

Objective lines (`OpeningQuest.guide_objective()`):
- "Free Mossy Puff from the sleepy vines"
- "Zap Mossy Puff to wake the sunbeam"
- "Catch the floating sunbeam"
- "Look up and zap the golden bud"
- "The lands are open! Follow an arch"

Counter (`OpeningQuest.guide_step_text()`): `☀ N of 3 sunbeams lit` (starts at 0 of 3, ticks 1, 2, 3).

Small prompt (`OpeningQuest.guide_prompt()`, device words applied by `HUD._device_words()`):
- `WASD Move • Mouse Look • Q Hold: vines`
- `WASD Move • Mouse Look • Click: zap Mossy`
- `WASD Move • Mouse Look • Space: jump`
- `WASD Move • Mouse Look • Click: zap bud`
- `Walk through the Grove arch`
- Pad swaps WASD/Mouse/Space/Click for Left stick/Right stick/A/X and Q for B; touch swaps for Left pad/Drag/↑/✦.

One-time lines:
- `OpeningQuest.guide_intro_line()`: "Move with WASD, look with the mouse, and click to fire at the sunbeam!"
- `OpeningQuest.lands_open_line()`: "The lands are open! Follow an arch to a new land."

## HUD layout and sizes

The guide is drawn with the same `_panel`/`_text` style as the existing adventure card and prompt badge (`BADGE_FILL #25273edf`, rim `#726582`, cream text), from `HUD._draw_first_guide()` and the pure layout function `HUD.guide_layout()`:

- **Objective card**: top-left at (18, 18). On the 1280x720 window (1152x648 canvas) the load-in card is 390x128 px: title 22 px, objective 21 px, counter 19 px. On the 960x540 handheld canvas it is 374x122 px: title 21 px, objective 20 px, counter 18 px. The card is clamped to the view width.
- **Edge arrow**: a 34 px circle with a cream chevron; centre 34 px inset from the screen edge, kept on the edge along the target bearing and nudged along the top edge if it would hit the top-left card. It shows when the target is off screen or farther than `GUIDE_FAR = 11.0 m`; it does not flash. The arrow's icon angle (`guide_arrow_angle`) equals the target bearing, and its rect is tracked for overlap checks.
- **Small prompt**: on desktop it is a 38 px-tall badge centred at `view.width/2`, centre y `view.height - 124`, just above the existing prompt band (which stays at y `view.height - 76`) and clear of the bottom control legend. On touch/handheld it sits under the card at x 18, y `card.end.y + 10` (150 on 960x540), away from the reticle and touch controls. It hides while a caption card is visible, like the existing prompt badge.
- **Old adventure card**: still `adventure_hidden` in meadow/grove/words as before; the new guide card is separate.

## Files changed

| File | Change |
|---|---|
| `godot/ui/hud.gd` | Added the first-guide state (`guide_active`, title/objective/step/prompt/target/arrow flags and telemetry rects), `guide_layout()`, `_guide_projection()`, `_draw_first_guide()`, `set_first_guide()`, the edge-arrow drawing, and WASD/Mouse/Space/Click device words. |
| `godot/world/adventure/opening_quest.gd` | Added a soft halo + veil shaft to the floating marker and a soft shaft on the first (mossy) beam; raised the first marker to y 7.8 so it clears the hub signs; added `guide_objective()`, `guide_step_text()`, `guide_prompt()`, `guide_intro_line()`, `lands_open_line()`. Existing `objective_text()`, `guide_line()`, `line_for()` and collect/unlock logic untouched. |
| `godot/world/meadow.gd` | Added first-guide state and `_refresh_first_guide()`, `_speech_busy()`, `_tick_first_guide()`. Called from `_refresh_status()`, `_process()`, enter and `_opening_complete()`. The guide is active in the Meadow until the third sunbeam and for 30 s after it, then hides. Existing lantern/Moss speech calls unchanged. |
| `godot/tools/qa/qa_495_first_guide.gd` | New windowed suite guard (below), with three stills when run with an output directory. |
| `godot/tools/qa/run_suite.sh` | Added `"first_guide|window|tools/qa/qa_495_first_guide.gd"` before `look_flicker`. |
| `docs/qa/495-first-puzzle-guide.md` | This record. |

## The guard and what it printed

`godot/tools/qa/qa_495_first_guide.gd` is the windowed suite entry `first_guide|window|tools/qa/qa_495_first_guide.gd`. It boots a fresh save at the real load-in pose, reads the HUD guide card/prompt/arrow, checks the world marker and its projection, waits for the existing load-in speech to finish and checks the one-time controls line arrives after it, then runs the three beams through the real `OpeningQuest.collect()` path, checking the objective, counter, marker/arrow target, arch lock state before and after the third beam, and the lands-open line. Layout is measured for the actual 1280x720 window canvas (1152x648) and a 960x540 handheld canvas (touch layout). It passes 89 checks / 0 failures in 33 s (standalone run, `godot/build/qa/495_guard.log`).

Key printed numbers from that run:

```
GUIDE495 VIEW window=(1280, 720) hud=(1152.0, 648.0) quality=low
GUIDE495 STATE tag='load-in' view=(1152.0, 648.0) window=(1280, 720) active=true title='Sunbeam Meadow' objective='Free Mossy Puff from the sleepy vines' step='☀ 0 of 3 sunbeams lit' prompt='WASD Move • Mouse Look • Q Hold: vines' card=[P: (18.0, 18.0), S: (390.0, 128.0)] prompt_rect=[P: (381.0, 505.0), S: (390.0, 38.0)] arrow_shown=true arrow_pos=(428.0, 34.0) arrow_angle_deg=-138.3 target_screen=(381.0, 150.0) target_on_screen=true card_draws=84
GUIDE495 SPEECH load-in busy=true voice_playing=true caption_card=false hint_text='' pending=true intro='["story-first-wick", "The first lantern is dark. Its wick hides in the Grove storybook."]'
GUIDE495 MARKER tag='load-in' visible=true meshes=4/4 at=(-7.80,7.80,15.20) screen=(381.0, 150.0) on_screen=true behind=false over_beam=true
GUIDE495 ARROW tag='load-in' target_world=(-7.80,7.80,15.20) camera=(0.85,2.50,34.00) dist=21.36 marker_screen=(381.0, 150.0) on_screen=true behind=false arrow_shown=true arrow_pos=(428.0, 34.0) arrow_angle_deg=-138.3 target_angle_deg=-138.3 position_angle_deg=-117.0 angle_err_deg=0.00 edge_gap_px=17.0 far_rule=11.0
GUIDE495 LAYOUT tag='1280x720 window canvas' view=(1152.0, 648.0) touch=false card=[P: (18.0, 18.0), S: (390.0, 128.0)] prompt=[P: (381.0, 505.0), S: (390.0, 38.0)] arrow=[P: (411.0, 17.0), S: (34.0, 34.0)] safe=[P: (52.0, 177.0), S: (1048.0, 339.0)] title_px=22 objective_px=21 step_px=19 prompt_px=19 covered=8.8% inside=true reticle_clear=true apart=true center_clear=true
GUIDE495 LAYOUT tag='handheld 960x540' view=(960.0, 540.0) touch=true card=[P: (18.0, 18.0), S: (374.0, 122.0)] prompt=[P: (18.0, 150.0), S: (372.0, 38.0)] arrow=[P: (395.0, 17.0), S: (34.0, 34.0)] safe=[P: (52.0, 171.0), S: (856.0, 119.0)] title_px=21 objective_px=20 step_px=18 prompt_px=18 covered=11.8% inside=true reticle_clear=true apart=true center_clear=true
GUIDE495 HINT wait_s=12.00 speech_busy=false hint_text='Move with WASD, look with the mouse, and click to fire at the sunbeam!' caption_card=false prompt='WASD Move • Mouse Look • Q Hold: vines' story_flag=true
GUIDE495 STATE tag='after-first' view=(1152.0, 648.0) window=(1280, 720) active=true title='Sunbeam Meadow' objective='Catch the floating sunbeam' step='☀ 1 of 3 sunbeams lit' prompt='WASD Move • Mouse Look • Space: jump' card=[P: (18.0, 18.0), S: (293.0, 128.0)] prompt_rect=[P: (386.0, 505.0), S: (380.0, 38.0)] arrow_shown=true arrow_pos=(1118.0, 82.0) arrow_angle_deg=-24.1 target_screen=(703.0, 267.0) target_on_screen=true card_draws=980
GUIDE495 ARROW tag='after-first' target_world=(5.60,3.17,13.20) camera=(0.85,2.50,34.00) dist=21.35 marker_screen=(703.0, 267.0) on_screen=true behind=false arrow_shown=true arrow_pos=(1118.0, 82.0) arrow_angle_deg=-24.1 target_angle_deg=-24.1 position_angle_deg=-24.1 angle_err_deg=0.00 edge_gap_px=17.0 far_rule=11.0
GUIDE495 LAYOUT tag='after-first handheld 960x540' view=(960.0, 540.0) touch=true card=[P: (18.0, 18.0), S: (283.0, 122.0)] prompt=[P: (18.0, 150.0), S: (361.0, 38.0)] arrow=[P: (909.0, 53.82779), S: (34.0, 34.0)] safe=[P: (52.0, 171.0), S: (856.0, 119.0)] title_px=21 objective_px=20 step_px=18 prompt_px=18 covered=9.5% inside=true reticle_clear=true apart=true center_clear=true
GUIDE495 STATE tag='after-second' view=(1152.0, 648.0) window=(1280, 720) active=true title='Sunbeam Meadow' objective='Look up and zap the golden bud' step='☀ 2 of 3 sunbeams lit' prompt='WASD Move • Mouse Look • Click: zap bud' card=[P: (18.0, 18.0), S: (336.0, 128.0)] prompt_rect=[P: (379.5, 505.0), S: (393.0, 38.0)] arrow_shown=true arrow_pos=(582.0, 34.0) arrow_angle_deg=-88.7 target_screen=(583.0, 11.0) target_on_screen=true card_draws=1062
GUIDE495 ARROW tag='after-second' target_world=(0.00,19.11,4.00) camera=(0.85,2.50,34.00) dist=34.30 marker_screen=(583.0, 11.0) on_screen=true behind=false arrow_shown=true arrow_pos=(582.0, 34.0) arrow_angle_deg=-88.7 target_angle_deg=-88.7 position_angle_deg=-88.7 angle_err_deg=0.00 edge_gap_px=17.0 far_rule=11.0
GUIDE495 LAYOUT tag='after-second handheld 960x540' view=(960.0, 540.0) touch=true card=[P: (18.0, 18.0), S: (323.0, 122.0)] prompt=[P: (18.0, 150.0), S: (374.0, 38.0)] arrow=[P: (468.211, 17.0), S: (34.0, 34.0)] safe=[P: (52.0, 171.0), S: (856.0, 119.0)] title_px=21 objective_px=20 step_px=18 prompt_px=18 covered=10.6% inside=true reticle_clear=true apart=true center_clear=true
GUIDE495 ARCH before-third grove_locked=true words_locked=true opening_ready=false
GUIDE495 STATE tag='after-third' view=(1152.0, 648.0) window=(1280, 720) active=true title='Sunbeam Meadow' objective='The lands are open! Follow an arch' step='☀ 3 of 3 sunbeams lit' prompt='Walk through the Grove arch' card=[P: (18.0, 18.0), S: (362.0, 128.0)] prompt_rect=[P: (441.0, 505.0), S: (270.0, 38.0)] arrow_shown=true arrow_pos=(34.0, 266.0) arrow_angle_deg=-173.9 target_screen=(317.0, 296.0) target_on_screen=true card_draws=1071
GUIDE495 ARCH after-third opening_ready=true grove_locked=false words_locked=false grove_thicket=false words_thicket=false target_dist_to_grove=0.00
GUIDE495 ARROW tag='after-third' target_world=(-30.00,0.98,-16.00) camera=(0.85,2.50,34.00) dist=58.77 marker_screen=(317.0, 296.0) on_screen=true behind=false arrow_shown=true arrow_pos=(34.0, 266.0) arrow_angle_deg=-173.9 target_angle_deg=-173.9 position_angle_deg=-173.9 angle_err_deg=0.00 edge_gap_px=17.0 far_rule=11.0
GUIDE495 LAYOUT tag='after-third handheld 960x540' view=(960.0, 540.0) touch=true card=[P: (18.0, 18.0), S: (347.0, 122.0)] prompt=[P: (18.0, 150.0), S: (258.0, 38.0)] arrow=[P: (17.0, 205.1545), S: (34.0, 34.0)] safe=[P: (52.0, 171.0), S: (856.0, 119.0)] title_px=21 objective_px=20 step_px=18 prompt_px=18 covered=10.3% inside=true reticle_clear=true apart=true center_clear=true
GUIDE495 LANDS_LINE wait_s=6.00 speech_busy=false hint_text='The lands are open! Follow an arch to a new land.' caption='The Grove Arch is awake! Walk through when you are ready.' objective='The lands are open! Follow an arch' prompt='Walk through the Grove arch'
GUIDE495 DONE view=(1152.0, 648.0) checks=89 failures=0
QA qa_495_first_guide: 89 check(s), 0 failure(s), 33 s
```

The guard also checks: objective text present and readable at load-in; counter starts at `☀ 0 of 3 sunbeams lit`; marker has 4/4 visible meshes; edge arrow at the screen edge (17 px gap), angle error 0.00° at each stage; the existing load-in speech finishes before the controls line; 3 of 3 lands-open line shown; and guide coverage is 8.8% of the 1280x720 canvas and 11.8% of the 960x540 handheld canvas, with the reticle and the central 40 px kept clear at both sizes.

Stills (1280x720 window, actual HUD):
- `godot/build/qa/495/stills/495-load-in-objective-marker.png`
- `godot/build/qa/495/stills/495-after-first-sunbeam.png`
- `godot/build/qa/495/stills/495-after-third-lands-open.png`
- downscaled review copies: `godot/build/qa/495/preview/*.jpg`

I looked at the three downscaled stills: the card reads clearly at load-in, the arrow sits on the top edge next to the card, and the after-third still shows "The lands are open! Follow an arch", `3 of 3 sunbeams lit`, "Walk through the Grove arch" and "The lands are open! Follow an arch to a new land."

## Suite result

Full gate on the Windows runner, fresh output directory `godot/build/qa/495-fix` (`godot/build/qa/495-suite-console.log`, `godot/build/qa/495-fix/suite-summary.txt`):

```
suite run 2026-12-20 21:56:17 UTC
commit=f80e0ba2f2476b08a2b6db5454c3ad641414164d
tree=dirty
entries=96
pass-lines=4379
fail-lines=0
exit=1
verdict=SUITE FAILED: 5 script(s)
```

`commit=f80e0ba` is `a36e138` (this piece) plus piece 492's record commit; `tree=dirty` is the untracked record/guard `.uid` files. The suite list now has 96 entries (93 in `run_suite.sh` plus the 3 slow campaign tests) after this piece adds `first_guide` and 492 adds `hit_miss`.

The entries the brief names:

- **`first_guide`** (new): `QA qa_495_first_guide: 89 check(s), 0 failure(s), 29 s` (suite log `godot/build/qa/495-fix/first_guide.log`).
- **`look_flicker`**: `QA qa_489_look_flicker: 15 check(s), 0 failure(s), 53 s` — **green on this run**, not red; no red/varying-count failure on this tree.
- **`hub_clarity`**: `Hub clarity guard: 33 check(s), 0 failure(s)` — stays green.
- **`flicker`**: `QA qa_458_flicker: 63 check(s), 0 failure(s), 53 s` — stays green.
- `aim_491`: `QA qa_491_3p_aim: 41 check(s), 0 failure(s), 9 s`.

**The suite is not all green: 5 other scripts failed (91 of 96 entries ok).** None of them is the new guard or the two named green guards:

- `reachability` (`tools/qa/qa_327_reach.gd`): 22 failures, all the same note on elevated pickups in every zone: `could not aim at the elevated pickup from start 4` (the test's aim helper does not put the pickup under the third-person camera-centre ray introduced in piece 491).
- `adventure` (`tests/adventure_smoke.gd`): 2 failures (`Completed words-library`, `Opened the scenery for words-library`) after the lesson zap loop; its `_aim()` uses the old head-ray aim.
- `quest` (`tests/quest_smoke.gd`): 13 failures starting at `The Leafwhisk frees the first letterling`; its `_aim()` also sets the camera pitch directly instead of `look_pitch`, so the camera-ray aim misses the targets.
- `quest_campaign` (`tests/quest_campaign_smoke.gd`): aborted with `SCRIPT ERROR: Invalid access to property or key 'item_nodes' on a base object of type 'Nil'` after the quest failed to advance; looks like the same stale aim helper.
- `close_clean` (`tools/qa/qa_234_close_clean.gd`): 1 failure (`the return is the cached node, not a rebuild`, `CLOSE234 cached=2 meadow_same=false`), plus the runner counts its `ERROR` line; this is the zone-cache path, not the guide.

These five are outside what piece 495 changed (no guide/HUD code runs in their failing aim/cache paths), and they were not hidden or weakened. They need their own fix pass: the likely cause for the four aim failures is that piece 491 moved third-person shots onto the camera-centre ray while older test helpers still aim along the child's head ray. Focused runs of `opening` (0 failures), `opening_quiet` (0 failures) and `hub_clarity` (33/0) pass on the final tree; the new guard and stills were produced from this tree. The full suite was not re-run after this record was written.

## What was not proven

- **No human or child watched it.** The guard measures text, rects, angles, state changes and pixels in stills; it cannot prove a child understands the words or finds the arrow on a real screen.
- **Handheld size is measured by layout, not on a handheld.** 960x540 was tested through `HUD.guide_layout()` with the touch layout; no physical phone/handheld or window resize was rendered and photographed at 960x540. The real 1280x720 run uses the project's 1152x648 canvas with expand, as noted in piece 491.
- **Pad/touch wording was not exercised live.** `_device_words()` swaps the prompt words (Left stick/Right stick/A/X, Left pad/Drag/↑/✦), but the guard ran on keyboard/mouse wording; no pad or touch input was injected in this piece.
- **Only the three stills were reviewed visually** (via downscaled JPGs). The first marker's halo/shaft clears the Pebblecount/Letterleaf signs in the still; its visibility through every camera angle during the walk was not checked.
- **Existing speech tests** `opening`, `opening_quiet`, `hub_clarity` were run focused and passed (0 failures; hub_clarity 33/0); the full suite result above is the broad check. The new lines are HUD hints with no audio recording, so the spoken part of the new guide wording is text only.
- **The guide card is intentionally session-scoped**: it hides 30 s after the third sunbeam in the Meadow and does not show on old saves that already have three sunbeams. That is a design choice, not a tested edge case for returning mid-opening saves beyond the focused opening smokes.
