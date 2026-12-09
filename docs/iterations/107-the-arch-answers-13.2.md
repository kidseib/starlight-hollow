# 107 — The arch answers, and the walk lands where the light went

Date: 9 December 2026. Version: `godot-alpha.11.22` (no new tag). Branch
`godot-development`, code `381adaf` plus this note.

## The complaint

The run beat gave the Meadow something to play with, and the walk ended at the
beacon. Then the child stood at the arch, the light flared, and there was
nothing left to want. "The game never made me want to go anywhere" is the
complaint this project answers; ending the best beat in the opening on a full
stop earns it again.

## What happens at the arch now

When the line finishes, the beacon hands off. A gold hoop leaves the orb, arcs
over the gate and settles upright on the Grove side, 5.5 m beyond the arch along
the gate's own facing, 3.8 m up, with a thin pillar of light and its own lamp on
the grass. A low three-note call (349.23 / 440 / 523.25 Hz, built by
`AdventureSound` like every other effect) sounds when it lands.

The child walks in. On the Grove side the same hoop is waiting 7 m from the
arrival spawn, upright and facing them, and walking to it makes it swell and
chime and marks the light reached. So the thing seen through the gate is a
place that exists, and following it ends where it is. No card, no prompt, no
menu, no new key, no counter. Reduced motion skips the arc and places the hoop
at once.

Both hoops are built hidden or at boot, so no run pays for a first draw.

## Measured (route probe, `qa_meadow_route.gd`)

Run `14.route11`: **39 checks, 0 failures, 93 s**. The Meadow walk is unchanged
(59.1 m, 19 samples, 18 discs, 7 of the first 10 in frame at spawn, completion
18/18 with 16 by foot, peak 2.44, reset, second run 5 lit, walk 21.3 s).

The want checks:

- the beacon's answer sends a light (`want_awake`) and it lands and stays;
- it waits **4.8 m beyond** the gate on the approach line;
- from the eye at the arch it is **on screen** at pixel `(604, 289)` of
  1280x720, and **no collider hides it**;
- after `_travel("grove")` the child stands at `(0,0,32)` and the same hoop is
  at `(0,2,25)`, **7.2 m away**, on screen, clear;
- walking to it **reaches** it at `(0,0,27)`.

Stills: `meadow-route-06-want` (the gold hoop over the gate stones, visible from
where the child stops) and `meadow-route-07-grove` (the hoop waiting ahead on
arrival in the Grove).

## The flake: cause found, and how far it is fixed

It was never noise, and it was not a focus pause.

The smoke called `_begin_play()` and then waited a fixed 55 frames (0.9 s)
before starting the density clock. In a windowed run `_begin_play()` warms
hidden views and only then hands control to the explorer; the clock was running
while the child could not move. That is the "fixed sleep instead of a wait" the
request named. `FIRST_SIXTY_WAIT` now waits for real control and prints it
(`control_after=0.00 s` headless, `2.55–2.60 s` windowed).

The rest is the driver. A forward-only walker with no avoidance wedges on the
market crate at `(11,-1,22)` and, on other runs, on the pond rim at
`(-17,-2,14)`: speed 0.00, position frozen, `active=true`. A child steps
around a crate; this driver cannot. A back-off-and-strafe dodge was tried for
one run and removed: it freed the crate but introduced a second wedge at the
rim and a 5.8 s gap, which failed a real check for the wrong reason.

So the verdict: **the 12/40 stop is a harness limit, not a game race** (the
game is active and responsive; the explorer simply presses into a static body).
The windowed scenario still stops at 12/40 at 11.0/min. The headless suite,
which is the gate, runs **31/40 at 27.0/min with a 4.6 s worst gap**. A driver
with real avoidance is the next harness change; it is not hidden.

## Numbers that had to hold (on this code)

- Chapter 1: **83.8 s**, **13**, **9.3/min**, payoff frame **17.20 ms, 0 over of
  1493**; the probe is red only in its known chapter-2 tail (8 failures, one
  25.02 m route step).
- Chapter 2: **32/0**, ask 11.8, hint 20.3, payoff 23.3, 4, **10.3/min**, payoff
  frame **21.31 ms, 0 over of 226**; resume **8/0**
  `paid=true asked=false target=true sky_awake=true`.
- Suite: **SUITE PASSED, exit 0, 2,574 PASS lines, 0 FAIL**.

## Build

`builds/2026-12-09_1930_11.22-meadow-answer-dev/`, **197,261,080 B**, SHA-256
`e153ffd2fd0972a3a8db81811ae1d0db94832aa11bb3cd2a0c929af945dd2ff4`, checked
against its own `SHA256.txt`.

## Caveats

Automated evidence only: no child, controller, touch, phone or listening review.
The hoops were judged from two stills at 900 px wide. Whether a child reads a
gold ring over the gate as "go there" is a playtest question, not a probe
question.
