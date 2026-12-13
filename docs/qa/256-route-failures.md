# 256 — the eight checks the walking route still failed

Work toward 11.57. **No build was cut**: `godot/build/windows-11.56-final/` was
not opened for writing, the version is still `godot-alpha.11.56` in `godot/VERSION`
and `godot/project.godot`, and no save key or save format moved.

Start: `HEAD = origin = b3fc12c5b8c90c1942d5f0bcd9054f1e9cb010ff`, branch
`godot-development`, tree clean.

**Result: 7 of the 8 are green at 1920x1080 and at 1152x648. The eighth (the
veil) is a real cost, not a wrong number, and it is left failing.**

| # | Check | Kind | Now |
| --- | --- | --- | --- |
| 1 | The packaged cold open plays its two authored lines | test fault | green |
| 2 | The packaged tree snore and leaf cue fire | test fault | green (re-pointed) |
| 3 | Holding the Leafwhisk frees Mossy Puff on the route | test fault | green |
| 4 | The route wakes the first sunbeam | same cause as 3 | green |
| 5 | Three sunbeams complete the opening on the route | same cause as 3 | green |
| 6 | The route carries all three sunbeams | same cause as 3 | green |
| 7 | The Grove arch is open at the end of the route | same cause as 3 | green |
| 8 | Handoff: veil 2640 ms (ceiling 2500) | game cost | **still red** |

## 1. The eight names, read from a real run

Two fresh runs on `b3fc12c` before any change, at 1920x1080 and at 1152x648,
wrote `47` checks and `8` failures each, with every fallback and soft-lock
counter at 0. The names are the eight above, in route order; the eighth carries
the measured milliseconds, which differ by run.

| | 1920x1080 | 1152x648 |
| --- | --- | --- |
| Checks | 47 | 47 |
| Failures | 8 | 8 |
| `look_fallbacks` / `move_fallbacks` | 0 / 0 | 0 / 0 |
| `pitch_ceilings` / `soft_locks` / `teleports` | 0 / 0 / 0 | 0 / 0 / 0 |
| `turn_injections` | 22 | 22 |
| Veil | **2640 ms** | **3827 ms** |

Logs: `docs/qa/256/before-*.log`. The eight are exactly the eight named in the
brief, so that list was complete and correctly worded.

## 2. Checks 1 and 2 — the cold-open beat was retired, the route still asked for it

**What the checks want.** `cold_open_lines.size() >= 2` and
`cues_seen` contains `snore` and `leaf`. Both read `ColdOpen.line_ids` and
`ColdOpen.cues_seen`, which are filled only by cues and lines the content
authors under `zones.meadow.opening.cold_open`.

**What they got.** `cold_open_lines = []` and `cold_open_cues = []` in every
run, before and after 253. `cold_open.fired` is `true`, so the beat object
starts; it has nothing to play.

**Why.** Piece 175 replaced the opening with the story spine and emptied that
block on purpose. Its note says so in a table ("The old cold open contradicted
the spine, so it was replaced, not kept") and gives a reason per retired line;
the shipped block today is `{"at": 3.8, "duration": 0.6, "lines": [],
"cues": []}`. The suite asserts it too: `opening_smoke` checks
`game.cold_open.start_at > 0.0 and not game.cold_open.has_content()`. What the
opening really plays before control is `catalog.cinematic`: two lines,
`story-open-one` and `story-open-two`, at 0.4 s and 2.0 s.

**Verdict: both checks are test faults.** The game does what 175 designed; the
route measured the retired beat and could never pass again.

**What changed.**

- `godot/world/intro_cinematic.gd` — a new `lines_spoken: Array[String]`, cleared
  in `play()` and appended in `_speak_cold_open()`. Three lines of evidence; no
  timing, timing order, voice, caption or layout changed. Before: no record of
  which opening lines were spoken. After: the ids, in order.
- `godot/world/qa_first_five.gd` — check 1 now asks for the two lines the
  content authors, compared against that record. Check 2's subject (the tree
  snore and the leaf) is gone from the content, so it now asks the invariant that
  survives: **every cue the content authors fires.** Today that is 0 authored and
  0 fired; a cue that is authored and dropped still fails it.

**Nothing a player sees changed.** The route's own print is
`FIRSTFIVE OPENING spoken=story-open-one,story-open-two authored=story-open-one,story-open-two`.

**The rejected alternative.** Restoring the two cues would make the old check
name true again, and the drawing code for `snore` and `leaf` is still in
`intro_cinematic.gd`. It was rejected because `opening_smoke` asserts that the
shipped beat carries **no content**: adding cues would turn a green suite entry
red to fix a route check. The dead cue code is noted at the end.

## 3. Checks 3–7 — one stand, one hold, three vines

**What the check wants.** `game.opening.rescue_ready`, which becomes true when
`tangles` is empty. A vine fills only when it is `best` (nearest) **and within
5.8 m of the player's camera** and the child holds zap with the Leafwhisk;
progress runs at 1.35/s, so one vine needs 0.74 s of holding.

**What the route did.** It walked to `_ground_at(-7.8, 15.2)` with a 3.0 m
tolerance, turned to `tangles[0]`, and held E for 300 frames (5 s) without
moving. Traced (`--qa-256-rescue-debug`, `docs/qa/256/rescue-trace-before.log`):

```
n=421 player=(-7.059, -0.956, 17.779) cam=(-3.786, -0.564, 19.788) whisk=true held=true
      tangles= d=7.19 p=0.00  d=4.30 p=0.11  d=7.23 p=0.00
n=451 ... d=7.20 p=0.00  d=4.19 p=0.79  d=7.24 p=0.00
n=461 ... d=7.20 p=0.00  d=7.24 p=0.00      <- the 4.30 m vine cleared
n=501 ... d=7.20 p=0.00  d=7.24 p=0.00      <- and never moved again
```

The player stands still for all 5 s. One vine is 4.30 m from the camera and
fills to 1.0. The other two are **7.20 m and 7.24 m** from the camera — past the
5.8 m reach — so their progress stays at 0.0 and `rescue_ready` never becomes
true.

**Why the five fail together.** `opening_quest.collect()` refuses
`meadow-sunbeam-mossy` while `not rescue_ready`, so the first sunbeam cannot be
woken; with two of three sunbeams, `opening_ready()` is false, the count is 2, and
the Meadow's Grove arch stays locked. One harness fault, five red checks.

**Verdict: test fault.** The game's verb is "hold the Leafwhisk near leaves", and
a child walks from vine to vine. The route stood once and held at a spot that
only reaches one of the three.

**What changed.** `godot/world/qa_first_five.gd` — the single 5 s hold became a
loop: while vines remain (at most 6 rounds), walk to the nearest remaining vine
(1.2 m tolerance, 8 s cap) with E still held, then hold for 90 more frames
(1.5 s). Nothing about the reach, the rate, the camera radius or the check
changed.

**Before / after, in numbers.**

| | Before | After |
| --- | --- | --- |
| Route stands at the vines | 1 | up to 3 (one per vine) |
| Vines cleared | 1 of 3 | 3 of 3 |
| `rescue_ready` | false | **true**, `tangles=0` |
| First sunbeam | refused by `collect()` | woken by a real zap |
| Sunbeam count | 2 | **3** |
| Grove arch | locked | **open** |
| `route_complete` | false | **true** |

**Nothing a player sees changed for checks 3–7**: game code for the rescue is
untouched. The walk costs 1 more `turn_injection` at 1920 (22 → 23) and 2 at
1152 (22 → 24); fallbacks stay 0.

## 4. Check 8 — the veil, which is real

**What it wants.** `warmup_ms <= 2500`: the child reaches control in under 2.5 s
of hidden first-view warmup. The bar is a ceiling a child would accept, not
today's number, and it was not moved.

**What it got.** 2640, 2881 and 3310 ms at 1920x1080 across three runs today,
and 3827 and 3220 at 1152x648. The same code path varies by 670 ms run to run on
this machine, so the check is red every time at 1920 and at 1152, but by
different margins.

**Why it is real.** The warmup sections of the last run (1920x1080):

| Section | 1920x1080 | 1152x648 |
| --- | --- | --- |
| turn (two warm camera poses) | **1509** | **1513** |
| sprites (20 copies, one frame) | **1171** | **999** |
| labels (one frame per Label3D) | 417 | 440 |
| hud / previews / unhide / ring / audio | 150 / 37 / 12 / 6 / 7 | 211 / 34 / 11 / 5 / 6 |
| **total** | **3310** | **3220** |

Two stages are 81% of it, and both were measured before as cost that cannot be
removed, only moved: 181 tried four ways to warm the turned view and moved the
frame from 541 to 447 ms and no further; 208 removed the stage outright and the
HUD stage rose by 2.4 s with control unchanged, and tried four sprite copies
instead of twenty and saw the stall return inside the walk. Trimming `labels`
(the next largest) would save at most ~400 ms, which does not close a 810 ms gap
at 1920 or a 720 ms gap at 1152.

**Verdict: a real game cost, not a stale number, and not fixed.** It needs a
performance piece with its own measurement loop (cut a stage, then prove no
first-draw stall moved into the walk), which is not this piece's job. 248's audit
recorded the same bar failing at 2747 ms.

## 5. The route after the fixes, both sizes

| | 1920x1080 | 1152x648 |
| --- | --- | --- |
| Checks | 47 | 47 |
| Failures | **1** (the veil) | **1** (the veil) |
| Veil | 3310 ms | 3220 ms |
| Press to control | 5850 ms (cap 22000) | 5157 ms (cap 22000) |
| `look_fallbacks` / `move_fallbacks` | 0 / 0 | 0 / 0 |
| `pitch_ceilings` / `soft_locks` / `teleports` | 0 / 0 / 0 | 0 / 0 / 0 |
| `turn_injections` / `pitch_injections` | 23 / 4 | 24 / 4 |
| `route_complete` | true | true |
| `beat_gate_pass` | true | true |
| Frames / seconds | 2280 / 25.27 | 2338 / 21.63 |

`route_complete` is computed before the handoff check is added, so it reports
the walk, not the perf bar; the run's exit code is 1 because of check 8.

Both sizes were run once after **all** the edits, not once per edit. The causes
were proven on the before-runs and the rescue trace; checks 1–2 depend only on
the opening record and checks 3–7 only on the rescue walk, so the two groups are
independent.

Logs `docs/qa/256/after-1920x1080.log`, `docs/qa/256/after-1152x648.log` and their
`first_five.json`.

## 6. The suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/256-suite` on the working tree of
this piece, `docs/qa/256/suite-summary.txt`:

```
suite run 2026-12-13 21:32:54 UTC
commit=b3fc12c5b8c90c1942d5f0bcd9054f1e9cb010ff
tree=dirty
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**71 entries, 3,252 pass-lines, 0 fail-lines, exit 0** — the same entry count and
the same pass-line count as 255, so nothing was added, removed or renumbered.
`tree=dirty` is this piece's untracked note and logs while the suite ran; the
tracked change is exactly what this commit holds.

No entry was added, deleted, weakened or renumbered. `qa_first_five` is not a
suite entry (it is the packaged route), and the two scripts this piece changed
are not suite entries either. `opening_smoke` still asserts the shipped cold
open carries no content, and it is green.

## 7. Files

| File | Change |
| --- | --- |
| `godot/world/intro_cinematic.gd` | records the ids of the opening lines it speaks |
| `godot/world/qa_first_five.gd` | checks 1–2 read the shipped beat; the rescue walks to each vine |

Evidence: `docs/qa/256/` (both route logs, both JSONs, the rescue trace).

## 8. Not proved, and open

- **The veil still fails** (see §4). A performance piece has to cut the sweep,
  not the check.
- **The dead cue code.** `intro_cinematic._cold_open_cue`, `_show_snore` and
  `_drop_leaf` handle a `snore` and a `leaf` cue that no content authors now.
  Nothing calls them; deleting them is a cleanup, not a route fix.
- **Nobody played it.** Every input is injected; no pad, touch or child.
- **One machine, one adapter** (AMD Radeon Graphics), one run per size after the
  fixes, and the veil varies by up to 670 ms between runs of the same tree.
- **A child who stands still** at 2.7 m from Mossy still frees only the nearest
  vine, because the reach is measured from the camera 3.6 m behind her. That is
  the shipped rule and this piece did not change it; the route now walks as a
  child would. Whether a standing child *expects* to reach all three was not
  measured.
