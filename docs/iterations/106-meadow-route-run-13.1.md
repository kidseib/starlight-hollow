# 106 — The Meadow's worn path answers a child's feet

Date: 8 December 2026. Version: `godot-alpha.11.22` (no new tag). Branch
`godot-development`, code `d5b1619` plus this note.

## The complaint

The route pass made the way out of the Meadow readable: a worn path, a beacon,
a crest that opens the lens. The boy still called the game a worksheet. A path
with a beacon at the end is still a path with a beacon at the end: you walk it
and nothing happens. Spyro and Astro Bot are full of things that answer you
while you move. This pass adds one of those, and nothing else.

## What the child does now

Every worn disc carries a dim gold ember, 0.78 m above the stone, bobbing
slowly so the train of them reads from across the meadow. No prompt, no button.
The child runs the path, and each disc their feet pass within 2.4 m of wakes
with a rising note and a warm disc. When sixteen are lit, the beacon answers:
the last two discs at the gate wake with it, a ring climbs the post, the halo
swells and the light jumps from about 1.2 to **2.44** for a moment, with a
chord.

Ten seconds later the line dims by itself, wherever the child is. Walk back and
run it again. There is no reward, no count, no save key, no inventory: the
answer is the point, and it can be repeated as often as a child wants.

Reduced motion keeps every ember still and skips the climbing ring; the light
answer stays.

## The route defect the probe found

The old worn line was a straight line from spawn `(0,-1,30)` to the arch
`(-30,-1,-16)`. That line crosses the pond: at `z=8` it runs at `x=-14.3`, and
the pond rim is a solid body around `(-16,8)` with a 7.4 m radius. The discs
between roughly 30 % and 50 % of the walk sat under water, and the probe's walk
stopped dead on the rim (`stopped 19.2 m short after 6 dodge(s)`).

The line now bends east of the pond through `(-6,18)`, `(-5,6)` and `(-11,-2)`,
then to the arch: **59.1 m**, 19 samples, 18 discs. The willow that wept into
the walking line at `(-7.2,11.5)` moved to `(-4,12)`: the pond hedge is still
in the mid view, but the path and the beacon beside it are clear. A later try at
`(6,9)` put its body on the opening density route and chapter 2's arch walk, so
it went back.

## Measured (route probe, `qa_meadow_route.gd`)

Run `13.14-route`: **29 checks, 0 failures, 81 s**. Full suite on `3935953`:
**2,574 PASS, 0 FAIL, exit 0** (`13.21-suite`). Chapter 1 **84.5 s**, **13**
interactions, **9.2/min**, payoff frame max **17.2 ms, 0 over** (`13.23`).
Chapter 2 cold **32/0** (ask 11.9, hint 19.4, payoff 22.4, 4, 10.7/min, frame
18.32 ms, 0 over of 244; `13.24-ch2`) and resume **8/0**
`paid=true asked=false target=true sky_awake=true` (`13.24-ch2r`). Stamp
`builds/2026-12-09_0135_11.22-meadow-run2-dev/`, **197,254,976 B**, SHA-256
`1b2120c2eca28141c6973c7748927f957f4332daa98894220d4c4e9915b12d5f`.

| What | Value |
|---|---|
| Path | 19 samples, **59.1 m**, 18 worn discs |
| Sightline from every sample to the beacon at eye height | **19/19** |
| Beacon on screen at spawn (1280×720) | `(313, 236)` |
| First ten discs in frame at spawn | **7** |
| Beacon breathing over 3 s | **0.90–1.40** |
| Mid-route | `(-5,-1,15)`, beacon clear, frame **58 %** open past 20 m |
| Crest | chosen at `(-14,-1,-4)`, view fan **0.86**; frame **83 %** open past 20 m |
| Crest lens | **76.0°** from 70° |
| Run, feet only | 4 discs lit after the first two legs, no press |
| Finished run | 18/18 lit, 16 by foot at `(-20,-1,-9)`, peak beacon **2.45** |
| Reset | line dim, `lit=0`, `ready=true` after the hold |
| Second run | **5** discs lit again on a second walk |
| Walk spawn → arch | **21.2 s** |

Stills in `13.14-route/`: `-01-spawn` (arrival view), `-01b-line` (the same
spawn turned down the line), `-02-mid` (path and beacon through the hedge),
`-02b-run` (the line the feet just woke, seen from behind), `-03-crest` (open
view, orb in frame), `-04-wake` (the beacon answering), `-05-line` (the finished
line awake behind the child).

## Sound

Four synthesized tones in `AdventureSound.clips`, built the way every other
effect in this project is built: `route-note-1` (659.25 Hz), `route-note-2`
(783.99), `route-note-3` (987.77) and `route-wake` (523.25/659.25/783.99/
1046.5). No new files, no voice line, no caption.

## What this does not prove

- Automated evidence only: the probe walks with injected keyboard input inside
  the engine. No child, controller, touch or hardware review. Whether the run is
  fun the second and third time is a child's judgement, not a measurement.
- The `-02b-run` and `-05-line` stills are looks from a moving probe, not composed
  shots; the line reads, but the framing is the walker's.
- The run finishes at 16 of 18 discs by foot (9.9 m from the arch), because the
  arch's standing stones have bodies; the last two discs at the gate wake with
  the beacon. That is a design choice, not a child's finish.
- The walk is about 20 s, still not the 60–90 s window in the brief. Nothing was
  padded to reach it.
- Chapter 1 and chapter 2 re-measured on this commit; their numbers are in the
  stamp's `BUILD.txt`.
