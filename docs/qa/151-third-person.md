# 151 — the explorer in the game, from a 3/4 chase camera

The animated body now drives the real player. The game moves the body; the
`AnimationPlayer` plays one clip from the state the child is in. A chase camera
sits about 4 m behind and 1.8 m up, a little to the side, and the child can
switch back to the old first-person view at any moment.

Merged into `godot-development` at `4041268` (merge commit, no history rewrite);
third person is the default view there and the Ally zip is untouched.

## The body in the game

`godot/assets/models/player.glb` was rebuilt at 485,152 B, 5,326 triangles,
SHA-256 `b4931808b9bb1ce555abf381b02915311deaf7c004061daeacb3215543a67392`.
The rig has **22 bones**, including two new cape bones: `cape_a` is a child of
the chest and `cape_b` a child of `cape_a`. The cape weights are split by height
so `cape_b` carries the hem; the cape trails in the run, lifts in the glide and
settles in the land. `qa_player_anim.gd` reads the same 22 bones and still
reports **47 checks, 0 failures**; 21 of 22 bones carry motion.

`explorer.tscn` instances the glb as `PlayerBody` under the player. In
`explorer.gd` `_ready()` finds its `AnimationPlayer` and `Skeleton3D`, sets the
four sustained clips to loop (`idle`, `run`, `fall`, `glide`) because a glb
carries no loop flag, and plays `idle`.

`_drive_body()` chooses the clip from the real state every frame:

| state | clip |
|---|---|
| `grab_state == 1` | `grab` |
| `grab_state == 2` | `pull_up` |
| gliding | `glide` |
| in the air, rising / falling | `jump_up` / `fall` |
| landed, 0.37 s | `land` |
| use press under 2 m/s | `interact` |
| moving faster than 0.6 m/s | `run` |
| otherwise | `idle` |

The run's playback speed follows the actual speed (`velocity / 6.8`, clamped
0.55–1.3) so a slow start does not skate. No movement value changed: 6.8 m/s
walk, 7.4 m/s jump, 16.5 m/s² gravity, the ledge's 1.32 m hang and 0.42 s pull
are the same numbers.

## The camera

- Wanted point: 4 m behind, 1.8 m up, 0.85 m to the side — about 12°, the 3/4
  offset that lets the stride read instead of hiding behind the cape.
- It looks at the head (1.45 m). The distance from the head is 4.45 m.
- Smoothing: 18/s horizontally, 30/s vertically. It snaps on the first frame
  after a toggle, so the jump never leaves the camera behind.
- Collision: a sphere cast (radius 0.22 m) from the head to the wanted point on
  layer 1, excluding the player. The camera sits at the cast fraction, so it
  pulls in before it enters a tree, a wall or the rim. A downward ray keeps it
  0.35 m above the ground.
- When the cast is fully blocked there is nowhere safe to sit, so the camera
  sits at the head and the body hides (the hide threshold is 1.1 m). The child
  sees the world from the head, not the inside of a collider.
- Aim: the ray starts 0.45 m in front of the head and follows the child's facing
  and look pitch. It does not use the camera's look-at pitch, which points down
  at the head and would aim at the ground.

The first-person camera keeps its old position, bob, landing dip, lead yaw,
push-out and FOV code. The only change is that the third-person block is guarded
by `if not third_person`.

**Toggle.** `V` (physical keycode 86), pad `RB` (button 10), the Comfort panel's
`View: Third person / First person` button, and the touch `◉`. Third person is
the default. It is safe mid-jump and mid-glide: the view owns no movement state,
so velocity and the clip continue; the camera snaps to the new rig on the next
frame. It never refuses.

The blaster view model shows only in first person; the body shows only in third
person. In third person the zap flash starts at the right hand's bone.

## What the probes say

`qa_third_person.gd` walks the opening in third person (in the suite): **45
checks, 0 failures**. The checks include:

- third person is the default; the body shows; the blaster does not; the body
  idles at spawn.
- the camera is 4.00 m behind, 1.8 m above the head, 0.85 m to the side, 4.45 m
  from the head, and starts outside geometry.
- running plays `run`, the clip loops (it does not stop after 0.4 s), the
  skeleton follows it, and the playback speed is 1.00.
- the jump plays `jump_up`, the descent `fall`, the landing `land`; the held jump
  glides and plays `glide`.
- the Falls ledge: `grab` on the catch, `pull_up` on the pull, the child ends on
  top (3.79 m against the 3.19 m lip).
- the camera stayed out of geometry: 0 hits of 20 sampled frames in the run, 0
  in the glide, 0 across the ledge catch and pull.
- `V` switches to first person (body hidden, blaster shown) and back; the toggle
  works mid-jump and returns to the same view.
- the third-person aim finds the ledge stone and the use press fires.

### The third-person retune

The jump, ledge and glide were tuned for a first-person eye. On the merged tree,
in third person (`qa_third_person.gd`, windowed):

| move | number | camera |
|---|---|---|
| jump | apex 2.88 m, air 1.40 s, lands on `land` | 4.47 m, body at (576, 370) of 1152×648 |
| glide | descends 1.08–1.17 m/s across runs | 4.47 m, body at the same screen point, 0 hits |
| ledge | lip 3.19 m, 2.81 m above the Falls base, ends at 3.79 m on top | 4.47 m, 0 hits across the grab and pull |

The body sits at 50% × 57% of the frame during the jump and the glide, so the
camera does not push it off screen. No movement value changed: no run speed,
jump height, jump timing, ledge height or glide rate. No camera value changed
either, because nothing measured wrong. The numbers cannot judge the mesh
against the lip; the grab still `04-grab.png` shows the lip in front of the body
and no cut.

### The feel pass

Measured on the windowed build at the Meadow spawn, before and after:

| Item | Before | After |
|---|---|---|
| Camera settle after a 120 degree turn (within 5 cm) | 71 ms | 58 ms |
| Camera settle after a jump land | 294 ms | 176 ms |
| Camera lag behind the head during a jump | not measured | 0.030 m max, 0.021 m at the apex |
| Camera dip on a land (third person) | 0 (the chase camera ignored `landing_dip`) | **0.054 m**, settled in 176 ms |
| Land clip | `land` | `land` |
| Body squash on a land | none (the rig carries none) | **0.915 scale** (8.5 %) for ~0.2 s |
| Stop distance from full run | 0.24 m | 0.24 m (no constant changed) |
| Start to full speed | 97 ms | 99–108 ms |
| Jump apex / air | 3.08 m / 1.48 s | 3.08 m / 1.48 s |

What changed in `godot/player/explorer.gd`: the chase camera head now adds
`landing_dip`, so a land dips the third-person camera; the dip settles over
0.19 s instead of 21 ms; the body squashes on a land (skipped under reduced
motion); one shared particle emitter (`LandDust`) fires a puff on landings, on
turns faster than 1.8 rad/s at run, and on every 1.55 m stride at run (skipped
under reduced motion); short pad rumbles (70–130 ms) fire on a land, on a zap
that hits and on a ledge grab, counted in `rumble_events` for the probes.

Probe `qa_feel.gd` (windowed): **13 checks, 0 failures**, 97 s, log
`godot/build/qa/151-feel-final/qa_feel.log`: turn 58 ms, land 176 ms, cam dip
0.054 m, squash 0.915, stop 0.24 m in 88 ms, start 90 ms, jump 3.08 m / 1.48 s
with the camera 0.030 m behind the head at most and 0.021 m at the apex, land
rumble 0 → 1 (one per land; the spawn settle gives none), zap rumble 3 → 4,
first-person dip -0.078 m.

The dust is 14 puffs of 0.12 m spheres scaled 0.55–1.6 (0.13–0.26 m), 0.7 s,
colour `#f1ead6`, fired at the feet. At the land peak the primitives rise by
608 (14 × ~43 triangles) and the draw calls do not rise (71 → 67; the camera
moves during the land, so read the primitive count, not the draw pair).

Stills in `docs/qa/151-feel/`: `05-land-puff.png` (the real chase distance: a
ring of cream puffs at the feet that does not hide the child), `06-pad-turn.png`
(a turn driven through `_look` at the pad's 2.1 rad/s step — the same code path
the stick uses, not a physical stick) and `07-land-dip-fp.png` (first person:
reticle, no body). The grab rumble is checked in `qa_third_person.gd`.

Open: the pad-turn still is not a physical stick; the dust and squash skip
under reduced motion but the land dip does not.

### The reticle and the Comfort row

The reticle belongs to the first-person eye: in third person the screen centre
is the child's own back, so the HUD draws no reticle there and the target glow
on the prop shows what the aim found. Four stills in
`godot/build/qa/151-reticle/` prove it: `01-open-tp` and `02-close-tp` (no
reticle anywhere near the body), `03-open-fp` and `04-close-fp` (the centre
ring, no body). Probe: **8 checks, 0 failures**.

The Comfort **View** row now follows the explorer's `view_changed` signal, not
only its own button. The pad probe reads the row after an RB toggle and after a
V toggle: **30 checks, 0 failures**.

### The handheld build

`godot/build/windows-11.36-third` is the stamped build: `StarlightHollow.exe`
**198,112,464 bytes**, SHA-256
`bf4bd67fb75affe7ccc895315693ba954c4c2060568c8845274ca4d4742783ca`, commit
`5861c6d`, suite 59/59 exit 0 (`godot/build/qa/151-build-suite`), preset
`Windows Desktop`; `STAMP.md` in the folder holds the detail. The exe boots
headless (exit 0, the Meadow built). The Ally zip
`godot/build/StarlightHollow-ally-test.zip` is **121,823,113 bytes**, SHA-256
`b7e3e7ee97634d9a15f1217f63f69f0b9c36ee7fefd5250133871270466aae8b`, built from
that folder.

`qa_pad_arc.gd` on the merged tree: **28 checks, 0 failures**, including "The d-pad reaches the View
button", "A switches the view", "The body follows the view", and "RB toggles the
view in play".
`qa_touch_arc.gd`: **16 checks, 0 failures**, including "The view button switches
the view" and back.

`qa_third_person_still.gd` (windowed): **11 checks, 0 failures**, including the
tight spot where the camera pulls in to 1.50 m and still shows the body.

### Suite

Full suite on the merged tree, `godot/build/qa/151-merge-suite2`:

`SUITE PASSED — 59 of 59 scripts, 0 failures (exit 0).`

`qa_third_person` runs headless in the suite (43/0, the two screen-framing
checks need a drawn viewport) and windowed on its own (45/0, body at 50% × 57%).

`quest_campaign_smoke.gd` is 0 in about 35 s; the whole suite is about 15 min.

Nine probes and gates asked for the old first-person rig, because they judge
the eye-height frame or precise zaps and the chase camera rewrote the pose they
set. Each asks for first person only once play has started; a toggle before
`active` leaves the rig half-applied.

- `qa_crown_density.gd` — 8/0. It now asks for first person and sets
  `look_pitch` to its stand aim; before, the chase camera overwrote the aim and
  the near band read 35 rays instead of 67.
- `qa_meadow_route.gd` — 39/0. It judges sightlines and the crest frame from the
  eye; the line's "starts dim" check is now `lit <= under_feet`, which is what
  its own comment says (the game does not warm the disc under the feet at rest).
- `character_beats_smoke.gd` — 0 failures. It runs in first person; its precise
  zaps are not a camera test.
- `zone_lift_smoke.gd` — 0 failures. Same reason.
- `movement_smoke.gd` — 0 failures. Its tool-model and eye-pitch checks are
  first-person numbers.
- `movement_feel_smoke.gd` — 0 failures. The camera lead it measures is the
  first-person camera's.
- `facing_smoke.gd` — 0 failures. Sign facing is judged from the eye.
- `camera_collision_smoke.gd` — 0 failures. It is an eye-versus-doorway test.
- `adventure_smoke.gd` — 0 failures. Its own `_aim` now sets `look_pitch`; the
  old `camera.rotation.x` write left the words-library zaps missing.

`slice_smoke.gd` stays in third person and its 0 is a real third-person proof:
its `_point_at` sets `look_pitch` from the head, and the touch zap then hits the
answer tile and solves the shape sign.


The suite list gained `third_person||tools/qa/qa_third_person.gd`, so Windows
and CI run it from now on.

### Aim assist and the blocked camera

The forgiving cone now casts from the aim ray, not from the chase camera: in
third person the camera looks at the head, so its old ray pointed at the child's
back and the ground. The offsets, the 15 m reach and the cone are unchanged.

`qa_third_person.gd` measures a near-miss band on a clean 0.4 m target 10 m out
and up, clear of the ledge art: the aim steps sideways 2 cm at a time, and each
step records where the direct ray misses and the assist still catches, in each
view.

| view | assist band (outer edge) |
|---|---|
| third person | 1.04 m |
| first person | 1.08 m |

Third person reaches 1.04 m and first person 1.08 m: a 4 cm difference at
9.5 m, about a quarter of a degree. The cause is the start point, not the cone:
third person casts from head + 0.45 m along the aim, first person from the eye,
and an angular cone edge lands 3–4 cm further out from the nearer start. The
cone, its offsets and its 15 m reach are identical; the probe's parity gate is
10 cm.

The blocked-camera case puts a slab 0.35 m along the camera line, freezes the
player and calls the real chase update. The camera stops 0.02 m from the head,
reports blocked, hides the body and keeps its last good rotation; the guarded
`look_at` is not called (the held rotation is that evidence) and the basis stays
orthonormal, and the probe log carries no `look_at` error. Probe: **45 checks,
0 failures**, 95 s.

## The perf cost

`qa_third_person_perf.gd`, 1280×720, Medium quality, one 4 s sample per view
after 60 skipped frames, on the real GPU, both at 60 fps (vsync):

| view | draw calls | process time | peak |
|---|---|---|---|
| third person | 1,856.0 | 17.72 ms | 19.05 ms |
| first person | 2,058.2 | 17.56 ms | 19.73 ms |
| difference | −202.2 | +0.16 ms | −0.68 ms |

Third person costs **0.16 ms of process time** (about 1%) and draws **202 fewer
calls**, because the blaster view model is hidden. Both views are at the 60 fps
vsync cap. No ceiling was raised and no budget value changed. This is one
machine and one spot; it is not a hardware FPS claim.

## Stills

`docs/qa/151-third-person/`, 1280×720, Medium quality, the real game, number
order:

1. `01-run.png` — the run on the Meadow path from the 3/4 offset.
2. `02-jump.png` — the jump, in the air.
3. `03-glide.png` — the glide, cape lifted, feet clear of the grass.
4. `04-grab.png` — the catch at the Falls ledge, hands at the lip.
5. `05-tight.png` — the tight spot: the camera pulled in to 1.50 m with the
   stone behind it, the body still shown.

## What is not proven

- No human or controller playtest. The pad and touch probes inject the same
  events; they do not prove a real controller's feel or a child's aim.
- The perf is one sample on this computer, at 60 fps with vsync. It does not
  prove a frame cost on the ROG Ally or in a dense island.
- The two beat smokes now run in first person. The third-person aim is proven
  only by the ledge-stone check, not by every authored target.
- The reticle is first-person only now; the aim cone and its offsets were not
  touched, so the third-person assist is unchanged.
- The assist band is measured on a probe-only target, not on every authored
  target; another target's size moves the direct edge, not the cone.

## The one thing to fix next

Raise the chase camera's look-at point by about 0.35 m (or draw the reticle at
the aim ray's far point) so the reticle clears the head, then re-shoot the five
stills and re-run the third-person probe.
