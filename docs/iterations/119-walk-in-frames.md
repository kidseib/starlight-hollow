# 11.25 — the walk-in frames: the bridge reads at 4 m, and why

## The frames

`qa_bridge_walk_frames.gd` puts the child 12 m out on path 4, faces him at the
crown and **holds forward**, taking a frame through his own camera at every
metre, stopping for the shot so the label is the true distance. No free camera
is created anywhere in the probe.

    WALKF at 12m along=16.2 y=-0.91
    WALKF at 10m along=15.0 y=-0.90   (the 11 m frame fell on the same stop)
    WALKF at 9m along=14.0 y=-0.89
    WALKF at 8m along=13.0 y=-0.90
    WALKF at 7m along=12.0 y=-0.93
    WALKF at 6m along=11.0 y=-0.97
    WALKF at 5m along=10.0 y=-1.02
    WALKF at 4m along=9.0 y=-1.10
    WALKF at 3m along=8.0 y=-1.20
    WALKF at 2m along=7.0 y=-1.33
    WALKF at 1m along=5.9 y=-1.49
    WALKF at 0m along=4.9 y=-1.42

Looking at the 8 m frame: the deck is **not in view**. The **sunbeam spire**, a
painted egg prop and a row of bush pads fill the middle of the frame between the
child and the bridge. At 4 m the deck, both ramps and the parapets are plain.

**One sentence: the bridge first reads with no helper at 4 m; from 8 m to 5 m
the sunbeam spire and the path-side props hide it, and that stretch is the real
sightline fault.**

The trunk seen in the old 8 m bar still is not the cause. The bar camera was
placed at 12.2 m along and stood **under** a tree; the map probe found no mesh
taller than 2.5 m within 5 m of that line. Lifting that tree's crown would fix
nothing, so nothing was lifted.

## What the next pass must do first

Move the approach clear of the **sunbeam spire** and the egg prop — by moving the
spire's footing or by shaping path 4's last 8 m so the walking line passes them
on one side. Re-run the walk-in probe; 7/10 only if the 8 m frame needs no
explaining at that point.

## Certification on this tree (bc6b64e)

- Suite: **SUITE PASSED, 50 scripts, 0 failures** (bridge_cross green).
- Chapter 1: 82.4 s, 12 interactions, 8.7/min, 34 checks 8 known failures.
- Chapter 2: 32/0, 58 s. Resume: 8/0, 32 s. Route: 39/0, 102 s. Returns: 44/0, 204 s.
- Crossing: 8/8, 76 frames on deck, peak -1.26, camera rise 0.04, no fall, far bank.
- One ch2 attempt showed a 110.9 ms payoff frame while the returns walk ran at
  the same time; re-run alone it was 32/0. Load artefact, recorded.

Stamp: `builds/2026-12-09_0650_11.26-walkable-dev`, 197,796,232 B,
SHA-256 `1e88c5b099319cd0ee8a9b177961c984227af5d8235e0596e6507673b88e5863`,
`sha256sum -c` OK, built from `bc6b64e`.
