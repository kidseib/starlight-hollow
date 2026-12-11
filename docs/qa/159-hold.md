# 159 — a real hold on the right arm

kidseib2's son played the frozen 11.38 build and said the tools float in front of
the child and the arms move on their own. Both faults were real.

## What was wrong

1. **The seat was in the wrong frame.** `_seat_held_tools()` put both props at a
   point in the *body's* frame, `Vector3(0.30, 0.86, -0.34)`, converted once into
   bone space. The probe measured the result: **0.306 m** from the hand bone
   origin to the prop, for both tools.
2. **The right arm kept swinging.** Every clip animates `upper_arm.R`,
   `forearm.R` and `hand.R` for a free arm. The prop rode the hand, so it swung
   with it — but from 0.31 m away it read as a tool floating in the air.

## The arm

Nine hold twins are baked by `godot/tools/build_player.py`, next to the plain
clips and with the same frame counts and timing:

`idle_hold, run_hold, jump_hold, fall_hold, land_hold, glide_hold, grab_hold,
pull_up_hold, interact_hold`

Each one is the plain clip with **only the right arm** replaced by the hold:
shoulder 0°, upper arm `x=-12°, z=9°` (down and a little in), forearm `x=64°`
(bent across the body), hand `x=6°`; the fist ends at hip height. The left arm,
the legs, the hips, the spine, the head and the cape come from the plain clip, so
the child still runs the way the child ran before.

The checked-in glb carries all 18 clips, and `run_hold` has **zero variation** on
`upper_arm.R` and `forearm.R` across its 13 baked keys (frames 0 to 12, read from
the glb's own rotation channels).

`explorer.gd` plays the hold twin whenever a tool is in the hand — that is, in
third person, the same condition that shows the prop — and the plain clip in
first person, where the body is hidden. The swap happens on the next
`_drive_body()` tick, not inside `_apply_view()`, so it is one frame after the
view changes; the body is hidden in that frame in first person, so it is not
visible. `current_clip` still names the state (`run`, `jump_up`, …) so nothing
else in the game had to change.

## The grip

The seat is now written in the **hand bone's own space**, once:

- the prop's own outward axis is turned onto the bone's `+Y`, which runs from the
  wrist down the fingers and is the forearm axis;
- its grip point is pinned **0.04 m** from the bone origin, inside the fist.

| tool | grip point (prop space) | outward axis | hand-to-handle | prop axis to forearm | fist to handle |
|---|---|---|---|---|---|
| Starbolt (`blaster.glb`, 0.62) | `(0, -0.17, 0)` | `-Z` (muzzle) | **0.040 m** | **0°** | touching |
| Leafwhisk (`leafwhisk.glb`, 0.52) | `(0, -0.16, 0)` | `+Y` (brush end) | **0.040 m** | **0°** | on the handle, a third down |

The angle between the prop axis and the forearm axis is zero by construction:
the same rotation that seats the prop sends its axis down the forearm. The
forearm's own axis and the hand bone's `+Y` differ by about 3° in the rig, which
is inside the measurement.

## The probes

| probe | what it measures | result |
|---|---|---|
| `qa_hold_grip.gd` | hand bone to grip point, both tools, 9 clips, 10 frames each, limit 0.08 m | **0.040 m everywhere**, 22 checks, 0 failures |
| `qa_hold_wrist.gd` | right wrist turn in every hold clip, limit 15° | **0.0° in the chest frame in all nine**; the plain run clip reads 75.9°; 15 checks, 0 failures |

Wrist turn per clip, chest frame, then the body root for the record:

| clip | in chest | in body root |
|---|---|---|
| `idle_hold` | 0.0° | 2.4° |
| `run_hold` | 0.0° | 22.8° |
| `jump_hold` | 0.0° | 16.5° |
| `fall_hold` | 0.0° | 1.3° |
| `land_hold` | 0.0° | 25.4° |
| `glide_hold` | 0.0° | 3.1° |
| `grab_hold` | 0.0° | 5.9° |
| `pull_up_hold` | 0.0° | 29.8° |
| `interact_hold` | 0.0° | 16.1° |
| plain `run` (no hold) | 75.9° | 89.6° |

The chest is the right frame for the limit: the arm's parent chain is the chest,
and the whole torso leans and twists as the child runs — that is the run, not the
arm. The body-root number is printed beside it so nothing is hidden.

## Stills — `docs/qa/159-hold/`

| file | what it shows |
|---|---|
| `idle-behind.png`, `idle-three-quarter.png` | standing, tool at the right hip, barrel forward |
| `run-behind.png`, `run-three-quarter.png` | mid-run: the tool stays at the hip while the legs and left arm run |
| `jump-behind.png`, `jump-three-quarter.png` | in the air, the arm still in the hold shape |
| `glide-behind.png`, `glide-three-quarter.png` | gliding, tool still in the hand |
| `grip-close-blaster.png` | the mitten on the Starbolt's grip, barrel out along the forearm |
| `grip-close-whisk.png` | the mitten on the Leafwhisk's handle, first try: the fist sat at the very top |
| `grip-close-whisk-2.png` | the mitten on the Leafwhisk's handle after the grip moved 0.06 m down it |

I looked at the idle, run, glide and both close stills. **The fist sits on the
handle in both close shots.** The Starbolt's burst through the back of the mitten
is not visible; the whisk's fist is at the top of its handle with the brush
pointing down-forward.

## First person

Unchanged. `_apply_view()` and the view-model positions (`blaster_home`, the whisk
at `(0.52, -0.41, -0.79)`) are untouched; the hold clips only play in third
person, where the view model is hidden anyway. `qa_held_tool.gd` still checks
that the body and the held prop hide and the view model returns.

## Rules kept

Run speed, jump height, jump timing, ledge and glide numbers are untouched: no
line of the movement code changed. The camera is untouched. No scene was
restructured; the only new nodes are the two QA probes' cameras.

## Checks

- `qa_hold_grip`: 22 checks, 0 failures.
- `qa_hold_wrist`: 15 checks, 0 failures.
- `qa_hold_stills`: 7 checks, 0 failures.
- `qa_held_tool` (the old held-tool probe) was **not** in `run_suite.sh` when this
  pass was written, so the first-person claim rested on reading the code. It is
  in the suite now, with `qa_hold_grip`, `qa_hold_wrist`, `qa_hold_stills` and
  `qa_pond_chase`, and the 11.40 suite run below covers all five.
- **Full suite: SUITE PASSED, exit 0** (`build/qa/159-suite`, 58 scripts, before
  the five hold probes were added to the list).
- **Pad probe `qa_pad_arc`: 30 checks, 0 failures.**

## Build

| file | bytes | SHA-256 |
|---|---|---|
| `godot/build/windows-11.39-grip/StarlightHollow.exe` | 198,276,520 | `5bea57e8429ea69ab93bb1c8dad6ce178909871b47fd3ea348683ea03b89242a` |
| `godot/build/StarlightHollow-ally-grip.zip` | 121,960,589 | `afdb8fa6e9ea15480f93c80487505fbd01ece819f162b2db027d20ed3d211b88` |

The new exe was booted from its own folder with `--quit-after 240`: **exit 0**, and
the log shows the world building (`POND_RIM_BUILD spots=22 mesh=yes`,
`OPENING_LAMP build id=meadow made=true`). It opens and runs. The zip held only
the exe and `BUILD.txt` — that was wrong: the ally zip has eight entries. The
11.40 build below fixes the layout. The 11.39 boot log was deleted with the
folder's `data/`, so that boot cannot be re-checked from the tree.

The frozen 11.38 folder, the 11.37 folder and
`StarlightHollow-ally-test.zip` were not written to. Their hashes at the end of
this pass: ally zip `5c16aa8e…46e6`, 11.38 exe `5fff61e6…7976`, 11.37 exe
`bc1f61a1…24bb`.

## Not proved

- No human, controller or child review of the hold. The son is the real test.
- The whisk's grip point moved from `(0, -0.22, 0)` to `(0, -0.16, 0)`, which
  puts the fist about a third down the handle with the rest of the handle below
  it. I judged that by eye from `grip-close-whisk-2.png`; the handle was not
  measured from the model's geometry.
- The 3/4 stills were taken from a camera parented to the child, not the chase
  camera.
