# Iteration 83 — Alpha 11.4 third slice: Page Puff's Choose the Next Page

**Date:** 6 December 2026
**Branch:** `godot-development`
**Code:** feature `d66a331` (Page Puff story, tests, two baked lines, native
capture); separate-process evidence `9b96d1d`; audit-1 hardening `fe43a46`
(single choice signal/writer, hostile two-ending repair, Codex ending line,
lesson-prompt-safe stand placement). Records follow in a docs checkpoint.
**Tag:** none new; `godot-alpha.11.0`–`11.3` stay at `c4a263e` / `f7dbaf1` /
`fea35f6` / `00a640e`.

## What shipped

Letterleaf Grove now has a third character beat: **Page Puff's Choose the Next
Page**, a small street-theatre stand beside Page Puff (`Friend1` at
`[24, 0.095, 26]`) at `friend + (-4.5, 0, 2.8)`, roughly `[19.5, 0.06, 28.8]`,
facing due south down the Words arrival approach. It is ordinary world furniture
with two layer-2 `ZapTarget` picture cards, reached by walking from the Words
spawn and using the normal E-key ray. It is not a landmark, lesson, treasure or
gated objective.

The placement is deliberate. The Words `words-story` lesson sits at
`[29.5, 0.156, 24.3]`, and `IslandRuntime.nearest_lesson()` prompts from 10.5 m.
The original stand was 7.0 m from that lesson; its instruction could reclaim the
voice channel a few frames after Page Puff's card line. The stand now measures
**10.96 m** from the lesson (and more from the walk-up), outside the prompt
radius, and faces south so Page Puff stays visible beside the board rather than
behind it. Focused checks cover both the placement and the line remaining on the
channel after the nearby lesson tick.

The two cards are pictures first:

- **MOSSY** — the sleepy ending: a mossy cushion, a sleepy moon and a moth.
- **STARRY** — the daring ending: a gold kite and its moon.

A single zap closes the choice for good:

- the chosen card tableau appears on the shelf;
- the lower board opens into a large framed story page with a matching flat
  illustration;
- a warm lamp and halo come on;
- the unchosen card disappears and both cards lose their ray layer;
- Page Puff reacts, Honey looks curious, and Page Puff's exact baked line plays;
- the choice is recorded as exactly one Codex Story page and the
  `grove-story-mossy` / `grove-story-starry` story flag. It never pays a
  treasure.

The choice signal is now `chosen(page_id: String)` with one runtime writer.
`PagePuffStory` aliases the save's allow-listed Grove ids. A hostile save with
both known ids is repaired on load to exactly one page: the narrative flag wins
when it names one ending, otherwise MOSSY. The Codex adds one line under its
existing Story pages total: **Page Puff's ending — The Sleepy Ending** or
**The Daring Ending**. The unchosen target is layer 0, so a stale ray or direct
call cannot rewrite the remembered choice.

The two shipped `af_sky` recordings are part of the voice library:

| id | voice / speed | duration | bytes | SHA-256 | exact caption |
|---|---|---:|---:|---|---|
| `story-page-mossy` | `af_sky` / 1.04 | 4,225 ms | 35,269 | `22cd4fc3f50bf3e11c687966b65471a537583c0c189da637e9948379145150a0` | “Ooh, a sleepy ending! The moth gets the pillow. Obviously.” |
| `story-page-starry` | `af_sky` / 1.04 | 3,975 ms | 30,970 | `41c08b0277fc67a28306b0876ade52bc1985f50401504d16c298cdfc1d53b27b` | “A daring ending! The kite gets the moon. Obviously.” |

The chosen page persists through a real island rebuild, a disk reload and a
fresh **separate OS process** boot. The native capture hands its written save
to a new Godot process, which loads the Grove and re-checks the page, frame,
tableau, lamp, inert card, Codex total and the named ending. A replay target on
the open page retells the same line and caption but never pays a second page.
The unchosen card is gone and inert.

Under reduced motion the daring mobile and kite hold their pose, and the sleepy
moth's wings hold, while the earned page, frame, art and warm light remain
visible. The stand is solid layer-1 furniture, but the cards and replay target
stay on layer 2, so the approach is ray-only and the stand does not block the
path.

The art uses the existing `Scenery` primitives only: a dark-wood theatre base,
posts, shelf and header, two picture cards, two tableaux, a framed page with a
flat illustration per ending, a brass rail, lamp, glow and a real `Label3D`
title. No `landmark_art.gd` kind, rotor entry, new save shape or parallel
system was added. Page Puff's friend art, the Words stage and the hourglass are
untouched.

## Verification

| Check | Result | Artifact |
|---|---|---|
| Focused `island_hours_smoke` | **PASS — 287 checks, 0 failures** (37 new Grove checks) | `build/qa/page-story-island-final.log`, rerun `build/qa/page-story-island-audit3.log` |
| Full headless suite | **PASS — 32 scripts, 0 failures**, **1,390 PASS lines**; `island_hours` 287/0, `adventure` 148/0, headless `quest_campaign` 207/0 | `build/qa/alpha11.4-words-suite-final4.out`, `godot/build/qa/alpha11.4-words-suite-final4/` |
| Native `qa_words_story_capture` | **PASS — 45 checks, 0 failures, 94 s**, 1920×1080 native GPU; real walk from the Words arrival to the stand, ordinary ray, exact daring line/caption, Codex total and ending, page/frame/tableau/lamp, in-session rebuild, disk reload and in-process fresh boot | `godot/build/qa/alpha11.4-words-story-final5/`, `build/qa/words-story-capture-final5.log` |
| Separate-process boot | **PASS — 9 checks, 0 failures, 3 s**, exit 0; a new Godot OS process loads the same save root and re-checks the daring page, frame, tableau, lamp, inert unchosen card, Codex total and ending | `build/qa/words-story-capture-final5.log` (`OS_BOOT:`) |
| Native performance sample | **498.0 mean / 498 max draw calls**, **6.94 ms mean / 9.16 ms p95**, 90 frames at 1920×1010 VSync off with HUD hidden; hiding only the stand gives **458.0 baseline**, a **40.0-call delta** | `build/qa/words-story-capture-final5.log` (`PERF_words-page-story`) |
| Native `qa_complete_campaign` | **PASS — 108 checks, 0 failures, 431 s**, exit 0; 550 turn / 49 pitch injections, 0 look / **1 move fallback** | `godot/build/qa/alpha11.4-words-campaign-final4/`, `build/qa/words-story-campaign-final4.log` |
| Windows export | **PASS — 212,131,144 bytes**, `BUILD.txt` `godot-alpha.11.3`, export race fix unchanged | `godot/build/windows/`, `build/qa/words-story-export-final4.log` |
| Packaged boot smoke | **PASS — exit 0**, 2,328 frames over 20 s, **116.3 FPS mean / 8.60 ms mean / 8.33 ms p95**, 644 mean / 971 max draw calls, 129.8 MB video memory, version matched | `build/qa/words-story-smoke-final4.log` |
| Still inspection | The two-card **MOSSY / STARRY** choice reads in the approach still with Page Puff, Honey and the Word stage visible; the chosen still shows the larger framed **THE DARING ENDING** page, gold kite/moon art, shelf tableau, lamp and Page Puff. No HUD or caption in the art stills. | `godot/build/qa/alpha11.4-words-story-final5/words-story-choice.png`, `words-story-chosen.png` |

The first still exposed a tiny, nearly edge-on chosen page and Page Puff hidden
behind the board. The page was made a front-facing framed surface with a
distinct illustration per ending, the stand was moved clear of the lesson
prompt and rotated south, and the chosen still was framed closer. The separate
process was raised from 8 to 9 checks by naming the Codex ending. No Cove
comparison was re-measured because this change does not touch the Cove scene.

An independent audit scored the first pass SPEC 8, DESIGN 7, CORRECTNESS 8 and
QUALITY 7; the single-signal/writer cleanup, hostile two-ending repair, Codex
ending line and placement repair above are the response. This record closes
that audit checkpoint.

## What is still open

- Character beats on the remaining four islands — Grove, Peaks, Cove and
  Hollow — then the two supernatural encounters and postgame relationship
  evolution remain in 11.4.
- Alpha 11.0 remains released at `godot-alpha.11.0` (`c4a263e`); no new 11.0
  feature gap was introduced here. Human listening, child-paced play,
  controller, touch and human visual review remain open evidence across the
  mission.
- The packaged EXE is boot-smoked but has no packaged route that visits Page
  Puff; the feature proof is the native editor capture and its separate-process
  save check. No new tag, no publication and no re-measurement of the Cove
  comparison.
- The beat adds no conversation tree beyond the two ending lines and the
  existing Page Puff ambient behaviour; the replay is the same line.
- The native campaign recovered one movement route with a fallback on this run
  (0 look / 1 move, 108 checks still green); that is recorded as route
  measurement, not a product failure.
