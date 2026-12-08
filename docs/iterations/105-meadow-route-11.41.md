# 105 — The Meadow's way out (11.41, 8 December 2026)

The boy's complaint was specific: the game never made him want to go anywhere.
Chapter 2 gave the Meadow a reason to stop and act; nothing gave it a reason to
walk. This pass is only that: the first thing a child sees when they cross the
Meadow gate, and the walk from there to Letterleaf Grove.

## What a child meets

- **A light on the horizon that is clearly a place.** A nine-and-a-half metre
  beacon stands on the Grove arch: a tapered brass post, a ring cage, a breathing
  amber orb in the cage, a halo that swells with it and one small light at its
  foot. It is visible from the spawn gate, left of the frame's centre,
  and it is the brightest vertical thing in the Meadow. The arch it stands on is
  also the thing you step through, so the light and the destination are the same
  object, not two.
- **A path that reads from one metre sixty.** Eighteen worn discs, slightly
  fatter in the middle, run from the gate to the arch; one-sided edge stones
  every third disc mark the border a child would follow with their eyes. Nothing
  floats, nothing glows, nothing is above the grass. The path is judged from the
  camera a child actually has, not from above.
- **One beat on the rise.** The crest is chosen by the view, not the height: the
  highest late point (55–92 % of the line) where at least half of a seven-ray fan
  across the upper forward view reaches past 20 m. A vertical sky check was not
  enough — the canopy can be open overhead and still wall the view forward — so
  the first attempt put a 76° lens on a wall of leaves and was replaced. Crossing
  the chosen point opens the lens from 70° to 76° over 1.2 s, holds it for 12 s
  and eases back at the same rate. It fires once per
  visit, and only after chapter 1 is paid: chapter 1's own walk can pass near
  this rise, and its lens has to stay the lens its stills were taken with. Under
  reduced motion the lens never moves.
- **The walk is 54.9 m, about 17 s at the game's speed.** The request's 60–90 s
  window is not a walk length here: the Meadow's first minute is the arrival,
  chapter 2's ask at 11.9 s, the hold and flame, and then this walk. The route
  was not padded with a switchback to reach a stopwatch figure.

## Why the lens lives in the Explorer now

The first version tweened `camera.fov` directly, and the probe measured 70.0° at
the crest: `Explorer._physics_process` writes `camera.fov` every frame from its walk and
fun kicks, so anything else animating the same property is overwritten. The
offset is now `vista_kick` in `explorer.gd`, driven in the same `_physics_process` that
writes the lens, with `open_vista(amount, seconds, hold)`. Any other beat that
wants to open the view uses that method.

## Measured

Probe `godot/tools/qa/qa_meadow_route.gd`, run on the Windows runner:

| | |
|---|---|
| Route | spawn `(0,-1,30)` → arch `(-30,-1,-16)`, **54.9 m**, 18 drawn samples |
| Beacon on screen at spawn | **yes**, projects to `(313, 236)` in 1280×720 |
| Sightline from the path at eye height | **18 / 18** samples clear to the beacon orb |
| Crest | highest **open-view** point in 55–92 % of the line: `(-25,-1,-8)`, view fan 0.67 |
| Crest lens | **76.0°** measured (70° base + 6°), vista fired |
| Crest frame | **100 %** of a 4×3 ray fan through the frame reaches past 20 m or leaves the world, with the gaze on the orb |
| Walk on real input | spawn → arch in **14.6 s** (the run moves at the game's own speed) |
| Worn discs in the frame at spawn | **7 of the first 10**, at eye height |
| Beacon breathing | light energy swings **1.22–1.40**, sampled over three seconds |
| Mid frame | **58 %** open by the fan, but the still shows the thicket: leaves cross the view even though rays pass between them |
| Checks | **18 checks, 0 failures**, 56 s (the run seeds `star-lantern-lit`, the state the crest beat is for) |
| Stills | `meadow-route-01-spawn.png`, `-02-mid.png`, `-03-crest.png` |

Evidence directory: `godot/build/qa/12.27-route/`.

The stills are the argument. At spawn the gate frames the meadow and the beacon
stands above the treeline at the far edge, with the worn discs leading out of
the gate. At mid-route the beacon is still centred ahead, seen over the path
between canopies. At the crest the near foliage drops away and the beacon stands against open
sky with the path stones running to the arch, rocks framing it: the frame opens
where the walk arrives. The mid-route still is the weaker one and is kept
honest — the middle of the walk is under the canopy, so it shows path stones and
a leaf close to the lens, not a vista.

## What this does not do

- It is not a new zone or a new save key. The lure is built for every child on
  the first Meadow visit, before chapter 1, and never asks for input.
- The Meadow's canopy still overhangs the first two strides of the path; the
  sightline check says the beacon is visible from every sample at eye height,
  but the spawn still shows a green canopy edge at the top of frame.
- Chapter 1 was not edited and no chapter-1 file is in the diff. Re-measured on
  this tree, `qa_opening_loop.gd` reaches the payoff in **84.1 s** with **14**
  total interactions and **10.0/min**, 0 forced control. That is not a
  like-for-like count: the 14th interaction is collected in the probe's
  chapter-2 tail, and that tail fails in this run exactly as it failed in the
  recorded benchmark (`103`), so the earlier 86.5 s / 13 / 9.0 record is kept
  and this run is reported beside it. The probe is red in that tail, not green.
- Chapter 2 stays the same beat: cold **32/0**, ask 11.9 s, hint 19.6 s,
  payoff 22.6 s, 4 interactions, 10.6/min, payoff frame 18.33 ms with 0 over of
  276, and the second boot **8/0** with `paid=true asked=false target=true
  sky_awake=true`. One earlier cold run on the same tree hit a single
  **81.89 ms** payoff frame, 1 over, and is kept in the stamp rather than
  dropped; the repeat was clean. Its returning-child line measured **0.0 / 7.1 / 14.8 /
  17.8 s** this time against the recorded 0.0 / 7.1 / 16.5 / 19.5 s; the ask,
  the order and the flags are unchanged, and the earlier figure stays in the
  record rather than being overwritten.
- This is automated evidence from stills and probe numbers. No child, no human
  playtest, no controller or touch pass.
