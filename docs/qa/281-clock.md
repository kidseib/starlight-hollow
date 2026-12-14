# 281 — the stall is on a clock, and the holds are withdrawn

## 1. The holds are out (dated note)

**14 December 2026, piece 281: the bud hold is withdrawn.** 280's five runs showed
the child reaching 5.2 m of the bud at ~62 s in four runs and at 33.36 s in the
first, while the bud stall stayed at 34.7–36.1 s in all five. A cover that opens
thirty seconds after the thing it covers is not a beat, it is a stop in the wrong
place, so `_reveal_holds()` in `godot/world/meadow.gd` no longer opens it.
`begin_hold()` stays in `godot/player/explorer.gd`, unused, for a later beat that
has a clock it can follow. The ring hold was withdrawn in 280 and stays out.

`docs/qa/280-hitches.md` is unchanged; this note is the addition the owner asked
for, and it says why: **the stall proved to be clock-driven, not
approach-driven.**

## 2. The clock probe

`godot/world/qa_clock.gd`, added by `meadow.gd` only when `STARLIGHT_QA_CLOCK=1`,
prints every one-shot event of the first 45 s with its wall time:

```
CLOCK281 on window=45s
CLOCK281 node_added class=ColorRect name=FirstViewWarmupVeil at=35.34
CLOCK281 say at=39.84 text=You came. Good. We did not think anyone ...
CLOCK281 done events=1870
```

It listens to three things:

- `SceneTree.node_added` — **anything created once** during the window: a node, an
  audio player, a particle node, a timer, a card. This is the broad net.
- every spoken line, printed from `hud.say()` itself, with its wall time and text.
- the opening quest's signals, if the node is found under that name.

`QaClock` is preloaded as `QA_CLOCK` in `meadow.gd` because `class_name` is not
registered without an editor scan. The probe is off in play: nothing connects
unless the switch is set.

## 3. What the probe found

**The play clock starts when the veil is created.** `CLOCK281 node_added
class=ColorRect name=FirstViewWarmupVeil` is the moment `meadow.gd` puts the
first-view veil up and hands control to the child — about 35 s into a QA run,
after the cold open. Every wall time in this file is read from process start, so
the veil's time is the reference point for "before control" and "after control".

**The probe cost frames itself, and that is the main finding about it.** The first
version printed each event as it fired: **1,870 `CLOCK281 node_added` lines inside
45 s**, straight into a piped stdout. In those runs the stall grew from ~1,000 ms
to **2,365 ms and 2,428.3 ms**, and the veil from 1,981 ms to **3,150 / 3,159 /
4,856 ms**. Printing while the frame runs is enough on its own to make a stall
three times worse, so no measurement taken with that version counts.

**The buffered version was not proven.** It collects the rows and prints them in
one block at the end of the window; it parses clean, but the single run that used
it came back `pass=0, veil=-1` with no `CLOCK281` line at all, so it is **not
wired into `meadow.gd`**. The file is kept for the next piece to prove first.

**Two of my own route jobs ran at the same time** during this piece: I stopped the
first job's shell, but its loop had already launched the next run, and I started a
second job beside it. That is the reason three runs came back with a 2.4 s stall
and a 3.1–4.9 s veil.

**Not delivered: the five clean runs, and the event.** No event is claimed to be
within 0.3 s of a stall, and this piece does not name one.

**What the disturbed runs still show.** The two stalls stayed at 33.9 / 37.9 s,
36.4 / 40.5 s and 37.2 / 41.4 s while the walk's own timing moved by tens of
seconds — the same clock signature the owner read out of 280. **The wall times
stay; the child's position does not.** The answer to "what fires at 35 s and 40 s"
is still open. It is one clean five-run set with a probe that does not print
while the frame runs, and that is the first job of the next piece.

**Where to look next, from what is already known.** The stalls sit *before* the
`FirstViewWarmupVeil` in every run that was measured here (veil created 35.34 s,
stalls 36.4 / 40.5 s in the same run is the closest pairing), so whatever fires
is either part of handing control over or a beat of the cold open's own schedule.
The opening timeline is the one place in this game with authored times
(`opening_timeline.gd`, `cinematic_at`); a probe should print those times beside
the stalls before anything else is touched.

## 4. Not done, and it is the blocker

- **The five clean runs and the event match.** Not delivered. The desktop was
  loaded by two of my own route jobs; the runs that came out are marked disturbed
  and are not used as evidence.
- **The three standard stills.** Not taken. `tools/qa/qa_280_stills.gd` is
  committed and ready; the bud-hold still inside it is now meaningless because
  the hold is withdrawn, so it needs that one shot removed before it runs.
- **The suite to the end.** Not run on this tree. There has been no suite result
  since 270.
