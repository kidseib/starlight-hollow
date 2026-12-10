# Starlight Hollow — 11.35-look

A playable Windows build. Copy the whole folder and run `StarlightHollow.exe`.
The game writes saves and settings to a `data` folder beside the executable.

This build carries the Words rim fix and the loose-ends commit (`0671eed`). The
previous build, `11.34-look`, predates both.

## What this build fixes

### The Words rim fall

Before: a child who walked off the top of the Words island fell about 12 m to
the cliff skirt and the game rescued him:

```
OPENING_LOOP_FALL island=words from=(-3,-12,57) to=(0,0,32) step=25.08
```

Now: one hidden wall of 96 vertical ribbon segments stands on the Words lip,
where the plateau ends. It is 6 m tall, follows the lip through its four inward
notches, and collides on both faces. The child stops at it and slides along it.

Probe: `godot/tools/qa/qa_rim_wall.gd`, suite entry `rim_wall`. It walks the child
straight out at 16 headings (22.5° apart) from 3.0 m inside the rim, 2.6 s each,
and asserts each one stays on the island, never enters the fall rescue and never
leaves the ground.

Numbers from this tree:

```
RIM_WALL island=words vertices=3673 lip=96 points=96 walls=1
RIM_RESULT headings=16 stayed=16 reached_rim=16 blocked=0 fell=0 rescued=0 worst_drop=-1.75
QA qa_rim_wall: 22 check(s), 0 failure(s), 53 s
```

`reached_rim=16` is the distance to the nearest rim segment; every printed
heading reads 0.33 m, which is the child's radius against the wall. The lip is at
radius 52.18 at its farthest and the rescue leash is 56.96, so the child is
stopped 4.8 m inside the leash.

Three earlier shapes failed and are on record: a box ring on the lip left gaps at
the inward notches and the child walked 9.7 m through at 45° and 225°; a
one-sided ribbon then let 8 of 16 headings fall 6 m. The shipped shape is one
closed ribbon with backface collision on.

### The bud height

Before: the first guard dropped `meadow-sunbeam-root` to 6.0 m, where the Star
Tree stood 1.52 m in front of it and the frame's bud pixel read as leaves
(`frames-before/bud-6m.png`).

Now: `content.json` states the rise as 16.2 and the bud stands at **15.969 m**,
0.28 m below where it was always drawn, with a clear eye ray. Hiding it changes
825 sampled pixels at the same stand (`frames-after/bud-16m.png`).

The five first-hit ground sites: all six world scripts now call `GroundProbe`,
which takes a collider as terrain when it sits on collision layer 4 or its name
contains "Ground", and queries layers `1|4`. `qa_ground_sites` holds 50 checks.
Four of the five sites were already clean on the ground; only the two calls that
reach the bud (site A in `meadow.gd`, site E in `opening_quest.gd`) needed it.

`qa_meadow_route` now runs inside the suite (39 checks, 47 s) instead of stalling
in `_capture`.

## What this build does not prove

- **The canopy step does not hold.** At the measured stand (-16, -1, 22), 1.45 m
  eye, under `CommonTree_2`, the near canopy is **0.409** and the middle is
  **0.325**: near leaves are **brighter** than middle leaves. The three-step plan
  0.30 / 0.50 / 0.55 is not what the world as built gives (near +0.11, middle
  −0.175). Closing that gap is a light change, and **no light change was made**.
  The sky band there reads 0.519.
- **No human has walked this build.** Every number here comes from a headless run
  on this tree. Nobody has played the rim, the bud view or the route with a
  keyboard, a controller or a child.
- The rim probe walks 16 radial headings for 2.6 s each. It does not test
  jumping, dashing, or a child who starts outside the wall (an old save).
- The build was booted headless only; the windowed path was not run.

## Suite

**55 of 55, SUITE PASSED**, run on the exact tree this build was exported from
(`/tmp/suite56.log`, 55 `ok`, 0 `FAIL`). `rim_wall` is entry 10: 22 checks, 0
failures, 52 s. `ground_sites` (50 checks) and `meadow_route` (39 checks, 47 s)
are entries too.

## Build

- `godot-alpha.11.22`, folder `godot/build/windows-11.35-look`.
- `StarlightHollow.exe`, 197,966,704 bytes, SHA-256
  `dc8ffba2aab9eb92c0138f2b103a8e974e5cd9c400792b6d10806eea9a0a097b`.
- `BUILD.txt`, `CREDITS.md`, `SHA256SUMS`, `frames-before/`, `frames-after/`
  are in this folder.
- Started headless from the build folder with `--headless --quit`: exit 0, and
  the log printed `ROUTE_LURE points=19 span=59.1` and
  `OPENING_LAMP build id=meadow made=true`.
