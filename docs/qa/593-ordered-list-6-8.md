# Piece 593 — 578 ordered list items 6, 7 and 9

25 December 2026. Branch `godot-development`, start HEAD `df66d9a` (592 build
11.101 record, tree clean and level with origin; `git fetch` showed no remote
movement). Code, probes, stills and probe logs commit **`4c2f5f2`** ("593: align
Grove pill and caption verbs, cap Listen repeats, hide HUD under the launch
title"). `godot/VERSION` stays `godot-alpha.11.75`. No export, no build, no
stamp, nothing on the Desktop changed; the playable build on the Desktop is
still `StarlightHollow-11.101-…`. The jetty collision rule and the five known
red probes were not touched.

Items worked, in the 578 list's own order:

| # | Item (578 §4 words, short) | Tag | Result |
|---|---|---|---|
| 6 | Align prompts and captions for the letter S (and other pills) | [polish] | fixed |
| 7 | Stop R from restarting the same guide clip | [defect] | fixed |
| 8 | Make B3 reachable by hand or say it is guard-only | [defect/feel fix] | **record-only, skipped** (guard-only B3 recorded below; no probe) |
| 9 | Finish the arrival title overlay before the card | [polish] | fixed |

Item 8 is a record-only matter: the 578 walk itself showed that in natural play
a chirp queues behind the guide voice clip (404/406 speech rule: a non-story
line never cuts a playing clip). Making a natural forced chirp cut the clip
would reverse a settled speech rule for a path the walk could not reach; the
guard `qa_576_b3_chirp_cuts_clip_chain.gd` (suite entry `audit576_b3`) already
covers the cut → replaced → replay chain. B3 is guard-only by design; no game
code was changed for it and the next open item (9) was taken.

## 1. Item 6 [polish] — one verb per action in the Grove pills and captions

**Cause.** `godot/world/adventure/grove_story.gd` `RESCUE_HINTS["grove-letter-s"]`
said "The letter S sleeps in the vines. Pick the Leafwhisk, then zap the letter
S free." while `island_quest.gd` `_authored_rescue_prompt` gave the pill
`Q  Leafwhisk  •  then Click: free the letter S`. The walk saw Q vs Pick and
Click vs zap for the same action. The U and N hints already matched their
pills ("Step on the wooden lever", "Hop onto the spring cap") and were left
unchanged.

**Fix.** `grove_story.gd` `RESCUE_HINTS["grove-letter-s"]` now reads: "The
letter S sleeps in the vines. Press Q for the Leafwhisk, then Click: free the
letter S." It has no baked voice clip (caption only, as before), so no audio
asset changed.

**Guard — `godot/tools/qa/qa_593_verbs.gd`, alias `audit593_verbs` (windowed).**
Grove fixture loaded into the real HUD, real keys. Stands at S, then rescues
and places S, stands at U, rescues and places U with the lever, stands at N.
Reads the pill (`hud.prompt_text`) and the R caption for each letter. 13 checks
including the Play and fixture checks.
- On `df66d9a` (before): **2 failure(s) of 13** (`docs/qa/593/probes/qa_593_verbs-before.log`):
  S caption "uses the pill's Q and Click" and "drops the old Pick / zap verbs".
  S pill and the U/N pill+caption checks already passed.
- After: **13 checks, 0 failure(s)** (`qa_593_verbs-after.log`), exit 0.
- Printed: S pill `Q  Leafwhisk  •  then Click: free the letter S`, S caption
  `The letter S sleeps in the vines. Press Q for the Leafwhisk, then Click: free the letter S.`;
  U pill/caption `↓ Step on the wooden lever: free the letter U` / "…Step on the
  wooden lever to free the letter U."; N pill/caption `↑ Hop onto the spring
  cap: free the letter N` / "…Hop onto the spring cap to free the letter N."

**Stills** (1280x720, same pose and same caption up):
- `docs/qa/593/stills/593-verbs-before.png` — I see the S Letterling in the
  vines, the pill `Q Leafwhisk • then Click: free the letter S` at the bottom,
  and the caption card above it reading "The letter S sleeps in the vines.
  Pick the Leafwhisk, then zap the letter S free." (Pick / zap).
- `docs/qa/593/stills/593-verbs-after.png` — same pose and pill; the caption
  card now reads "The letter S sleeps in the vines. Press Q for the Leafwhisk,
  then Click: free the letter S." (Q / Click, matching the pill).

## 2. Item 7 [defect] — R does not restart the same guide clip

**Cause.** `godot/world/meadow.gd` `_replay()` fell through to `_guide()` for
every R away from a lesson, a letterling or the sun clock. `_guide()` called
`_record(line)` every time, so a second R inside the guide clip restarted the
same clip (`call-site-33a3f8f5`, "Explore this island…"). The 578 log showed
two `playing call-site-33a3f8f5.ogg` events 3.66 s apart. Also
`grove_story.gd` `listen()` returned false next to a completed Letterling, so
R there fell through to the same guide line.

**Fix.**
- `meadow.gd`: new `REPLAY_GUIDE_HOLD_MS := 8000`, `_replay_guide_text`,
  `_replay_guide_msec`. `_guide(speak := true, from_replay := false)`; `_replay()`
  calls `_guide(true, true)`. When the same guide line is asked for by R again
  inside 8 s, the guide stays on screen and the clip is not restarted or
  queued; after 8 s quiet R speaks the guide again. Automatic `_guide()` calls
  (travel, idle) are unchanged.
- `grove_story.gd` `listen(at)`: it now finds the nearest sleeping Letterling
  and the nearest completed one separately. A completed Letterling within the
  existing 5.2 m reach gives the next useful hint via `_next_rescue_hint()`:
  "Place the letter X in the Sun Arch first." while carrying, "Find the letter
  X next." otherwise, and after the word is done the Star Seed / meadow arch
  hint. Sleeping-Letterling behaviour, the ordered next-letter wording and the
  lesson replay stay as they were.

**Guard — `godot/tools/qa/qa_593_r_hint.gd`, alias `audit593_r_hint` (windowed).**
Grove fixture with the opening arc closed (`star-lantern-lit`, `star-planted`
in story). Stands well away from every Letterling (6.5 m) and lesson (5 m),
presses R, then R again 1 s later, then rescues S beside it and presses R at
the completed S. 11 checks including the Play and fixture checks.
- On `df66d9a` (before): **4 failure(s) of 11** (`qa_593_r_hint-before.log`):
  `P593 R_SECOND … playing=2 queued=2` (second R restarted and re-queued the
  same clip), `P593 R_DONE caption='Explore this island…'` (completed S fell
  through to the guide line).
- After: **11 checks, 0 failure(s)** (`qa_593_r_hint-after.log`), exit 0:
  `P593 R_FIRST … playing=1 queued=1`; `P593 R_SECOND … playing=1 queued=1`
  (capped, caption still the guide line); `P593 R_DONE caption='Place the
  letter S in the Sun Arch first.'`.
- `qa_523_grove_clarity.gd` re-run on the fixed tree: **67 checks, 0
  failure(s)**, exit 0 (its R-at-S hint, pulse and round checks still pass).

**Stills**: `593-r-repeat-before.png` and `593-r-repeat-after.png` are the same
pose after the second R. By eye both show the same guide caption card ("Explore
this island. Find a glowing sign, listen to Honey, and zap your answer.") — the
visual is identical because the cap keeps the first line on screen; the
difference is the narration log (one playing/queued event instead of two) shown
in the probe logs. `593-r-done-before.png` shows the guide caption beside the
freed S; `593-r-done-after.png` shows the card "Carry the letter S to the Sun
Arch" with the caption gone to the next useful hint (printed by the probe:
"Place the letter S in the Sun Arch first." — the caption card is short-lived
and the capture lands after its hold, so the still shows the card state).

## 3. Item 9 [polish] — the launch title finishes before the card

**Cause.** `godot/world/meadow.gd` `_warm_hidden_views()` starts the splash
fade-out (`ui/loading_splash.gd`, 0.6 s) just before `_begin_play()` activates
the explorer, and the HUD paints as soon as the explorer is active. For the
whole fade the task card and caption sat under the semi-transparent splash, so
the 578 fresh arrival showed the title ghosting over `SUNBEAM MEADOW / Free
Mossy Puff…` (`578/stills/02-meadow-arrival.png`).

**Fix.** `godot/ui/hud.gd`: new `startup_cover()` returns true while the
`FirstViewWarmupVeil` (the loading splash and its veil) is a child of the HUD.
`_draw()` returns early while covered (no card, reticle, prompt or strip under
the title), and `_process()` keeps `caption_card.visible` false while covered.
The splash still fades over the live world as before; the card appears on the
first frame after the veil is gone.

**Guard — `godot/tools/qa/qa_593_start_splash.gd`, alias `audit593_splash`
(windowed).** Fresh save, real Play button, waits for the real splash and its
fade-out, freezes a mid-fade frame (alpha 0.76), captures the frame with the
guide card on and then off (game tick and time frozen so the guide refresh
cannot overwrite the flag), and counts differing pixels inside the guide-card
rect; then lets the fade end and repeats. 8 checks.
- On `df66d9a` (before): **1 failure(s) of 8** (`qa_593_start_splash-before.log`):
  `P593 SPLASH mid alpha=0.76 guide_active=true caption_card=false
  card_pixels=64378` — the card is painted under the fading title (64,378
  differing pixels in the card rect; after the fade 64,464).
- After: **8 checks, 0 failure(s)** (`qa_593_start_splash-after.log`), exit 0:
  `mid … card_pixels=0`; `after … card_pixels=64464` (the card is painted once
  the title is gone). `caption_card=false` during the fade in both runs.

**Stills** (1280x720, same fresh arrival and same mid-fade moment):
- `docs/qa/593/stills/593-arrival-fade-before.png` — I see the loading title
  "Starlight Hollow: A Learning Adventure" over the dark night-sky tree, and
  through it the task card "SUNBEAM MEADOW / Free Mossy Puff from the sleepy
  vines / 0 of 3 sunbeams lit" and the control strip ghosting at the top-left
  and bottom.
- `docs/qa/593/stills/593-arrival-fade-after.png` — same title and same fade
  moment; the ghost card and strip are gone (only the title, tree, hint and
  tip). The scene behind is still the live Meadow.
- `docs/qa/593/stills/593-arrival-card-after.png` — a moment later, the title
  has gone; the full card "SUNBEAM MEADOW / Free Mossy Puff from the sleepy
  vines / ☀ 0 of 3 sunbeams lit", the prompt pill and the control strip are on
  screen with no title over them. (`593-arrival-card-before.png` is the before
  tree's first clean-card frame, same layout.)

## 4. Before / after counts

| Probe (suite alias) | Before (`df66d9a`) | After (`4c2f5f2`) | Exit after |
|---|---|---|---|
| `qa_593_verbs.gd` (`audit593_verbs`) | 13 checks / 2 fail | 13 / 0 | 0 |
| `qa_593_r_hint.gd` (`audit593_r_hint`) | 11 checks / 4 fail | 11 / 0 | 0 |
| `qa_593_start_splash.gd` (`audit593_splash`) | 8 checks / 1 fail | 8 / 0 | 0 |
| `qa_523_grove_clarity.gd` (not a suite entry) | — | 67 / 0 | 0 |

All three new probes are registered in `godot/tools/qa/run_suite.sh` as window
entries (`audit593_verbs`, `audit593_r_hint`, `audit593_splash`), so the suite
grew from 113 to 116 entries.

## 5. Suite

Full suite run through `tools/qa/windows/qa.ps1` on the clean tree at
`4c2f5f2`; logs in `godot/build/qa/593-suite/`, console
`godot/build/qa/593-suite-console.log`, summary
`docs/qa/593/suite/suite-summary.txt`:

```
suite run 2026-12-25 16:11:22 UTC
commit=4c2f5f23ae905cd4cdb74e8cfd5e35bda6d798b1
tree=clean
entries=116
pass-lines=4941
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console lines: 116 `ok` lines, 0 `FAIL` lines, `SUITE PASSED`, exit 0. The
aliases `audit593_verbs`, `audit593_r_hint`, `audit593_splash` and
`audit576_b3` all report `ok (0 failures)`. The five known red probes are not
suite entries and were not touched. Console copy:
`docs/qa/593/suite/593-suite-console.log`.

## 6. What is not proven

- **By hand on a build with `4c2f5f2`.** No build was made and the Desktop
  playable is 11.101, which still has all three behaviours. The proof rests on
  the three windowed guards and their stills (injected input, real window).
- **Second-half R cycle / a completed word.** The guard checks the second R
  inside 8 s and the completed S while carrying; R after the word is complete
  (Star Seed / meadow arch hint) was written but not exercised by a probe.
- **Item 7 still after the cap.** `593-r-repeat-after.png` looks the same as
  before by design (the first line stays up); the difference is in the narration
  log, not the picture. Only the first two R events and the done-S caption were
  measured.
- **Caption ghost under the fade for other zones / returning saves.** The
  startup splash runs only on a fresh real-display launch; the probe covers the
  fresh Meadow start. A returning save goes through the same `_warm_hidden_views`
  veil and the same HUD gate, but was not separately shot.
- **Item 8 (B3) by hand** remains not hand-walkable; it stays guard-only, as
  recorded above.
- **Sound, touch, gamepad, hardware FPS and uncapped timing** were not tested
  in this piece.
- **The five known red probes** (`qa_first_fifteen`, `qa_opening_loop`,
  `qa_331_perf`, `qa_331_stills`, `qa_356_cove_check`) were not touched.

## 7. State and remaining ordered list

All three fixes, probes, stills and logs are pushed on `godot-development`;
this record and the suite summary follow in the record commit. Scratch:
`godot/build/qa/593-*` (ignored build output) and the temp resize script under
`godot/build/qa/593-pre/` are scratch and removed.

Still open from `docs/qa/578-walk-11.97.md` §4 (in order):

8. Make B3 reachable by hand or say it is guard-only. (record-only; recorded
   guard-only here, no code fix)
10. Improve wrong-pad feedback on Peaks.
11. Raise default mouse-look sensitivity.
12. Add contrast help for small targets in dusk lands.
13. Explain the closing-card numbers.
14. Run the uncapped / hardware checks.
15. Decide the title of the extra menu views/touch chips on desktop.

Closed by this piece: 6, 7, 9. Earlier closed: 1–2 (579), 3–5 (581/587).
