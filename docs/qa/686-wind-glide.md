# 686 — Wind Glide and the Grove glide gap

Date: 2026-12-30. Branch `godot-development`, on top of `69180c0` (and Max's `09b8e9d` audit). No build,
no export, `godot/VERSION` untouched. Max's `685` audit file untouched.

**What was already there.** A glide has existed since piece 237 (`explorer.gd`: held jump,
`GLIDE_FALL -1.35`, `GLIDE_CARRY 7.8`, `GLIDE_MIN_AIR 0.18`, `GLIDE_STEER 66`, a paper sail in her free
hand, a one-time hint, keyboard / pad / touch, wind columns, `qa_237_glide.gd`). The piece adds to that
one glide instead of building a second one (project rule: do not build a parallel system). What was
missing and is added here: a time limit, release really ending the glide, a leaf under her feet and a
mote trail, reduced motion on the look, a block while carrying a lesson stone, the new hint words, the
Grove gap with a reward, and the new probe `tools/qa/qa_glide.gd`.

## 1. What the move does, and every number

Hold the jump button while falling (after a jump or a step off an edge). Sink is capped at a gentle
1.35 m/s, forward carry 7.8 m/s, steering 66 m/s² (sharper than the 34 m/s² of plain air). Release,
the time limit and landing close the leaf; a closed leaf does not reopen until she lands. While rising
or on the ground nothing happens.

| number | value | why |
|---|---|---|
| `GLIDE_FALL` | -1.35 m/s (old) | the gentle sink of piece 237; kept |
| `GLIDE_GRAVITY` | 5.2 m/s² (old) | how fast the sink settles to -1.35 (measured: 0.21 s after the leaf opens) |
| `GLIDE_CARRY` | 7.8 m/s (old) | 1.15× the 6.8 m/s walk, so the leaf outruns a walk |
| `GLIDE_MIN_AIR` | 0.18 s (old) | no leaf on the first frames of a hop |
| `GLIDE_STEER` | 66 m/s² (old) | the curve of the drift |
| `GLIDE_MAX_TIME` | **2.4 s per air time (new)** | measured: the 10 m gap needs 1.40 s of glide; 2.4 s gives room over the gap and caps the carry at 2.4 × 7.8 = 18.7 m from the apex, so one leaf cannot cross an island |
| `GLIDE_MOTES` | 12 (new) | one MultiMesh, one draw call |
| leaf | blade 0.74 × 0.46 m, 0.075 m thick, 0.03 m rib, 0.025 m stem | built in code from one squashed sphere and two boxes, attached under her feet on the body node |
| hint text | `↑  Hold jump to glide on a leaf` (was `↑  Hold to float down on your sail`) | the same badge, new words to match the leaf and the held jump |

**Bug fixed on the way:** before this piece, letting go of jump while gliding did not clear `gliding`;
the sail stayed open and the glide clip kept playing until she landed, while the fall was already
normal. Now release sets `glide_spent` and clears `gliding` in the same physics frame.

Reduced motion: same sink (-1.35) and same carry (7.8), the leaf still shows, no lean, no bank, no
flutter, no motes.

## 2. The arc (measured, `docs/qa/686/logs/green-run.log`, headless 60 Hz)

From the take-off ledge, running jump from 1.0 m behind the edge (t: y above the ground under the
tower: vy : forward speed):

| t (s) | plain jump y | plain vy | glide y | glide vy | glide vh |
|---|---|---|---|---|---|
| 0.01 | 4.14 | 7.40 | 4.14 | 7.40 | 6.80 |
| 0.28 | 5.27 | 4.10 | 5.49 | 3.00 | 6.80 |
| 0.41 | 5.58 | 2.45 | 5.73 | 0.92 | 6.80 |
| 0.55 | 5.77 | -0.04 | 5.76 | -0.21 | 7.80 |
| 0.81 | 5.19 | -4.07 | 5.52 | -1.35 | 7.80 |
| 1.01 | 4.02 | -7.37 | 4.80 | -1.35 | 7.80 |
| 1.35 | — | — | 4.80 → 4.62 | -1.35 | 7.80 |
| land | 8.96 m past the edge, 0.04 m below ground level (the grass 4 m down) | | 13.99 m past the edge, 4.02 m up (the terrace top) | | |

- jump apex: 5.77 m above the local ground = 1.77 m above the ledge top.
- glide: opens 0.55 s into the jump, sink settles at -1.35 m/s, forward 7.80 m/s, **glide time 1.40 s**,
  total jump-to-landing 1.93 s, 13.99 m past the edge.
- time limit (jump from the ledge, steer off the side, hold jump all the way): the leaf closes at
  **2.41–2.43 s** while she is still in the air, and holding jump through the rest of the fall does not
  open it again.

## 3. The Grove gap geometry (`godot/world/glide_gap.gd`, hooked in `island_runtime._add_glide_gap`)

- Site: Grove at (-18.0, -10.0) heading west (-1, 0, 0); ground from a ray at build time. Chosen from
  `docs/qa/686/logs/site_scan.log` and `site_scan2.log`: the strip x in [-42, -10], z in [-11, -9] holds
  only flat ground; the nearest trunk is at (-4, -10), 3.4 m behind the last step. No Grove content moved.
- Take-off ledge: 2.8 × 2.6 m platform, top 4.0 m above the ground, on a 1.0 m radius bark column.
- Jump chain behind it: three platforms 2.0 × 2.4 m at 1.0, 2.0 and 3.0 m, 0.7 m gaps, then the 4.0 m
  ledge: each rise is 1.0 m, the measured jump apex is 1.77 m.
- Gap: **10.0 m** between the take-off front edge and the terrace front edge, both tops at 4.0 m.
- Landing terrace: 3.6 × 7.0 m, top 4.0 m, on a 1.45 m bark column.
- Measured: plain jump (held to the apex) lands **8.96 m** past the edge, 1.04 m short of the terrace,
  on the grass 4 m below (safe, no wall, no lost state). The glide lands **13.99 m** past the edge,
  3.99 m onto the 7 m terrace.
- Reward: a wind lantern 4.2 m behind the terrace edge (14.2 m from the take-off edge): post, frame,
  glass orb, `ZapTarget` 0.95 × 1.3 × 0.95 on layer 2. A zap (real `E` key, aimed with `_aim_shot_at`)
  lights it, shows a warm glow orb and emits `rewarded`; the island then emits the caption line
  `The wind lantern is lit! The leaf carried you across.` (no baked clip, so caption only).
- Sight line: from the take-off ledge the terrace and its lantern are straight ahead with nothing
  between (green-noon still 01).

## 4. Probe (`godot/tools/qa/qa_glide.gd`, registered as `wind_glide` in `tools/qa/run_suite.sh`)

Drives the real inputs only: `_key(KEY_SPACE)`, `InputEventJoypadButton` JOY_BUTTON_A, `InputEventScreenTouch`
on the jump control, `_key(KEY_W/KEY_D/KEY_E)`. It calls no glide function and names no new constant.

**Red first (code at `69180c0`, probe only; `docs/qa/686/logs/red-run.log`): 18 checks, 2 failures**, both
for the right reasons:
- `No glide while a carry-lesson stone is in her hand` — the old tree glides while a stone is in hand.
- `The Grove glide gap is in the world` — the old tree has no gap.
Everything already true stayed green: walk 6.79 m/s, no glide on the ground or while rising, one-time
prompt on pad and touch.

**Green (`8be22d7`, `docs/qa/686/logs/green-run.log`): 45 checks, 0 failures, 40 s headless.**
Windowed stills runs (`STARLIGHT_QA_GLIDE_STILLS=1`): green-noon 49/0, dusk 49/0.

Checks that can go red: child in control; walk speed 6.3–7.2 m/s; no glide from standing / while her feet
are on the ground / while rising; no glide on the ground after landing with jump held; a held jump from
standing jumps then opens the leaf when she falls; pad and touch first falls show the hint (badge up,
marked taught); carry-lesson stone: no glide; plain jump opens no leaf and does not cross; plain jump
lands safely below; glide opens, lands on the terrace, sink 1.15–1.55, carry 7.0–8.6, glide time inside
the limit; reward lights on a real zap; time limit ends the leaf in the air at 2.4 s and it does not
reopen; landing ends the glide and closes the leaf; release ends it within 2 frames and pressing again
does not reopen it; reduced motion: same sink and carry, crosses the gap, lean < 0.03 rad (measured
0.000), motes hidden; motion on: motes visible and lean > 0.08 rad; pad held jump glides and the sail is
shown; touch held jump glides; both release ends it.

Wall-clock walk speed was replaced by the engine's own m/s on ten physics frames after a dusk windowed
run read 6.03 m/s on a hitching frame (the rule did not change; the measurement did).

## 5. Devices: what a hold is

- **Keyboard:** Space held down (`Input.is_action_pressed("jump")`), release = key up.
- **Pad:** A held down (`InputEventJoypadButton` JOY_BUTTON_A → the same `jump` action), release = button up.
- **Touch:** a finger staying on the same jump button (the HUD control `explorer.controls().jump`,
  `InputEventScreenTouch` pressed and not yet released → `jump_finger`, `jump_hold`), release = finger up.
  Tested through `InputEventScreenTouch` on the control's window point; `touch_mode` is put back after.

All three reach the same `holding_jump := jump_hold or Input.is_action_pressed("jump")`.

## 6. Prompt and captions

The first fall with room shows the HUD hint badge `↑  Hold jump to glide on a leaf` once
(`explorer.glide_hint`, `hud.show_hint`, `_device_words` shows `A` for pad, the arrow for keyboard and
touch). It is shown for pad and touch first falls, and it does not repeat (`glide_hinted`).
**Not spoken:** every spoken line in this game is a baked clip under `assets/adventure_voice` with an
entry in `tools/voice/manifest.json`; there is no runtime TTS and no clip exists for this line. The
line is on screen only; adding speech needs a voice bake (millisecond: not done here).

## 7. Stills (`docs/qa/686/stills/`, 1200x690, D3D12, third person, HUD on, zone caption card held off)

| still | what it shows |
|---|---|
| `686-green-noon-01-takeoff.png` | green noon: child on the take-off ledge, the 10 m gap and the landing terrace with the wind lantern dead ahead |
| `686-green-noon-02-glide.png` | green noon: mid-glide over the gap, paper sail in her hand, mote trail behind her (the leaf under her feet is hidden by her body from the chase camera) |
| `686-green-noon-03-landed.png` | green noon: landed on the 7 m terrace, lantern post ahead |
| `686-green-noon-04-reward.png` | green noon: the wind lantern lit (warm glow orb over the lantern) |
| `686-dusk-01-takeoff.png` | dusk: same take-off view, dusk light |
| `686-dusk-02-glide.png` | dusk: mid-glide with sail and motes |
| `686-dusk-03-landed.png` | dusk: landed on the terrace |
| `686-dusk-04-reward.png` | dusk: wind lantern lit |

## 8. Smoke (fixed tree, `docs/qa/686/logs/`)

| check | result |
|---|---|
| headless boot `--qa-build-170` | ok=true, **37 checks / 0 failures**, exit 0 |
| windowed D3D12 boot | ok=true, **38 checks / 0 failures**, exit 0 |
| `qa_first_five` (windowed) | **FAIL=0**, exit 1 (beat gate false, as before) |
| `qa_third_person` headless | **54 / 0**, exit 0 |
| `qa_third_person` windowed | **56 / 0**, exit 0 |
| `island_hours_smoke` headless | **290 PASS / 0 failure(s)**, exit 0 (existing `LandmarkArt: KINDS.book must declare rotor_rest` stderr line) |
| `qa_glide` headless (final probe) | **45 / 0**, exit 0, walk 6.80 m/s |
| `qa_glide` windowed, green-noon stills | **49 / 0**, exit 0 |
| `qa_glide` windowed, dusk stills | **49 / 0**, exit 0 |

Other suite entries that cover jump, movement, pad and touch input (headless, `logs/smoke-*.log`):

- glide237 exit=0 :: QA qa_237_glide: 53 check(s), 0 failure(s), 20 s
- movement exit=0 :: Movement smoke: 0 failure(s)
- movement_feel exit=0 :: Movement feel smoke: 0 failure(s)
- pad_arc exit=0 :: QA qa_pad_arc: 30 check(s), 0 failure(s), 7 s
- touch_arc exit=0 :: QA qa_touch_arc: 16 check(s), 0 failure(s), 4 s
- wind_lift exit=0 :: QA qa_wind_lift: 25 check(s), 0 failure(s), 13 s

No full gate was run.


## 9. Commits

- `8be22d7` — Wind Glide code, Grove gap, probe, suite entry, scan logs, red and green probe logs.
- next commit — record, stills, smoke logs, `MISSION_STATE.md`.

## 10. Not proven

- No human hand, thumb or pad was on it; all input is injected events.
- One screen (1200x690, D3D12, AMD Radeon); other sizes and resolutions were not checked.
- Feel is judged from numbers and frames only: sink 1.35, carry 7.8, glide 1.40 s over the gap.
- The frame cost of the glide, the leaf and the motes was not measured against the 45/75 fps bars on
  this host. The leaf adds four hidden meshes, the motes one MultiMesh of 12 small spheres; both are
  visible only while gliding, third person, motion on.
- The leaf mesh under her feet is not clearly visible in the from-behind stills (blocked by her body);
  it is checked only by node state and the mote/lean checks.
- The hint line is not spoken (no baked clip); the lantern reward line is a caption only (no clip).
- The Grove gap was placed from a collider scan, not walked in from the arrival path by a player; the
  jump chain was not climbed step by step by the probe (it stands on the ledge directly).
- The wind columns (Falls) still override the time limit while she is inside one: that is a different
  ride and was left as it was.
- Other zones' lesson stands and travel beats share `glide_blocked`; only the carry-lesson block was
  exercised by the probe.
