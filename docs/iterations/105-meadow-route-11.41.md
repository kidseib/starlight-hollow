# 105 — The Meadow's way out (11.41, 8 December 2026)

The boy's complaint was specific: the game never made him want to go anywhere.
Chapter 2 gave the Meadow a reason to stop and act; nothing gave it a reason to
walk. This pass is only that: the first thing a child sees when they cross the
Meadow gate, and the walk from there to Letterleaf Grove.

## What a child meets

- **A light on the horizon that is clearly a place.** A nine-and-a-half metre
  beacon stands on the Grove arch: a tapered brass post, a ring cage, a breathing
  amber orb in the cage, a halo that swells with it and one small light at its
  foot. It is visible from the spawn gate, on the right-hand side of the view,
  and it is the brightest vertical thing in the Meadow. The arch it stands on is
  also the thing you step through, so the light and the destination are the same
  object, not two.
- **A path that reads from one metre sixty.** Eighteen worn discs, slightly
  fatter in the middle, run from the gate to the arch; one-sided edge stones
  every third disc mark the border a child would follow with their eyes. Nothing
  floats, nothing glows, nothing is above the grass. The path is judged from the
  camera a child actually has, not from above.
- **One beat on the rise.** The highest ground in the middle of the walk (35–78 %
  of the line) is the crest. Crossing it opens the lens from 70° to 76° over
  1.2 s, holds it for 12 s and eases back at the same rate. It fires once per
  visit. Under reduced motion the lens never moves.

## Why the lens lives in the Explorer now

The first version tweened `camera.fov` directly, and the probe measured 70.0° at
the crest: `Explorer._process` writes `camera.fov` every frame from its walk and
fun kicks, so anything else animating the same property is overwritten. The
offset is now `vista_kick` in `explorer.gd`, driven in the same `_process` that
writes the lens, with `open_vista(amount, seconds, hold)`. Any other beat that
wants to open the view uses that method.

## Measured

Probe `godot/tools/qa/qa_meadow_route.gd`, run on the Windows runner:

| | |
|---|---|
| Route | spawn `(0,-1,30)` → arch `(-30,-1,-16)`, **54.9 m**, 18 drawn samples |
| Beacon on screen at spawn | **yes**, projects to `(313, 236)` in 1280×720 |
| Sightline from the path at eye height | **18 / 18** samples clear to the beacon orb |
| Crest | highest ground between 35 % and 78 % of the line, `(-12,-2,7)` |
| Crest lens | **76.0°** measured (70° base + 6°), vista fired |
| Walk on real input | spawn → arch in **16.9 s** (the run moves at the game's own speed) |
| Checks | **10 checks, 0 failures**, 57 s |
| Stills | `meadow-route-01-spawn.png`, `-02-mid.png`, `-03-crest.png` |

Evidence directory: `godot/build/qa/12.17-route/`.

The stills are the argument. At spawn the gate frames the meadow and the beacon
stands above the treeline at the far edge, with the worn discs leading out of
the gate. At mid-route the beacon is still centred ahead, seen over the path
between canopies. At the crest the near foliage drops away and the beacon sits
against open sky with the path stones running to it: the frame opens where the
ground does.

## What this does not do

- It is not a new zone or a new save key. The lure is built for every child on
  the first Meadow visit, before chapter 1, and never asks for input.
- The Meadow's canopy still overhangs the first two strides of the path; the
  sightline check says the beacon is visible from every sample at eye height,
  but the spawn still shows a green canopy edge at the top of frame.
- Chapter 1's and chapter 2's recorded numbers are unchanged: the only shared
  file is `player/explorer.gd`, and the new offset is zero unless a vista asks
  for it.
- This is automated evidence from stills and probe numbers. No child, no human
  playtest, no controller or touch pass.
