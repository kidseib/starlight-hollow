# Piece 544 — small-screen readability at 1200x690

Date: 23 December 2026. Branch `godot-development`, start HEAD `bba0b86` (pulled, tree clean). Window 01:44 → 02:05 UTC (about 21 min; target 85, hard stop 105). QA record, evidence stills and handoff files only. **No game code, probe, art, scene, click box, prompt wording, perf bar or version changed.** `godot/VERSION` stays `godot-alpha.11.75`.

## 1. Result in one line

**Nothing in the game reads or works wrongly at 1200x690, and the 5 failures of the 542 run were not a small-screen problem and not a probe size expectation either.** They were one swallowed `E` press at the Storysong Glade sun page in one background probe run; the other four failures are its cascade. The same probe, on the same sealed build, at 1200x690, passes **81 checks / 0 failures** on rerun. No fix was needed, so there is no code change and no new guard.

## 2. The 5 failures, one by one

From `docs/qa/542/packed-526-1200x690-fail5.log`: 76 `PASS:` lines of 81 checks. The `FAIL:` lines went to stderr through `push_error` and were not kept; the five missing checks are identified by matching the 81 `_check()` calls in `godot/tools/qa/qa_526_clarity.gd` against the log.

| # | Check (as written in `qa_526_clarity.gd`) | What the player sees at 1200x690 | Verdict |
| --- | --- | --- | --- |
| 1 | `D14: Click takes the sun page (carrying 'words-page-sun')` | The sun page is a big cream picture card (sun, ring, three-orb wisp). It reads at 62 px from 8.5 m and 82 px from 6.5 m on the 1152-wide canvas (stills `page-8m`, `page-6m`), the prompt pill reads `Click  pick up the sun page` at 2.6 m, the ring sits on the reticle, and a click takes the page. **In the 542 run the page stayed where it was and the click did nothing.** | **Not a small-screen problem.** One swallowed `E` press in that run (see §3, §4). Works at 1200x690 on rerun (6 runs, §5). |
| 2 | `D14: the card moves on to carry the page to the Story Stage` | On pickup the task card grows from `STORYSONG GLADE / Find 3 story pages / Pages 0/3` (250 px wide) to `STORYSONG GLADE / Carry the sun page to the Story Stage / Pages 1/3` (385 px wide) inside the 1152-wide canvas, with 749 px to spare (still `stage-prompt`). **In the 542 run the card stayed `Find 3 story pages / Pages 0/3`.** | **Not a real problem.** Cascade of #1: the page was never picked up (`G526 CARD tag=glade-carry ... objective='Find 3 story pages' step='Pages 0/3'`). |
| 3 | `D14: the Stage prompt names the button and the page` | At the Story Stage with the sun page in hand the prompt reads `Click  place the sun page on the Story Stage`. Without the page in hand it reads `✦  Bring a story page to the Story Stage`. **In the 542 run the player saw the without-page line** (`G526 STAGE_PROMPT text='✦  Bring a story page to the Story Stage'`). | **Not a real problem.** Cascade of #1: the prompt is the correct one for empty hands. |
| 4 | `D14: Click places the sun page on the Story Stage` | With the page in hand a click places it; the sun picture appears on the stage board (still `after-place`). **In the 542 run there was nothing to place.** | **Not a real problem.** Cascade of #1. |
| 5 | `D14: after placing, the card reads Pages 1/3 and the plain goal` | After placing, the card reads `STORYSONG GLADE / Find 3 story pages / Pages 1/3` and the edge arrow moves to the next page (still `after-place`). **In the 542 run the card stayed `Pages 0/3` and the arrow still pointed at the sun page** (`PASS: the guide arrow moves to the next page (words-page-sun)`). | **Not a real problem.** Cascade of #1. |

None of the five is a check that is size-dependent by design: see §6 for the numbers.

## 3. What the 542 log shows

- Line 98: `QA: Play button signal fallback` — the probe's boot click on **Play** was dropped, so the run's window was in the background.
- Lines 218, 220: the page picture reads 62 px at 8.5 m and 82 px at 6.5 m (thresholds 45 and 55), PASS at 1200x690.
- Line 222: `G526 PAGE_PROMPT text='Click  pick up the sun page'`, PASS.
- Line 224: `PASS: D14: the aim ray at the sun page hits its target` — the reticle was on the `ZapTarget` on that frame.
- Then the probe held `E` for 0.3 s (`_zap(0.3)`); the page was not taken: `carrying` stayed empty, the card did not change, the Stage prompt was the empty-hand line, the placement did not happen. Every check before and after this one press passed, including the four other D14 checks that need no click.

In the game an `E` press is ignored when `explorer.active` is false: `explorer.gd` `_input()` returns at once (`if not active: return`). `active` goes false only for a pause/title card (`meadow.gd` `_pause()`, which also runs on window focus-out), the Explorer's Codex, the celebration book, or the opening cinematic. A pause card leaves the world ticking, so prompts keep updating as they did in the log. The next step, `_travel_to("meadow")`, calls `_ensure_playing()` (hide menu, `set_active(true)`), and everything after it passed — which is exactly the shape of the 542 log. A second, outer candidate is simply a lost injected key event in a busy background window. The log is stdout only (the `FAIL:` text and any focus line were on stderr and were not kept), so **which of the two happened in that one run cannot be proven**; the runner's flags for that ad-hoc 1200x690 run were not recorded either. What is proven is that it is not the window size (§4, §5, §6).

## 4. Reruns at 1200x690 and 1280x720 (this piece)

All runs today on `bba0b86` and on the Desktop `StarlightHollow-11.91-2026-12-22` sealed EXE (SHA-256 `bfb45264c1a2d13345888361c6ad24cbeb5a6e5f155f96303d0a6a1b37489db6`, unchanged). Packed runs used the 542 method: console Godot as host, `--main-pack <sealed EXE>`, `--audio-driver Dummy`, a fresh scratch `--data-root`, `STARLIGHT_QA_GRABBER=0`, the probe copied with `extends "qa_base.gd"` (same body as `qa_526_clarity.gd`), `--qa-no-focus-pause` unless noted.

| Run | Build under test | Size | Result | D14 block |
| --- | --- | --- | --- | --- |
| 542 record (the failing log) | sealed 11.91 EXE pack | 1200x690 | 81 / **5** | five failures, §2 |
| 542 record | sealed 11.91 EXE pack | 1280x720 | 81 / 0 | all pass |
| 544 rerun 1 (`qa_526_clarity.gd`, dev tree `--path godot`) | `bba0b86` tree | 1200x690 | 81 / 1 (boot Play check only) | **5/5 pass** |
| 544 rerun 2 (`qa_526_clarity.gd`, dev tree `--path godot`) | `bba0b86` tree | 1280x720 | 81 / 1 (boot Play check only) | **5/5 pass** |
| 544 packed 1 | sealed 11.91 EXE | 1200x690 | **81 / 0**, 66 s | **5/5 pass** |
| 544 packed 2 | sealed 11.91 EXE | 1280x720 | 81 / 1 (boot Play check only) | **5/5 pass** |
| 544 packed 3, no `--qa-no-focus-pause` | sealed 11.91 EXE | 1200x690 | **81 / 0**, 66 s | **5/5 pass** |
| 544 packed 4, no `--qa-no-focus-pause` | sealed 11.91 EXE | 1280x720 | **81 / 0**, 68 s | **5/5 pass** |

- D14 picked up `words-page-sun`, moved the card to `Carry the sun page to the Story Stage / Pages 1/3`, showed `Click  place the sun page on the Story Stage`, placed it and read `Find 3 story pages / Pages 1/3` in all six 544 runs at both sizes.
- The one failure in three of my windowed reruns is the harness boot check `Play button leaves the title screen`, at both sizes: in a hidden/background console host the boot click drops, the probe emits the button signal as fallback, and in that host `_enter()` starts the cold-open cinematic instead of clearing the card within the 45-frame wait. It is a QA-harness boot artifact of my run host, not the five checks, not size-related, and not touched. In the 542 record's 1280x720 run and my packed runs 1 and 3–4 the same fallback passed.

**Before / after for the failing five: 542 at 1200x690 = 0 of 5 pass (81 checks, 5 failures); 544 at 1200x690 = 5 of 5 pass (81 checks, 0 failures, sealed 11.91 EXE, twice).**

## 5. Is any of the five size-dependent?

No. The game draws one logical canvas and stretches it to the window (`project.godot`: viewport 1152x648, `stretch/mode="canvas_items"`, `stretch/aspect="expand"`):

| Window | Logical canvas (`game.hud.size`) | Scale | Card rect reported by the probe |
| --- | --- | --- | --- |
| 1200x690 | 1152 x 662.4 | 1.0417 | P (18, 18) S (250, 128) |
| 1280x720 | 1152 x 648.0 | 1.1111 | P (18, 18) S (250, 128) |

`qa_526_clarity.gd` measures in that canvas space (`_screen_rect` uses `camera.unproject_position()` and `Vector2(game.hud.size)`), and it reads no window size anywhere. Measured page-picture width:

| Run | 8.5 m (threshold 45) | 6.5 m (threshold 55) |
| --- | --- | --- |
| 542, 1200x690 | 61.7 canvas px | 81.7 canvas px |
| 544 dev, 1200x690 | 61.7 | 81.7 |
| 544 sealed, 1200x690 | 62.2 | 80.9 / 81.0 |
| 544 dev, 1280x720 | 60.4 | 79.9 |
| 544 sealed, 1280x720 | 60.9 | 79.2 |

The numbers at 1200x690 are 1–4 % *larger* than at 1280x720 and pass both thresholds with 26–45 % margin at either size. The HUD's own compact branch (`guide_layout`: `compact := view.x < 1050.0`) is not reached at 1200x690, so the card, prompt and captions use the same 21 / 20 / 18 / 19 logical-pixel fonts at both sizes, and nothing is clipped or overlapped at 1200x690 in the stills (§7).

So there is **no probe size expectation to make honest**: no probe number, threshold or runner default was changed, and no probe that passes was touched.

## 6. What changed

- **Game: nothing.** Nothing real was found at 1200x690, so there was nothing to fix under the rules (no wording, style, colour, art, scene, click box, gameplay or perf change).
- **Probes: nothing.** `qa_526_clarity.gd` and `qa_base.gd` are untouched.
- **Guard: none added.** `qa_544_small_screen.gd` would have to check "what was fixed" and be red on the old tree and green on the new one; here the old tree and the new tree are the same tree, so a guard would prove nothing. The evidence is the 8 probe runs in §4 instead.

## 7. Stills (1200x690, sealed `godot-alpha.11.91` EXE, from packed run 1, all viewed by eye)

In `docs/qa/544/stills/`:

- `544-1200x690-526-glade-card.png` — Glade load-in: card `STORYSONG GLADE / Find 3 story pages / Pages 0/3`, entry caption, control strip; all inside frame, no overlap.
- `544-1200x690-526-glade-page-8m.png` — the sun page and its picture from 8.5 m (caption card up, so the prompt pill is held by the caption rule).
- `544-1200x690-526-glade-page-6m.png` — same from 6.5 m; the picture reads clearly.
- `544-1200x690-526-glade-page-prompt.png` — 2.6 m, reticle on the page, page picture large and sharp.
- `544-1200x690-526-glade-stage-prompt.png` — at the Story Stage carrying: card `Carry the sun page to the Story Stage / Pages 1/3` (385 px wide inside 1152), sun page in hand, caption `You did it!` (which holds the prompt pill for that moment; the probe reads the prompt text `Click  place the sun page on the Story Stage`).
- `544-1200x690-526-glade-after-place.png` — after placing: card `Find 3 story pages / Pages 1/3`, sun picture placed on the board, edge arrow at right, caption `That page fits. Look for the next picture on the story stand.`

All six read cleanly at 1200x690: the task card, prompt, captions, control strip, top badges, tally chip, edge arrow and reticle are inside the frame with no overlap or cut-off text. The other 12 stills of the same run (Falls, Grove, Meadow) were checked on a contact sheet and are equally clean.

## 8. Not proven, and notes for the owner

- **Real handheld look is still owed.** All of this was done in a window on a desktop monitor (D3D12 on an AMD Radeon iGPU, 1920x1050 host desktop), not on the real 7-inch ROG Ally screen. The 1200x690 window was the 543 test window; the Ally panel is 1920x1080 (spec, not tested here), where the logical canvas equals the 1280x720 one (1152x648, scale 1.667). Whether the card, prompt and caption text is big enough by eye on the 7-inch panel has not been checked and cannot be from here.
- **The exact cause of the one swallowed `E` in the 542 1200x690 run is not proven** (stdout-only log, ad-hoc run flags not recorded). It did not reproduce in any of six runs at both sizes on the same sealed EXE, with and without `--qa-no-focus-pause`.
- **Note (not fixed, probe untouched):** `qa_526_clarity`'s D14 pickup is a single 0.3 s `E` press after an aim check; one swallowed press costs five false failures. A future piece could let that one press retry once before judging — not changed here because the probe passes and this piece must not touch it.
- **Note (harness boot):** in a hidden/background console host the boot `Play` click can drop and the signal fallback then starts the cold-open cinematic instead of clearing the start card within 45 frames (`FAIL: Play button leaves the title screen`, seen at both sizes in 3 of my 6 windowed reruns). Not part of the five, not size-related, untouched.
- No new defect (D28 and up are unused).

## 9. State at the end

- Committed on `godot-development` with this record, the six stills, `HANDOFF.md` and `MISSION_STATE.md`; no game, probe, art, scene, click box, perf bar or version change, no defect fixed.
- Scratch outputs are in `build/qa/544-old/` (dev-tree runs), `build/qa/544-packed/` (sealed-EXE runs) and `build/qa/544/` (contact sheet); `godot/build/qa/` is gitignored. The Desktop 11.91 copy was read only, not changed.
