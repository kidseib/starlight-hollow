# 107 — The arch answers, and the walk ends on a want

Date: 9 December 2026. Version: `godot-alpha.11.22` (no new tag). Branch
`godot-development`, code `381adaf` plus this note.

## The complaint

The run beat gave the Meadow something to play with, and the walk ended at the
beacon. Then the child stood at the arch, the light flared, and there was
nothing left to want. "The game never made me want to go anywhere" is the
complaint this whole project answers; ending the best beat in the opening on a
full stop is how a game earns it again.

## What happens at the arch now

When the line finishes, the beacon does not end the moment. It hands off. A
ring of gold light leaves the orb, arcs over the gate and settles upright on
the Grove side, 5.5 m beyond the arch along the gate's own facing, 3.8 m above
the ground, with a thin pillar of light under it and its own lamp on the grass.
A low three-note call (349.23 / 440 / 523.25 Hz, built by `AdventureSound` like
every other effect) sounds when it lands.

From where the child stops, it is a hoop of light through the opening of the
gate: the shape of a door, in the direction the gate already goes. Walk in and
the island it marks is the one the arch was always for. No card, no prompt, no
menu, no new key, no counter. Reduced motion skips the arc and places the hoop
at once.

The light is built hidden at boot, so no run pays for its first draw.

## Measured (route probe, `qa_meadow_route.gd`)

Run `14.route9`: **34 checks, 0 failures, 85 s**. The walk is unchanged
(59.1 m, 19 samples, 18 discs, 7 of the first 10 discs in frame at spawn,
21.3 s spawn to arch, completion 18/18 with 16 by foot, peak 2.44, reset, second
run 5 lit). The five new checks are the want:

- the beacon's answer sends a light (`want_awake`);
- it lands and stays (`want_settled`);
- it waits **4.8 m beyond** the gate along the approach;
- from the eye at the arch it is **on screen** at pixel `(604, 289)` of 1280x720;
- **no collider hides it** (a ray from the camera to it is clear).

The still `meadow-route-06-want` is taken after a 2.6 m sidestep so the beacon
pole does not split the hoop.

## The flake

Six windowed runs of `tests/first_sixty_smoke.gd` stopped at **12/40** route
points and **11 interactions** (59.99–60.03 s of physics), while the same tree
in the headless suite reached **37/40** at **31.0/min** with a 4.6 s worst gap.
The walker stalls at one route point; it is not slow. The cause is not proven.
The runs showed the explorer was not active right after `_begin_play`, and the
QA runner now passes `--qa-no-focus-pause` so a focus-out from the console
cannot pause an automated walk. That is a safeguard, not a cure, and the smoke
is unchanged. The headless suite number is the one the project counts.

## Numbers that had to hold

- Chapter 1: **84.2 s**, **13** interactions, **9.3/min**, payoff frame max
  **17.68 ms, 0 over of 1497**. The probe is red only in its known chapter-2
  tail (8 failures, one 25.02 m route step).
- Chapter 2: **32/0**, ask 11.9, hint 21.2, payoff 24.2, 4, 9.9/min, payoff
  frame **21.00 ms, 0 over of 223**; resume **8/0**
  `paid=true asked=false target=true sky_awake=true`.
- Suite: **SUITE PASSED, exit 0, 2,573 PASS lines, 0 FAIL**.

## Build

`builds/2026-12-09_1845_11.22-meadow-want-dev/`, **197,258,080 B**, SHA-256
`7c3145874082fc0d3095c8d6a9014b94405547c03ff3fdef08092f6bf567e2bb`, checked
against its own `SHA256.txt`.

## Caveats

Automated evidence only: no child, controller, touch, phone or listening review.
The hoop was judged from one still at 900 px wide. Whether a child reads a gold
ring over the gate as "go there" is a playtest question, not a probe question.
