# 11.22 — draw attribution retired: the noise is bigger than any group

Date: 8 December 2026
Version: `godot-alpha.11.22` (the build reports this; the pass is named the same)
Branch: `godot-development`

## Verdict

Part A ran its 60 minutes and **did not find a group outside the noise**. This
retires the "find the expensive draw group and merge it" line of attack with
numbers rather than another resource cut. Part B (the chapter 2 want-chain) was
**not** attempted, because a spoken ask needs baked clips and this machine cannot
record them; the scope is written down below so the next pass can start from it.

## What was added (committed, re-runnable)

- **`--qa-hide=primitives,props,labels,emitters,sprites,hud`** in
  `godot/world/meadow.gd`. It hides a draw group after the scene is built and
  before the warm. Verified working: `--qa-hide=hud` hides the HUD and breaks the
  probe's own readouts (8 checks, 8 failures), which is also why HUD is not a
  usable group for this probe.
- **`QA_SHOT_DIR=<dir>`** captures `veil.png` (the frame the child actually
  stares at) and `control.png` (the first control frame). Both are in the stamp's
  `screenshots/`; the veil is a flat near-black screen, which is the point.

## Why no pair was measured

First-draw cost happens **once per process**. A hide/show pair inside one run
measures steady-state draw cost, which is not the 12.6 s; and flipping the switch
mid-warm cannot re-create a first draw. The only comparable measurement is
cold-run against cold-run, and today's five clean cold runs on effectively
identical configuration measured:

| Run | Veil | Press → control | Worst frame | Over budget |
| --- | --- | --- | --- | --- |
| 11.23 stamped 1 | 12,594 ms | 34,732 ms | 137.50 ms | 2 |
| 11.23 stamped 2 | 12,731 ms | 34,863 ms | 142.54 ms | 2 |
| today, primitives hidden | 16,550 ms | 38,654 ms | 138.16 ms | 2 |
| today, props hidden | 17,418 ms | 39,583 ms | 148.15 ms | 2 |
| today, clean baseline | **5,439 ms** | **27,655 ms** | **14.68 ms** | **0** |

The spread is **5,439–17,418 ms, a factor of 3.2**, with the *hidden* runs
slower than both the stamped pair and the clean baseline. No group effect of any
plausible size can be resolved against that. The honest statement is: **the warm
frame submits ~1,700 draws and the first-draw cost is not attributable to any
group this harness can isolate.** It is also not stable run to run — it depends
on machine state (driver cache, background load), which is why five attempts at
this number have disagreed.

A second, worse surprise in the same table: the clean baseline run had **zero
frames over budget** and a 14.68 ms worst frame, with no `golden_bud` spike at
all. That stall is still real — it appears in most runs at 137–148 ms — but it is
not deterministic per launch, and a single green run must never be read as a fix.

## What this means for the 12.6 s

The number that stands is the *range*: a cold start puts the child behind a
near-black veil for **5.4–17.4 s**, most often around 12–13 s, before a 17.8 s
cinematic already counted separately. No scheduler change (11.22b) and no
resource cut (11.23) moved it, and it cannot be attributed per group. The next
attempt must change the rendering architecture (fewer draw calls per frame by
construction, or a cheaper renderer), not tune what is drawn.

## Part B — not attempted, and why

A second ask-playoff chain needs, at minimum: one new friend line asking for a
concrete thing, a hint escalation, a success line, and captions — all of which
the project's first rule requires to be **baked clips**, and no clip can be
recorded here. Reusing an existing clip out of context would break the "everything
spoken, captions mirror the clip" contract, so the chain was not faked.

What the next pass needs, in order: pick the ask from the existing physical
vocabulary (carry/pour/light/trace), write the three line ids, bake the clips,
add them to `docs/VOICE.md`, then build the chain on `opening.gd`'s pattern and
extend `qa_opening_loop.gd` to time it cold with the same visibility and
interactions-per-minute metrics as chapter 1.

## Gate

Unchanged and honestly red: `WARMUP_BUDGET_MS = 2500`, `CONTROL_BUDGET_MS =
22000`. Today's clean run (5,439 / 27,655) still fails the veil ceiling; the
stamped pair fails both.

## Not proven

- No human, child, controller or touch review.
- No group attribution; no MultiMesh attempt (there was nothing to justify one).
- The 5.4 s run was not repeated — it is evidence of variance, not a new state.
