# 340 — Crouch and the three crouch-only pickups

Date: 15 December 2026
Branch: `godot-development`
Start HEAD: `daac14c` (version `godot-alpha.11.65`; no version bump, no export, no seal folder touched)
Code commits: `315f5d9` (game code), `e5949e8` (crouch probe and reachability step); this record is the following docs commit.

## 1. Result

- One new input action, `crouch`, bound to **Shift** on keyboard (physical keycode
  4194325), **D-pad down** on pad (`JOY_BUTTON_DPAD_DOWN = 12`), and a touch
  button at `frame - Vector2(248, 178)` (radius 32, glyph `▼`).
- Hold-to-crouch state in `Explorer`: body 0.62x tall / 1.10x wide, 0.12 s blend,
  0.70x walk speed (6.80 -> 4.76 m/s), 0.45 m lower first-person eye, normal
  `JUMP_SPEED` 7.4 m/s jump out, 8 frames to stand back up from a held crouch.
- One crouch-only pickup per opening zone: `FunPickup39` in Meadow, Grove and
  Words, taken from the existing walk-in set and lowered from 0.88 m to 0.43 m
  under a low four-post wooden cover. Prompt: `Shift  Duck under` (pad:
  `D↓  Duck under`, touch: `▼  Duck under`).
- `qa_340_crouch.gd`: **94 checks / 0 failures** (34 s); five 1280x720 stills
  written and viewed.
- Reachability: `REACH327_SUMMARY taken=126/126 failures=0` (128 checks / 0
  failures, 214 s).
- `bridge_cross`: 8 checks / 0 failures; `game_feel`: 43 PASS / 0 failures.
- Perf Low 1920x1080 warm, before and after (see §7): all means stayed above the
  45 fps floor; no ceiling raised.
- Full suite (`qa.ps1 -Out build/qa/340`): **75 entries / 3,459 pass / 0 fail /
exit 0 / SUITE PASSED** at `e5949e8` (see §8).

## 2. What was free and what was bound

Existing 13 actions in `godot/project.godot`: `left`, `right`, `forward`, `back`,
`jump`, `zap`, `puff`, `tool`, `view`, `replay`, `codex`, `pause`, `start`.
Existing keyboard keys in use: W/A/S/D, arrows, Space, E, F, Q, V, R, C, Escape,
Enter. **Shift was free.**

Pad buttons in use across the 13 actions: 0 (jump/start), 1 (tool), 2 (zap),
3 (replay), 6 (pause), 9 (codex), 10 (view), 11 (puff). Free buttons are
**4, 5, 7, 8, 12, 13, 14**. Chosen: **D-pad down (12)**, because puff already
uses D-pad up (11), so down is its natural opposite and sits outside the
stick/face-button set used for movement and actions. It is only read by
`Explorer._physics_process` while the child is active; menus still own the
d-pad for focus.

Touch layout before 340 (canvas coordinates, `frame = visible rect size`):

| control | position | radius |
| --- | --- | --- |
| move | `(92, frame.y - 96)` | 66 |
| zap `✦` | `frame - (78, 100)` | 49 |
| jump `↑` | `frame - (182, 66)` | 36 |
| replay `♪` | `(frame.x - 52, 51)` | 31 |
| pause `Ⅱ` | `(frame.x - 135, 51)` | 31 |
| codex `▤` | `(frame.x - 52, 102)` | 31 |
| tool `↻` | `frame - (77, 221)` | 34 |
| view `◉` | `frame - (77, 300)` | 31 |
| puff `✧` | `frame - (168, 178)` | 36 |

New touch crouch button: `frame - (248, 178)`, **radius 32**, glyph `▼` (already
covered by the HUD's DejaVu Sans fallback set). At 1152x648 this is
`(904, 470)` against puff at `(984, 470)`: **80 px apart**, 12 px clear of the
68 px radii sum. The touch hit tests use radii 38 for crouch and 40 for puff, so
the press targets are also 80 px apart and do not overlap. Nearest control is
puff (80 px); distances to jump ~130 px, tool ~176 px, zap ~187 px, view ~227 px,
move ~830 px.

`crouch` was added to the keyboard remap screen (`KEY_ACTIONS`, label `Crouch`)
so Shift can be remapped and Reset to defaults restores it.

## 3. Crouch state and pose numbers

Constants in `godot/player/explorer.gd`:

| value | number |
| --- | --- |
| `CROUCH_SPEED_MULT` | 0.70 (walk 6.80 -> 4.76 m/s) |
| `CROUCH_BLEND_TIME` | 0.12 s (down and up; measured return 8 physics frames) |
| `CROUCH_SCALE_Y` | 0.62 body height |
| `CROUCH_SCALE_WIDE` | 1.10 body width/depth |
| `CROUCH_EYE_DROP` | 0.45 m lower first-person eye (1.42 -> 0.97 m) |
| jump | unchanged `JUMP_SPEED` 7.4 m/s; crouch clears on the jump frame |

Rules:

- Hold-to-crouch: `Input.is_action_pressed("crouch")`, or a finger held on the
  touch crouch button (`crouch_finger`), only while `is_on_floor()` and not
  during a beat/grab. No toggle, no crawl, no slide, no new movement physics:
  acceleration 58, friction 62, gravity 16.5, coyote 0.20, jump buffer 0.20,
  glide, aim ray origin (1.45 m), aim allowance and reach are untouched.
- The pose is the existing `land_squash` body scale combined multiplicatively
  with the crouch scale (`body.scale = body_base_scale * Vector3((1+0.065*land_squash)*crouch_wide, (1-0.13*land_squash)*crouch_y, ...)`).
  No new animation clip or asset; the existing idle/run/jump clips play.
- Third person and ledge cameras were not changed. The chase camera still looks
  at `global_position + 1.45` and keeps its 4 m / 1.8 m / 0.85 m rig; only the
  first-person eye drops by 0.45 m. Because the crouch lives in the body scale,
  it does not fight the chase camera or ledges; the crouch was fitted to the
  existing camera rather than the camera moved for the crouch.
- `set_active(false)` and `_begin_grab` clear crouching, crouch blend and the
  pose scale so a pause or grab cannot leave the body squashed.

Probe output (`qa_340_crouch.gd`):

```
CROUCH340_BINDING action=crouch keys=[4194325] pads=[12]
CROUCH340_DEVICE device=keyboard engaged=true blend=1.00 scale_y=0.620
CROUCH340_DEVICE device=pad button=12 engaged=true blend=1.00 pad_active=true
CROUCH340_TOUCH at=(904.0, 470.0) radius=32 puff=(984.0, 470.0) gap_puff=80.0 nearest=puff gap=80.0
CROUCH340_DEVICE device=touch pos=(904.0, 470.0) engaged=true blend=1.00 finger=0
CROUCH340_POSE blend=1.00 standing=(1.000,1.000,1.000) crouched=(1.100,0.620,1.100) eye_drop=0.45
CROUCH340_RETURN frames=8 blend=0.000 scale_y=1.000
CROUCH340_SPEED standing=6.80 crouched=4.76 ratio=0.70 expected=0.70
CROUCH340_JUMP standing_vy=7.40 crouched_vy=7.40 landed=true crouching=false
CROUCH340_WORDS keyboard='Shift  Duck under' pad='D↓  Duck under' touch='▼  Duck under'
```

The keyboard, pad and touch checks each inject the real event for that binding
(`InputEventKey` with physical Shift, `InputEventJoypadButton` button 12,
`InputEventScreenTouch` at `controls().crouch`) and check both the held crouch
and the clean return after release. The touch press also leaves
`third_person` unchanged and clears `crouch_finger` on lift.

## 4. Pickups changed and prompts

No pickup was added. Each opening zone keeps **40 pickups = 32 walk-in + 8
elevated** (Meadow, Grove, Words = 120 pickups total; 96 walk-in, 24 elevated;
plus the 6 finds the reachability probe counts = 126 items). The three
crouch-only pickups are taken from the 96 walk-in set, so 24 elevated / 96
walk-in and `WALK_IN_MAX_BASE_HEIGHT = 1.10` are unchanged.

Moved pickups (all index 39 = `FunPickup39`, previously normal walk-in at
0.88 m above ground, now `crouch_only` and lowered 0.45 m to **0.43 m** above
ground, still `walk_in = true`):

| zone | pickup | base x, z (ground) | before | after |
| --- | --- | --- | --- | --- |
| Meadow | `FunPickup39` | (18.80, -31.86), ground -1.09 | walk-in, 0.88 m | crouch-only walk-in, 0.43 m |
| Grove | `FunPickup39` | (-25.74, -21.08), ground -0.31 | walk-in, 0.88 m | crouch-only walk-in, 0.43 m |
| Words | `FunPickup39` | (-33.11, -8.68), ground -0.59 | walk-in, 0.88 m | crouch-only walk-in, 0.43 m |

Indices 0-2 were deliberately not used: `game_feel_smoke.gd` and
`qa_331_perf.gd` take `FunPickup0..2` directly while standing.

Each crouch pickup has a visual-only low wooden cover built in `FunPass` from
six `Scenery.box` primitives: four posts `0.14 x 0.88 x 0.14` at
`(±0.82, 0.44, ±0.56)` and a roof slab `1.90 x 0.14 x 1.40` centred at
`y = 0.95`; measured world height **0.00..1.02 m** (roof underside 0.88 m,
above the 0.43 m bobbing orb and below a standing child's head). The cover has
no collider (no new movement physics and no effect on reach/aim; the ground
probe and portal checks see nothing new) and is batched by `StaticBatch` into
1 draw per cover (`CrouchCover0 5 meshes -> 1 draw(s)` in the zone build log).
The pickup node is not parented to the cover, so the pop animation stays as it
was.

Take rule in `FunPass._take_pickup`: `crouch_only` returns before marking the
pickup taken when the player is not `crouching`. That blocks the walk-in take and
a zap hit while standing; the wind puff never calls `_take_pickup` and still only
nudges. Probe per zone:

```
CROUCH340_INVENTORY zone=meadow total=40 walk_in=32 elevated=8 crouch_only=1 covers=1
CROUCH340_COVER zone=meadow meshes=6 height=0.00..1.02
CROUCH340_STILL name=340-crouch-meadow cover=true prompt='Shift  Duck under'
CROUCH340_STAND zone=meadow node=FunPickup39 taken=false interactions=0
CROUCH340_TAKE zone=meadow node=FunPickup39 index=39 frames=1 taken=true interactions_gain=1 rise=0.90 hidden=true
```

and the same six lines for `zone=grove` and `zone=words` (all 94 checks passed).

Prompt text is `Shift  Duck under` (two spaces after the device token, matching
the existing `Q  Hold ✦ on the vines` style; plain words for a 7-year-old).
`FunPass.nearest_crouch_prompt(at)` returns it within 3.2 m flat of an untaken
crouch pickup; `meadow.gd _update_prompt` asks the zone's FunPass after the
find/bundle prompts win, and does not show it during the opening arc.
`HUD._device_words` maps it to `D↓  Duck under` when `pad_active`, and
`▼  Duck under` when `explorer.touch_mode`, so the words match the control the
child is using.

`qa_327_reach.gd` now holds Shift (crouch) during the walk-in trial for an item
with `crouch_only` and reports a fail if crouch does not engage; it is the
probe's stand-in for the player holding crouch, not a weakened reach check. All
three `FunPickup39` rows were taken with `walk_taken=true`, `above=0.430`,
`pop_rise=0.900/0.901/0.902`, `hidden=true`, `ok=true`.

## 5. Stills (1280x720, `qa.ps1 -Out build/qa/340/probe -Scenario tools/qa/qa_340_crouch.gd`)

All five were written and viewed:

- `340-pose-standing.png` — child standing at Meadow spawn from the normal
  chase camera, HUD hidden.
- `340-pose-crouched.png` — same camera, child holding Shift: visibly shorter
  and squatter (0.62 tall, 1.10 wide), same place and camera.
- `340-crouch-meadow.png` — Meadow low cover, lowered orb under the roof, child
  in front, HUD prompt `Shift  Duck under` visible over the keyboard legend.
- `340-crouch-grove.png` — Grove low cover and orb under it, live prompt visible.
- `340-crouch-words.png` — Words low cover and orb under it, live prompt visible.

The zone stills show the reason to duck: a low table/ledge roof at about 1 m,
four posts, and the glowing orb underneath it. The pose pair shows the same
child, same frame, only the crouch pose changed.

## 6. Reachability, bridge and game feel

- `qa_327_reach.gd` (headless): 128 checks / 0 failures, 214 s;
  `REACH327_INVENTORY` Meadow 40 (32 walk-in, 8 elevated), Grove 40 (32, 8),
  Words 40 (32, 8); `REACH327_SUMMARY taken=126/126 failures=0`.
- `qa_bridge_cross.gd` (headless): 8 checks / 0 failures, 14 s. `qa_bridge_capture`
  and the bridge were not edited.
- `game_feel_smoke.gd` (headless): 43 PASS / 0 failures.
- Also run and passing on this tree: `first_sixty_smoke.gd` (0 failures — the
  opening route skips the late crouch pickup with no gap over 5 s),
  `qa_touch_arc.gd` (16/0), `input_remap_smoke.gd` (0 failures),
  `qa_199_keys.gd` (23/0), `movement_smoke.gd` (0 failures),
  `qa_third_person.gd` (53/0).

## 7. Performance (Low preset, 1920x1080 window, warm cache)

Method: `qa.ps1 -Scenario tools/qa/qa_331_perf.gd`, Low preset, window
1920x1080 (canvas 1152x648), `cold=false`, same user shader cache (269 files).
Host: AMD Ryzen Z1 (6 cores), AMD Radeon Graphics, 12 GB RAM, 1920x1080
desktop. Host load is `Win32_Processor.LoadPercentage`, free physical MB and
process count taken around each run.

| run | when | commit/tree | imported / shader cache files | host load, free MB, procs | idle fps (over22) | pickups fps (over22) | relight fps (over22) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| before | clean baseline before any 340 edit | clean `daac14c` | 16602 / 269 | load 12% (after), 4712 MB, 265 | 65.1 (0) | 63.7 (0) | 97.2 (1) |
| after 1 | 340 working tree (content = `e5949e8`), uncommitted at run time | `e5949e8` content | 16612 / 269 | before 26%, after 40%; 4885/4844 MB; 263/264 | 54.4 (0) | 52.6 (0) | 77.4 (1) |
| after 2 | same 340 working tree | `e5949e8` content | 16612 / 269 | before 12%, after 10%; 4837/4846 MB; 263/264 | 51.2 (1) | 47.5 (29) | 69.5 (1) |
| control HEAD | same session, 340 changes stashed to clean `daac14c` | clean `daac14c` | 16612 / 269 | before 18%, after 21%; 4841/4850 MB; 263 | 51.0 (2) | 49.1 (6) | 71.6 (1) |

Interpretation: the machine was slower during the after runs than during the
first baseline (host load up to 40%, later ~10-21%), and the same-session
control on the unchanged HEAD code measured nearly the same as after 2
(idle 51.0 vs 51.2; pickups 49.1 vs 47.5; relight 71.6 vs 69.5). The 340 change
adds only one merged low cover (1 draw, 5 boxes) to the current zone, and the
control confirms it is not the cause of the drop. All reported means stay above
the **45 fps floor** (lowest mean: 47.5 pickups in after 2; control 49.1).
No ceiling, quality setting or pixel ratio was raised. Per-frame `over22` counts
are reported exactly as printed by `qa_331_perf.gd`; after 2 had 29 frames over
22.2 ms in the 3.4 s pickup window on the loaded host, while the same-session
HEAD control had 6.

Raw lines (`QA331_PERF` / `QA331_CACHE`) are in
`godot/build/qa/340/before-perf/qa_331_perf.log`,
`godot/build/qa/340/after-perf/qa_331_perf.log`,
`godot/build/qa/340/after-perf-2/qa_331_perf.log`, and
`godot/build/qa/340/control-head/qa_331_perf.log`; host lines are beside them in
`build/qa/340/*host*.txt`.

## 8. Full suite

Command, run after committing code and probes:

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/340
```

`godot/build/qa/340/suite-summary.txt`:

```
suite run 2026-12-15 19:00:24 UTC
commit=e5949e824635c2959e065a08d3b04593e94f0dce
tree=dirty
entries=75
pass-lines=3459
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**75 entries / 3,459 pass / 0 fail / exit 0 / SUITE PASSED** — the same entry
and pass-line counts as the 337 suite, so adding the 14th input action, the
HUD row and the three crouch pickups changed no test totals. `tree=dirty` only
because the untracked draft of this documentation file existed in the working
tree during the run; code and probes were at `e5949e8`. The suite logs are in
`godot/build/qa/340/` (`reachability.log`, `game_feel.log`, `first_sixty.log`,
`touch_arc.log`, `input_remap.log`, `keys_pad_b_cancel_and_close.log`,
`version_stamp.log`, etc.).

## 9. What could not be proved

- No physical pad or touchscreen hardware was driven: keyboard Shift,
  `InputEventJoypadButton` 12 and real `InputEventScreenTouch` coordinates were
  injected through Godot's input path in the harness. The touch glyph `▼` and
  the button geometry are drawn/tested at 1152x648 canvas scale, not touched on
  a physical Ally screen.
- No human child playtest; the prompt wording is short plain words but its
  readability by a 7-year-old is not measured here.
- `qa_321_crouch.gd` is a historical 321 probe that asserts the tree has **no**
  crouch action/state/clip. It is not in `run_suite.sh`, was not edited, and was
  not rerun; it would fail by design now that 340 adds crouch.
- Perf is not on a quiet, locked host: the after runs drifted with host load,
  and the control-on-HEAD run in §7 is the evidence that the drop is host
  drift, not a measured proof of zero cost. The floor 45 was met by every mean
  reported; no claim of identical frame times is made.
- Audio and vibration were not changed and not auditioned (Dummy audio driver).
- The full suite ran at `e5949e8` while this doc was an untracked draft, so
  `suite-summary.txt` records `tree=dirty`; the code/probe tree itself was
  committed and the suite totals are 75/3,459/0 with exit 0 and SUITE PASSED.
