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
with a rising note and a warm disc. When fifteen are lit, the beacon answers:
the last three discs wake with it, a ring climbs the post, the halo swells and
the light jumps from about 1.2 to **2.35–2.76** for a moment, with a chord.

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
the walking line at `(-7.2,11.5)` moved to `(-4,12)`, so the middle of the walk
is grass and water rather than a face full of leaves.

## Measured (route probe, `qa_meadow_route.gd`)

Run `13.9-route`: **28 checks, 0 failures, 81 s**.

| What | Value |
|---|---|
| Path | 19 samples, **59.1 m**, 18 worn discs |
| Sightline from every sample to the beacon at eye height | **19/19** |
| Beacon on screen at spawn (1280×720) | `(313, 236)` |
| First ten discs in frame at spawn | **7** |
| Beacon breathing over 3 s | **0.90–1.40** |
| Mid-route | `(-5,-1,15)`, beacon clear, frame **58 %** open past 20 m |
| Crest | `(-14,-1,-4)`, view fan **0.86**; frame **83 %** open past 20 m |
| Crest lens | **76.0°** from 70° |
| Run, feet only | 4 discs lit after the first two legs, no press |
| Finished run | 18/18 lit at `(-18,-1,-7)`, peak beacon **2.58** |
| Reset | line dim, `lit=0`, `ready=true` after the hold |
| Second run | **5** discs lit again on a second walk |
| Walk spawn → arch | **20.4 s** |

Stills in `13.9-route/`: `-01-spawn` (dim train ahead), `-02-mid` (path and
beacon through the hedge), `-02b-run` (the line the feet just woke, seen from
behind), `-03-crest` (open view, orb in frame), `-04-wake` (the finished line
awake behind the child).

## Sound

Four synthesized tones in `AdventureSound.clips`, built the way every other
effect in this project is built: `route-note-1` (659.25 Hz), `route-note-2`
(783.99), `route-note-3` (987.77) and `route-wake` (523.25/659.25/783.99/
1046.5). No new files, no voice line, no caption.

## What this does not prove

- Automated evidence only: the probe walks with injected keyboard input inside
  the engine. No child, controller, touch or hardware review. Whether the run is
  fun the second and third time is a child's judgement, not a measurement.
- The `-02b-run` still is a look back from a moving probe, not a composed shot;
  the line reads, but the framing is the walker's.
- The walk is about 20 s, still not the 60–90 s window in the brief. Nothing was
  padded to reach it.
- Chapter 1 and chapter 2 re-measured on this commit; their numbers are in the
  stamp's `BUILD.txt`.
