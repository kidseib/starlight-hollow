# 11.22 — chapter 2 measured, and the veil's variant count

Date: 8 December 2026
Version: `godot-alpha.11.22` (what the build reports)
Branch: `godot-development`

## Part A — chapter 2 is measured, on two clearly named clocks

The old probe died walking back across the whole Words island. Chapter 2 got its
own harness instead: `godot/tools/qa/qa_chapter_two.gd` boots the packaged EXE,
presses Play, and writes the same story flags a returning child has. Nothing in
the shipped game changed for it.

Run `build/qa/11.30-ch2` — exit 0, 22 checks, 0 failures:

| | Chapter 1 | Chapter 2 |
| --- | --- | --- |
| Cold boot → ask **spoken** | 86.5 s to payoff (whole route) | 21.3 s to payoff, ask shown at **11.9 s** |
| Ask queued (gate done at 4.8 s) | — | **4.8 s** |
| Ask → hint | next-want line at payoff +5 s | **8.2 s** after the ask shows (11 s of standing still, measured from the fire) |
| Hint → payoff | — | **1.2 s** |
| Cold boot → payoff | **86.5 s** | **21.3 s** |
| Interactions | 13 | 4 |
| Interactions per minute | 9.0 | **11.3** |
| Payoff frame | 14.22 ms, 0 over | **19.48 ms, 0 over** (147 paid frames) |
| Wide look after | — | 17.58 ms, 0 over (reported apart) |

Two clocks, both printed by the probe so neither can be quoted as the other:

- `CHAPTER2_CLOCK` runs from the moment control is handed over and **includes**
  the 4.8 s gate proof (the child is walked to the lantern while chapter 1 is
  undone to prove nothing fires). Cold boot to payoff: **21.3 s**.
- `CHAPTER2_RETURNING` measures from the moment chapter 1 is already done — what
  a returning child at that spot gets: ask queued **0.0 s**, ask shown **7.1 s**
  (the cold-open line is still holding the caption), hint **15.3 s**, payoff
  **16.5 s**.

The 7.1 s between "ask queued" and "ask shown" is real and is the cold-open line
finishing; the hint's 11 s dwell starts at the fire, which is why the ask→hint
gap reads 8.2 s rather than 11 s.

**Proved, not asserted:**

- **The gate holds.** Standing *at* the lantern with chapter 1 undone gives no
  ask and no zap target.
- **The ask is visible in words**, and the still shows it.
- **The hint escalates**: it names the button and does not contain the ask.
- **The payoff is visible twice**: post paper and ember recoloured; the first
  sleeping return lantern gets `awake`, a halo ring and a 9 m spill. Two stills:
  one with both projected, one from the open path with a clear ray to the
  sleeper.
- **Save/reload**: the flag reaches disk, a fresh `AdventureSave` reads it, and a
  freshly built lantern node arrives `paid`, silent, with no zap target.

## Part B — the veil's variant count

`--qa-variants` counts **distinct material keys** submitted by the warm frame:
shader program + feature defines (shading mode, transparency, cull, depth,
emission, textures, vertex colour, billboard, rim, clearcoat, anisotropy,
backlight) + surface format. It is the in-game stand-in for "shader variants
built during the veil"; GDScript has no pipeline counter.

Artifact: `build/qa/11.30-variants/run.log`.

**Result: 22 keys for 1,018 mesh instances** in the warm frustum. One bucket is
260 instances; the top six cover 937 of 1,018.

So the veil is not paying for variant sprawl: 22 variants is an ordinary scene.
Since a cached run still takes 5.2 s and a cold one 10–12 s, the cost is building
those 22 pipelines plus driver work and first-use texture upload, not the number
of shapes. **No safe variant cut fell out of the count, so none was attempted.**
Six keys print `fmt<null>` (meshes that expose no surface format through this
path), so 22 is a close upper bound rather than an exact pipeline count.

## Gate

Unchanged and red: `WARMUP_BUDGET_MS = 2500`, `CONTROL_BUDGET_MS = 22000`.

## Not proven

- No human, child, controller or touch review of chapter 2.
- The 11 s hint delay and 7.5 m ask radius are design guesses.
- The variant count is a material-key proxy.
- Payoff-frame timings vary run to run (19.48 ms here, 20.82 ms on the audit's
  re-run); both are under budget, and neither is a fixed constant.
