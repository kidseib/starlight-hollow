# 176 — the sweep, measured step by step

Piece 176, 11 December 2026, branch `godot-development`, started at HEAD
`cd2f18a` (tree clean).

## What the sweep spent, before the change

One probe run (`qa_175_story`, same probe that gave 17,509 ms in 175). Every
stage already had its own timer (`PERF warm <stage>`); the numbers are that
run's:

| stage | ms | what it does |
| --- | --- | --- |
| `audio` | 859 | synthesizes the wishing-lights theme (19.2 s) and its ambience |
| `unhide` | 9 | makes the 765 hidden nodes visible |
| `ring` | **12,118** | draws every authored warm point twice (90 poses) |
| `labels` | 291 | one close view per Label3D, whole alphabet |
| `lessons` | 167 | close views of lesson boards and portal titles |
| `path` | 170 | twelve poses along the walk-in |
| `hud` | 194 | caption, task card and glyph warm-up |
| `previews` | 808 | keepsake, character-beat and landmark previews |
| **total** | **14,620** | control at **20,829 ms** |

## Finding the real cost

The ring was the suspect, so it was cut and measured, twice:

| experiment | poses in `ring` | `ring` ms |
| --- | --- | --- |
| all points | 90 | 12,118 |
| nearest 6 points | 18 | 11,036 |
| three base points only | 6 | 10,719 |
| **no unhide at all** | 6 | **85** |

Cutting poses saved nothing. Turning off the unhide removed 10.6 s in one step.
So the 10.7 s was **the first draw of the whole hidden set** — the arch, the
stones, the boards, the keepsake and landmark previews — not the pose count.
Each hidden prop compiles its pipeline on the frame some camera first shows it,
and the sweep was buying that bill up front for every prop on the island.

## The cut

Allowed by the piece: warm only what the camera can see at the start; move work
that the first frame does not need off the blocking path. So:

- **Unhide only props within 8 m of the spawn** (8 of 905 hidden nodes). Every
  other prop keeps its own visibility rule and is drawn for the first time when
  the child walks to it.
- **Ring: two close views** (spawn eye and the Star Tree) plus the two nearest
  authored points, two angles each: 8 poses.
- **Removed the `lessons` and `path` stages** (337 ms together). Neither is in
  the first controllable frame.
- Kept `audio`, `labels`, `hud` and `previews`: the audio is the reveal's theme,
  the labels and HUD glyphs are the first caption, and `zone_lift_smoke` asserts
  that the real warmup draws the keepsake previews.
- The cinematic's pre-control beat is now **4.8 s** (was 7.0 s) and its black
  cover lifts inside the beat, at 2.8-4.2 s.

## After, per stage and per run

Run 1 (`build/qa/176-final1.log`):

| stage | ms |
| --- | --- |
| `audio` | 670 |
| `unhide` (8 of 905 nodes, radius 8) | 9 |
| `ring` (8 poses) | 2,028 |
| `labels` | 216 |
| `hud` | 136 |
| `previews` | 667 |
| **sweep total** | **3,730** |

Three measured runs of the same probe:

| run | sweep (`veil`) ms | control (`total`) ms | probe checks |
| --- | --- | --- | --- |
| 1 | 3,730 | **7,524** | 20, 0 failures |
| 2 | 3,862 | **7,652** | 20, 0 failures |
| 3 | 3,810 | **7,605** | 20, 0 failures |

The 10-second target is met in all three, with about 2.4 s of margin. The sweep
itself is **3.7-3.9 s**, about 0.8 s over the 3 s aim; the remaining stages are
the audio synthesis (0.67 s), the keepsake previews the suite asserts (0.67 s)
and the HUD/label glyph warm-up (0.35 s), none of which belongs to the first
frame's visibility.

## Not proven

- The far props that are no longer drawn behind the veil now compile on the
  frame the child first sees them. **No probe measured that first-sight cost**;
  the suite's frame gates are the only detector, and they were run after this
  change (see `docs/qa/176-build.md`).
- `qa_first_five`'s own handoff ceiling (`WARMUP_BUDGET_MS` 2500) is still below
  the 3,730 ms measured here. That probe is not in the suite list; it is not run
  in this piece.
- The sweep was measured on one machine, one GPU (AMD Radeon) and one engine
  build.
