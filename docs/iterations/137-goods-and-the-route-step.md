# 137 — the goods on the counters, and what the 24.97 m step was

## The route step

The route gate's 25 m step is **not** a fresh island at the origin. The probe
now prints the event:

```
OPENING_LOOP_FALL island=words from=(-3.0, -12.0, 57.0) to=(0.0, 0.0, 32.0) step=25.08
```

The child walked off the words rim, fell 12 m below the world, and the game's
fall rescue returned them to the words spawn. Same island, so the probe's
island-change reset did not fire and the rescue read as a teleport.

The probe now counts a jump as a rescue when the previous sample is under the
world (y < -2) and prints `OPENING_LOOP_FALL`. The teleport check passes. The
walk-off is the probe's own approach line to the Meadow arch, not a route a
child takes; the game's rescue works.

The second-act chain still fails **7 of 34** (was 8): the child reaches the
words rim instead of the Meadow arch, so the chapter 2 ask never starts. This is
recorded, not fixed.

## The goods

Each stall has one trade, built as ten shapes on the counter (0.3–0.55 m, no
collision):

| stall | trade | shapes |
|---|---|---|
| red awning | fruit | six warm orbs, three colours |
| amber awning | cloth | three folded bolts plus one hanging over the front |
| blue pavilion (special) | pottery | four jars on the front counter, three on the back |
| teal straggler | roots | five squat greens and browns |

Materials are named `goods_fruit`, `goods_cloth`, `goods_pottery`, `goods_roots`
and sit in colours warmer or cooler than the timber.

**What the frames show** (`godot/build/qa/137c.stalls/`):

- `stalls-4m.png`: the fruit pile and the cream folded cloth read on the two
  counters, clear against the wood.
- `stalls-8m.png`: the camera looks at the pavilion's **back wall**; the goods
  are behind it. The five rays name stall wood and the cloth under the counter.
  The goods' own rays stop at the same wall. So the goods do **not** read at
  8 m from that side. Frame named, left as it is.
- `stalls-counter.png`: the fruit orbs and the red hanging cloth fill the
  frame; the goods read by eye at the counter too. The five fixed rays still
  land on wood and cloth, because they sample the frame's centre and corners,
  not the shapes.

## The cove shells

The shell models are authored with their base below the origin. Each quest item
now carries a `lift` in metres from the sweep's ground rays: shell one 0.19,
shell two 0.19, shell three 0.18. `_build_item` applies it, so the shells sit on
the sand.

## Not done

No Meadow palette pass. I captured `meadow-spawn.png` (`art_meadow.gd`) but the
frame came out black, so I have no opening view to judge and I changed no colour
or light. The look of the meadow is unchanged. The cove shell corner was not
captured either.

The `cove_shell` prop the sweep reads at -0.45 is the treasure model shared by
all treasure items; it is not one of the three named shells and is not lifted.
