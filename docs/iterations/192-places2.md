# 192 — the market turns to the path, and the far bank pays

## 1. The market sightline

The answer was the view, not another prop. The square moved **out from behind the
Star Tree** and every counter turned **west, to the path**.

| Thing | Before | After |
|---|---|---|
| stall 1 (red awning) | `(3.90, 3.80)` yaw -0.47 | `(5.60, 3.40)` yaw -1.15 |
| stall 2 (ochre awning) | `(3.90, 6.20)` yaw -0.50 | `(6.60, 6.00)` yaw -1.15 |
| stall 3 (blue, special, lit) | `(6.60, 0.20)` yaw -0.60 | `(8.40, 0.60)` yaw -1.15 |
| stall 4 (trail, teal) | `(6.20, 17.40)` -1.55 | unchanged |
| eight ground props | x 2.5-5.6, z 0.9-7.0 | crate `(7.3,3.8)`, basket `(5.0,3.0)`, pot `(6.2,2.6)`, sack `(7.7,6.3)`, bucket `(5.0,7.1)`, cloth `(5.3,8.7)`, crate `(6.6,7.1)`, basket `(7.3,2.5)` |
| pennant rope | `(1.45, 2.2)` to `(8.35, 6.9)` | `(3.60, 9.20)` to `(3.60, 0.20)`, flags turned west |
| market pool light | `(4.9, 4.6)` | `(6.9, 4.4)` |

**Where it sits and why.** The square now stands 2-6 m east of the path with its
front edge on the walking line, and the Star Tree — unmoved at `(0, 0, 4)` — frames
the left of the view instead of covering it. The first move I tried was
**3.6 m further east and 1.8 m further north**; it read well (`first move` stills
were thrown away) but it put the ochre counter across the authored sparkle trail,
and the first-sixty route test dropped from 31 touches a minute to **7**: the
walker walked into the counter at `(8.09, 8.97)` and never moved again. That is a
child's route slowed to a stop, so the square came back 2 m west to `x 5.6-8.4`,
where the trail passes in front of the awnings. **The square is where the trail
already expects a market, and it now faces the path.**

**Reading the new stills.** `docs/qa/192-places2/`:
- `191-market-before.png`: the trunk takes the left half, both awnings sit behind
  it, and the goods are three small orange marks.
- `191-market-after.png` (path, 12 m): the trunk is the left frame, the blue and
  ochre awnings stand clear in the middle, the pennant line crosses the front, and
  the warm pool sits under them. **It reads as a market, not only as an open
  place.**
- `191-market-near-after.png` (5 m): the counters fill the frame, the flag row
  reads as separate colours, and the crates and sacks are at knee height.

**The pennants were not changed.** At 12 m they read as a coloured line with
separate flags at 5 m, so widening or thinning them would have been a change
without a reason.

## 2. The reward for crossing

One small paper lantern on the far bank at `(-18.6, 5.2)`, built in
`meadow.gd::_build_bridge_lantern`. The child zaps it once; it lights, a warm pool
appears, and the coin and restore effects play. It is the game's own `ZapTarget`,
`Scenery` primitives and effect bus.

**The save change is one flag:** `meadow-bridge-lit`, added to the story whitelist
in `AdventureSave` (`story_ids`). Nothing else in the save shape changed.

- A **fresh save** has no key, so the lantern starts dark.
- An **old save** never names the key, and `_known_ids` drops unknown keys, so it
  loads with the lantern dark and keeps every flag it had.
- A save that lit the lantern carries the key, and the reload finds it lit with no
  sound and no second pay.
- An unknown key in the same slot is **dropped**, not trusted.

## 3. The market voice — not shipped

The brief allowed a self-baked bell measured at -16 LUFS. This machine has **no
LUFS meter and no offline audio toolchain**: no ffmpeg, no sox, no Python, and the
project's Kokoro bake path is not installed here. A bell written by hand into a
`.wav` could be produced, but its loudness could not be **measured**, and the rule
is "if it cannot be measured at -16 LUFS, do not ship it". The slot stays open.
The honest fix is to install ffmpeg, bake one 0.6 s bell, measure integrated
loudness, and play it from a positional `AudioStreamPlayer3D` at the square with
`volume_db` set from that measurement.

## Frame cost, 300 frames per stand

**The valid pair** was taken back to back on a quiet machine (before with the
change stashed, after immediately with it in):

| Stand | Before mean / worst (ms) | After mean / worst (ms) | Delta |
|---|---|---|---|
| market, from the path | 11.67 / 18.4 | 11.93 / 18.5 | **+0.26** |
| market, 5 m | 10.80 / 16.7 | 10.97 / 16.6 | **+0.17** |
| bridge near end | 12.54 / 18.8 | 12.65 / 18.5 | **+0.11** |
| bridge far bank | 13.72 / 21.1 | 13.86 / 20.3 | **+0.14** |

**0 frames over 22.2 ms in either run at any stand.** A **second pair, taken after
the 2 m nudge** to the square, was **thrown away**: the whole machine had drifted
(11.7 to 14.7 ms on the same unchanged before-run), and that pair reported the
bridge 1.7 ms *slower* after the change, where no geometry changed at all. The
objects are identical between the two positions — three stalls, eight props, one
pool light — so the first pair measures the piece and the second measures the
machine.

## Not proven

- Nobody has walked it. The market judgement is mine, on stills.
- The pennants were never watched moving; only built and sampled.
- The far-bank lantern's light was never seen switching on by a hand. The travel
  probe and the save test cover the mechanism, not a play session.
- The far-bank lantern rebuilds a paper lantern that `meadow_lantern.gd` already
  builds, and it allocates its warm material on the pay frame. Both are recorded
  as cost, not as done.

## The save audit, and the defect it found

The independent audit of the save path ran before the push and **blocked it on one
real defect**: the lantern was parented to the scene root and was not in
`_hub_objects()`, so after crossing the bridge and travelling, a post, a light and
a zappable `StaticBody3D` on layer 2 — the layer the aim ray sees — stayed
standing at `(-18.6, 5.2)` in every other zone, and a zap from there would have
written the Meadow flag.

Fixed before the push:

- the lantern is now built under the Meadow world (`world.add_child`), so it
  travels and hides with the hub;
- `bridge_lantern` is now in `_hub_objects()`, so leaving the Meadow also zeroes
  its zap target's layer and disables its processing.

`godot/tools/qa/qa_192_lantern.gd` (suite entry `lantern_travel`) proves it:
built and visible at home, **hidden and not zappable on an island**, visible and
zappable again on return, and a lit lantern carries a light with no target left,
**12 checks, 0 failures**.

The audit's seven other save questions were all NOT A RISK with the proving line:
old saves load with the flag off; a save written by this build loses only the key
in an older reader; the key is whitelisted and pays nothing on its own; nothing
else in the save shape changed; the flag is written once; and the new test runs
headless on a throwaway base.
