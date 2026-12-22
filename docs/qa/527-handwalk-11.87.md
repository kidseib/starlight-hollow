# 527 — short hand walk of `godot-alpha.11.87`: Tallybrook Falls, Storysong Glade, Sunbeam Meadow

22 December 2026, UTC clock. Walk ran 06:43–06:57 UTC (piece 527). No game code, art, scene, audio, perf number, ceiling or test was edited. No build or export was made. No suite was re-run. The Desktop folder was never launched and never edited (scratch copy only).

**Result: the blockers and loud items read clear by hand in 11.87. The Falls Starberry is visible from the hub path and taken with its prompt (D11); the Glade shows its task card, goal line, caption and log entry on load-in and the page card reads as a picture card at 5–12 m (D14); the pool bank deflects the child and it never stood on water (D13, partial — see §6); the goal lines did not repeat in either session (D12: one queue per step). The Meadow card shows at arrival after planting and while carrying the Seed (D5), and the plant spot shows `Click  plant the Star Seed` (D6). D8 and D9 were not re-checked by hand (probe only).**

## 1. Build and walk copy

- Build walked: the Desktop stamp `C:\Users\error\Desktop\StarlightHollow-11.87-2026-12-21` (63 files, 274,697,914 bytes, `SHA256SUMS` 62/62 OK, `seal_check.ps1 -Seal` exit 0, EXE SHA-256 `60db264728c5bba24791a7de5b9762d2507c52d1361155e6ad09279921b4d44f`, `BUILD.txt` `godot-alpha.11.87`).
- Walk copy: `%TEMP%\sh527-walk` (`/tmp/sh527-walk`), copied from the Desktop folder (EXE hash equal). Saves copied from the 525 scratch (`stars=["grove"]`, `gates=["falls-mill-sluice"]`, three paddles fitted, Grove done, Star Seed planted, Glade not entered). Only edits in the scratch saves: `zone` set to `falls` (launch 1), `words` (launch 2), `meadow` (launch 3); launch 4 also removed `star-planted` from `story` so the Seed was carried. Nothing else changed; nothing was planted or finished.
- Launch: `--windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`, four launches (pids 25440, 16804, 23956, 22228). Input: only `godot/tools/qa/windows/mouselook.ps1` (`focus`, `clickat`, `key -Hold`, `move`). Captures: window grab `build/qa/527/work/` (1200x690 PNG + 900-px JPG previews, UTC clock in every name; gitignored), **15 committed** at `docs/qa/527/stills/`. The agent viewed the JPG previews.

## 2. Tallybrook Falls (launch 1, 06:43–06:52 UTC)

| UTC | What happened |
| --- | --- |
| 06:43:15 | Title, `clickat` Play (281, 364) → Falls load-in (`064335-after-play2`): card `The Counting Falls • Tallybrook Falls / Find the Starberry`, caption "Splash! The crossing is open. The Starberry is on the far bank.", `✦ 53`. The pink Starberry with its pink ring and wisp is visible on the right of the frame from the spawn path. |
| 06:43:52 | Walked toward the counting wheel (`064352-walk1`): the berry orb with its pink ring/wisp and the pale guide column show clearly at the far bank right of the wheel. |
| 06:44–06:48 | Walked the hub, turned around the wheel and the teal rock (one dead-end into the arch leg), came on the far bank: the berry stands on a stone in the open, pink ground ring + three-orb wisp, guide column above (`064824-around`). |
| 06:48:38 | Within reach the prompt reads `Click  take the Starberry` (`064838-berry-near`); reticle not on the berry. |
| 06:49–06:50 | First `E` while the reticle was off the berry zapped a lesson target instead (caption "Two, then three more. One, two, three, four, five! Zap five."). `E` acts on the reticle; the prompt alone does not take the berry. Turned the view until the reticle sat on the berry and pressed `E` (`065018-berry-taken3`): caption "The falls are counting in order again! One Starberry is yours.", card `Return through the meadow arch`, berry gone. Save: `stars=["grove","falls"]`, `story` gains `story-falls-complete`. |
| 06:50–06:52 | Walked at the pool from the east: the child stayed on the grass at the rim and slid along the outside of the bank ring to the west bank (`065113-pool-bank2`: child at the bank; the bench, its back rail and a chair standing in the water; `065128-pool-bank3`: west bank, on the grass). No capture shows the child on water. |

## 3. Storysong Glade (launch 2, 06:52–06:54 UTC)

| UTC | What happened |
| --- | --- |
| 06:52:58 | Glade load-in (`065258-glade-in1`): card `STORYSYNG GLADE / Find 3 story pages / Pages 0/3` top-left with the edge arrow at the next page; caption "Find the three missing pages. Put the sun first, then the dog, then the hat." Narration log: `chapter93-story-guide` queued once, 20.4 s into the launch. On the left the sun page card reads as a cream card with a plum rim and a sun picture at ~12 m; the Story Stage with its three slots is ahead. |
| 06:53:03–06:53:37 | Walked toward the stage (`065303-glade-in2`, `065321-glade-page-near`): the sun page card stays readable on the left at ~8 m. |
| 06:53:37 | Beside the page spot (`065337-glade-page-face`): the hat page card at 2 m is a cream card with a plum rim and a hat picture, in its ring and wisp; prompt `Click  pick up the hat page`; the sun page card is still readable on the left at ~8 m; the Stage plaque shows the three pictures. |
| 06:54:05 | `E` took the hat page (`065405-glade-hat-taken2`): card `Carry the hat page to the Story Stage / Pages 1/3`, edge arrow at the Stage, hat card in hand; log `chapter93-story-carry` "Bring that picture page back to the stage." once. Not placed; sun page not taken; the Glade was not finished. |

## 4. Sunbeam Meadow (launches 3 and 4, 06:54–06:57 UTC)

- Launch 3 (after the Falls star): load-in card `SUNBEAM MEADOW / Visit Pattern Peaks / Starberries 2/5` with the edge arrow (`065437-meadow-in`).
- Launch 4 (scratch save without `star-planted`, Seed carried): load-in card `SUNBEAM MEADOW / Plant the Star Seed at the Star Tree / Star Seed 1/1` with the edge arrow (`065527-meadow2-in`). Walked to the Star Tree base: the white ring with the gold star is visible and the prompt reads `Click  plant the Star Seed` (`065546-meadow2-spot1`). The Seed was **not** planted (not redone by design).
- Not seen by hand: the `Q  Stow the Leafwhisk  •  then Click: plant the Star Seed` prompt and the whisk answer (probe only).

## 5. D12 count (narration logs in the scratch copy)

- Falls session `narration-1797921788.log` (23 lines, 06:43–06:52, ~9.5 min): `chapter92-sluice-opened` queued **1** (25.1 s), `story-falls-complete` **1**, `call-site-05b38371` **1**; `chapter92-wheel-guide` **0**; `wick-first` **1**, `wick-mill` **1**; station prompts/hints once each. **No goal line repeated.** The 525 session had `chapter92-wheel-guide` 29 times and `chapter92-sluice-opened` 21–26 times.
- Glade session `narration-1797922360.log` (7 lines, ~2 min): `chapter93-story-guide` queued **1**, `chapter93-story-carry` **1**, `praise-47aa2927` **1**.
- `creature-intro-44a7651a` played 4 times in the Falls log (a Mossy Puff's own line when the child stands near it, not the goal line).

## 6. What is proven and what is not

**Proven by hand in 11.87:** D11 (visible from the hub path, pink ring and wisp, prompt `Click  take the Starberry`, `E` takes it, save gets `stars=["falls"]` and `story-falls-complete`); D14 (Glade card, non-empty goal, live counter `Pages 0/3`, edge arrow, arrival caption, log entry `chapter93-story-guide`, cream/plum/sun page card readable at 5–12 m, hat card at 2 m, prompt, `E` takes the page, counter moves to `Pages 1/3`); D12 (no goal-line repeat in either session); D5 (Meadow card after planting and while carrying the Seed); D6 prompt at the plant spot.

**Proven by probe only (not re-checked by hand in 527):** D8 wording, D9 arch view, the whisk-out plant prompt and the whisk answer, the square-on bank stop at the Falls pool.

**Partial / not proven by hand:**
- D13: the child stayed on the grass at the pool rim and slid around the bank ring to the west bank; I did not land a straight square-on walk into the water in this short walk. The numeric proof is the probe (`qa_526_clarity.gd` D13 checks: stopped at rim ratio 1.22) and the packed probe (81/0).
- The Falls Starberry was taken about 7 minutes after load-in, including the detour around the wheel, the teal rock and one wrong `E` (reticle off the berry). The prompt alone does not take it: `E` zaps what the reticle is on.
- Wick's bench, its back rail and a chair stand in the pool water (seen at `065113-pool-bank2`); not moved.
- The Glade was entered by a scratch save with `zone = words` (not walked through the meadow arch this time); the Story Stage placement and the sun and dog pages were not done; the Glade was not finished.
- The Meadow plant prompt was checked on a scratch save variant with the Seed carried; planting was not redone.
- No frame rate measured; sound not heard (captions only); no pad or touch test. No child playtest.

## 7. Next

- Decide whether Wick's bench, its back rail and the chair move out of the Falls pool (owner decision; reported in 526 and seen again at `065113-pool-bank2`).
- Continue the 11.87 walk from where 527 stopped: Glade sun and dog pages and the Story Stage (order sun → dog → hat), then Pattern Peaks, Lantern Hollow, Pebblecount Cove, the ending.
