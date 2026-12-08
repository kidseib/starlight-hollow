# 11.22 — the lit payoff is fixed by measurement; `golden_bud` is narrowed to renderer work

Date: 8 December 2026
Version: `godot-alpha.11.22`
Branch: `godot-development`
Stamp: `builds/2026-12-08_0645_11.22-dev/`
EXE: **197,089,096 bytes**, SHA-256
`a54dcabbaac091f31c55f5ddc42a1117ca5867ee05af9fef4b22295be0e1826b`

## Verdict

This is a **dev stamp**: the lit payoff now passes, the cold first five does not.
Gameplay, content, captions and the opening arc are unchanged.

- Lit payoff, two cold runs: **17.95 ms** and **17.08 ms** frames, **4.5 ms** and
  **3.8 ms** of script, **23/23 checks, 0 failures** each (was 600.35 ms / 578.25
  / 595.74 with 1 failure).
- First five, two cold runs: **143.17 ms** and **127.11 ms**, two over-budget
  `golden_bud` frames each, **46/46 checks, 0 failures, 0 soft locks**, and both
  runs now report `performance_pass: false`.
- Hidden handoff warmup, measured for the first time: **13.9 s / 15.6 s**.
- Full suite: see the stamp's `suite.log` (48 `ok` lines, 0 `FAIL`, exit 0).

No run is averaged, relaxed or discarded.

## The lit payoff: cause and fix

The probe now prints a per-step cost line for the reveal. The cold run answered
the question outright:

```
PERF payoff total=586.9 write=2.4 lit=0.2 audio=583.8 line=0.5 guide=0.0 ring=0.0
```

**583.8 of the 600 ms was `sound.set_zone("wishing-lights")`.** A zone theme is
19.2 s of 22 kHz audio synthesized sample by sample in GDScript
(`AdventureSound._theme_stream`), and the zone ambience is a 7 s loop built the
same way (`_ambient_stream`). Both were built inside the zone change, so the
lantern's reveal frame paid for the whole song.

The fix is placement, not a cheaper song:

- `AdventureSound.prewarm_themes()` builds a zone's music **and** ambience.
- `Meadow._warm_hidden_views()` awaits one frame so the veil has actually
  painted, then prewarms **`wishing-lights` only** — the zone the reveal
  switches to. Prewarming all three opening zones cost ~2 s of handoff for
  stalls no probe had measured.
- `_ambient_stream()` now caches per zone instead of regenerating on every
  zone change.

Result: `PERF payoff total=4.5 … audio=0.4` and `total=3.8 … audio=0.3`.
The reveal frames are 17.95 ms and 17.08 ms, inside the 22.2 ms budget, with no
visual change.

**Measurement note that cost 11.21 an entire wrong attribution:**
`Performance.get_monitor(Performance.TIME_PROCESS)` in this engine build lags
several frames. It reported **158 ms** and **303 ms** process samples on 12 ms
frames in the same run. Every conclusion drawn from it in 11.21 and the first
draft of 11.22 was unsound; the stopwatch lines (`PERF …`) are authoritative.

## `golden_bud`: what it is not

The spike is a **fixed 127–143 ms across four cold runs** stall on the frame the third sunbeam is
collected, at the authored 59.7° look-up (`camera.rotation.x = 1.0417`), 300
draws, 0.6 ms renderer setup. What the new instrumented probe (`SPIKE_NEW_MESHES`
/ `SPIKE_NEW_MATERIALS`, frustum-aware) and the hide experiments established:

| Probe | Result |
| --- | --- |
| Script work on the frame | `PERF opening_found total=0.6`, `PERF opening_complete total=1.4` |
| 250 first-seen meshes under `star_tree_alpha8` | red herring: **138.07 ms with the whole model hidden**, 191 draws |
| Crown orb `tree_top_star` + `StarHalo` | hidden: **139.49 ms** |
| HUD | hidden: **138.06 ms**, 282 draws |
| Warm the tree's full AABB from the beat pose + 4 sides | **137.48 ms** |
| Warm the exact pitch range up to 1.22 rad | **137.20 ms** (pitch sweep); 137.48 ms was the AABB run |

So the wait is not the Star Tree model, not the crown orb, not the HUD, not
script, and warming the view does not move it. It stays in draw
submission/present at that one frame. It is **repeatable** and therefore still
blocks the gate under the stated rule, even though kidseib2 accepts one-off
spikes.

Kept from the audit-2 work because they are correct on their own terms:

- Lit materials cached in `_build_sky()`; `_apply_lit()` only assigns them.
- `StarlightLanternPlinth` built at boot, hidden in Meadow, shown in Words.
- GateBloom built and warmed at boot; celebration burst warmed.
- The vanished-lit-state experiment stays removed: it made the payoff worse.

## What the independent audit caught

Three findings were real and are fixed here:

- **The warmup froze the last cinematic frame.** The veil was added and then
  ~2 s of synthesis ran synchronously, with the first `await` after it, so the
  child watched a still frame while the handoff was supposed to be covered.
  There is now an `await get_tree().process_frame` immediately after the veil
  and camera are added, before any synthesis.
- **A second over-budget family was in the data and not in the record.** Run 2
  of the first stamp had `mossy_vines` at **77.27 ms** (5.96 s) and **48.91 ms**
  (6.01 s) — the Leafwhisk rescue — alongside the `golden_bud` frame, and the
  stamp said every over-budget frame was `golden_bud`. The record is corrected;
  the rescue stall is not yet diagnosed and is listed as open.
- **The probe called that run a pass.** Its beat list omitted `mossy_vines` and
  `second_pass_bud`, and its total limit is `max(3, 0.1%)`, so a 136 ms frame
  plus a 77/49 ms pair reported `performance_pass: true`. Both stages are in the
  beat list now and both runs report `false`.

Two smaller corrections: the ~46 lines of crown-orb and Star-Tree-model warm
frames are deleted (hiding both left the stall intact, so they were verified
useless), and the probe's stage seed now walks a cached mesh list instead of
re-walking 2,760 nodes on frames it then measures.

## Tooling and correctness fixes

- **`project.godot` still said `godot-alpha.11.21`.** The packaged EXE reported
  the old version even though `godot/VERSION` was bumped; both are 11.22 now.
- **The packaged first-five run segfaulted on exit (139).** The QA spike PNG was
  saved on a `WorkerThreadPool` task that the process never joined. `_finish()`
  now waits for it.
- The first-five probe reports the meshes and materials that were not on screen
  when the stage began, and both probes seed their “seen” set with a frustum
  test, so “new” means “newly rasterized” rather than “was hidden”.

## Remaining work

- `mossy_vines` (Leafwhisk rescue, ~6 s): a 77/49 ms pair in one run, absent in
  others. Not diagnosed.
- The hidden handoff warmup is **13.9–15.6 s**, now printed as
  `PERF warmup total=…` in every run. It is not covered by any gate; it is the
  next thing to attack after the queue item.
- `golden_bud` needs a trace below Godot’s counters — a renderer-level capture of
the first 59.7° up-look (the frame is not CPU, not scene content, and not
affected by any warm view). Until then this stamp stays labelled a dev stamp.
