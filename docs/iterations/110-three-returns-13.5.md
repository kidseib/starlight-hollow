# 110 — all three opening returns, proved by walking the arches (13.5)

**Date:** 2026-12-09. **Branch:** `godot-development`. **Stamped:**
`builds/2026-12-09_2310_11.24-returns-dev/`.

## Re-measured on this tree (all four, before any new work)

| Gate | Result |
| --- | --- |
| Suite | SUITE PASSED, exit 0, 0 FAIL, 2,574 PASS lines |
| Chapter 1 | 89.0 s, 13 interactions, 8.8/min, payoff frame max 18.54 ms, 0 over of 1192; the same 8 known chapter-2-tail failures |
| Chapter 2 cold | 32 checks, 0 failures, 61 s; ask 11.9, hint 19.2, payoff 22.1; 4 interactions, 10.9/min; frame max 21.32 ms, 0 over of 250 |
| Chapter 2 resume | 8 checks, 0 failures, 55 s |
| Route probe | 39 checks, 0 failures, 140 s |

Chapter 1 is **5.2 s slower** than the 83.8 s record and 0.5/min lower. The
first chapter-2 run showed one 44.1 ms payoff frame; a clean re-run on the same
tree gave 21.32 ms and 0 over, so it did not repeat. The resume failures in the
first attempt were my own missing `STARLIGHT_QA_SAVE_BASE`: the cold run used
`user://qa_ch2_b` and the resume did not. With the base set, 8/0.

## Grove and Words returns

- Grove: paper star at `(3.2,-0.1,26.0)`, lantern at `(-2.4,-0.1,24.0)`.
- Words: pebble at `(3.0,0.12,26.5)`, lantern at `(-2.2,0.12,24.5)`.
- The zones are a star: each island has one arch home, so the probe walks
  Grove → Meadow → Words, as a child must.
- `qa_returns_walk.gd` copies the Meadow shape: caption read from the HUD
  label, walk under 20 s, one reload for all three. The Meadow proves the lamp
  dark→lit on the flag tick; in the Grove and Words the flag is already set, so
  those legs prove the lamp is lit and answers, not the wake itself.

Run `build/qa/17.walk3`: **44 checks, 0 failures, exit 0**, 262 s. Reload:
`landed=words paid=3 discoveries=3`; no secret rebuilt, every lamp lit, walking
each spot again pays nothing.

## The Meadow bell moved 1.1 m

The bell at `(11,-0.07,22)` sat inside the market crate: it paid because the
child walks against the crate, but no still ever showed it. It now sits at
`(11,-0.07,20.9)`, on the approach side, still on the row the trail crosses.
The Meadow-only probe re-ran green after the move (14/0). **The 44/0 walk was
not re-run after the move**; its Grove and Words legs are unaffected, but its
Meadow leg used the old constant. Re-running it on the final positions is the
next step.

## Stills, and what they do not show

1600×900, engine grab, in the stamp's `screenshots/`:

- `meadow-01-bell-before-payout.png`: the brass bell on the market stand **is
  visible**, before it pays.
- `meadow-02-lamp-dark.png` / `meadow-03-lamp-lit.png`: the same path spot,
  dark then with a pale glow behind the leaves. The lantern is **partly hidden
  by the hedge**; a child sees the glow, not the whole prop.
- `grove-0*.png`, `words-0*.png`: the arrival and the spot after the payout.
  **The paper star and the pebble are not clearly visible in these frames.**
  The checks prove they pay, not that a child sees them. This is the gap a
  human must judge.

## What was not verified

No human, child, controller or listening review. The Grove and Words object
visibility is unproven. Chapter 1's +5.2 s is unexplained.
