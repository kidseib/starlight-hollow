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
the time limit and landing close the leaf; a closed leaf does not reopen until she lands, with one
exception: inside a wind column the press re-opens it and the limit does not count (see §10). While
rising or on the ground nothing happens. (Corrected in 689a from Max's `docs/qa/689-audit-686.md`, §4.7.)

| number | value | why |
|---|---|---|
| `GLIDE_FALL` | -1.35 m/s (old) | the gentle sink of piece 237; kept |
| `GLIDE_GRAVITY` | 5.2 m/s² (old) | how fast the sink settles to -1.35 (measured: `vy` at the open 0.55 s is -0.21 m/s and first reaches -1.35 m/s at 0.82 s, **0.27 s** later; the old 0.21 was the `vy` value at the open, not a time; `green-run.log:151`, audit §4.1) |
| `GLIDE_CARRY` | 7.8 m/s (old) | 1.15× the 6.8 m/s walk, so the leaf outruns a walk |
| `GLIDE_MIN_AIR` | 0.18 s (old) | no leaf on the first frames of a hop |
| `GLIDE_STEER` | 66 m/s² (old) | the curve of the drift |
| `GLIDE_MAX_TIME` | **2.4 s per air time (new)** | measured: the 10 m gap needs 1.40 s of glide; 2.4 s gives room over the gap and caps the carry at 2.4 × 7.8 = 18.7 m from the apex, so one leaf cannot cross an island (outside a wind column, §10) |
| `GLIDE_MOTES` | 12 (new) | one MultiMesh, one draw call |
| leaf | blade 0.74 × 0.46 m, 0.075 m thick; rib box **0.045 × 0.03 × 0.78 m** at y 0.118; stem box **0.03 × 0.025 × 0.22 m** at z 0.50 | built in code from one squashed sphere and two boxes, 3 mesh instances under her feet on the body node; the blade is 0.46 m deep so the rib and stem stick 0.38 m past its back edge (audit §4.2). 689a carries the leaf 0.62 m forward of her feet so it shows in the glide |
| hint text | `↑  Hold jump to glide on a leaf` (was `↑  Hold to float down on your sail`) | the same badge, new words to match the leaf and the held jump |

**Bug fixed on the way:** before this piece, letting go of jump while gliding did not clear `gliding`;
the sail stayed open and the glide clip kept playing until she landed, while the fall was already
normal. Now release sets `glide_spent` and clears `gliding` in the same physics frame.

Reduced motion: same sink (-1.35) and same carry (7.8), the leaf still shows, no lean, no bank, no
flutter, no motes.

## 2. The arc (measured, `docs/qa/686/logs/green-run.log`, headless 60 Hz)

From the take-off ledge, running jump from 1.0 m behind the edge (t: y above the ground under the
tower: vy : forward speed):

Plain jump columns (the log's own samples, audit §4.3):

| t (s) | plain y | plain vy | plain vh |
|---|---|---|---|
| 0.02 | 4.14 | 7.40 | 6.80 |
| 0.22 | 5.27 | 4.10 | 6.80 |
| 0.32 | 5.58 | 2.45 | 6.80 |
| 0.42 | 5.73 | 0.92 | 6.80 |
| 0.52 | 5.77 | -0.04 | 6.80 |
| 0.62 | 5.71 | -1.00 | 6.80 |
| 0.82 | 5.19 | -4.07 | 6.80 |
| 1.02 | 4.02 | -7.37 | 6.80 |
| 1.32 | 1.03 | -12.32 | 6.80 |

Glide columns (the log's own samples, `green-run.log:151`):

| t (s) | glide y | glide vy | glide vh |
|---|---|---|---|
| 0.02 | 4.14 | 7.40 | 6.80 |
| 0.28 | 5.49 | 3.00 | 6.80 |
| 0.42 | 5.73 | 0.92 | 6.80 |
| 0.55 | 5.76 | -0.21 | 7.80 |
| 0.68 | 5.68 | -0.91 | 7.80 |
| 0.82 | 5.52 | -1.35 | 7.80 |
| 1.35 | 4.80 | -1.35 | 7.80 |
| 1.88 | 4.08 | -1.35 | 7.80 |
| land | 8.96 m past the edge, 0.04 m below ground level (the grass 4 m down) | | 13.99 m past the edge, 4.02 m up (the terrace top) | | |

- jump apex: 5.77 m above the local ground = 1.77 m above the ledge top.
- glide: opens 0.55 s into the jump, sink settles at -1.35 m/s 0.27 s later, forward 7.80 m/s,
  **glide time 1.40 s**, total jump-to-landing **1.94 s** (1.93 s is the reduced-motion run),
  13.99 m past the edge.
- time limit (jump from the ledge, steer off the side, hold jump all the way): the leaf closes at
  **2.42 s** in every run (`green-run.log:159`, `stills-green-noon.log:185`, `stills-dusk.log:185`) while
  she is still in the air, and holding jump through the rest of the fall does not open it again.

## 3. The Grove gap geometry (`godot/world/glide_gap.gd`, hooked in `island_runtime._add_glide_gap`)

- Site: Grove at (-18.0, -10.0) heading west (-1, 0, 0); ground from a ray at build time. Chosen from
  `docs/qa/686/logs/site_scan.log` and `site_scan2.log`: `site_scan2.log` shows no layer-1 body in the
  strip x in [-42, -10], z in [-11, -9] except the `Walkable_col` floor, and the nearest trunk is at
  (-4, -10), 3.4 m behind the first step. The ground is **not flat**: -0.19 to -0.42 m along the strip
  (`site_scan.log`: x=-10 → -0.19, x=-20 → -0.38, x=-30 → -0.42); both tops are relative to the ground
  at (-18, -10). No Grove content moved. (Audit §4.8.)
- Take-off ledge: 2.8 × 2.6 m platform, top 4.0 m above the ground, on a 1.0 m radius bark column.
- Jump chain behind it (686): three platforms 2.0 × 2.4 m at 1.0, 2.0 and 3.0 m, 0.7 m gaps, then the
  4.0 m ledge: each rise is 1.0 m, the measured jump apex is 1.77 m. **Not climbable**: a held running
  jump (above +1.0 m for 0.165–0.88 s at 6.80 m/s = 4.9 m of travel) comes down 0.48–2.88 m past the
  next step's far edge, and a tap jump peaks at 1.06 m by measurement (0.93 m by the constants).
  **Rebuilt in 689a**: four 0.8 m rises on 7.0 m deep touching treads on the ledge's north side; see
  `docs/qa/689a-glide-fix.md`. (Audit §2.1, §4.6.)
- Gap: **10.0 m** between the take-off front edge and the terrace front edge, both tops at 4.0 m.
- Landing terrace: 3.6 × 7.0 m, top 4.0 m, on a 1.45 m bark column.
- Measured: plain jump (held to the apex) lands **8.96 m** past the edge, 1.04 m short of the terrace,
  on the grass 4 m below (safe, no wall, no lost state). The glide lands **13.99 m** past the edge,
  3.99 m onto the 7 m terrace.
- Reward: a wind lantern behind the terrace edge: post, frame, glass orb, `ZapTarget` 0.95 × 1.3 ×
  0.95 on layer 2. A zap (real `E` key, aimed with `_aim_shot_at`) lights it, shows a glow orb and
  emits `rewarded`; the island then emits the caption line `The wind lantern is lit! The leaf carried
  you across.` (no baked clip, so caption only). In 686 the lantern stood 4.2 m behind the terrace
  edge (0.21 m past the 3.99 m glide landing) with no collider, and the bulb sat on her hat in both
  landed stills. **689a** moved it to 1.35 m to the side and 6.0 m behind the edge and gave the post
  a collider. The lit orb reads white/cream (`#ffe9a0`, emission 2.2), not warm; the warm tint shows
  on the floor around it (audit §3, §4.12).
- Sight line: from the take-off ledge the terrace and its lantern are straight ahead with nothing
  between (green-noon still 01). The ledge floor and the drop are **not visible** in still 01: they
  sit behind the bottom caption and control bands, and the gap reads as grass (audit §4.13). The
  gap reads as a gap in still 02.

## 4. Probe (`godot/tools/qa/qa_glide.gd`, registered as `wind_glide` in `tools/qa/run_suite.sh`)

The glide inputs are real: `_key(KEY_SPACE)`, `InputEventJoypadButton` JOY_BUTTON_A, `InputEventScreenTouch`
on the jump control, `_key(KEY_W/KEY_D/KEY_E)`. It does call no glide function, but it does name new
686 items (`gap.TOP`, `gap.take_edge_z`, `gap.land_edge_z`, `gap.LAND_D`, `gap.LAND_W`,
`gap.lantern_point()`, `gap.lit`, `explorer.glide_motes`) and it sets state **directly**: `gliding`,
`glide_hinted` (twice), `reduced_motion`, `lesson.carrying`, and it calls `lesson._pick_up(idx)`
directly (`qa_glide.gd`). The red run on the old tree is 18 checks, not 45 (the probe returns when the
Grove or the gap is missing). (Audit §4.9.)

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
touch). It is shown for pad and touch first falls in `qa_glide`; **that it does not repeat is proven by
`qa_237_glide`** (`docs/qa/686/logs/smoke-glide237.log`, 53/0 with its one-time and under-twelve-words
checks), not by `qa_glide` (which sets `glide_hinted = false` twice and never checks a repeat).
(Audit §4.10.) 689a adds one short hint when a carried stone blocks the leaf: `Hands full — put it
 down to glide`; it does not spend the glide hint.
**Not spoken:** every spoken line in this game is a baked clip under `assets/adventure_voice` with an
entry in `tools/voice/manifest.json`; there is no runtime TTS and no clip exists for this line. The
line is on screen only; adding speech needs a voice bake (millisecond: not done here).

## 7. Stills (`docs/qa/686/stills/`, 1200x690, D3D12, third person, HUD on, zone caption card held off)

| still | what it shows |
|---|---|
| `686-green-noon-01-takeoff.png` | green noon: child on the take-off ledge, the 10 m gap and the landing terrace with the wind lantern dead ahead; the ledge floor and the drop are hidden behind the bottom caption/control bands, and the gap reads as grass (audit §4.13) |
| `686-green-noon-02-glide.png` | green noon: mid-glide over the gap, paper sail in her hand, mote trail behind her (the leaf under her feet is hidden by her body from the chase camera; 689a moves it 0.62 m forward and shows it in `docs/qa/689a/`) |
| `686-green-noon-03-landed.png` | green noon: landed on the 7 m terrace, lantern post ahead |
| `686-green-noon-04-reward.png` | green noon: the wind lantern lit (glow orb reads white/cream, not warm; the caption line is not in the still) |
| `686-dusk-01-takeoff.png` | dusk: same take-off view, dusk light |
| `686-dusk-02-glide.png` | dusk: mid-glide with sail and motes |
| `686-dusk-03-landed.png` | dusk: landed on the terrace; the lantern bulb sits on her hat (moved in 689a) |
| `686-dusk-04-reward.png` | dusk: wind lantern lit, orb white/cream, no caption |

No still shows the caption line: `_snap` zeroes `caption_time` and hides the caption card before each
shot (audit §4.14).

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
  this host. The leaf is 3 mesh instances (pad, rib, stem) plus the motes MultiMesh node (12 small
  spheres) = 4 nodes. The leaf shows while gliding, third person, **with reduced motion on as well**;
  only the motes need motion on (audit §4.11).
- The leaf mesh under her feet is not clearly visible in the 686 from-behind stills (blocked by her
  body); it is checked only by node state and the mote/lean checks. 689a offsets it forward and adds
  stills in `docs/qa/689a/`.
- The hint line is not spoken (no baked clip); the lantern reward line is a caption only (no clip).
- The Grove gap was placed from a collider scan, not walked in from the arrival path by a player; the
  jump chain was not climbed step by step by the 686 probe (it stands on the ledge directly). 689a
  adds a real-input climb in `qa_glide.gd` (`docs/qa/689a-glide-fix.md`).
- The wind columns (Falls) still override the time limit while she is inside one: that is a different
  ride and was left as it was.
- Other zones' lesson stands and travel beats share `glide_blocked`; only the carry-lesson block was
  exercised by the probe.
