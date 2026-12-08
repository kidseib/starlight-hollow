# 104 — Chapter 2, from correct to wanted (11.40, 8 December 2026)

Chapter 2 was measured and mechanically right, and still read as a second
worksheet question: walk up, zap a lantern the same way chapter 1 taught, hear a
line. This pass changes the moment, not the systems.

## What changed, and why each one

**1. The lantern wants to be noticed before Honey speaks.** Inside 12 m the ember and
its warm light breathe (a slow 2.4 rad/s pulse) and a slow spark circles the paper,
while the lantern stays dark enough that "dark too" is still true. It starts
when chapter 1 pays, so the walk back down the Meadow path has something alive at
the end of it. It costs one 0.055 m orb, built and drawn at a thousandth of its
size from boot, so it has no first-draw cost.

**2. The verb is hold, not zap.** Chapter 1 is a tap. Chapter 2 now asks the child
to point at the paper and *keep holding* for 1.1 s, and the ember climbs from dull
to white-hot as they hold, then settles back if they let go. A tap still throws
the usual sparkle and pays nothing — the probe asserts that a 0.45 s hold has not
paid. This is the interaction variety the playtest asked for without a new input,
a new HUD element or a new system.

**3. The light leaves.** Paying no longer just lights the post. A 0.52 m mote
lifts off the paper, arcs 5 m above the straight line and crosses 81.5 m to the
first sleeper in 1.8 s at a constant, visible size. The sleeper wakes
where it lands — halo, 9 m spill, chime — and the post drops to a soft ember
because the light moved rather than multiplied. Under reduced motion the flight
is skipped and the sleeper wakes immediately.

The ask, hint and payoff lines were re-written for the new verb and re-baked
(`docs/VOICE.md` rows updated; ask 49,630 B, hint 37,490 B, lit 34,240 B).

## Re-measured, same harness, same save base

`build/qa/11.70-ch2a` (cold boot) and `11.70-ch2b` (second process): 32 checks and
8 checks, 0 failures each.

| | before (11.33) | now |
|---|---|---|
| ask shown | 11.9 s | **11.8–11.9 s** |
| hint | 20.1–20.6 s | **19.7–21.4 s** |
| payoff | 21.3–21.8 s | **21.6–23.6 s** |
| interactions / rate | 4, 11.0/min | **4, 10.2–11.3/min** |
| payoff frame | 19.4–20.8 ms, 0 over | **19.63–21.75 ms, 0 over** (after the clip warm) |
| wide look | 17.6–20.7 ms | **16.6–20.1 ms, 0 over** |

The extra second between ask and hint is the child stopping to look at a lantern
that is now visibly breathing; it is not a stall.

**A frame was over, and the cause was found.** In about half the runs one frame
on the start of the flight measured 22.5–25.6 ms against the 22.2 ms budget; the
other ~250 frames of the window stayed 19–21 ms. It was not the mote (hiding it
changed nothing), not its size (halving it changed nothing) and not the still
capture (the window is paused for that). It was the **payoff voice clip decoding
on its first play**: the new `meadow-return-lit` Ogg was decoded inside the frame
the child was watching. `AdventureSound.warm_clip` plus decoding the three
`meadow-return-*` streams behind the veil moved that work to boot, and the stamped run now measures **19.63 ms**, 0 over budget, in a **32-check,
0-failure** pass (`build/qa/11.70-ch2a`), with the earlier 19.85 / 20.00 ms pair
confirming it across runs. This is worth
carrying to any line that first plays a new clip on a story beat.

## What was tried and dropped

- A still of the light in the air: at four metres the departing spark is a dot,
  and a picture that does not show the thing is worse evidence than none. The
  journey is asserted by position ("the flame is in the air, closing on the
  sleeper") and by the wake on arrival instead.
- Shrinking the mote: no effect on the over-budget frame, so the size stayed at
  what reads best (2.2× at launch).
- Toning the lit paper down from emission 1.3 to 0.55: this one stayed. At 1.3 the
  globe clipped to paper-white and read as a lamp-shaped hole at four metres.

## Not changed

Chapter 1's route, lines, timings and stills are untouched. The gate still holds
(no ask and no target before `star-lantern-lit`), the second boot still reports
`CHAPTER2_RESUME paid=true asked=false target=true sky_awake=true`, and the
payoff still writes `meadow-return-lit` to disk.
