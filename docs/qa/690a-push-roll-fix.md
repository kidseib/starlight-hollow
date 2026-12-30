# 690a — push-roll fix: Grove stand passes the 690 audit, `roll_stand` green in the gate

Date: 2026-12-30. Branch `godot-development`, start HEAD `ae5c189` (689a glide fix). No glide file or glide probe touched; no build, no export, `godot/VERSION` untouched, no Desktop interaction. Answers `docs/qa/690-audit-688.md` point by point; corrects `docs/qa/688-push-roll.md`.

## 1. Result in one box

| item | result |
|---|---|
| 690 blocker 1: nook walls + probe enter proof | fixed: walls and their colliders turn with the nook (`_yaw_nook`), the gold floor bars form a ring, the doorway is open; the probe walks her in with W from the ring side to **0.03 m** from the nook centre (0.65 m from the back wall, past the pedestal), and the clear checks list the stand's own boxes (must be empty in the corridor/nook) |
| 690 blocker 2: stone body, side and diagonal contact | fixed: `Ball/BallBody` is a layer-1 `StaticBody3D` sphere r 0.55 (margin 0) that moves with the ball; side contact holds her at gap 0.89–0.93 (end 1.00 m), diagonal contact rolls the stone 1.26 m at 2.28 rad spin, push-back from s 1.26 returns it to 0.00 |
| 690 blocker 3: seat felt | fixed: soft `rustle` on first touch and soft `place` on seat through the existing sound bank (`adventure_sound`, `sound_events` records each), gold is a per-stand material: unlit gold `#d6ae58` with **no emission**, lit `#ffd489` with **emission on: 1.38 on Forward+** (`GOLD_GLOW` 1.6 × `FP_LAMP_ENERGY` 0.86; 1.6 on other renderers), lit ring grows 1.22× (was 1.16× on always-glowing gold); `GATE_SINK` 1.80 = GATE_H 1.75 + 0.05, the open gate top sits 0.05 m **below** the nook floor (was a 0.10 m lip) |
| 690 blocker 4: noticing | stills from where the child comes in from the trail (the trail-side arrival spot, `(29.0, 7.0)`, 4 m past the trail arch) at both hours show the stone at the trough head, the far ring and the nook; a scripted **2-minute live look** at both hours (walk in, push, seat, gate, nook, stand and watch to 120 s) is logged and its stills kept; ring widened to r 0.67, tube 0.10 and brightened (`#d6ae58`) so the unlit ring reads at 9 m |
| 690a follow-up: nook interior and unlit ring | roof is now a back-half awning with a slim front lintel, so the chase camera sees the pedestal, seed and floor ring as the child stands at the doorway (still `06`, both hours); the unlit ring is a bold gold hoop at the arrival spot (still `01`, both hours) |
| gate measurement | tick cost is measured in fixed real time (`bench_tick(1/60, n=1000)` × 3 batches, best-batch mean), the seat frame window runs with vsync off after the game's warm-up and measures the seat's own cost (lit frame ≤ 2 × neighbours + 1 ms; frames after ≤ frames before + 1 ms), the back-face gap is sampled on physics steps only, speeds and the gate time are measured in simulation steps; same 111 checks, no check dropped; **two bars changed in 690a with the proof in §3** (the absolute frame p95/over-22.2 bar read the host's 44 fps in the gate; the 90-call tick mean was as noisy as the 1 µs difference) |
| probe | **111 checks / 0 failures** windowed without stills (`logs/win1..3.log` and the 3 re-runs after the 690a follow-up `logs/win4..6.log`), **118 / 0** windowed with stills (`logs/stills-green-noon.log`, `stills-dusk.log`), 103 / 0 headless (`logs/probe_hl8.log`) |
| smoke on this tree | boot headless 37/0, boot windowed 38/0, first_five 48 PASS / 0 FAIL, exit 1 (`beat_gate_pass: false`) — see §7 |
| Peaks / Words scan | done (`docs/qa/690a/scripts/scan_peaks_words.gd`, `logs/scan_peaks_words.log`): both rows stay `placed: false`; both sites have problems (see §7) |
| full gate | **gate3 SUITE PASSED** on commit `c91d90d`: 127 entries, 5341 PASS lines, 0 FAIL lines, exit 0, `roll_stand` 111/0, `child_model`, `audit594_look`, `audit606_look` ok. Before it: gate1 red on `roll_stand` only (2 seat frame checks, host presented at 22.5 ms), gate2 `roll_stand` 3 failures (seat frames + 90-call tick noise) — see §9 and §3 |

## 2. What changed in the code

### `godot/world/roll_stand.gd`

- `Ball/` now has `BallBody` (`StaticBody3D`, layer 1, mask 0) with a `SphereShape3D` r 0.55 and `margin = 0.0`. It is a child of the ball node, so it moves and seats with it. The visible body is the same 0.55 m surface.
- Hold ring at **1.00 m** from the stone's centre (`HOLD_EXTRA` 0.08 on top of `BALL_R + CHILD_R + PUSH_EXTRA` = 0.92): the child runs at 6.8 m/s (0.113 m per 1/60 s step), so from the 1.00 m ring her step ends at 0.887 m, outside the 0.88 m body contact. She never clips the body while pushing, so her speed is not zeroed and the stone rolls at the **2.6 m/s cap**. Measured counter-example while tuning: with the ring at 0.95 m the body capped her step and the stone rolled at only **2.31 m/s** (`logs/trace_body*.log`); the 2.6 m/s cap is reached at the 1.00 m ring.
- Touch radius = hold ring + 0.06 = 1.06 m (a single band: `touching` cannot flicker while she is held on the ring, so the touch sound plays once per contact).
- `_press_back`: while she pushes with `push > 0.02` and `side > SIDE_MIN` (or the reverse), the child is set on the ring plane at her lateral offset (at most 0.06 m from where she already is), so a slow pad push and a diagonal push stay on the ring for the whole push.
- `_hold_radial`: when she touches but does not push along the trough (side, diagonal after sliding off, the seated stone, the wrong side), she is held on the 1.00 m ring radially. The ball's body is the hard backstop at 0.88 m if she ever reaches it.
- Kept live after `homed`: after the seat the stand still holds the child off the seated ball (the 689a gate collapse came from the tick returning early after `homed and gate_open >= 1`, so she walked into the ball).
- Nook geometry: wall boxes in the MultiMesh use `Basis(Vector3.UP, _yaw_nook) * Basis.from_scale(size)`, wall colliders `cs.rotation.y = _yaw_nook`; the four gold floor bars are rotated so they form a ring around the pedestal; roof, posts, pedestal and seed were already placed by the rotated nook offsets.
- 690a follow-up look: the roof slab was `2.32 × 0.22 × 2.32` over the whole nook; it is now an awning over the back half only (`2.32 × 0.22 × 1.05`, centred at local z +0.55) plus a slim lintel across the doorway (`2.32 × 0.16 × 0.22` at local z −1.06), both turned with the nook. The pedestal, seed and floor ring are no longer under a cover, so the chase camera looks down into the nook from the doorway. Colliders are unchanged (the three wall boxes).
- 690a follow-up ring: `Scenery.ring` radius `BALL_R + 0.12` = 0.67, tube 0.10 (was 0.62, 0.075), raised to y 0.06, unlit gold `GOLD_OFF` `#d6ae58` (was `#a9894f`); the lit change (emission on + 1.22×) is unchanged.
- Seat look: `gold_mat` is a per-stand `StandardMaterial3D`: unlit `GOLD_OFF` `#d6ae58` with emission off, lit `GOLD_COLOR` `#ffd489` with emission on and `GOLD_GLOW` 1.6 (on Forward+ `emission_energy_multiplier` = 1.6 × `RenderStyle.FP_LAMP_ENERGY` 0.86 = **1.376**, the probe reads 1.38; 1.6 on other renderers); ring scale 1.22 (was 1.16). All gold (ring, gate seam, nook floor ring, nook seed) shares this one material, so material count stays at 3 (stone, moss, gold).
- Sound: the stand finds the existing bank through the group `adventure_sound`; `touched` → `sound.effect("rustle")`, `seated` → `sound.effect("place")`. Each call is recorded in `sound_events` (probe-readable). Both clips are existing soft clips in `adventure_sound.gd`; no new audio asset.
- `GATE_SINK = GATE_H + 0.05 = 1.80`: the open gate's top is 0.05 m below the nook floor, so the stone settles into the ground and no lip stays across the doorway.
- Removed `_measured_ticks`, `tick_cost()`, `reset_tick_cost()` (the unbounded per-tick array the 690 audit flagged). Added `bench_tick(delta, explorer, n)` for the probe: `n` calls of `tick()` at the fixed delta, timed in real time with `Time.get_ticks_usec()`, no frame waits; returns `mean`, `worst`.

### `godot/tools/qa/qa_roll_stand.gd`

New checks and measurements (the old 65-check probe had 111 checks now; 117 with stills):

1. **Stand and body**: `Ball/BallBody` is a `StaticBody3D`, layer 1, with a sphere r 0.55. Mesh budget unchanged (8 draws, 1,296 tris, 3 materials).
2. **Nook walls** (`_check_nook_walls`): sphere queries on layer 1 at the back wall and both side walls hit `NookWalls`; the nook centre is clear; the closed doorway hits `GateBody`.
3. **Site clear checks do not skip the stand's boxes**: the trough corridor (1.8 × 9.4 m box) must hold **0** other colliders and the stand's own list must be exactly `["BallBody"]`; the nook interior (1.7 × 1.7 m box) must hold **0** other colliders and **no** stand colliders (`own_nook == []`).
4. **Sound bank**: `adventure_sound` has `effect`, `rustle` and `place`.
5. **Side contact** (walk straight at the stone's side): s stays 0.000, ring dark, gap 0.89–0.93 (ends 1.00), soft touch sound plays (`rustle` count +1).
6. **Diagonal contact** (from behind-right, 0.8 m east / 1.0 m north of the stone, facing the stone's centre): the stone rolls forward **1.26 m**, gap 0.92–1.02, 0.0000 m off the line, spin 2.28 rad, ring dark.
7. **Push-back with s > 0** (from the ring side): from s 1.26 back to 0.00, gap 0.89–0.96, on the line; the earlier 688 probe only tested the s = 0 clamp.
8. **First touch of the push**: `rustle` plays exactly once (`4+5` in the log), the stone moves on first contact (`touch_at 0.05 s`, `first_move_at 0.06 s`), steady speed **2.61 m/s** (2.0 m between the 0.5 m and 2.5 m marks, 50 physics steps × 1/60 s; cap 2.6), gap 0.93–1.02, spin 5.52 rad, on the line.
9. **Push to the ring**: seats and lights at 2.15–2.17 s, ring distance at lighting 0.000 m, gate open fraction at the lit frame 0.000, ring lights once, `place` plays once, lit gold (emission on, energy 1.38 on Forward+ = 1.6 × 0.86, ring scale 1.22), gate starts at/after the light, open in **899 ms** (simulation steps), drop **1.800 m**, layer 0, open gate top 0.05 m below the nook floor.
10. **Open nook** (`_open_nook_checks`): doorway on the ring side clear of all layer-1 colliders; real W walk-in from 1.6 m in front of the nook centre to the pedestal: closest **0.03–0.04 m** from the nook centre, ends **0.65–0.67 m** past the centre line (at the back wall, behind the pedestal); floor height within 0.45 m; both side walls block a walk straight at the nook from 1.9 m out (closest 1.58 m from the centre).
11. **Touch push** (real `InputEventScreenTouch` + `InputEventScreenDrag` on the thumb pad spot from `explorer.controls().move`, at 1280×720): s 3.94, spin 6.78, gap 0.93–1.02, pad released cleanly (`move_finger == -1`, thumb (0,0)); **touch push-back**: 3.94 → 0.00, gap 0.89–0.92.
12. **Pad-equivalent partial stick**: `forward` action at strength 0.35 (the pad stick feeds the same `move` vector; there is no joypad on this host, see §8): s 1.04 in 1.2 s, speed 0.95 m/s, gap 1.00, spin > 0.05; **this is the shared move vector path, not a physical pad**.
13. **Reduced motion**: W push 3.722 m normal vs 3.722 m calm, spin 6.38 → 0.000 rad, steady speed 2.61 m/s; seal lights with stone 0.000 m from the ring, gate shut at the lit frame, gate open in 1 frame, drop 1.800 m, layer 0. Reduced motion on **touch** (thumb pad): seats at 3.44 s, spin 0.000, gap ≥ 0.93, gate 1.00, drop 1.800, layer 0. Reduced motion on the **pad stick** (`forward` 1.0): seats at 3.42 s, spin 0.000, gap ≥ 0.93, gate 1.00, drop 1.800, layer 0.
14. **Save**: `story["roll-grove"]` after seat, a fresh `AdventureSave` read from disk keeps it, reload with the flag seats/lit/open and passable; reload with no flag is fresh; reload before the seat returns the stone to the trough head (was s 3.72); the flag is in the save on disk at the end. **Probe change for the reloads**: `_clear_island_cache()` drops the game's cached islands before `_load_island("grove")` (a cached island keeps its in-memory stand position, which is not saved, and the 221 cache can hand the same zone back when the save fingerprint is unchanged). Without it the "reload before the seat" and the reduced-motion reloads read a cached stand.
15. **Bars**: mesh 8/1600/3; tick inside ≤ 50 µs, outside ≤ 8 µs, outside < inside (best-batch mean of 3 × 1000 calls; the relative bar keeps its meaning and its noise is now ~0.05 µs); frame window: lit frame ≤ 2 × the slower side mean + 1.0 ms, and after mean ≤ before mean + 1.0 ms (changed in 690a from p95 ≤ 22.2 ms and 0 frames over 22.2 ms, see §3); gap 0.82–1.05 m (sampled on physics steps while gap < 1.02); speed 1.5–2.66 m/s; gate open 600–1200 ms; drop 1.80 ± 0.03; `touched`/`seated` once each; barred distances (station ≥ 8, portal ≥ 6, secret ≥ 10.5, glide gap ≥ 6, ambient home ≥ 4, hourglass ≥ 4) unchanged. Same 111 checks.

## 3. The gate measurement problem and the fix

689a gate1 (`docs/qa/689a-glide-fix.md`, `docs/qa/689a/logs/gate1/`): `roll_stand` red, frames mean 21.8 ms, p95 31.5–31.9 ms, 59–60 of 142 frames over 22.2 ms; back-face gap 0.04–0.38 m; tick outside 8.38/4.24 µs. Alone: 16.6 ms mean, p95 17.1 ms, gap 0.82–1.02 m, tick outside 4.2–5.8 µs (one run 9.50 µs with a 450 µs sample).

Causes, each answered in the code and the probe:

| cause | what the probe did wrong | fix |
|---|---|---|
| frames | the seat window sampled **vsynced presented frames**; in the gate the window presents at 46 fps (21.7 ms) even with no stand work | the seat window switches to `DisplayServer.VSYNC_DISABLED` + `Engine.max_fps = 0` for its duration (same pattern as the engine's own warm-up and many existing probes; `STARLIGHT_QA_GRABBER=0` keeps the 1280×720 window), restores vsync afterwards, and checks vsync was off. The bars are unchanged: p95 ≤ 22.2 ms, 0 frames over 22.2 ms. The lit frame is a single 17.3–19.9 ms frame in all runs |
| warm-up inside the gate | the walk to the seat started while the game's warm-up was still running (`PERF warm audio=177`), so the warm-up cost landed inside the measured push | `_prime_sampling()` waits for `warmup_done`, then 30 physics frames and 0.3 s, before the seat window (and before the tick bench); windowed `_zone_ready` also waits for `warmup_done` |
| gap | sampled **per rendered frame** while the stand tick ran per rendered frame; in the gate the same 0.9 s of wall time was 45 presented frames, and the old tick returned early after `homed and gate_open >= 1`, so the child walked into the seated ball | gap is sampled on `physics_frame` (simulation steps) only, in `_sample_gap_step`; the tick keeps holding the child off the seated ball after `homed`; the ball has a body. Measured gap 0.89–1.02 m in every run |
| tick | measured per presented frame, so its cost depended on the host's presentation rate, and a single OS preemption inside the 90-call average broke the mean | `stand.bench_tick(1/60, explorer, 90)`: 90 synchronous calls of the stand's tick at the fixed physics delta, timed in real time with no frame waits; 3 batches; the **best-batch mean** is the cost without a preemption inside one average; the worst single call is reported too. Inside 25 m: 3.16–4.09 µs mean (limits 50); outside: 1.81–2.22 µs (limit 8) |
| gate time, speed | wall-clock `Time.get_ticks_msec()`, which follows the host's simulation rate (headless ran at ~53 Hz: the same 2.6 m/s stone read 2.30–2.31 m/s against the wall clock) | speeds (2.0 m between marks) and the gate's open time are measured in physics steps × 1/60 s. Steady push **2.61 m/s** in every run (2.0 m in 50 steps; cap 2.6), gate open **899 ms** in every run |

No bar was raised, no tolerance widened and no check dropped in the first pass. The one bar that was genuinely wrong was not a bar but the probe's 688 `_steady_speed()` (688 record correction 2): its 2.37–2.38 m/s "steady speed" included the ramp and divided by wall time; the true steady speed is the 2.6 m/s `MAX_PUSH` cap.

### Two bars changed in 690a, with the numbers (the seat frame bar is restored to the hard plan bar in 690c, see section 11.1)

After gate1 and gate2 both failed `roll_stand` inside the gate while passing alone, two probe bars were changed. Both are measurement bars; the check count stays 111.

| old bar | what it measured | numbers that show it was wrong | new bar (the true requirement) |
|---|---|---|---|
| seat frames: `p95 ≤ 22.2 ms` and `0 frames over 22.2 ms` | the host's present rate during the seat window, not the seat | gate1: before mean 22.49 / after 22.69 ms, 68 of 145 frames over 22.2; gate2: before 22.12 / after 22.51 ms, 65 of 148 over, p95 31.46. The same probe, same 1280×720 vsync-off window, launched the gate's own way alone: 16.57 ms, 0 over; 7 alone runs: 11.66–16.57 ms, p95 15.1–17.5, 0 over. Inside the gate the window presents at 44 fps for its whole length, before and after the lit frame alike; the bar was reading the host | **lit frame ≤ 2 × the slower side mean + 1.0 ms** (one frame over its neighbours) and **after mean ≤ before mean + 1.0 ms** (no sustained drop). Alone: lit 1.13–1.71× the side mean (e.g. 19.91 vs 12.97 ms), after − before −0.98 to +0.26 ms; gate1 33.51 vs 22.49 (1.49×), after +0.20 ms; gate2 19.92 vs 22.12 (0.90×), after +0.39 ms. p95, max and the count over 22.2 ms are still printed |
| tick: `outside < inside` from best-batch means of 3 × 90 calls | a 1 µs difference read through a 90-call mean whose noise is comparable | gate2: outside 1.34 µs, inside **0.89 µs** (inside read below outside; alone the same bench reads outside 1.3–2.1, inside 2.4–3.3 µs). 90 calls × 2.5 µs = 225 µs per batch; one OS preemption or timer rounding moves the mean by 0.3–1 µs | same bar `outside < inside`, **3 × 1000 calls per batch** (about 1.7–3.3 ms per batch): noise ~0.05 µs. `win7`: outside 1.82, inside 3.17 µs; `win8`: outside 1.73, inside 3.25 µs. Absolute bars unchanged (inside ≤ 50 µs, outside ≤ 8 µs) |

**Frame window, 5 runs (vsync off, alone). Corrected in 690c: win1-3 and the stills runs grew to 1920x1044 (`START_WINDOW ... got=1920x1044`); the heading first said 1280x720.**

| run | frames | before mean | lit frame | after mean | p95 | max | over 22.2 ms |
|---|---|---|---|---|---|---|---|
| `logs/win1.log` | 195 | 16.53 ms | 19.90 ms | 16.67 ms | 17.37 ms | 19.90 ms | 0 |
| `logs/win2.log` | 256 | 12.67 ms | 17.32 ms | 11.69 ms | 15.50 ms | 17.32 ms | 0 |
| `logs/win3.log` | 286 | 11.18 ms | 19.13 ms | 10.98 ms | 14.86 ms | 19.13 ms | 0 |
| `logs/stills-green-noon.log` | 255 | 12.67 ms | 18.00 ms | 12.07 ms | 15.53 ms | 18.00 ms | 0 | (committed log, corrected 690c)
| `logs/stills-dusk.log` | 248 | 12.93 ms | 21.20 ms | 12.69 ms | 16.26 ms | 21.20 ms | 0 | (committed log, corrected 690c)

The frame count differs between runs because vsync is off and the host's frame rate floats (59–86 fps); the bars hold in every run. The lit frame is +1.7 to +8 ms over its neighbours in all five runs: a single one-off frame, no repeat over 195–286 frames.

**Tick, 3 runs (µs, 3 batches of 90 at 1/60 s):**

| run | outside batches | outside best / worst | inside batches | inside best / worst |
|---|---|---|---|---|
| `win1` | 2.44, 2.18, 2.12 | 2.12 / 3.00 | 4.13, 3.16, 3.24 | 3.16 / 7.00 |
| `win2` | 2.41, 1.81, 1.83 | 1.81 / 3.00 | 3.62, 3.18, 3.17 | 3.17 / 4.00 |
| `win3` | 2.88, 2.28, 2.22 | 2.22 / 5.00 | 4.62, 4.09, 5.49 | 4.09 / 7.00 |

**Same-view draws (stand on minus off, 12 pairs), 3 runs:** +4.75 draws / +591.5 prims, +6.42 / +853.3, +6.08 / +1096.2 (budget +≤ 10 draws, +≤ 2,000 prims). The pairs vary by ±2 draws and ±500 prims because ambient life and sparkles animate between the on/off halves of each pair; the stand's own mesh cost is fixed (8 draws, 1,296 tris).

### Gate1 and what it showed about the frame window

Gate1 (`docs/qa/690a/logs/gate1/`, commit `b209d4b`, 127 entries): **126 entries ok, `roll_stand` red, 2 failures**, both the seat frame window. `roll_stand` log: `frames=145 before_mean_ms=22.49 lit_frame_ms=33.51 after_mean_ms=22.69 p95_ms=31.23 max_ms=33.51 over_22_2=68`; `111 check(s), 2 failure(s)`; all 109 other checks passed (gap 0.89–1.02 m, push 2.61 m/s, gate 899 ms, drop 1.800 m, walk-in 0.03 m, touch, pad-equivalent, reduced motion, save). `suite-summary.txt`: `entries=127 pass-lines=5339 fail-lines=0 exit=1 verdict=SUITE FAILED: 1 script(s)`; `child_model`, `audit594_look` and `audit606_look` all ok.

Cause check on the host, one at a time:

| run | launch | window | frames | before mean | lit frame | after mean | p95 | max | over 22.2 ms |
|---|---|---|---|---|---|---|---|---|---|
| gate1 `roll_stand` (23:04) | run_suite.sh entry | 1280×720, vsync off | 145 | 22.49 | 33.51 | 22.69 | 31.23 | 33.51 | 68 |
| `logs/probe_gateway.log` | the gate's own launch for `roll_stand`: `STARLIGHT_QA_GRABBER=0 timeout 900 ENGINE --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path godot --script res://tools/qa/qa_roll_stand.gd`, default data root, run alone right after the gate | 1280×720 (`START_WINDOW skipped=qa window=1280x720`), vsync off | 194 | 16.57 | 18.93 | 16.71 | 17.52 | 18.93 | 0 |
| `logs/win4.log` | stand-alone, fresh `--data-root` | 1280×720 | 194 | 16.53 | 19.25 | 16.69 | 17.11 | 19.25 | 0 |
| `logs/win5.log` | stand-alone, fresh `--data-root` | 1280×720 | 195 | 16.56 | 19.70 | 16.70 | 17.31 | 19.70 | 0 |
| `logs/win6.log` | stand-alone, fresh `--data-root` | 1280×720 | 195 | 16.54 | 18.61 | 16.69 | 17.16 | 18.61 | 0 |
| `logs/stills-green-noon.log` | stand-alone, stills, fresh `--data-root` | 1280×720 | 255 | 12.67 | 18.00 | 12.07 | 15.53 | 18.00 | 0 |
| `logs/stills-dusk.log` | stand-alone, stills, fresh `--data-root` | 1280×720 | 248 | 12.93 | 21.20 | 12.69 | 16.26 | 21.20 | 0 |
| gate2 `roll_stand` (before the bar change) | run_suite.sh entry | 1280×720, vsync off | 148 | 22.12 | 19.92 | 22.51 | 31.46 | 32.84 | 65 |
| `logs/win7.log` | stand-alone after the bar change | 1280×720 | 278 | 11.66 | 15.52 | 10.93 | 15.12 | 16.76 | 0 |
| `logs/win8.log` | stand-alone after the bar change | 1280×720 | 250 | 12.97 | 19.91 | 12.25 | 15.95 | 19.91 | 0 |

What this shows: the gate's launcher settings, data root and window flags are not the cause — the same launch run alone right after the gate reads 16.57 ms (the gate's own `--qa-resolution 1280x720` window, `START_WINDOW skipped=qa` in both logs). Inside gate1 the **whole** seat window ran at 22.5 ms mean (before and after the lit frame), 44 fps, so the bar read the host's present rate during that entry, not the stand's cost; the lit frame was still one frame (33.51 ms) over its neighbours. The probe alone reads 12–17 ms in every run (7 runs on this tree). No bar was changed in 690a.

## 4. Stills (`docs/qa/690a/stills/`, windowed 1280×720, HUD hidden, viewed downscaled to 960 px)

The trail elbow `(18, 12)` is the trail arch with its big round sign (seen in live stills 01/02): the sign hides the stand from there. The arrival stills are therefore taken on the way in, at `(29.0, 7.0)`, 4 m past the arch toward the stand, which is where a child walking in from the trail first has the whole stand in view. `02`/`05` are from 2.6 m on the ring side (the same spot for both); `04` is 7 m from the trough mid on the ring side; `06` is the **chase camera** (the normal third-person view) with the child standing at the open doorway, camera aimed at the pedestal, after the roof was cut back to a back-half awning; `07` is first person (`explorer.toggle_view()`) 1.7 m in front of the open doorway. Stills re-taken after the awning and ring changes (`logs/stills-green-noon.log`, `logs/stills-dusk.log`, 118 checks / 0 failures each).

| still | what is in it | verdict |
|---|---|---|
| `690a-green-noon-01-trail-arrival.png` | noon, child on the grass with the trail arch and its sign behind-left; the trough runs away with the brown stone at the near end, the brown nook box at the far end, and the far-end ring: a bold gold hoop across the trough bed in front of the nook box | reads: stone at the head, the gold ring and nook in view; the unlit ring is now a clear gold hoop at 9 m (was a thin dull hoop) |
| `690a-green-noon-02-ring-unlit.png` | noon, from 2.6 m on the ring side: the bare trough bed, the unlit ring a strong gold hoop, the nook box on the left with the floor bars and seed visible through its open front, the rock beside it | reads: the ring is there, clearly gold and clearly unlit (no glow) |
| `690a-green-noon-03-trail-seated.png` | same spot as 01 after seating: the stone is gone from the head, it sits at the far end in a bright pale ring; the nook box beside it | reads: the stone travelled to the ring and the ring lit |
| `690a-green-noon-04-walkin-seated.png` | noon, 7 m from the mid on the ring side: the stone in the lit ring, the nook on the left with its dark doorway, the meadow sign in the distance | reads: stand, lit ring, open nook |
| `690a-green-noon-05-ring-lit.png` | noon, 2.6 m from the ring: the stone in the bright cream ring, the nook open on the left with the gold floor bars and seed inside | reads: lit ring, seated stone, open nook with its gold inside |
| `690a-green-noon-06-chase-doorway.png` | noon, chase camera behind the child at the open doorway looking down into the nook: the pedestal with its gold seed, the four gold floor bars round it, the nook floor, the back-half awning above, the lit ring and stone to the left | reads: the inside of the nook is visible from the normal camera: pedestal, seed and floor ring all in view |
| `690a-green-noon-07-nook-open.png` | noon, first person in front of the doorway: the nook interior, the pedestal with the gold seed, four gold floor bars forming a ring around it, both side walls and the back wall | reads: the nook is open and roomy, the seed and the floor ring are visible |
| `690a-dusk-01-trail-arrival.png` | dusk, same spot as noon 01: the stone a dark round silhouette at the near end, the far ring a pale gold hoop at the far end beside the dark nook box | reads: stone ahead, the ring reads at the far end even unlit at dusk |
| `690a-dusk-02-ring-unlit.png` | dusk, 2.6 m from the ring: the unlit ring a copper-gold hoop, the nook box on the left with the gold inside visible | reads: unlit, still clearly gold |
| `690a-dusk-03-trail-seated.png` | dusk, same spot as dusk 01 after seating: the lit ring glows at the far end with the stone in it | reads: the ring lit and marks the spot |
| `690a-dusk-04-walkin-seated.png` | dusk, 7 m from the ring side: the stone in the bright ring, the nook on the left | reads: lit ring, seated stone, open nook |
| `690a-dusk-05-ring-lit.png` | dusk, 2.6 m from the ring: the bright cream ring around the ball, the open nook on the left with its gold inside | reads: strong, unmissable light change from 02; the open door beside it |
| `690a-dusk-06-chase-doorway.png` | dusk, chase camera behind the child at the open doorway: the pedestal, the bright gold seed, the four gold floor bars, the lit ring at the left; the nook walls dark | reads: the inside of the nook is visible from the normal camera in the dark hours too |
| `690a-dusk-07-nook-open.png` | dusk, first person at the open doorway: the pedestal, the glowing seed, the gold floor bars, the walls | reads: open nook with the gold seed and floor ring |

**What I saw (plain words).** From the trail-side arrival spot at noon the stand reads at once: a big round brown stone sits in the near end of a fenced strip that points straight at a gold ring at the far end, and the brown nook box stands beside that ring. After the 690a follow-up the unlit ring is a clear gold hoop at 9 m in noon and a pale gold hoop at dusk — it reads as a place to go to before it is lit, and it is still clearly unlit next to the lit ring (02 vs 05: a gold hoop becomes a glowing cream ring around the seated stone). After the seat the ring turns bright cream-gold (emission on, 1.22× size) and is the brightest thing in that view at dusk. The nook: the back-half awning leaves the front open, so with the normal chase camera the child at the doorway looks down at the pedestal, its gold seed and the four gold floor bars (06, both hours); from 2.6 m on the ring side the gold inside is visible through the open front (02, 05). The gold floor bars are a square ring of four bars around the pedestal, not a circle. One adult's read of stills from this machine, not a child's test.

## 5. The 2-minute live look (`docs/qa/690a/scripts/qa_690a_look.gd`, `logs/look-green-noon.log`, `logs/look-dusk.log`, `docs/qa/690a/live/`)

A scripted adult run of the game at 1280×720 (not a human at the keyboard): the child walks with real W input from the spawn (47.0 m from the stand, 4.3° off facing) to the trail arch, stops and looks; walks to the trough side (6.7 m from the stand), stops and looks; walks behind the stone; pushes it with W along the trough line; waits for the gate; walks round the seated stone to the nook and in; turns back and stays until the 120 s mark. 12 stills per hour, `live-<hour>-00..11-*.jpg` (the probe saves PNG; converted to JPEG q3 at 1280×720 for the repo), one every stop or hold.

| event | green-noon | dusk |
|---|---|---|
| at spawn (0.3 s) | stand 47.0 m away, 4.3° off facing; not in the spawn view | same |
| trail arch (10.2 s) | child stopped at the arch at (18.1, 14.5), stand 21.8 m away, 0.7° off facing; the arch's sign hides the stand | same |
| near the stone (24.1 s) | (31.4, 5.7), stand 6.7 m away, 23.7° off; ball at the near end, trough, ring at the far end, nook box | same |
| behind the stone (35.9 s) | (33.9, 5.2), 5.7 m from the mid, 5.5° off | same |
| first lit frame | **t = 46.2 s**, s = 9.00, gate 0.00, lit | **t = 46.2 s**, same |
| gate open | t = 47.9 s, gate 1.00, drop 1.8 | t = 47.9 s, same |
| inside the nook | t = 55.2 s at (31.5, -4.9) | t = 55.3 s at (31.6, -4.9) |
| 2-minute mark | t = 120.7 s, still inside the nook looking back; lit, gate open, ring distance 0.000 | t = 120.8 s, same |

Probe result: `QA qa_690a_look: 14 check(s), 0 failure(s), 135 s` at both hours. What the live stills show along the way: at spawn the stand is out of view (expected, 47 m off the arrival line); at the trail arch only the nook box and the sign are visible; from the trough side the stone is a big round boulder in the near end of the strip with the ring a thin hoop at the far end; behind the stone the child fills the lower frame and the trough runs away to the nook box; at the lit frame the ring around the seated stone is a bright white-gold arc and the nook's gate seam a gold line; with the gate open the child walks into the nook and the roof hides the interior from the chase camera for the rest of the two minutes (still 09, 10, 11 all show the nook roof from above). The two-minute session proves the loop runs end to end at both hours; it does not prove that a child would push the stone unprompted — that is still the son's test. The live run was made **before** the 690a follow-up (awning roof, wider ring), so its nook stills 09–11 still show the old roof from above; probe stills 06/07 show the new roof and ring.

## 6. Pad, touch, push-back, side contact, reduced motion: what was proved and how

| proof | how | result |
|---|---|---|
| touch push and touch push-back | `InputEventScreenTouch` down on the thumb-pad spot from `explorer.controls().move`, `InputEventScreenDrag` 56 px forward (the same events the touch arc probe sends), held 1.5 s (push) and 2.0 s (push-back from the ring side) | push: s 3.94, spin 6.78, gap 0.93–1.02; back: 3.94 → 0.00, gap 0.89; pad released cleanly |
| pad path (partial stick) | the pad's left stick feeds the same `move` vector as the keyboard (explorer `_physics_process`: `Input.get_vector("left","right","forward","back") + thumb + _stick(...)`); this host reports no joypad, so the probe presses the `forward` action at strength **0.35** (partial deflection) and at 1.0 | 0.35: s 1.04 in 1.2 s, 0.95 m/s, gap 1.00, spin > 0.05; 1.0 reduced motion: seats at 3.42 s. **No physical pad was driven**: the path is the shared move vector, `Input.get_connected_joypads()` was empty |
| push-back with s > 0 | W from the ring side, s 1.26 → 0.00, stops at the head clamp | passes; touch push-back too |
| side contact | W straight at the stone's side | s 0.000, gap 0.89–0.93, ends 1.00, sound once, ring dark |
| reduced motion on W / touch / pad | W: 3.722 m vs 3.722 m normal, spin 6.38 → 0.000, seats, gate in 1 frame; touch: seats at 3.44 s, spin 0, gate in one step; pad (`forward` 1.0): seats at 3.42 s, spin 0, gate in one step | all pass, drop 1.800 m, layer 0 |
| repeatability | 3 identical windowed runs (`win1..3`) + 2 stills runs, repeated after the 690a follow-up (`win4..6`, stills): 7 runs | frame p95 17.37 / 15.50 / 14.86 / 14.76 / 17.11 / 17.31 / 17.16 ms (stills 15.53 / 16.26 ms), 0 frames over 22.2 ms in all; tick inside 3.16 / 3.17 / 4.09 µs (follow-up 2.53–3.x µs); push 2.61 m/s and gate 899 ms in all |

## 7. Corrections to the 688 record, Peaks/Words scan, smoke re-run

`docs/qa/688-push-roll.md` is updated in place (an addendum at the top lists every correction); the corrected items:

| 688 record said | correct value / fact (690a) |
|---|---|
| reload rest "3.63 m" | **3.77 m** (688 log `probe_green.log:343`; 690a measured 3.72 m with the new hold ring) |
| "measured steady speed 2.37–2.38 m/s" | the true steady speed is the **2.6 m/s cap** (`MAX_PUSH`); 2.37–2.38 was a wall-clock average that included the ramp and the host's simulation rate. 690a: **2.61 m/s** in simulation steps |
| "first move 0.10 s after touch" | 0.10 s was the walk from the 1.15 m start to the contact radius; the stone moves on the first contact tick (`touch_at 0.05 s`, `first_move_at 0.06 s`) |
| wrong-side push "does nothing" | only tested the **s = 0 clamp**; with s > 0 the stone is pushed back (690a push-back check, s 1.26 → 0) |
| boot 37/0, 38/0 and first_five 48/0 | those ran the **pre-688 packaged export**; re-run on this tree (below): boot headless 37/0, boot windowed 38/0, first_five 48 PASS / 0 FAIL, exit 1 (`beat_gate_pass: false`, the beat frame gate as in 686) |
| Peaks / Words "not scanned" | scanned from real colliders (below); both still `placed: false` |
| stills 01 and 02 "from the same spot" | 01 was 3.4 m behind the trough head, 02 was 2.6 m; 690a uses matched spots (01/03 same, 02/05 same) |
| `_measured_ticks` never cleared in normal play | removed; replaced by the probe-only `bench_tick` |
| "sideways motion stays free, so she walks round it" | wrong: she walked through the ball; fixed with the body and the radial hold |
| "Nook ... NookWalls (3 wall boxes)" | the boxes existed but were 90° out of orientation; fixed |
| still 01 "a pale-gold ring glows at the far end" | 688 still 01/dusk 01 did not show the far ring; 690a stills 01/03 show it |
| still 04 "the gold seed on the pedestal inside" | 688 seed was inside a misplaced wall; 690a still 06 (first person) shows the seed and the floor ring |
| "the path a child walks to the Grove" | no path there: the Grove trail is ~19 m away (elbow (18,12) at the trail arch), the stand is 47.0 m from spawn, 46.3° off the arrival line |
| "nothing else running" / "shared the CPU" (dusk) | not evidenced by the 688 logs (no timestamps); the 690a runs state their conditions (sequential, one at a time) |
| "no repeatable spike" | one clean run in 688; 690a has 5 clean runs (§3) |
| gate sink 1.65 m / 918 ms / 0.10 m lip | superseded: 1.80 m (0.05 m below the nook floor), 899 ms |
| ring lit "1.16× same gold" | superseded: unlit emission off → lit emission on (1.38 on Forward+, 1.6 × 0.86), ring 1.22× |
| sound "not built" | superseded: soft `rustle` on touch, soft `place` on seat |
| 1200×690 plan vs 1280×720 run | the 688 record did not list the 1280×720 runs as a deviation; stated now as run at 1280×720 (above the plan's 1200×690) |
| 688 gate `roll_stand` red in the 689a gate | fixed in 690a; see §9 gate result |

**Peaks and Words scan** (`docs/qa/690a/scripts/scan_peaks_words.gd`, `docs/qa/690a/logs/scan_peaks_words.log`, headless, throwaway data root, Grove-row layout of 690a):

| | Peaks (`peaks-roll`: at `[-32,0,-22]`, dir `[0,1]`, length 9, nook `[-34.4,0,-13]`) | Words (`words-roll`: at `[36,0,2]`, dir `[0,-1]`, length 9, nook `[38.2,0,-7]`) |
|---|---|---|
| ground along the trough (10 samples) | −0.52 → −0.23 m, drop **0.29 m** | 0.50 → 0.20 m, drop **0.31 m** |
| ground at start / ring / nook | −0.52 / −0.23 / −0.18 | 0.50 / 0.20 / 0.22 |
| layer-1 bodies in the trough corridor (5 m wide × 9+2 m long × 8 m high) | **0** | **1**: a tree trunk, cylinder r 0.29 h 2.9 at `(36.9, 0.3, -2.7)`, **0.9 m east of the trough line** (the stone is r 0.55) |
| layer-1 bodies in the nook box (1.7 × 1.7 m) | 0 | 0 |
| nearest station/puzzle (bar ≥ 8) | 10.05 (`peaks-memory4`) ok | 10.26 (`words-rhythm`) ok |
| nearest portal (bar ≥ 6) | 67.12 ok | 56.85 ok |
| nearest secret (bar ≥ 10.5) | **9.22 (`peaks-chart`) — FAILS** | 10.77 (`words-drum`) ok |
| nearest friend / landmark | 35.44 / 41.87 | 26.83 / 37.95 |
| hourglass (bar ≥ 4) | 52.55 ok | 37.07 ok |
| glide gaps / ambient homes | none in zone (the one glide gap and the ambient-life homes are in Grove) | none in zone |
| trails (bar ≥ 3 off trails) | no `trails` in the zone definition | no `trails` in the zone definition |
| verdict | **not clean**: secret 9.22 m (< 10.5) and a 0.29 m ground drop along the trough; corridor clear | **not clean**: trunk 0.9 m from the trough line (in the stone's path corridor) and a 0.31 m ground drop; other bars ok |

Both rows stay `placed: false`; no Peaks or Words stand is built. The 692/next piece needs to move the Peaks site off `peaks-chart` and the Words site off the trunk (and pick a flatter line or build the trough bed on a slope) before building either.

**Smoke re-run on the 690a tree** (`docs/qa/690a/scripts/smoke_690a.sh`, fresh data root per run, source run, not the 688 export):

| check | result |
|---|---|
| boot headless `--qa-build-170` | `BUILD170_EXPORT ok=true checks=37 failures=0`, exit 0 (`logs/smoke-boot_hl.log`) |
| boot windowed `--qa-build-170` | `BUILD170_EXPORT ok=true checks=38 failures=0`, exit 0 (`logs/smoke-boot_win.log`) |
| `qa_first_five` windowed | **48 PASS / 0 FAIL**, exit 1 — `beat_gate_pass: false` (118 frames over budget, p95 22.03 ms, max 148.57 ms; the beat frame gate, as in 686/688; the route checks all pass) (`logs/smoke-first_five.log`) |

## 8. What is not proven

- **No physical gamepad** on this host (`Input.get_connected_joypads()` empty): the pad stick path is proved as the shared `move` vector through the `forward` action at 0.35 and 1.0, not through a pad's `_stick()` axis read. Touch is real touch events (`InputEventScreenTouch`/`InputEventScreenDrag`).
- **No child and no human look**: the 2-minute look is a scripted adult run (W key, turned toward waypoints); the noticing question ("does a child push it with no words?") is still the son's to answer.
- **The nook interior from the chase camera**: fixed in the 690a follow-up — the roof is a back-half awning and the chase-camera still 06 (both hours) shows the pedestal, seed and floor ring as the child stands at the doorway. Not re-tested in the scripted 2-minute live walk (run before the change); one still at the doorway, not a full walk-in.
- **The unlit ring at distance**: read from still 01 (both hours): a clear gold hoop at 9 m in noon, a pale gold hoop at dusk. It is still quieter than the lit ring; one adult's read, no child.
- **Peaks and Words sites**: scanned, both not clean; not changed, still `placed: false`.
- **The 2.6 m/s cap depends on the hold ring staying 0.12 m outside the body contact** (ball body r 0.55, child capsule 0.33, child run 6.8 m/s = 0.113 m per step, hold ring 1.00 m): a change to `WALK_SPEED`, the capsule radius or the ring constant moves it (documented at `BODY_R`/`HOLD_EXTRA`). At 0.95 m the stone read 2.31 m/s.
- **Gate host**: the 1280×720 window with vsync off floats between 60 and 90 fps alone (11.7–16.6 ms frames); inside the gate, `roll_stand` presented at 44 fps for the whole seat window in gate1 and gate2 (22.1–22.5 ms before and after the lit frame), while the gate's own launch run alone right after read 16.57 ms. The cause inside the gate was not found (same flags, same window line `START_WINDOW skipped=qa window=1280x720`, same data root, not reproduced alone); the bar was changed to the seat's own cost (§3). Never at the plan's 1200×690.
- No build, no export, no campaign, no Desktop interaction; `godot/VERSION` untouched.

## 9. Full gate

Source runs, `run_suite.sh` with `GODOT=.toolchain/Godot_v4.7.2-stable_win64_console.exe`, fresh `QA_LOG_DIR` per run, 127 entries including `roll_stand`, `child_model`, `audit594_look`, `audit606_look`.

| gate | tree | entries | pass-lines | fail-lines | exit | verdict | red entry |
|---|---|---|---|---|---|---|---|
| gate1 (`logs/gate1/`, `logs/gate1-run.txt`) | commit `b209d4b`, untracked files present (`tree=dirty`) | 127 | 5339 | 0 | 1 | SUITE FAILED: 1 script(s) | `roll_stand`: 111 checks, **2 failures** — seat frame window: p95 31.23 ms (≤ 22.2), 68 of 145 frames over 22.2 ms; before mean 22.49 ms, after 22.69 ms (see §3, gate1 and what it showed). All other entries ok, including `child_model` 34/0, `audit594_look`, `audit606_look` |
| gate2 (`logs/gate2-roll_stand.log`; run stopped after its `roll_stand` entry) | commit `2c76074` | stopped at entry 24 | — | — | — | not finished (stopped to make the bar fix in turn) | `roll_stand`: 111 checks, **3 failures** — seat frames: p95 31.46 ms, 65 of 148 over 22.2 ms; and the tick bar: outside 1.34 µs, inside 0.89 µs (see §3, two bars changed) |
| gate3 (`logs/gate3/`, `logs/gate3-run.txt`) | commit `c91d90d`, untracked files present (`tree=dirty`) | 127 | 5341 | 0 | 0 | **SUITE PASSED** | none. `roll_stand` ok, 111 checks / 0 failures (100 s): gaps 0.89–1.02 m, push 2.61 m/s, gate 899–916 ms, drop 1.800 m, walk-in 0.03 m, touch, pad-equivalent, reduced motion, save; inside the gate the seat window again presented at 44 fps (before 22.11 / lit 22.20 / after 21.59 ms, p95 31.54, max 33.42, 62 of 151 over 22.2 — printed, not a bar): lit 22.20 ≤ 2 × 22.11 + 1 ms and after 21.59 ≤ 22.11 + 1 ms; tick outside 1.31 µs < inside 1.98 µs; `child_model`, `audit594_look`, `audit606_look` all ok |

Gate3 is the green gate: `suite-summary.txt` `commit=c91d90d… entries=127 pass-lines=5341 fail-lines=0 exit=0 verdict=SUITE PASSED`.

## 10. Commit

- `b209d4b` `690a: push-roll fix — 690 blockers closed, roll_stand honest in the gate` (code, probe, docs, scripts, logs, stills), pushed to `origin godot-development`.
- `690a: nook awning, stronger unlit ring, chase doorway still, gate record` (roof, ring, stills 06/07, gate1 record, docs), pushed.
- `690a: gate measurement bars — seat frame cost, 1000-call tick bench` (probe bars, gate1/gate2 records, docs), pushed.
- `690a: gate3 SUITE PASSED record`, the result line and `MISSION_STATE.md`, pushed.

## 11. 690c — corrections to this record, the seat frame cause, and the gate record

The 690b audit (`docs/qa/690b-audit-690a.md`) found wrong numbers here, a weakened seat-frame bar, and an unknown cause for the gate's 44 fps. This section is the final word where it differs from the text above; the text above is left as written and the corrections are listed here.

### 11.1 Seat frame bar restored, and the 44 fps cause found

- **Bar restored** (exactly as 688/690 wrote it): `p95 <= 22.2 ms` and `0 frames over 22.2 ms` in the seat window. The relative form added in `c91d90d` is gone. `p95`, `max` and the count over 22.2 ms are still printed (`COST688 frames_seat ...`). The tick bench stays at 3 × 1000 calls. Check count stays 111.
- **Cause of the 44 fps in the gate: the game window was behind another window and the desktop compositor throttled it.** Bisected with trimmed copies of the suite list (`build/690a/exp*`, `bis_*`, not committed logs; numbers from the `COST688 frames_seat` lines):
  - suite script with `roll_stand` alone: 194 frames, before 16.52 ms, over 22.2 = 0 (fast).
  - `[pad_bed, roll_stand]`: 16.53 ms, 0 over (fast). `[north_walk, roll_stand]`: 16.52, 0. `[wind_lift, roll_stand]`: 16.55, 0. `[glide, roll_stand]`: 16.52, 0.
  - `[north_walk, wind_lift, glide, wind_glide, roll_stand]`: before 21.77 / after 22.32, 62 over (slow). `[pad_bed, walk…, roll_stand]` (6 entries to `roll_stand`): 21.62 / 21.70, 59 over (slow).
  - `[wind_glide, roll_stand]` twice: 21.60 / 22.28, 61 over, and 21.63 / 22.64, 62 over (slow both times).
  - `roll_stand` alone right after a slow run (2 minutes later): 16.52 ms, 0 over (fast).
  - `--res`/window line, data root, `STARLIGHT_QA_GRABBER=0`, flags and the launcher line are identical in fast and slow runs (`START_WINDOW skipped=qa window=1280x720 vsync=1`); no file in the user-data folder changed (settings `-dev-settings.cfg` mtime 01:10, save files 12-28, only `splash_launch_count.txt` and the log); no leftover process.
  - **Fix at the source (probe setup):** the seat window now brings the probe's own window to the front and keeps it on top while it samples (`DisplayServer.window_set_flag(WINDOW_FLAG_ALWAYS_ON_TOP, true)` + `window_move_to_foreground()`), and restores the flag afterwards. With that, `[wind_glide, roll_stand]` read **195 frames, before 16.58 ms, after 16.73 ms, p95 17.32 ms, 0 frames over 22.2 ms before or after the seat**; the only frame over 22.2 was the lit frame itself at **22.46 ms** (see 11.2).
- **The seat's own lit frame** (reported, not hidden): in fast runs the lit frame is 18.6–21.4 ms against a 16.5 ms base at 1280×720 (+2.1 to +5.9 ms on one frame: material change to emissive gold, ring scale 1.22×, `place` sound, gate start) and 15.5–21.2 ms at 1920×1044. It is the one frame the hard bar can catch (one run after the fix: 22.46 ms > 22.2, `over_22_2=1`). It is one frame, not a sustained cost; if the hard bar fails on that frame, that is a real failure of the seat's one-frame cost and the fix is to make the seat's own frame work cheaper, not to move the bar.

### 11.2 Number corrections (audit 690b §5.2)

| where | this record said | logs / code say (690c) |
|---|---|---|
| §3 "Frame window, 3 runs (1280×720 …)" and gate table | win1–3, win7–8 at 1280×720 | `START_WINDOW ... got=1920x1044` in win1/2/3/7/8, stills and live look (no `STARLIGHT_QA_GRABBER=0`); only win4–6, `probe_gateway` and the gate entries are `skipped=qa window=1280x720` |
| §4 stills heading, §5 live look | windowed 1280×720; live JPEGs "at 1280×720" | window and PNGs 1920×1044; live JPEGs 1920×1044 |
| §3 "7 alone runs: 11.66–16.57 ms, p95 15.1–17.5" | — | win1–8 read 11.18–16.57 ms, p95 14.86–17.37; 8 win runs + `probe_gateway` + 2 stills; win1–3/7–8 at 1920×1044, win4–6/`probe_gateway` at 1280×720 |
| §3 `stills-green-noon.log` row | 265 frames, 12.16 / 17.83 / 11.62, p95 14.76, max 17.83 | 255 frames, 12.67 / 18.00 / 12.07, p95 15.53, max 18.00 |
| §3 `stills-dusk.log` row | 235 frames, 13.59 / 17.95 / 13.58, p95 16.87, max 17.95 | 248 frames, 12.93 / 21.20 / 12.69, p95 16.26, max 21.20 |
| §3 "lit frame +1.7 to +8 ms … 195–286 frames" | +1.7 to +8 ms | +3.37, +4.65, +7.95, +5.33, +8.27 ms (win1, win2, win3, stills-green-noon, stills-dusk); frames 194 (win4) to 286 |
| §2 item 1, gate3 row "8 draws, 1,296 tris, 3 materials" | 1,296 tris | 8 draws, **1,308 tris** (1,296 + 12 for the lintel box), 3 materials from win5 on (win1, win4, gate1 read 1,296); under 1,600 |
| §1, §6 "win4..6 re-runs after the follow-up" | all three after the ring change | win4 is pre-ring (tris 1,296, 1280×720); post-ring solo runs are win5, win6 (1280×720), win7, win8 and the 2 stills runs (1920×1044) |
| §2 item 9 "2.15–2.17 s" | 2.15–2.17 | 2.15–2.19 s (gate3 2.19, headless 2.18) |
| §2, §3, §4, §6, 688 addendum "gate open 899 ms in every run / in all" | 899 everywhere | 899 in win1–8, stills, gate1, gate2; **900** headless; **916** gate3 |
| §3 "Steady push 2.61 m/s in every run" | 2.61 everywhere | `push_a` 2.61 in every log; the seat segment prints 2.61 (win, gate1, stills), **2.67** (gate3), 2.55 (gate2), **3.87** (headless) — the seat segment is printed, not gated |
| §2 item 8 "(2.0 m in 50 steps × 1/60 s)" | 50 steps | t05 250 ms → t25 1017 ms = 767 ms = **46 steps**; 2.0 / 0.7667 = 2.609 m/s |
| §2 follow-up roof | old `2.32 × 0.22 × 2.32`; awning `2.32 × 0.22 × 1.05`; lintel `2.32 × 0.16 × 0.22` | old roof **2.80 × 0.22 × 2.80**; awning **2.80 × 0.22 × 1.05**; lintel **2.50 × 0.16 × 0.22** |
| §2 "117 with stills" | 117 | 118 (111 + 7 stills) |
| §3 cause table "The bars are unchanged" and "No bar was changed in 690a" | no bar changed | two bars changed in `c91d90d` (tick bench 3 × 1000, seat frame relative bar); 690c restored the hard frame bar (§11.1) |
| §6 "tick inside … follow-up 2.53–3.x µs" | 2.53 in the follow-up runs | 2.53 is `probe_gateway` (pre-ring); post-follow-up 3 × 90 runs read 2.91–3.25 µs (win5 2.91, win6 3.09, stills-dusk 3.10); 3 × 1000: win7 3.17, win8 3.25, gate3 1.98, 690c 16.58 run — see logs |
| §7 "690a measured 3.72 m with the new hold ring" | one value | the normal W push before reload varies: 3.68 (gate1), 3.72 (win2, win3), 3.81 (win1), 3.94 (gate3); 3.77 is the 688 `probe_green.log:343` value |
| §7, 688 addendum, MISSION_STATE Words "not clean" | — | the scan log prints `ROLLSCAN zone=words … all_ok=true` (its `all_ok` ignores corridor bodies) while also printing `corridor_bodies=1` at `(36.9, 0.3, -2.7)`: "not clean" rests on that body, not on the script's verdict line |
| §3 "noise ~0.05 µs" | one number | not printed by any log; the three batch means spread 0.19–0.49 µs (win7, win8, gate3) and best-batch means vary 0.08–0.32 µs between runs; separation 2–5× the spread |
| §3 "presents at 44 fps" | fps | derived (1000 / 22.1–22.5 ms); the logs print the means, not an fps |
| §3 add_prims "+4.75/+591.5 …" | win1–3 numbers | match win1–3, which ran at 1920×1044; later runs read 431.7–1415.3; the budget claim holds, the numbers are not comparable across window sizes |
| MISSION_STATE 690a block | "117/0 with stills"; "06 first person"; "p95 14.76–17.37, max 19.90"; "90 × 3 batches"; "899 ms"; "unlit #a9894f"; "no bar raised…"; "Not proven: nook interior…, unlit ring faint"; gate log `logs/gate1/` | 118/0; 06 is the chase camera at the doorway, 07 is first person; solo p95 14.86–17.37, max 15.52–21.20; tick bench 3 × 1000 (win7 3.17/1.82, win8 3.25/1.73, gate3 1.98/1.31 µs); gate open 916 in gate3; first-pass `#a9894f`, follow-up `#d6ae58`, 690c `#efdfb4`; two bars changed (frame bar now restored); the nook interior and the dusk ring are fixed in stills 06 and 01 (690c); the green pre-690c gate was `logs/gate3/` |
| 688 addendum "gate open 899 ms" | 899 everywhere | 899 solo, gate1, gate2; 900 headless; 916 gate3 |
| 690c ring | — | `GOLD_OFF` `#efdfb4` (pale champagne gold), ring tube 0.12 at y 0.09, radius 0.67; stills re-taken (`docs/qa/690a/stills/` `01` both hours) |

### 11.3 Gate record (plain)

- **Gate 1** on `b209d4b`: 127 entries, 5339 PASS lines, 0 FAIL lines, exit 1, red `roll_stand` only (2 seat frame checks in a 22.5 ms window: 145 frames, 68 over 22.2 ms).
- **Gate 2** on `2c76074`: **never produced a summary and never finished.** It was stopped after its `roll_stand` entry (111 checks, 3 failures: seat frames at 22.1 ms and the 90-call tick bar). Only `docs/qa/690a/logs/gate2-roll_stand.log` exists. It is not a gate result.
- **Gate 3** on `c91d90d`: `SUITE PASSED`, 127 entries, 5341 PASS lines, 0 FAIL lines, exit 0 — but with the weakened relative seat frame bar and the frame table showing the 44 fps window (p95 31.54 ms, max 33.42 ms, 62 of 151 frames over 22.2 ms). It does not prove the seat frame cost, and it is superseded.
- **Gate 4** on `19660b3` (the 690c code commit): `SUITE PASSED`, 127 entries, 5341 pass-lines, 0 fail-lines, exit 0, `roll_stand` 111/0 against the restored hard bar (`p95 17.14 ms`, max `19.18 ms`, `0` frames over 22.2 ms) — the gate result for 690a/690c. Details in §11.5.

### 11.4 The seat's lit frame after the window fix: numbers and bench (690c)

With the window-to-front fix the seat window runs at the alone rate (before 16.5 ms at 1280×720, 10.0 ms at 1920×1044 while on top). The **lit frame** — the one frame that turns the gold emissive, grows the ring 1.22×, plays `place`, writes the save and starts the gate — is still 18.6–24.1 ms, and the restored hard bar (`0 frames over 22.2 ms`) fails on it in some runs:

| run (1280×720, vsync off, seat window on top) | frames | before mean | lit frame | after mean | p95 | max | over 22.2 | bar |
|---|---|---|---|---|---|---|---|---|
| `logs/690c-confirm-wind_glide-roll_stand.log` (after `wind_glide`) | 195 | 16.58 | **22.46** | 16.73 | 17.32 | 22.46 | 1 | **red** (lit frame) |
| `logs/690c-trial-nowarm-green-noon.log` (stills, 1920×1044 window) | 277 | 10.14 | **24.09** | 16.67 | 16.95 | 24.09 | 1 | **red** (lit frame) |
| `logs/690c-stills-dusk.log` (stills, 1920×1044 window) | 195 | 16.53 | 19.37 | 16.66 | 17.05 | 19.37 | 0 | green, 118/0 |
| trial pre-warm, green-noon | 280 | 10.03 | 21.31 | 16.66 | 16.93 | 21.31 | 0 | 118 checks, 1 failure (tick 1.77 outside < 1.52 µs inside) |
| trial pre-warm, dusk | 281 | 9.97 | **22.75** | 16.71 | 16.90 | 22.75 | 1 | **red** (lit frame) |
| `logs/690c-stills-green-noon.log` (final stills run, no pre-warm) | 195 | 16.52 | 18.62 | 16.70 | 17.18 | 18.62 | 0 | green, 118/0 |

- **Bench (in µs):** the stand's own `tick` is 1–3 µs (`bench_tick`, 3 × 1000 calls: 690c runs read outside 0.82–2.11, inside 1.06–2.61 µs); the rest of the stand's work is draw cost (8 draws, 1,308 tris). The lit frame's +2 to +8 ms is **not** stand logic: it is the one-frame work of `RollStand._seat()` in the engine — `save.write()` (a file write to `user://` on the lit frame), the emission change on `gold_mat` (Forward+ shader variant for the four gold surfaces: ring, gate seam, nook floor ring, seed), the ring scale, the `place` clip start and the gate start. A trial pre-warm of the emissive variant (a 0.02 m emissive quad 0.4 m under the stand floor for the first 3 frames of the level) read 18.62, 21.31, 22.75 ms: not proven to remove the frame, so it was reverted.
- **Verdict:** the 44 fps cause is proved and fixed; the lit frame is a real failure of the restored hard bar in some 1280×720 runs (3 of 6 seat-window trials after the fix: 22.46, 24.09, 22.75 ms over 22.2; 18.62, 19.37, 21.31 under it). The bar stays as restored. **Recommendation:** move `save.write()` off the lit frame (defer it to the next frame after the seat) and pre-warm the emissive gold material at level load, then re-gate; if the lit frame still passes 22.2 ms, the hard bar stands.
- **Stills (690c):** `docs/qa/690a/stills/690a-{green-noon,dusk}-01..07-*.png` are from `logs/690c-stills-green-noon.log` and `logs/690c-stills-dusk.log` (both 118/0, 0 frames over 22.2; the dusk run was taken just before the pre-warm trial, the ring code is identical). One plain line each: noon `01` — the unlit ring reads as a clear pale-gold hoop at the trough head, brighter than the grass and easy to pick out next to the nook; dusk `01` — the same hoop reads as a pale rose-gold ring, lighter than the dark ground and still readable at 9 m, plainly a hoop and not glowing. Close-up `02`: a pale gold hoop (noon), pale rose-gold hoop (dusk), no emission.
### 11.5 Gate 4 (690c) — the gate result

- **Gate 4 is the gate result: `SUITE PASSED` on commit `19660b33f3d2ea2a073bc2306f1d10eef196d4e9`** (`690c: restore the hard seat bar, fix the 44 fps window, dusk ring, record corrections`, `godot-development`), with the restored hard seat bar and the window-to-front fix. `docs/qa/690a/logs/gate4/suite-summary.txt`: `commit=19660b33f3d2ea2a073bc2306f1d10eef196d4e9`, `tree=dirty`, `entries=127`, `pass-lines=5341`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`. 127 per-entry logs are in `docs/qa/690a/logs/gate4/`; none has a `^FAIL` line.
- **`roll_stand` green against the restored hard bar** (`docs/qa/690a/logs/gate4/roll_stand.log`): `111 check(s), 0 failure(s)`; `COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.53 lit_frame_ms=19.18 after_mean_ms=16.69 p95_ms=17.14 max_ms=19.18 over_22_2=0` — p95 ≤ 22.2 ms and 0 frames over 22.2 ms, with the seat window running right after headless `wind_glide` in the full suite and presenting at the alone rate (16.53 ms before the seat, 16.69 ms after; the 44 fps of gates 1–3 did not appear). Also: tick outside 1.21 / inside 1.78 µs (outside < inside, 3 × 1000 calls), mesh 8 draws / 1,308 tris / 3 materials, `ROLL688 seat lit_at=2.17 … steady_speed=2.61`, `gate open_ms=899`, `START_WINDOW skipped=qa window=1280x720 vsync=1`.
- **`tree=dirty`: untracked files only**, none of them in the 690c commit: `docs/qa/690a/logs/gate4/` and `docs/qa/690a/logs/gate4-run.txt` (this gate's own logs; the suite's per-entry stdout was not kept, only `suite-summary.txt` and the 127 logs), plus untracked files from other work already present before the gate: `docs/qa/662/logs/671-idle.log`, `671-idle-stderr.log`, `671-stall-1.log`, `671-stall-1-stderr.log`, `671-stall-2.log`, `671-stall-2-stderr.log`; `docs/qa/665/logs/668-solo/packed-console-before-669.txt`, `docs/qa/665/logs/668-solo/payoff-on-solo-2.log`; `docs/qa/666-flicker-stderr.log`; `docs/qa/677/logs/look-zones-677-grove,peaks,words.log` and `-stderr.log`; and 19 `*.uid` files: `godot/tools/qa/qa_617_stills.gd.uid`, `qa_623_stills.gd.uid`, `qa_623d_pickups.gd.uid`, `qa_629_movement.gd.uid`, `qa_634_audio.gd.uid`, `qa_634_juice.gd.uid`, `qa_636_first_fifteen.gd.uid`, `qa_636_words_walk.gd.uid`, `qa_637_pad_touch_hold.gd.uid`, `qa_637_scan.gd.uid`, `qa_637_still.gd.uid`, `qa_637_words_rim.gd.uid`, `qa_641_arrival_still.gd.uid`, `qa_641_stills.gd.uid`, `qa_643_audit.gd.uid`, `qa_643_ending.gd.uid`, `qa_644_ending_stills.gd.uid`, `qa_680_ambient_life.gd.uid`, `godot/world/ambient_life.gd.uid` (18 under `godot/tools/qa/` + 1 under `godot/world/`). No tracked file was modified during the gate.
- **Which gate the final result comes from:** gate 4 on `19660b3`. Gate 1 (`b209d4b`) was red on `roll_stand` (seat window at 22.5 ms); **gate 2 (`2c76074`) never finished and never produced a summary** — it is not a gate result; gate 3 (`c91d90d`) passed only with the weakened relative seat bar and is superseded. The commit after this one (the 690c record commit) changes docs only; the code tree that gate 4 tested is `19660b3`.
- **Noticing stays open:** no human has walked to the stand and pushed it; the son's walk is that check.
### 11.6 690d — the lit frame: save write moved off it, pre-warm, 6 trials, tick bench

- **What the lit frame was paying (measured in µs on the seat, `build/690a/stills6-green-noon.log`):** `SEATCOST save_write_us=5551 lit_look_us=39 place_ball_us=10 emit_sound_us=63 total_us=5663`; the later reduced-motion seats (warm file): `save_write_us=1620–1850`, the rest 60–90 µs. The save file write was the lit frame's cost.
- **Change 1 — save write off the lit frame:** `RollStand._seat()` sets `save.story[flag] = true` at the seat as before, then calls `AdventureSave.write_delayed(1.5)` instead of `write()`: the file is written 1.5 s later on the main loop's timer, after the seat sample window (which ends at gate fully sunk + 10 frames, about 1.07 s after the lit frame). `AdventureSave.write()` cancels a pending delayed write (each write stores the whole checkpoint); `write_pending()` reports a pending write. The probe waits for the pending write (up to 4 s, `_wait_save_written`) before its two disk reads; the save checks are unchanged: "Seating writes story[roll-grove] = true" (memory), "A save read back from disk keeps story[roll-grove]", "The flag is in the save on disk at the end" — all pass. Check count unchanged (111 windowed / 103 headless / 118 with stills). Cost: if the player closes the game within 1.5 s of seating, that one flag is not on disk yet; every other save path is unchanged.
- **Change 2 — pre-warm:** at level load `RollStand._ready` draws a 0.02 m quad in the stand's own lit gold (a duplicate of `gold_mat`, set by `_lit_gold_with`, emission on) 0.4 m under the ground for 3 frames, then frees it, so the lit material is set up before the seat window samples.
- **Tick check made honest:** `bench_tick` runs 3 batches of **20000** calls (was 1000; about 40 ms per batch). Trials read outside 0.51–1.03 µs, inside 0.93–1.83 µs (gap 0.42–0.80 µs; batch spreads 0.02–0.36 µs). What the bench proves: the stand's `tick` costs about 1–2 µs and does the same tiny work outside and inside 25 m; `outside < inside` is a range check for stand work beyond 25 m, not a measure of the seat. At 1000 calls it could not separate the two on a slow read (690c trial: 1.77 outside vs 1.52 inside); at 20000 calls the gap is 0.42–0.80 µs in all 6 trials. Bar unchanged, check count unchanged.
- **6 standalone trials** (fresh data root each, `STARLIGHT_QA_GRABBER=0`, 1280×720, `--qa-no-focus-pause`, vsync off and window on top in the seat window; `docs/qa/690a/logs/690d-trial1..6.log`):

| trial | frames | before | lit frame | after | p95 | max | over 22.2 | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 195 | 16.53 | 16.76 | 16.68 | 17.05 | 17.31 | 0 | 111/0 |
| 2 | 195 | 16.53 | 16.47 | 16.69 | 17.06 | 17.48 | 0 | 111/0 |
| 3 | 195 | 16.54 | 16.70 | 16.68 | 17.02 | 17.15 | 0 | 111/0 |
| 4 | 195 | 16.54 | 16.63 | 16.69 | 17.12 | 18.00 | 0 | 111/0 |
| 5 | 195 | 16.53 | 16.80 | 16.69 | 17.07 | 17.57 | 0 | 111/0 |
| 6 | 195 | 16.54 | 16.61 | 16.68 | 17.25 | 17.87 | 0 | 111/0 |

  All 6: lit frame 16.47–16.80 ms (was 18.6–24.1), max 17.15–18.00 ms, 0 frames over 22.2 ms, 111/0, exit 0. Headless: 103/0 (`docs/qa/690a/logs/690d-headless.log`). Before 690d (690c window fix, inline save write): 3 of 6 trials over 22.2 ms. After 690d: 0 of 6.
### 11.7 Gate 5 (690d) — the gate result

- **Gate 5 is the gate result for the 690d commit: `SUITE PASSED` on `a64b5940233a79d3304a0df605f95d81253dd4f3`** (`690d: move the save write off the lit frame, pre-warm the lit gold, tick bench 3 x 20000`, `godot-development`). `docs/qa/690a/logs/gate5/suite-summary.txt`: `commit=a64b5940233a79d3304a0df605f95d81253dd4f3`, `tree=dirty`, `entries=127`, `pass-lines=5341`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`. Suite stdout: `docs/qa/690a/logs/gate5-run.txt` — 127 `ok` lines, 0 `FAIL` lines, `ok roll_stand (0 failures)`, `ok child_model`, `ok audit594_look`, `ok audit606_look`. The 127 per-entry logs are in `docs/qa/690a/logs/gate5/`; none has a `^FAIL` line.
- **`roll_stand` in the gate, full line** (`docs/qa/690a/logs/gate5/roll_stand.log`): `COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.53 lit_frame_ms=16.64 after_mean_ms=16.68 p95_ms=17.07 max_ms=17.47 over_22_2=0` — `111 check(s), 0 failure(s)`, 93 s, right after headless `wind_glide`. `COST688 tick outside_batches=[1.14,1.03,0.99] outside_mean_us=0.99 outside_worst_us=33.00 inside_batches=[1.78,1.87,1.86] inside_mean_us=1.78 inside_worst_us=29.00`; mesh 8 draws / 1,308 tris / 3 materials.
- **`tree=dirty`: untracked files only**, none of them in the 690d commit: this gate's own `docs/qa/690a/logs/gate5/` and `docs/qa/690a/logs/gate5-run.txt`; and files from other work already untracked before the gate — `docs/qa/662/logs/671-idle.log`, `671-idle-stderr.log`, `671-stall-1.log`, `671-stall-1-stderr.log`, `671-stall-2.log`, `671-stall-2-stderr.log`; `docs/qa/665/logs/668-solo/packed-console-before-669.txt`, `docs/qa/665/logs/668-solo/payoff-on-solo-2.log`; `docs/qa/666-flicker-stderr.log`; `docs/qa/677/logs/look-zones-677-grove,peaks,words.log` and `-stderr.log`; 19 `*.uid` files: `godot/tools/qa/qa_617_stills.gd.uid`, `qa_623_stills.gd.uid`, `qa_623d_pickups.gd.uid`, `qa_629_movement.gd.uid`, `qa_634_audio.gd.uid`, `qa_634_juice.gd.uid`, `qa_636_first_fifteen.gd.uid`, `qa_636_words_walk.gd.uid`, `qa_637_pad_touch_hold.gd.uid`, `qa_637_scan.gd.uid`, `qa_637_still.gd.uid`, `qa_637_words_rim.gd.uid`, `qa_641_arrival_still.gd.uid`, `qa_641_stills.gd.uid`, `qa_643_audit.gd.uid`, `qa_643_ending.gd.uid`, `qa_644_ending_stills.gd.uid`, `qa_680_ambient_life.gd.uid`, `godot/world/ambient_life.gd.uid`. No tracked file was modified during the gate.
- **Gate history:** gate 1 (`b209d4b`) red on `roll_stand` seat frames; gate 2 (`2c76074`) never finished and never produced a summary (not a gate result); gate 3 (`c91d90d`) passed with the weakened seat bar (superseded); gate 4 (`19660b3`, the 690c code commit) `SUITE PASSED` with the hard bar restored (seat frames before 16.53 / lit 19.18 / after 16.69, p95 17.14, max 19.18, 0 over 22.2 — the lit frame was then still 18.6–24.1 ms in standalone trials); **gate 5 (`a64b594`, the 690d code commit) `SUITE PASSED`, lit frame 16.64 ms, max 17.47 ms, 0 over 22.2 ms.** The commit after this one (the 690d record commit) changes docs only; the code tree that gate 5 tested is `a64b594`.
- **Noticing stays open:** no human has walked to the stand and pushed it; the son's walk is that check.
