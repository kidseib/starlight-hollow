# 11.22b — the handoff is 1.9 s shorter, and now it is gated

Date: 8 December 2026
Version: `godot-alpha.11.22` (no bump; this pass changes no content)
Branch: `godot-development`
Stamp: `builds/2026-12-08_1120_11.22b-dev/`

## Verdict

The child's wait from pressing Play to control is **1.9 s shorter**, and the
handoff now fails a run if it grows. It is **not** short: the veil is still
**12.6 s**, and the measurements below say why that number cannot be scheduled
away.

| | 11.22 | 11.22b (cold, two runs) |
| --- | --- | --- |
| Veil after the cinematic | 14,563 ms | **12,595 / 12,744 ms** |
| Press → control (cinematic + veil) | 36,675 ms | **34,765 / 34,927 ms** |
| Same, payoff probe (shorter cinematic) | — | **14,205 / 14,203 ms** |
| First five worst frame | 143.17 / 127.11 ms | **137.98 / 140.02 ms** (run 1 is 10.9 ms slower than 11.22's best; same two `golden_bud` frames, inside the 127–143 spread) |
| First-five over budget | 2 `golden_bud` | **2 `golden_bud`** |
| First-five checks | 46 | **47/47, 0 failures, 0 soft locks** |
| Lit payoff | 17.95 / 17.08 ms | **17.50 / 16.46 ms**, 23/23, 0 over |
| Veil with a warm shader cache | — | **9,550 ms** |

No content, caption, save or opening-arc change. `_apply_lit()` and the plinth
behaviour are exactly as 11.22 left them.

## What was removed, and what it cost

The warmup is a sequence of "render this pose once so its first draw happens
behind the veil" frames. Section stopwatches were added to it (`PERF warm
<name>=ms`) before anything was cut. Cold baseline:

```
audio=571 unhide=3 bursts=3797 ring=7229 labels=235 lessons=115 bud=467 path=1351 hud=153 previews=640 total=14563
```

- **Deleted: the 56-frame golden-bud orbit and pitch sweep** (467 ms). 11.22
  already proved warming that view does not move the stall it was written for
  (137.20 ms warm against 138.07 ms with the model hidden), so it was handoff
  cost with no benefit.
- **Deleted: the crown-orb and Star-Tree-model warm frames** (11.22's own
  follow-up; hiding both left the stall at ~138 ms).
- **Cut: the pose ring from four sides to two** and the path sweep from 144
  frames to 12.
- **Cut: the gate-bloom and celebration particle bursts** (two systems at about
  2 s each). They now warm the first time each effect is actually reached.
  First five on the new build shows no new spike (max 137.98 / 140.02 ms, both
  `golden_bud`).
- **Vsync is disabled for the duration of the covered warm** and restored
  before control, which removed about 1 s of pure per-pose waiting.

## What was tried and rejected, with numbers

- **Warming into a 160×90 `SubViewport` that shares the world** (to keep the main
  camera on the player): **22,449 ms**, worse than 14,563. The extra pass
  re-renders the whole scene every frame and particle pipeline work doubled.
  Reverted, and the reason is a comment in the source.
- **Cutting frames as such**: 206 fewer awaited frames bought about 1 s, because
  the cost is per *first draw*, not per frame. The section totals also swing
  between runs (the ring measured 6.0, 6.5 and 10.5 s across builds with the same
  content), so single-run section deltas are not trustworthy; only totals are.
- **Dropping the bursts** did not reduce the total either; the driver charged the
  same work to the ring's first frame.

**Conclusion for the next pass:** the remaining ~12.6 s is the Meadow's own GPU
first-draw (hundreds of unique meshes) plus driver pipeline work, not scheduler
overhead. The real lever is fewer/merged meshes and shared materials in the
first-view set — an art-pipeline change, not a warmup change. A warm shader cache
already halves the second-launch wait (9,550 ms).

## The new gate

`godot/world/qa_first_five.gd` now measures and gates the handoff:

- `Meadow` records `warmup_ms` (veil) and `time_to_control_ms` (press → control)
  and prints `PERF control total=… veil=… started=…`.
- `WARMUP_BUDGET_MS = 13000` and `CONTROL_BUDGET_MS = 35000` are the ceilings —
  not targets. They are set just above today's measured state so a regression
  fails the run instead of passing silently; the target remains ≤2.5 s of veil.
- The probe emits one check ("Handoff: veil … press to control …") and folds
  `handoff_pass` into `performance_pass`. Both runs: 47 checks, 0 failures,
  `handoff_pass: true`, `performance_pass: false` (the `golden_bud` cadence).
- `beat_stage_max_ms` is now the per-stage **map** its name promised; it shipped
  as a single float, so a reader looking up `mossy_vines` found nothing. The
  single value stays as `beat_max_ms`.

## `mossy_vines`: what the pair is

Run 2 of 11.22 carried a **77.27 ms** frame at 5.96 s and **48.91 ms** at 6.01 s
in the `mossy_vines` stage — two adjacent frames, so a cadence under the owner
rule. That stage begins when the Leafwhisk rescue completes: `_on_rescue_cleared`
switches Mossy to its celebrate animation (`mossy_creature.react("celebrate")`),
sends it home and speaks a line. The script handlers were already 0.6–1.4 ms on
comparable frames, so the cost is the creature's first animated pose draw, not
the logic. It did **not** recur in the four runs since (all four show only
`golden_bud` over budget), which matches a first-use compile rather than a
per-frame cost. Not proven: it needs a spike capture at 5.96 s, and the probe only
captures the first over-budget frame, which is always the golden bud.

## Record fixes

- `beat_stage_max_ms` map (above).
- The stamp's build time now matches the EXE it contains.
- The three `SUITE PASSED` quotes (this pass's stamp, the 11.22 iteration doc
  and the 11.22 stamp) are replaced with what the artifacts contain: "48 `ok`
  lines, 0 `FAIL`, exit 0". The first audit of this pass caught that only one of
  the three had actually been changed, and that the 11.22 stamp's build time
  still contradicted its EXE; both are fixed and checked against the files.
- The iteration doc's "~135–145 ms" is corrected to the measured 127–143 ms span.
- `MISSION_STATE.md`'s header (HEAD, version, milestone) and `HANDOFF.md`'s
  "current packaged proof" line now point at this pass.

## Stamp drift (stated, not hidden)

The EXE in `builds/2026-12-08_1120_11.22b-dev/` was built before the follow-up
commit that starts `Meadow.warmup_ms` at `-1`, so inside that artifact a run with
`--qa-no-warmup` would still report veil 0 and satisfy the handoff gate. Every
number in this document comes from that EXE, and a run that does warm is
identical either way. The fix is in source at HEAD; the artifact is not rebuilt
for a one-line default.

## Not proven

- No human, child, controller or touch review. The veil is shorter, not short.
- The celebration's first emit is now unwarmed; the first-five route does not
  reach a star, so a hitch there would not have been seen by this pass's runs.
- The 9,550 ms warm-cache number is one run, not two.
