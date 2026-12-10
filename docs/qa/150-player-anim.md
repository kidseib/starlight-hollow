# 150 — the explorer's nine clips

The body from iteration 149 now carries nine named clips, baked into
`godot/assets/models/player.glb` and imported by Godot as one AnimationPlayer.
Everything is in place: no root motion, the game still moves the body. The rig
is unchanged (20 bones); no joint made a clip impossible.

Branch `third-person`. `godot-development` and the Ally zip are untouched.

## The clips

| clip | length | frames at 30 fps | kind |
|---|---|---|---|
| `idle` | 3.000 s | 90 | loop: breath, weight shift, head drift |
| `run` | 0.400 s | 12 | loop: two contacts, two flights |
| `jump_up` | 0.500 s | 15 | one-shot: crouch, push, reach |
| `fall` | 0.600 s | 18 | loop: arms out, legs split |
| `land` | 0.367 s | 11 | one-shot: 0.10 s squash, then settle |
| `glide` | 0.800 s | 24 | loop: arms wide, body 20° forward |
| `grab` | 0.267 s | 8 | one-shot: neutral to the hang |
| `pull_up` | 0.433 s | 13 | one-shot: hang to neutral |
| `interact` | 0.467 s | 14 | one-shot: right-hand reach |

The game's own numbers set the timing. The jump rises for 0.50 s: 7.4 m/s
against 16.5 m/s², with the soft apex (0.58×) under 1.25 m/s. The ledge hang is
1.32 m below the lip (`hang_point()`), and the pull is 0.42 s in
`explorer.gd`; the clip is 0.433 s, one frame longer at 30 fps. The glide loop
matches the held glide, not a one-shot.

## The run and the 6.8 m/s

The game moves the body at 6.8 m/s (`WALK_SPEED`). A planted foot must travel
backwards at exactly that speed, or the child skates.

- Cycle 0.400 s, so the body covers 2.72 m per cycle: two steps of 1.36 m.
- Stance is 0.0926 s (2.78 frames of 12). At 6.8 m/s the ankle travels 0.63 m,
  from 0.30 m in front of the hips to 0.33 m behind them. That is inside the
  leg's reach: the hip drops to 0.72–0.755 m in stance and rises to 0.79 m in
  flight, and a two-bone solve sets the thigh, knee and foot every frame.
- The rest of each step (0.73 m) happens in flight, which is why the run reads
  as a bound rather than a jog. The legs are 0.71 m long; a longer stance would
  put the foot outside their reach.
- Measured in the engine: the stance ankle moves at **6.831 and 6.835 m/s**
  (0.5% above 6.8, from the hip bob). No skate.

## Loop and neutral checks

`godot/tools/qa/qa_player_anim.gd` loads the glb, samples every bone at the
first and last frame of each clip, and compares. Rotation is the angle between
pose quaternions; position is the distance between pose positions.

| clip | first vs last (loop) | start vs neutral | end vs neutral |
|---|---|---|---|
| `idle` | 0.0396° / 0.000000 m | — | — |
| `run` | 0.0560° / 0.000000 m | — | — |
| `fall` | 0.0000° / 0.000000 m | — | — |
| `glide` | 0.0560° / 0.000000 m | — | — |
| `jump_up` | — | 0.0000° | 0.0000° |
| `land` | — | 0.0000° | 0.0000° |
| `interact` | — | 0.0000° | 0.0000° |
| `grab` | — | 0.0000° | 150.1168° (the hang) |
| `pull_up` | — | 150.1168° (the hang) | 0.0000° |

The worst loop difference is 0.056°, one eighteenth of a degree: no pop. The
one-shots that stand alone start and end at the neutral pose to 0.0000°.
`grab` and `pull_up` are a chain: `grab` ends on the hang and `pull_up` starts
there with a 0.0000° difference, and the pair opens and closes at neutral. A
`grab` that ended neutral would drop the hands off the lip before the pull.

19 of the 20 bones carry tracks; `root` is the stationary base and holds no
keys. Probe result: **47 checks, 0 failures**.

## Stills

`docs/qa/150-player-anim/`:

- `run-01.png` … `run-06.png` — one loop at phases 0, 1/6, 2/6, 3/6, 4/6, 5/6
  (frames 0, 2, 4, 6, 8, 10), from the real Meadow at the route start, camera
  4 m behind and 1.8 m up, 1280×720, Medium quality so the feet are grounded.
- `engine-back.png` — the same camera with the run pose at phase 0.5, to sit
  beside iteration 149's standing shot.

The still probe is `godot/tools/qa/qa_player_run_still.gd` (branch only, 14
checks, 0 failures). `QA_ALL_CLIPS=1` also writes one still per clip for review.

## What is not proven

- The clips are not wired into the game. `explorer.gd` on `godot-development`
  still runs the first-person camera and has no AnimationPlayer; that is the
  next turn's job.
- I looked at the clips as stills and as side renders, not in motion. The run
  loop closes and the stance foot does not slide, but the feel of the timing at
  60 fps is unproven.
- The cape has no bones. It follows the chest and spine, so it leans and
  swings with the body but does not trail on its own.

## Least happy with

The run as seen from directly behind. The chase camera looks along the sagittal
plane, so the stride shows mostly in the boots and the body bob, and the cape
hides the thighs. The side renders show a clean stride; the 4 m strip shows a
small figure. The next levers are a slight camera offset (a 3/4 chase angle) or
two cape bones, not more leg swing.

## Rebuild

```
cd godot
"C:/Users/error/tools/blender/blender-4.5.3-windows-x64/blender.exe" -b \
  -P tools/build_player.py -- --shots /tmp/player-150 --poses /tmp/pose-sheet
```

`--poses` writes fast Workbench side renders of the key poses; it is a debug
option of the build script, not a deliverable.
