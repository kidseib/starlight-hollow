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
| `qa_first_fifteen.gd` | **21 checks / 7 failures**, route 44 s, 2 of 3 sunbeams | **21 / 1** first round; **20 / 0** second pass | Before: 21 checks = **20 game checks + 1 probe guard**; 7 reds = **6 game reds** (holding the Leafwhisk at the vines freed only one vine; the rescue, Mossy, third sunbeam and open arch all failed behind it) **+ the probe guard**. First 636 round: 21 / 1, the 1 red was the probe guard only (the probe ended without `_complete()`). Second pass: `_complete()` added at the end; **20 checks, 0 failures** (`logs/after2-first_fifteen.log`). |
| `qa_opening_loop.gd` | **7 / 2** (aborted at the vines after 31 s: `Holding the Leafwhisk frees Mossy Puff on the measure` + probe end) | **12 / 2** (183 s; reaches Words arrival; `LEAFWHISK after rescue=true tangles=0`) | The vines red cleared and the route now walks the vines, the three sunbeams, Grove arrival, the wick, the return and Words arrival. The 2 remaining reds: (a) `The measure walks the last open path to the sky lantern` — `walk_to` stopped 6.6 m short after 71 dodges in Words (`pos=(-36.96,-0.72,-28.49)`, target `(-38,-5.36,-35)`); **second pass diagnosis: real geometry, not the probe (see §9.3) — the Words rim wall blocks the way to the sky lantern**; (b) the probe-end guard that follows the abort. Left declared red. |
| `qa_599_closing_card.gd` | 23 / 0 | 23 / 0 | — |
| `qa_599_desktop_menus.gd` (keyboard/mouse, pad, touch prompt paths) | 23 / 0 | 23 / 0 | — |
| `qa_495_first_guide.gd` | 89 / 0 | 89 / 0 first round; **91 / 0** second pass | First guide text, hint order, lands-open line, layout all still pass. Second pass: the opening-line guard now reads the device-keyed current Meadow line and adds 2 checks (line contains `vines` and `Q:`; pad line has `Left stick`, `B:`, no `WASD`/`Q:`). The clip is the same clip, kept (`logs/after2-first_guide.log`). |
| `qa_579_vines_pointer.gd` | not run | 12 / 0 | Beacon, arrow, guide card still pass. |
| `island_hours` (`tests/island_hours_smoke.gd`) | 290 / 0 headless | 290 / 0 headless | Windowed run (not its mode) failed 37 time-of-day checks; headless run is the valid one and matches the baseline. |
| `qa_636_first_fifteen.gd` (new probe) | 2 of 6 checks pass: first pickup inside a minute, pad vine prompt | **6 / 0** first round; **11 / 0** second pass | Second pass adds: first goal line leaves the card after Mossy wakes, banner does not repeat on a second hook call, plus the banner stills/timings (`logs/probe-banner.log`). |

The probe's `_print_summary` in the before log shows the before state; its
banner checks are expected reds on the base because the banner did not exist.

On `qa_first_fifteen` and `qa_opening_loop`: I did not weaken or change any
check. Both remaining `qa_opening_loop` reds are in the Words half of the
route, after the part this piece changed. The second pass traced the walker's
stop to the Words rim wall (§9.3): a real blocker, declared red, outside 636.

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

## 9. Second pass (same branch, on top of the first round)

Clock: started 10:21, finished before 11:21 (one hour cap). New logs:
`logs/after2-first_guide.log`, `logs/after2-first_fifteen.log`,
`logs/after2-summary.txt`, `logs/probe-banner.log`, `logs/words-walk.log`.
New stills: `stills/after/636-banner-frame0.png`, `636-banner-hold.png`,
`636-banner-late.png`, `636-banner-gone.png` (1920x1050, same pose as
`636-first-sign-done`).

### 9.1 `qa_first_fifteen.gd` now calls `_complete()`

- The before reds were **21 checks = 20 game checks + 1 probe guard**; the 7
  reds were **6 game reds + the probe guard**. The first 636 round left only
  the probe guard (21 checks / 1 red).
- Fix: `_complete()` is called after the last capture, as the other probes do.
  No expectation was relaxed.
- Re-run on the second-pass tree: **20 checks, 0 failures** (`route_seconds=42
  sunbeams=3 spark=true`). The count is 20 now because the guard check is not
  added when `_complete()` has stamped completion.

### 9.2 `qa_495_first_guide.gd` pin updated to the current device-keyed line

- `opening_quest.gd`: `guide_intro_line()` now returns `Move with WASD, look
  with the mouse, and Q: tickle the vines!` (HUD text only; it is not a voiced
  clip). The clip is the same clip, kept.
- `qa_495_first_guide.gd`: the opening-line guard reads
  `game.hud._device_words(game.opening.guide_intro_line())`. Two checks added:
  the line contains `vines` and `Q:`; its pad form contains `Left stick` and
  `B:` and no `WASD` / `Q:`.
- Re-run: **91 checks, 0 failures** (was 89 / 0).

### 9.3 The `qa_opening_loop` Words walker: real geometry, a must-fix blocker

Diagnostic probe `godot/tools/qa/qa_636_words_walk.gd` (`logs/words-walk.log`),
travels to Words, walks the probe's three waypoints, then measures the ground,
colliders and the rim against the sky lantern:

- Legs 1 and 2 of the Words walk reach `(-33, -15)`; the walk to `(-38, -35)`
  stops at `(-36.99, -0.72, -28.46)`, 6.6 m short, after 71 dodges.
- A ray from the child's eye hits `RimWall/RimWall_col` at `(-37, 0, -29)`,
  **0.44 m in front of the child**. Ground profile ahead: `0 m 0.76, 1 m -1.06,
  2 m -1.46, 4 m -2.76, 6 m -4.71` — the plateau lip and then a steep drop.
- `RIM_WALL island=words points=96 walls=1`. Nearest point of the Words rim
  outline to the lantern `DEST (-38, -38)` is **7.50 m**, at `(-35, -31)`;
  `DEST` is **outside** the rim.
- `starlight_lantern.gd:591`: the lantern lights when the child is within
  **5.0 m** of `DEST (-38, -38)` with the wick. Every point inside the rim is
  at least 7.50 m from `DEST`.

**Conclusion:** the walker is not stuck on its own steering. The Words rim
wall (built for `words`, `falls`, `cove` to stop a fall off the south rim)
stands between the playable plateau and the sky lantern's plinth; the lantern
and its `star-lantern-lit` payoff cannot be reached on foot at `4a8b82b`.
Location: Words south rim, around `(-37, -29)`; the lantern plinth sits at
`(-38, -38)` about 4.7 m below the rim. This is a must-fix **outside piece
636** and is not fixed here; `qa_opening_loop` stays **12 / 2** (declared red:
the lantern walk and the probe-end guard).

### 9.4 The banner, still and in motion (1920x1050)

From `logs/probe-banner.log` and the four `636-banner-*` stills:

- **On the frame the sign completes**: `shape.select(answer)` calls
  `_first_done()` synchronously, so `first_done_title='You did it!'` and
  `first_done_timer=2.60` are set on the selection frame; the panel fades in
  over 0.19 s (frame-0 still shows it at low alpha).
- **How long it stays**: timer 2.60 s of play. Probe samples: at
  `t=2381 ms` timer `1.90`; at `t=7035 ms` timer `0.19`; at `t=9006 ms`
  cleared (`title==''`). That run ran at about 10–17 fps on a loaded host, so
  2.6 s of play took ~7 s of wall clock; on a normal frame rate it is 2.6 s.
- **Whether it covers the band**: no. HUD box `(471,148 243x92)` on the
  1152x648 canvas; caption card `(257,405 670x90)`; prompt badge
  `(572,551 40x42)`; guide card `(18,18 307x128)`; guide prompt
  `(393,505 398x38)`; all four intersections `false`. Still `636-banner-hold`
  shows the caption `One sunbeam! Mossy Puff sneezed it out. Two more to
  find!`, the guide card (`Catch the floating sunbeam / 1 of 3 sunbeams lit`),
  the guide pill and the control strip all clear of the banner.
- **What it does overlap**: at this camera pose the banner's right edge sits
  under the world-space arch label `Pebblecount Cove`, which draws over it
  (see `636-banner-hold.png`). Not a band or HUD control, but the banner is
  partly covered there. The panel is translucent, so the sky and trees show
  through it.
- **Whether it repeats inside one save**: no. After it cleared, the probe
  called `game._first_done()` again: `first_done_title=''`, story flag
  `first-sign-done=true`; check passes.
- **Frame cost, honest line**: this host was loaded (spawn idle mean
  31.0 ms, sign idle 56.6 ms in this run), so the banner-run frame numbers
  are not usable for a banner cost claim. The first-round numbers stand: the
  vine poll is 0.649 µs per call; the banner then measured about +0.5 to +1 ms
  in the solve window mean including the one-time `progress.write()`, with no
  repeatable stall — **not proven under 0.2 ms, and not claimed**.

### 9.5 Two cheap checks

- **Does the first goal card come back after it is done?** No.
  `opening_quest.guide_objective()` shows `Free Mossy Puff from the sleepy
  vines` only while `sunbeam_count() == 0` and `rescue_ready` is false. Once
  Mossy wakes (9.2 s) it is `Zap Mossy Puff to wake the sunbeam`; after the
  first sunbeam `Catch the floating sunbeam`; `rescue_ready` and sunbeam
  discoveries are never unset, and `opening_phase` (the only branch that reads
  that line) needs `not opening_ready()`. Probe: after the first sunbeam the
  card reads `Catch the floating sunbeam` / `☀ 1 of 3 sunbeams lit` and the
  check that the first line has left the card passes. After the lands open
  the card only ever shows the open-arch / next-land line. The first line is
  gone for good.
- **Does any prompt show while the child is mid-jump or mid-fall?** Yes, the
  prompt does stay up mid-air. Probe: at the vines with the prompt
  `Q  Take out the Leafwhisk` up, the probe pressed Space and sampled 28
  airborne frames: `PROBE636 midjump air_frames=28 prompt_shown_in_air=28`.
  The action it asks for (Q: switch tool) still works in the air, so the child
  can act on it; the guide card and caption are always up mid-air by design.
  `_update_prompt` has no floor test. Not changed: no prompt in the opening
  asks for something that needs the ground, and hiding prompts mid-jump would
  make them flash off on every hop. Left as a note.

### 9.6 What a child sees at 0, 5 and 20 seconds (after both passes)

- **0 s**: the game view with the card top-left `Sunbeam Meadow / Free Mossy
  Puff from the sleepy vines / ☀ 0 of 3 sunbeams lit`; the guide prompt
  `WASD Move • Mouse Look • Q: tickle the vines` (pad: `Left stick Move •
  Right stick Look • B: tickle the vines`); the control strip at the bottom.
- **5 s**: the first pickup has been taken (`✦`, 3.8 s), the band shows
  `✧ Puff the wind here` near the vines and the prompt `Q  Take out the
  Leafwhisk` sits at the vines.
- **20 s**: the vines are free (9.2 s), Mossy has woken (12.8 s), the card
  reads `Catch the floating sunbeam / ☀ 1 of 3 sunbeams lit`, the caption
  `One sunbeam! Mossy Puff sneezed it out. Two more to find!` is in the band,
  and on the first sign solve the gold-rimmed `You did it! / First sign
  solved` banner sits upper-centre for 2.6 s while the sign's own caption
  `You did it!` is below.

### 9.7 The one thing to fix next in the first minute

Move the sky lantern payoff back inside the playable rim: put the lantern's
plinth / its 5.0 m trigger where the child can stand (or open the Words rim
at the lantern), because at `4a8b82b` the chapter's final step cannot be
finished on foot. It is a must-fix outside 636.
