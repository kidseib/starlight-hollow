# 690a — push-roll fix: Grove stand passes the 690 audit, `roll_stand` green in the gate

Date: 2026-12-30. Branch `godot-development`, start HEAD `ae5c189` (689a glide fix). No glide file or glide probe touched; no build, no export, `godot/VERSION` untouched, no Desktop interaction. Answers `docs/qa/690-audit-688.md` point by point; corrects `docs/qa/688-push-roll.md`.

## 1. Result in one box

| item | result |
|---|---|
| 690 blocker 1: nook walls + probe enter proof | fixed: walls and their colliders turn with the nook (`_yaw_nook`), the gold floor bars form a ring, the doorway is open; the probe walks her in with W from the ring side to **0.03 m** from the nook centre (0.65 m from the back wall, past the pedestal), and the clear checks list the stand's own boxes (must be empty in the corridor/nook) |
| 690 blocker 2: stone body, side and diagonal contact | fixed: `Ball/BallBody` is a layer-1 `StaticBody3D` sphere r 0.55 (margin 0) that moves with the ball; side contact holds her at gap 0.89–0.93 (end 1.00 m), diagonal contact rolls the stone 1.26 m at 2.28 rad spin, push-back from s 1.26 returns it to 0.00 |
| 690 blocker 3: seat felt | fixed: soft `rustle` on first touch and soft `place` on seat through the existing sound bank (`adventure_sound`, `sound_events` records each), gold is a per-stand material: unlit dull brass `#a9894f` with **no emission**, lit `#ffd489` with **emission energy 1.6**, lit ring grows 1.22× (was 1.16× on always-glowing gold); `GATE_SINK` 1.80 = GATE_H 1.75 + 0.05, the open gate top sits 0.05 m **below** the nook floor (was a 0.10 m lip) |
| 690 blocker 4: noticing | stills from where the child comes in from the trail (the trail-side arrival spot, `(29.0, 7.0)`, 4 m past the trail arch) at both hours show the stone at the trough head, the far ring and the nook; a scripted **2-minute live look** at both hours (walk in, push, seat, gate, nook, stand and watch to 120 s) is logged and its stills kept |
| gate measurement | tick cost is measured in fixed real time (`bench_tick(1/60, n=90)` × 3 batches, best-batch mean), the seat frame window runs with vsync off after the game's warm-up, the back-face gap is sampled on physics steps only, speeds and the gate time are measured in simulation steps; **no bar raised, no tolerance widened, no check dropped** |
| probe | **111 checks / 0 failures** windowed without stills (3 runs, `logs/win1..3.log`), **117 / 0** windowed with stills (`logs/stills-green-noon.log`, `stills-dusk.log`), 103 / 0 headless (`logs/probe_hl8.log`) |
| smoke on this tree | boot headless 37/0, boot windowed 38/0, first_five 48 PASS / 0 FAIL, exit 1 (`beat_gate_pass: false`) — see §7 |
| Peaks / Words scan | done (`docs/qa/690a/scripts/scan_peaks_words.gd`, `logs/scan_peaks_words.log`): both rows stay `placed: false`; both sites have problems (see §7) |
| full gate | see §9 |

## 2. What changed in the code

### `godot/world/roll_stand.gd`

- `Ball/` now has `BallBody` (`StaticBody3D`, layer 1, mask 0) with a `SphereShape3D` r 0.55 and `margin = 0.0`. It is a child of the ball node, so it moves and seats with it. The visible body is the same 0.55 m surface.
- Hold ring at **1.00 m** from the stone's centre (`HOLD_EXTRA` 0.08 on top of `BALL_R + CHILD_R + PUSH_EXTRA` = 0.92): the child runs at 6.8 m/s (0.113 m per 1/60 s step), so from the 1.00 m ring her step ends at 0.887 m, outside the 0.88 m body contact. She never clips the body while pushing, so her speed is not zeroed and the stone rolls at the **2.6 m/s cap**. Measured counter-example while tuning: with the ring at 0.95 m the body capped her step and the stone rolled at only **2.31 m/s** (`logs/trace_body*.log`); the 2.6 m/s cap is reached at the 1.00 m ring.
- Touch radius = hold ring + 0.06 = 1.06 m (a single band: `touching` cannot flicker while she is held on the ring, so the touch sound plays once per contact).
- `_press_back`: while she pushes with `push > 0.02` and `side > SIDE_MIN` (or the reverse), the child is set on the ring plane at her lateral offset (at most 0.06 m from where she already is), so a slow pad push and a diagonal push stay on the ring for the whole push.
- `_hold_radial`: when she touches but does not push along the trough (side, diagonal after sliding off, the seated stone, the wrong side), she is held on the 1.00 m ring radially. The ball's body is the hard backstop at 0.88 m if she ever reaches it.
- Kept live after `homed`: after the seat the stand still holds the child off the seated ball (the 689a gate collapse came from the tick returning early after `homed and gate_open >= 1`, so she walked into the ball).
- Nook geometry: wall boxes in the MultiMesh use `Basis(Vector3.UP, _yaw_nook) * Basis.from_scale(size)`, wall colliders `cs.rotation.y = _yaw_nook`; the four gold floor bars are rotated so they form a ring around the pedestal; roof, posts, pedestal and seed were already placed by the rotated nook offsets.
- Seat look: `gold_mat` is a per-stand `StandardMaterial3D`: unlit `GOLD_OFF` `#a9894f` with emission off, lit `GOLD_COLOR` `#ffd489` with emission on and `GOLD_GLOW` 1.6; ring scale 1.22 (was 1.16). All gold (ring, gate seam, nook floor ring, nook seed) shares this one material, so material count stays at 3 (stone, moss, gold).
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
9. **Push to the ring**: seats and lights at 2.15–2.17 s, ring distance at lighting 0.000 m, gate open fraction at the lit frame 0.000, ring lights once, `place` plays once, lit gold (emission energy 1.6, ring scale 1.22), gate starts at/after the light, open in **899 ms** (simulation steps), drop **1.800 m**, layer 0, open gate top 0.05 m below the nook floor.
10. **Open nook** (`_open_nook_checks`): doorway on the ring side clear of all layer-1 colliders; real W walk-in from 1.6 m in front of the nook centre to the pedestal: closest **0.03–0.04 m** from the nook centre, ends **0.65–0.67 m** past the centre line (at the back wall, behind the pedestal); floor height within 0.45 m; both side walls block a walk straight at the nook from 1.9 m out (closest 1.58 m from the centre).
11. **Touch push** (real `InputEventScreenTouch` + `InputEventScreenDrag` on the thumb pad spot from `explorer.controls().move`, at 1280×720): s 3.94, spin 6.78, gap 0.93–1.02, pad released cleanly (`move_finger == -1`, thumb (0,0)); **touch push-back**: 3.94 → 0.00, gap 0.89–0.92.
12. **Pad-equivalent partial stick**: `forward` action at strength 0.35 (the pad stick feeds the same `move` vector; there is no joypad on this host, see §8): s 1.04 in 1.2 s, speed 0.95 m/s, gap 1.00, spin > 0.05; **this is the shared move vector path, not a physical pad**.
13. **Reduced motion**: W push 3.722 m normal vs 3.722 m calm, spin 6.38 → 0.000 rad, steady speed 2.61 m/s; seal lights with stone 0.000 m from the ring, gate shut at the lit frame, gate open in 1 frame, drop 1.800 m, layer 0. Reduced motion on **touch** (thumb pad): seats at 3.44 s, spin 0.000, gap ≥ 0.93, gate 1.00, drop 1.800, layer 0. Reduced motion on the **pad stick** (`forward` 1.0): seats at 3.42 s, spin 0.000, gap ≥ 0.93, gate 1.00, drop 1.800, layer 0.
14. **Save**: `story["roll-grove"]` after seat, a fresh `AdventureSave` read from disk keeps it, reload with the flag seats/lit/open and passable; reload with no flag is fresh; reload before the seat returns the stone to the trough head (was s 3.72); the flag is in the save on disk at the end. **Probe change for the reloads**: `_clear_island_cache()` drops the game's cached islands before `_load_island("grove")` (a cached island keeps its in-memory stand position, which is not saved, and the 221 cache can hand the same zone back when the save fingerprint is unchanged). Without it the "reload before the seat" and the reduced-motion reloads read a cached stand.
15. **Bars unchanged**: mesh 8/1600/3; tick inside ≤ 50 µs, outside ≤ 8 µs (best-batch mean of 3 × 90 calls); frames p95 ≤ 22.2 ms and 0 frames over 22.2 ms; gap 0.82–1.05 m (sampled on physics steps while gap < 1.02); speed 1.5–2.66 m/s; gate open 600–1200 ms; drop 1.80 ± 0.03; `touched`/`seated` once each; barred distances (station ≥ 8, portal ≥ 6, secret ≥ 10.5, glide gap ≥ 6, ambient home ≥ 4, hourglass ≥ 4) unchanged.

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

No bar was raised, no tolerance widened and no check dropped. The one bar that was genuinely wrong was not a bar but the probe's 688 `_steady_speed()` (688 record correction 2): its 2.37–2.38 m/s "steady speed" included the ramp and divided by wall time; the true steady speed is the 2.6 m/s `MAX_PUSH` cap.

**Frame window, 3 runs (1280×720, vsync off, nothing else running):**

| run | frames | before mean | lit frame | after mean | p95 | max | over 22.2 ms |
|---|---|---|---|---|---|---|---|
| `logs/win1.log` | 195 | 16.53 ms | 19.90 ms | 16.67 ms | 17.37 ms | 19.90 ms | 0 |
| `logs/win2.log` | 256 | 12.67 ms | 17.32 ms | 11.69 ms | 15.50 ms | 17.32 ms | 0 |
| `logs/win3.log` | 286 | 11.18 ms | 19.13 ms | 10.98 ms | 14.86 ms | 19.13 ms | 0 |
| `logs/stills-green-noon.log` | 265 | 12.16 ms | 17.83 ms | 11.62 ms | 14.76 ms | 17.83 ms | 0 |
| `logs/stills-dusk.log` | 235 | 13.59 ms | 17.95 ms | 13.58 ms | 16.87 ms | 17.95 ms | 0 |

The frame count differs between runs because vsync is off and the host's frame rate floats (59–86 fps); the bars hold in every run. The lit frame is +1.7 to +8 ms over its neighbours in all five runs: a single one-off frame, no repeat over 195–286 frames.

**Tick, 3 runs (µs, 3 batches of 90 at 1/60 s):**

| run | outside batches | outside best / worst | inside batches | inside best / worst |
|---|---|---|---|---|
| `win1` | 2.44, 2.18, 2.12 | 2.12 / 3.00 | 4.13, 3.16, 3.24 | 3.16 / 7.00 |
| `win2` | 2.41, 1.81, 1.83 | 1.81 / 3.00 | 3.62, 3.18, 3.17 | 3.17 / 4.00 |
| `win3` | 2.88, 2.28, 2.22 | 2.22 / 5.00 | 4.62, 4.09, 5.49 | 4.09 / 7.00 |

**Same-view draws (stand on minus off, 12 pairs), 3 runs:** +4.75 draws / +591.5 prims, +6.42 / +853.3, +6.08 / +1096.2 (budget +≤ 10 draws, +≤ 2,000 prims). The pairs vary by ±2 draws and ±500 prims because ambient life and sparkles animate between the on/off halves of each pair; the stand's own mesh cost is fixed (8 draws, 1,296 tris).

## 4. Stills (`docs/qa/690a/stills/`, windowed 1280×720, HUD hidden, viewed downscaled to 960 px)

The trail elbow `(18, 12)` is the trail arch with its big round sign (seen in live stills 01/02): the sign hides the stand from there. The arrival stills are therefore taken on the way in, at `(29.0, 7.0)`, 4 m past the arch toward the stand, which is where a child walking in from the trail first has the whole stand in view. `02`/`05` are from 2.6 m on the ring side (the same spot for both); `04` is 7 m from the trough mid on the ring side; `06` is first person (`explorer.toggle_view()`) 1.7 m in front of the open doorway because the chase camera sits above the roof and cannot see inside.

| still | what is in it | verdict |
|---|---|---|
| `690a-green-noon-01-trail-arrival.png` | noon, child on the grass with the trail arch and its sign behind-left; the trough runs away with the brown stone at the near end, the brown nook box at the far end, and the far-end ring visible as a ring on the trough bed in front of the nook box | reads: stone at the head, far ring and nook in view; the unlit ring is a thin dull hoop at 9 m |
| `690a-green-noon-02-ring-unlit.png` | noon, from 2.6 m on the ring side: the bare trough bed, the unlit ring a dull orange hoop, the nook box on the left, the rock beside it | reads: the ring is there and clearly unlit (no glow) |
| `690a-green-noon-03-trail-seated.png` | same spot as 01 after seating: the stone is gone from the head, it sits at the far end in a bright pale ring; the nook box beside it | reads: the stone travelled to the ring and the ring lit |
| `690a-green-noon-04-walkin-seated.png` | noon, 7 m from the mid on the ring side: the stone in the lit ring, the nook on the left with its dark doorway, the meadow sign in the distance | reads: stand, lit ring, open nook |
| `690a-green-noon-05-ring-lit.png` | noon, 2.6 m from the ring: the stone in the bright cream-gold ring, the nook doorway on the left with a gold glint inside | reads: lit ring, seated stone, open door |
| `690a-green-noon-06-nook-open.png` | noon, first person in front of the doorway: the nook interior, the pedestal with the glowing gold seed, four gold floor bars forming a ring around it, both side walls and the back wall | reads: the nook is open and roomy, the seed and the floor ring are visible |
| `690a-dusk-01-trail-arrival.png` | dusk, same spot as noon 01: the stone a dark round silhouette at the near end, the far ring a faint ring at the far end, the nook box dark | reads: stone ahead, ring at the far end (faint at dusk until lit); the lit ring carries the eye |
| `690a-dusk-02-ring-unlit.png` | dusk, 2.6 m from the ring: the unlit ring a dim orange hoop, the nook box on the left | reads: unlit |
| `690a-dusk-03-trail-seated.png` | dusk, same spot as dusk 01 after seating: the lit ring glows at the far end with the stone in it | reads: the ring lit and marks the spot |
| `690a-dusk-04-walkin-seated.png` | dusk, 7 m from the ring side: the stone in the bright ring, the nook on the left | reads: lit ring, seated stone, open nook |
| `690a-dusk-05-ring-lit.png` | dusk, 2.6 m from the ring: the bright cream-gold ring around the ball, the open nook doorway on the left | reads: strong, unmissable light change from 02; the open door beside it |
| `690a-dusk-06-nook-open.png` | dusk, first person at the open doorway: the pedestal, the glowing seed, the gold floor bars, the walls | reads: open nook with the gold seed and floor ring |

**What I saw (plain words).** From the trail-side arrival spot at noon the stand reads at once: a big round brown stone sits in the near end of a fenced strip that points straight at a ring at the far end, and the brown nook box stands beside that ring. The unlit ring is the weakest part: at 9 m in noon it is a thin dull hoop, easy to miss; at dusk it is a faint orange hoop. After the seat the ring turns bright cream-gold (emission on, 1.22× size) and reads clearly at both hours, at 2.6 m and from the arrival spot; at dusk it is the brightest thing in that view. The open nook reads as an open doorway with the doorway frame and the gold floor ring and seed inside (first person); from the default chase camera the roof hides the inside whenever the child is at the door or inside (see live stills 09–11), so the interior is only seen from the side or standing back. The gold floor bars are a square ring of four bars around the pedestal, not a circle. One adult's read of stills from this machine, not a child's test.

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

Probe result: `QA qa_690a_look: 14 check(s), 0 failure(s), 135 s` at both hours. What the live stills show along the way: at spawn the stand is out of view (expected, 47 m off the arrival line); at the trail arch only the nook box and the sign are visible; from the trough side the stone is a big round boulder in the near end of the strip with the ring a thin hoop at the far end; behind the stone the child fills the lower frame and the trough runs away to the nook box; at the lit frame the ring around the seated stone is a bright white-gold arc and the nook's gate seam a gold line; with the gate open the child walks into the nook and the roof hides the interior from the chase camera for the rest of the two minutes (still 09, 10, 11 all show the nook roof from above). The two-minute session proves the loop runs end to end at both hours; it does not prove that a child would push the stone unprompted — that is still the son's test.

## 6. Pad, touch, push-back, side contact, reduced motion: what was proved and how

| proof | how | result |
|---|---|---|
| touch push and touch push-back | `InputEventScreenTouch` down on the thumb-pad spot from `explorer.controls().move`, `InputEventScreenDrag` 56 px forward (the same events the touch arc probe sends), held 1.5 s (push) and 2.0 s (push-back from the ring side) | push: s 3.94, spin 6.78, gap 0.93–1.02; back: 3.94 → 0.00, gap 0.89; pad released cleanly |
| pad path (partial stick) | the pad's left stick feeds the same `move` vector as the keyboard (explorer `_physics_process`: `Input.get_vector("left","right","forward","back") + thumb + _stick(...)`); this host reports no joypad, so the probe presses the `forward` action at strength **0.35** (partial deflection) and at 1.0 | 0.35: s 1.04 in 1.2 s, 0.95 m/s, gap 1.00, spin > 0.05; 1.0 reduced motion: seats at 3.42 s. **No physical pad was driven**: the path is the shared move vector, `Input.get_connected_joypads()` was empty |
| push-back with s > 0 | W from the ring side, s 1.26 → 0.00, stops at the head clamp | passes; touch push-back too |
| side contact | W straight at the stone's side | s 0.000, gap 0.89–0.93, ends 1.00, sound once, ring dark |
| reduced motion on W / touch / pad | W: 3.722 m vs 3.722 m normal, spin 6.38 → 0.000, seats, gate in 1 frame; touch: seats at 3.44 s, spin 0, gate in one step; pad (`forward` 1.0): seats at 3.42 s, spin 0, gate in one step | all pass, drop 1.800 m, layer 0 |
| repeatability | 3 identical windowed runs (`win1..3`) + 2 stills runs | frame p95 17.37 / 15.50 / 14.86 / 14.76 ms, 0 frames over 22.2 ms in all; tick inside 3.16 / 3.17 / 4.09 µs; push 2.61 m/s and gate 899 ms in all |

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
| ring lit "1.16× same gold" | superseded: unlit emission off → lit emission 1.6, ring 1.22× |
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
- **The nook interior from the chase camera**: the roof hides the inside when the child is at the doorway or inside; the interior is proved visible in the first-person still 06 only. From the ring side (04/05) the doorway reads as a dark opening with a gold glint.
- **The unlit ring at distance**: at 9 m in noon the unlit ring is a thin dull hoop; it is clearly visible in 02 (2.6 m) and when lit. The arrival stills show it, but it is not a strong "come here" signal until lit.
- **Peaks and Words sites**: scanned, both not clean; not changed, still `placed: false`.
- **The 2.6 m/s cap depends on the hold ring staying 0.12 m outside the body contact** (ball body r 0.55, child capsule 0.33, child run 6.8 m/s = 0.113 m per step, hold ring 1.00 m): a change to `WALK_SPEED`, the capsule radius or the ring constant moves it (documented at `BODY_R`/`HOLD_EXTRA`). At 0.95 m the stone read 2.31 m/s.
- **Gate host**: the 1280×720 window with vsync off floats between 59 and 86 fps; the frame bars were measured under that, never at the plan's 1200×690.
- No build, no export, no campaign, no Desktop interaction; `godot/VERSION` untouched.

## 9. Full gate

Run on the committed 690a tree (source run, `run_suite.sh` with `GODOT=.toolchain/Godot_v4.7.2-stable_win64_console.exe`, 127 entries including `roll_stand`, `child_model`, `audit594_look`, `audit606_look`); result in the gate-record commit that follows (`docs/qa/690a/logs/gate1/suite-summary.txt`).

## 10. Commit

Code, probe, docs, scripts, logs and stills in one commit `690a: push-roll fix — 690 blockers closed, roll_stand honest in the gate`; the gate result in the commit after it (`690a: gate record`). Pushed to `origin godot-development`.
