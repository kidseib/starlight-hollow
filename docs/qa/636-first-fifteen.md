# Piece 636 — the first fifteen minutes

Branch `636-onboarding` off `godot-development` at `4a8b82b`, in worktree
`build/worktrees/636-onboarding`. No build, no export. `godot/VERSION`,
`MISSION_STATE.md` and `docs/qa/build-*` untouched. No new system, story,
quest, art or sound asset: only text, timing, reach, conditions and HUD flow
of what existed. Record: this file. Evidence: `docs/qa/636/` (`stills/before`,
`stills/after`, `logs/`). Probe: `godot/tools/qa/qa_636_first_fifteen.gd`.

**No person has played this yet.** The numbers come from an automated probe
that drives the real Play path and real input at 1920x1050 D3D12; the child's
eye and hand are still the open question.

## 0. What the first minutes looked like at `4a8b82b` (measured)

Probe `qa_636_first_fifteen.gd` on the clean base (`logs/probe-before.log`,
`stills/before/`). Times are seconds after control.

- 0.0 s card `Sunbeam Meadow | Free Mossy Puff from the sleepy vines | ☀ 0 of 3
  sunbeams lit | WASD Move • Mouse Look • Q: Leafwhisk tickles vines`.
- 3.9 s first pickup (`✦` taken on the path to the vines — inside a minute
  before and after). 3.3 s hint `✧ Puff the wind here` appears in the band.
- At the vines there was **no prompt at all** (`at_vines_prompt=''`): the old
  `Q  Hold ✦ on the vines` line sat inside the non-opening branch and never
  showed in the opening arc, and it described the wrong action anyway (no
  hold, no click: the Leafwhisk tickles by itself while you stand in reach).
- **The first task stalled.** With the Leafwhisk out and the child standing at
  the vines, only the nearest vine cleared; the other two were outside the
  5.8 m reach because that reach was measured from the **camera** 3.5 m behind
  the child. The probe stood there for 10 s and timed out; the vines only
  finished at **25.1 s**, when the walk toward Mossy Puff moved the child
  closer. The same cause is the whole of `qa_first_fifteen`'s 7 reds and the
  `qa_opening_loop` abort (`LEAFWHISK at=(-6.0, -1.0, 18.0) tangles=3
  nearest=5.07 plan=4.60 range=5.80`, then `after rescue=false tangles=2`).
- The one-time controls hint (`Move with WASD, look with the mouse, and click
  to fire at the sunbeam!`) landed at 19.0 s, after the child had already
  pressed Q, and it sat in the same band as the persistent guide prompt.
- On a pad the guide prompt read `Left stick Move • Right stick Look • **Q:**
  Leafwhisk tickles vines` — `_device_words` replaced `Q  ` (two spaces) but
  not `Q:`.
- On the first sign solve the screen showed the caption `You did it!` from the
  sign's own praise clip, a gold ring and sparkles, and no separate banner.

## 1. What changed

1. **The first task works from one stand and reads on screen** (`opening_quest.gd`,
   `meadow.gd`).
   - Tickle reach is now measured from the **child** (`player.global_position`)
     and is **5.0 m** (was 5.8 m from the camera). The gold reach ring is drawn
     at the same 5.0 m (was 5.7). Same three vines, same completion condition,
     same reward. Standing at the knot now clears all three in about 1 s.
   - At the vines, and only there, the opening arc now shows one prompt:
     `Q  Take out the Leafwhisk` — and only while the Leafwhisk is stowed. With
     it out, the gold ring shows the reach and the band stays empty.
   - The old wrong line `Q  Hold ✦ on the vines` is gone (replaced everywhere
     by the same condition: at the vines, whisk stowed, `Q  Take out the
     Leafwhisk`).
2. **Plainer guide text, same pinned promises** (`opening_quest.gd`, `hud.gd`).
   - Guide prompt step 0: `WASD Move • Mouse Look • Q: tickle the vines`
     (was `… Q: Leafwhisk tickles vines`; still contains Move, Look, Q).
   - Step 2: `… Click: zap the golden bud` (was `… Click: zap bud`).
   - `_device_words` now maps `Q:` to `B:` on a pad and `↻:` on touch. Pad guide
     prompt: `Left stick Move • Right stick Look • B: tickle the vines`.
3. **One controls line at a time** (`hud.gd`). While the one-time hint is in the
   band, the small guide prompt pill is not drawn; it returns when the hint
   goes. Before and after still `636-at-vines`: before shows the guide pill and
   a hint stacked; after shows only the band line.
4. **One clear "you did it" at the first completion** (`meadow.gd`, `hud.gd`).
   - New HUD banner `You did it!` / `First sign solved`: one gold-rimmed panel
     at the upper middle (30% height), fades in 0.19 s, holds, clears itself
     after 2.6 s. Its glyphs and sizes (34, 40 px) are added to the existing
     warm-up glyph pass, so no first-draw glyph cost.
   - Fires once per save on the **first sign completed** (either the Shape
     Station `_complete` path or any `LessonStation` `_complete_lesson` path),
     guarded by `progress.story["first-sign-done"]`, so it never repeats.
   - Tied to the 634 loop: the same moment plays the existing 634 soft
     `milestone` clip (two low notes) through the zone's `AdventureSound`,
     beside the existing win sound, sign ring and sparkles. Same words as the
     shape station's own praise caption (`You did it!`), so caption and banner
     agree. No new sound asset.
5. **Nothing else was changed**: pickups, counts, rewards, saves (other than
   the one `first-sign-done` story flag), speech clips, caption text and order
   are untouched.

## 2. The first minute now (after, `logs/probe-after.log`)

Same probe, same fresh save, same Play path, same poses:

| Moment | Before | After |
|---|---|---|
| Control | 0.0 s | 0.0 s |
| First pickup (`✦`) | 3.9 s | **3.8 s** |
| Prompt at the vines | none (`''`) | **`Q  Take out the Leafwhisk` at 3.9 s, as the child reaches the vines** |
| Vines free after Q | 25.1 s, only after walking away | **9.2 s (about 1 s of standing)** |
| First sunbeam (Mossy) | not reached in the 10 s hold (walked on) | **12.8 s** |
| First sign solved, banner | 29.5 s, no banner | **19.5 s, `You did it! / First sign solved`, cleared after 2.6 s** |
| Guide prompt on pad | `… Q: Leafwhisk tickles vines` (Q on a pad) | `Left stick Move • Right stick Look • B: tickle the vines` |
| Lines in the first 19 s (timeline) | 14 events: card, 3 captions, hint x2, pickup, vine prompts, sunbeam card | 18 events, one of them the new vine prompt and one the sunbeam card; no caption or line was added |

After timeline head: `0.0 card`, `0.6 caption "The way north is shut…"`,
`3.6 hint "Puff the wind here"`, `3.9 prompt "Q Take out the Leafwhisk"`,
`4.1 FIRST_PICKUP`, `4.2 caption "Light it and the path opens…"`, `7.7 caption
"Take what the light leaves…"`, `9.8 card "Zap Mossy Puff…"` + `VINES_FREE`,
`13.5 card "Catch the floating sunbeam…"`, `19.2 FIRST_SIGN`, banner.
The later one-time controls hint and "The first lantern is dark…" line were
still queued behind speech in both runs; they arrive when speech is quiet
(pinned by `qa_495_first_guide`, 89/0).

## 3. Stills (1920x1050, same camera poses, `docs/qa/636/stills/before|after/`)

`636-spawn`, `636-first-pickup`, `636-at-vines`, `636-vines-free`,
`636-first-sunbeam`, `636-at-sign`, `636-first-sign-done`.

Looked at (downscaled previews of the full PNGs): `before/636-at-vines` (guide
prompt pill visible beside the hint line), `after/636-at-vines` (the guide
prompt pill is hidden while the hint owns the band), `before/636-first-sign-done`
(no banner), `after/636-first-sign-done` (banner `You did it! / First sign
solved` centred above the caption). The new `Q Take out the Leafwhisk` prompt
is in the timeline log; it is not in the `at-vines` still because the
contextual `Puff the wind here` hint owned the band at that pose.
Not viewed: the other five pairs were captured but only checked for size
(1920x1050) and existence.

## 4. Frame cost

Probe `qa_636_first_fifteen.gd`, 1920x1050 D3D12 windowed, vsync on, same
machine; `FRAMES636` lines in both probe logs.

| Sample | Before mean / p95 / max ms, over 22.2 ms | After mean / p95 / max ms, over 22.2 ms |
|---|---|---|
| spawn idle (38 frames) | 21.58 / 36.17 / 50.53, 3 (noisy run) | 16.11 / 17.43 / 23.11, 1 |
| sign idle (before solving) | 15.43 / 16.64 / 17.38, 0 (42) | 16.17 / 17.39 / 18.08, 0 (41) |
| first sign solve window (40 frames, banner in after) | 14.96 / 17.06 / 17.82, 0 (42) | 16.68 / 20.48 / 24.05, 1 (38) |

- The one per-frame addition is the vine prompt check `_at_vines` (at most
  three distance checks, only while no other prompt is up in the opening):
  measured **0.649 µs per call** (10,000 calls in the probe) = **0.00065 ms per
  frame**.
- The banner draws only while its 2.6 s timer runs: one panel and two strings
  at warmed glyph sizes, plus one float timer step per frame. In the final
  after run the solve window mean is **+0.51 ms** over its own sign idle; in the
  before run the same window was **−0.47 ms** under idle. The host was noisy
  (other Godot builds running; spawn runs varied 16–22 ms mean), and the single
  24.05 ms frame in the after window is the frame that also does the one-time
  `progress.write()` for the `first-sign-done` flag. So: the per-frame poll is
  measured far under 0.2 ms; **I cannot prove the banner's draw is under
  0.2 ms on this host** — the measured window difference is about +1 ms in the
  mean including the save write, with no repeatable stall.
- The vines event window is not comparable before/after (before got stuck for
  8 s in it: 444 frames, 246 over 22.2 ms; after ends in 112 frames, 3 over).
- No tween was added for the banner.

## 5. Checks (counts, before → after)

Logs in `docs/qa/636/logs/`, `before-summary.txt`, `after-summary.txt`.

| Check | Before (`4a8b82b`) | After | What the reds are |
|---|---|---|---|
| `qa_first_fifteen.gd` | **21 checks / 7 failures**, route 44 s, 2 of 3 sunbeams | **21 / 1**, route 41 s, 3 of 3 sunbeams | Before: holding the Leafwhisk at the vines freed only one vine; the rescue, Mossy, third sunbeam and open arch all failed behind it. After: every gameplay check passes. **The 1 remaining red is the probe's own missing `_complete()` call**: `qa_first_fifteen.gd` ends at `_capture("first-fifteen-gate")` without calling `_complete()`, so `qa_base`'s completion guard always fails on this probe, before and after. Left untouched (not a gameplay check). |
| `qa_opening_loop.gd` | **7 / 2** (aborted at the vines after 31 s: `Holding the Leafwhisk frees Mossy Puff on the measure` + probe end) | **12 / 2** (183 s; reaches Words arrival; `LEAFWHISK after rescue=true tangles=0`) | The vines red cleared and the route now walks the vines, the three sunbeams, Grove arrival, the wick, the return and Words arrival. The 2 remaining reds: (a) `The measure walks the last open path to the sky lantern` — `walk_to` stopped 6.6 m short after 71 dodges in Words (`pos=(-36.96,-0.72,-28.49)`, target `(-38,-5.36,-35)`), the probe's dodge walker stuck on Words scenery, not touched by this piece; (b) the probe-end guard that follows the abort. Before, this probe never got past the vines, so the Words walker was not reached. |
| `qa_599_closing_card.gd` | 23 / 0 | 23 / 0 | — |
| `qa_599_desktop_menus.gd` (keyboard/mouse, pad, touch prompt paths) | 23 / 0 | 23 / 0 | — |
| `qa_495_first_guide.gd` | 89 / 0 | 89 / 0 | First guide text, hint order, lands-open line, layout all still pass unchanged. |
| `qa_579_vines_pointer.gd` | not run | 12 / 0 | Beacon, arrow, guide card still pass. |
| `island_hours` (`tests/island_hours_smoke.gd`) | 290 / 0 headless | 290 / 0 headless | Windowed run (not its mode) failed 37 time-of-day checks; headless run is the valid one and matches the baseline. |
| `qa_636_first_fifteen.gd` (new probe) | 2 of 6 checks pass: first pickup inside a minute, pad vine prompt | **6 / 0**: + banner shown, banner clears, pad guide prompt uses B | — |

The probe's `_print_summary` in the before log shows the before state; its
banner checks are expected reds on the base because the banner did not exist.

On `qa_first_fifteen` and `qa_opening_loop`: I did not weaken or change any
check. Both remaining `qa_opening_loop` reds are in the Words half of the
route, after the part this piece changed; the walker stops 6.6 m from the
target after 71 dodge attempts, which is a waypoint/scenery problem of that
probe in Words, and it was hidden before because the run died at the vines.

## 6. Rejected or left alone, and why

- **Rewording the pinned lines**: the one-time controls line `Move with WASD,
  look with the mouse, and click to fire at the sunbeam!`, the objectives
  `Free Mossy Puff from the sleepy vines`, `Catch the floating sunbeam`, `Look
  up and zap the golden bud`, `The lands are open! Follow an arch`, the title
  `Sunbeam Meadow`, the step `☀ N of 3 sunbeams lit`, the control strip and the
  edge pill `Guide` are all pinned by `qa_495_first_guide`, `qa_579_vines_pointer`,
  `qa_581_*` and `qa_599_desktop_menus`. Left untouched. The controls line is
  also the one first-minute line that still disagrees with the card (it says
  "click to fire at the sunbeam" while step 0 is Q on the vines): that text
  needs a matching voiced clip and a new guard expectation, so it is flagged
  here, not bent.
- **A second prompt for "stand near the vines" while the Leafwhisk is out**:
  rejected; the gold ring shows the reach and a second line would stack with
  the guide prompt.
- **A new sound or particle for the first sign**: rejected; reused the 634
  `milestone` clip and the existing sign ring/sparkles and win sound.
- **A general prompt debounce in `set_prompt`**: rejected; guards read
  `prompt_text` on the same frame as an input, and the `Turn… / Click…` change
  at Mossy is the aim help reacting to the look, not a timer bug.
- **Changing speech clips, captions or the queue order**: out of scope (voiced
  content); untouched.
- **Moving pickups or the vines closer**: not needed; the first pickup is
  already 3.8 s from control on the path to the vines.

## 7. Not proven

- No person has played this; no ear or hand check. One automated probe run
  each (plus extra after runs for frame sampling) on one desktop.
- The `You did it!` banner was captured and read in one still; a child's
  reaction and the banner's overlap with real HUD states (menus, celebration
  book, photo mode) were not checked.
- Only the Meadow first minutes were measured. The first-sign banner and the
  `first-sign-done` flag also fire in other lands through `_complete_lesson`;
  no other land was walked by hand for this.
- `qa_opening_loop` still ends red in Words (walker stuck 6.6 m short); the
  Chapter 2 half and the payoff of that probe were not reached in this run.
- The banner draw cost is not proven under 0.2 ms (see section 4); the
  per-frame poll is measured at 0.00065 ms.
- Pad and touch prompts were checked as text transforms only (`_device_words`),
  not with a real controller or touch device.
- No full 124-entry gate, no export, no build. `godot/VERSION` and
  `MISSION_STATE.md` are not touched on this branch.
- The success caption on the shape station says `You did it!`, so the banner
  repeats those two words with `First sign solved` under them; not seen in
  motion.

## 8. Files changed

- `godot/world/adventure/opening_quest.gd` — child-based 5.0 m tickle reach,
  ring 5.0 m, guide prompt wording (`Q: tickle the vines`, `Click: zap the
  golden bud`).
- `godot/world/meadow.gd` — `_at_vines`, vine prompt in the opening arc and
  outside it (`Q  Take out the Leafwhisk`, whisk stowed, at the vines),
  `_first_done` on the first sign (`_complete` and `_complete_lesson`).
- `godot/ui/hud.gd` — `first_done()` banner and its draw/clear, guide prompt
  hidden while the hint is up, `Q:` device words, glyph warm sizes 34/40.
- `godot/tools/qa/qa_636_first_fifteen.gd` — new probe.
- `docs/qa/636-first-fifteen.md`, `docs/qa/636/`.
