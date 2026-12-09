# 111 — the returns read, the walk is re-proved, and the +5.2 s is found (13.6)

**Date:** 2026-12-09. **Branch:** `godot-development`.

## 1. The walk on the final tree

`qa_returns_walk.gd` re-ran after the bell moved to `(11,-0.07,20.9)` and after
the new shapes: **44 checks, 0 failures, exit 0, 299 s** (`build/qa/18.walk2`).
The earlier 44/0 predated the move; this one covers it. Note 110's old wording
is corrected below.

## 2. Why the star and pebble did not read: they had no shape

The measurement first, from the path at the child's eye height, nine rays to a
0.5 m box around each object (`qa_return_visibility.gd`, `build/qa/18.vis`):

| Zone | Node | On screen | Pixel | Clear rays |
| --- | --- | --- | --- | --- |
| Grove star | (3,1,26) | yes at 10/8/6/4/2 m | (621–626, 329–333) | **9/9 at every distance** |
| Words pebble | (3,1,27) | yes at 10/8/6/4/2 m | (620–625, 329–334) | **9/9 at every distance** |

Nothing blocked them. They were invisible because `island_runtime.gd` had no
`"paperstar"` or `"pebble"` branch: both fell through to the default gold orb.
The stills were showing that orb, not the find. That branch was lost in the
first, withdrawn pass and never re-added.

Fix: a real silhouette for each.

- Paper star: two crossed plates, 0.62 × 0.16, at 0° and 45°, a cream fold at
  the centre and a warm ring behind; `fixed_front` so it faces the path instead
  of spinning edge-on.
- Pebble: one flattened stone, a pale worn top, a thin dark seam and a low warm
  ring on the ground.

After the fix, stills at 1600×900 (`build/qa/18.vis2`):

| File | What it shows |
| --- | --- |
| `grove-path.png` (6 m) | the star as a small pale-gold shape at the reticle, ring visible |
| `grove-close.png` (2 m) | the crossed paper star, clearly a star |
| `words-path.png` (6 m) | the flat stone with its gold ring at the reticle |
| `words-close.png` (2 m) | the stone with the worn top and halo, clearly a stone |

The walk re-ran after the shapes (44/0) and the paid / leaves / caption / reload
checks are unchanged.

## 3. Chapter 1's +5.2 s: the lantern's debug print

The 89.0 s run printed `RETURN_LANTERN_STATE` twice a second while the child was
within 8 m of the Meadow lantern — and the chapter-1 route passes within 7.9 m
of it. Those prints, plus a per-frame `OS.is_debug_build()` call, sat inside the
payoff window; the log holds dozens of them.

Removed the periodic print and the unused `NEAR` / `probe_clock` / `gate`
fields. Re-ran the same scenario on the same tree:

| Run | Seconds | Interactions | Per min | Payoff frame |
| --- | --- | --- | --- | --- |
| 11.22 record | 83.8 | 13 | 9.3 | 17.20 ms |
| before the fix | 89.0 | 13 | 8.8 | 18.54 ms |
| **after the fix** | **85.4** | **13** | **9.1** | **16.91 ms, 0 over of 1435** |

So 3.6 s of the 5.2 were the print spam. The remaining 1.6 s is run variance
(this project's first_sixty varies 4.6–5.3 s between runs). Nothing was
re-baselined and the budgets are untouched: 2,500 / 22,000, still red.

## 4. Every gate on the final tree

| Gate | Result |
| --- | --- |
| Suite | SUITE PASSED, exit 0, 0 FAIL, 2,574 PASS lines |
| Chapter 1 | 85.4 s, 13, 9.1/min, 16.91 ms, 0 over |
| Chapter 2 | 32 checks, 0 failures, 83 s; ask 12.2, hint 21.6, payoff 24.7; 9.7/min; frame max 18.55 ms, 0 over of 200 |
| Chapter 2 resume | 8 checks, 0 failures, 54 s |
| Route probe | 39 checks, 0 failures, 124 s |
| Returns walk | 44 checks, 0 failures, 299 s |

## What was not verified

No human, child, controller or listening review. The visibility measurement is
line of sight plus screen position, not a child's eye: the star at 6 m is a
small warm shape, and a person should judge whether it is enough.

## Correction to note 110

Note 110 said both Meadow probes re-ran after the 1.1 m bell move. Only the
Meadow-only probe did; the 44/0 walk predated it. The walk has now been re-run
on the final positions (44/0, 299 s) and that is the number to use.
