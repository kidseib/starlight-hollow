# 689a — Wind Glide fix after Max's 689 audit of 686

Date: 2026-12-30. Branch `godot-development`, code commit `f6cef80` on top of `798d54e` (688, not
touched). No build, no export, `godot/VERSION` untouched. Audit read: `docs/qa/689-audit-686.md`
(`1a1ad2e`). Record corrected: `docs/qa/686-wind-glide.md` (all 14 points in audit §4).

## 1. What changed, in the audit's order

1. **Climb rebuilt and climbed.** `godot/world/glide_gap.gd`: four steps at 0.8 / 1.6 / 2.4 / 3.2 m
   (`STEP_RISE 0.8`, `STEPS 4`) on 7.0 m deep touching treads (`STEP_D 7.0`, `STEP_GAP 0.0`,
   `STEP_W 2.4`), on the ledge's north side (`CHAIN_OFFSET 1.6`: lane world x -17.6..-15.2, world z
   -8.6..+19.4), then the 4.0 m ledge. The gap is still 10.0 m (a plain jump lands 8.96 m, short).
   The ledge was made deeper from the take-off edge back (`TAKE_EDGE_Z -1.3`, `TAKE_D 4.2`, was
   2.6) and shifted east so the lane clears the Grove lesson-stone rings (scan:
   `docs/qa/689a/logs/scan_climb.log`): grove-b's stone at (-18.9, 21.95) is 1.3 m west of the lane
   edge, grove-cat's ring 1.6 m; a low moss kerb (0.3 x 0.4 m) on the ledge's south side stops a
   runner. `qa_glide.gd` now climbs from the ground with **real W + Space input** (5 jumps, the tap
   press is 2 frames, the held press is released at apex) for both a tap climb and a held climb
   before any glide test (`_climb_checks`, `CLIMB689` lines in `docs/qa/689a/logs/probe_g9.log`).
   Why these numbers: the measured arcs (`docs/qa/689a/logs/measure_jump.log`, script
   `docs/qa/689a/scripts/measure_jump.gd`): a 1-frame tap peaks at **1.06 m** and crosses +0.8 m at
   about 3.3 m; a held-to-apex jump peaks at **1.77 m** and crosses +0.8 m about 6.0–6.6 m from the
   press (an earlier 6.80 m/s arc gave 8.96 m to the ground); a full hold opens the leaf (~frame 32)
   and glides 6.25–10.0 m. So the press points are 1.6 m (tap) or 4.4 m (held; 3.4 m from the
   ground) back from each tread edge.
   Measured (final probe, both climbs 5/5 clean, she stays on the tread, no leaf opens):
   | jump | tread band c (m) | tap lands c / inside (m) | held lands c / inside (m) |
   |---|---|---|---|
   | 1 (ground) | 21.0..28.0 | 25.63 / 2.37 | 25.05 / 2.95 |
   | 2 | 14.0..21.0 | 19.05 / 1.95 | 18.47 / 2.53 |
   | 3 | 7.0..14.0 | 12.03 / 1.97 | 11.90 / 2.10 |
   | 4 | 0.0..7.0 | 5.00 / 2.00 | 5.21 / 1.79 |
   | 5 (ledge) | -2.8..0.0 | -2.03 / 0.77 | -1.81 / 0.99 |
2. **Lantern clear of the landing, post solid.** `LAMP_BACK 6.0` (was 4.2) and `LAMP_SIDE 1.35`
   (new: the post, frame, cage, bulb, glow and `ZapTarget` stand 1.35 m to the side of the landing
   line). Measured: the lantern is **1.35 m to the side** and **2.01 m behind** the 3.99 m landing
   (probe check `The lantern stands clear of the landing line`). The post is now `_solid_cyl(0.06,
   1.45, ..., 6)` with a cylinder collider (it was a plain mesh).
3. **Leaf reads in the glide.** `explorer.gd`: `GLIDE_LEAF_FORWARD -0.62`, `glide_leaf.position =
   Vector3(0, 0, GLIDE_LEAF_FORWARD)` (was under her feet); probe check `The leaf is carried 0.62 m
   ahead of her feet so it shows in the glide`. New stills `689a-*-02-glide.png`.
4. **Hands-full hint.** `explorer.gd`: new `signal glide_blocked_hint`, `GLIDE_BLOCKED_HINT_COOL 6.0`,
   emitted when a held jump falls with room but `glide_blocked` holds her; `meadow.gd` shows
   `Hands full — put it down to glide` (7 words). Measured (probe): `GLIDE689 carry_hint='Hands full
   — put it down to glide' glide_hinted=false glide_blocked=true`; the glide hint is not spent.
5. **Old sail wording.** `tools/qa/qa_429_hint_prompt.gd` (`SAIL_HINT := "Hold jump to glide on a
   leaf"`), `tools/qa/qa_386_flow.gd` (`_hint_ms("↑  Hold jump to glide on a leaf")`),
   `ui/loading_splash.gd` tip `Tip: hold jump to glide on a leaf.`
6. **686 record corrected** with audit §4 points 1–14 (numbers, leaf parts, plain sample times,
   total 1.94 s, limit 2.42 s, wind-column exception, strip/ground claim, probe direct state
   setting and names, non-repeat proof is `qa_237_glide`, 3 leaf meshes + motes node shown with
   reduced motion, white orb, hidden ledge in still 01, caption not in stills).

## 2. Measured numbers (final tree)

- Probe headless (`docs/qa/689a/logs/probe_g9.log`): **71 checks, 0 failures, 51 s, exit 0**.
- Probe windowed stills, D3D12 1200x690: green-noon **76 / 0, exit 0** (`logs/stills_noon.log`),
  dusk **76 / 0, exit 0** (`logs/stills_dusk.log`).
- Glide (`probe_g9.log`): plain jump lands 8.96 m past the edge, 1.40 s; glide lands **13.99 m**
  past the edge, 4.02 m above ground, **glide time 1.41 s, total 1.94 s, sink 1.35 m/s, carry
  7.80 m/s**; reduced motion 13.99 m, 1.40 s glide, 1.93 s total. The climb picks up no lesson
  stone (`GLIDE689` shows no carried item at gap start; the old overlap with the grove-cat ring
  produced `glide_blocked=true` and 15 glide failures before the lane was moved).
- Still runs took 62–65 s each; the still run takes 5 stills per hour (`00-climb`, `01-takeoff`,
  `02-glide`, `03-landed`, `04-reward`).

## 3. Stills (`docs/qa/689a/`, 1200x690, D3D12, third person, HUD on)

Viewed (green-noon): `00-climb` (chain of four moss-topped treads at the ledge's side, ledge and
wind lantern on the terrace above), `01-takeoff` (child on the ledge; the terrace with the lantern
post ahead across the gap), `02-glide` (mid-air descending to the terrace, motes behind her; the pale leaf pad shows ahead/left
of her body in a 2x crop), `03-landed` at both hours (child on the terrace; the lantern post and its
white bulb now stand clear to her right, 1.35 m off the landing line and 2.01 m behind her, not on
her hat). `04-reward` was seen in the run before the lantern side move (still 04 stands facing the
lantern; the probe checks the real E zap lights it). Dusk: `02-glide` and `03-landed` viewed.

## 4. What is not proven

- No human hand, thumb or pad; all input is injected events.
- The new climb checks were **not** run against the old 686 chain as a red run (the old chain has
  none of the `climb_*` helpers; the probe needs the new file). The red run in `docs/qa/686/` is
  the 686 one (18 checks / 2 failures).
- The leaf visibility is judged from one 1200x690 screen and a cropped still; the pad is pale
  against green grass and small in frame.
- Only green-noon and dusk; other hours, sizes and frame cost were not checked.
- The climb lane clearance from the rings is from a collider scan (`scan_climb.log`) and the probe
  path; a child hugging the west edge of the treads (world x -17.6) passes 1.3 m from grove-b's
  stone and 1.6 m from the grove-cat ring, not walked by a human.
- **The full gate is not green yet**: `roll_stand` (piece 688's probe) is red inside the gate
  on this host; see §5. The 689a entries are green inside the gates: `wind_glide` 71/0 (gate 1, 2,
  4, 5), `glide` 53/0 (gate 1, 2, 4, 5), `hint_prompt` 19/0 (gate 1, 2), `child_model` 34/0 (gate 2).

## 5. The full gate: five runs, four reds, what each was

The suite is `bash godot/tools/qa/run_suite.sh` (127 entries in the full mode) with
`GODOT=.toolchain/Godot_v4.7.2-stable_win64_console.exe` and a fresh `QA_LOG_DIR`. Logs of the
red entries and the reruns are under `docs/qa/689a/logs/gate*` and `logs/rerun`.

| run | tree | outcome |
|---|---|---|
| gate 1 | `f6cef80` | completed: 127 entries, 5288 PASS lines, 0 FAIL lines, exit 1, **SUITE FAILED: 4 scripts** (`roll_stand`, `child_model`, `audit594_look`, `audit606_look`); summary in `logs/gate1/suite-summary.txt` |
| gate 2 | `39961f3` | interrupted by the turn limit at 91 of 127 entries (no summary); `roll_stand` red, the rest of the 90 entries green (`logs/gate2/`) |
| gate 3 | `67268d2` | killed after `roll_stand` went red; it ran at the same time as the still-alive gate 2 (two gates at once), so its numbers are not used |
| gate 4 | `67268d2` | killed after `roll_stand` went red at entry 23 of 127 (`logs/gate4/`) |
| gate 5 | `67268d2` | killed after `roll_stand` went red at entry 23 of 127 (`logs/gate5/`) |

**Red 1: `child_model` (`qa_448_child_model.gd`) - a real red left by 686, fixed.** The probe checks
"the body has no extra mesh pieces besides the held tools (4)". The 3 glide-leaf meshes that 686
added under `GlideLeaf` (pad, rib, stem) were counted as extra body pieces. 686 never ran the gate.
Fix in the probe (commit `39961f3`): it now finds the leaf meshes by `explorer.glide_leaf` and
checks they are exactly 3, and keeps `extra == 1` for every other mesh, so a new stray mesh still
fails. 34 checks / 0 failures headless (`logs/rerun/448.log`), 34/0 inside gate 2.

**Reds 2 and 3: `audit594_look` and `audit606_look` - gate harness setup, fixed.** Root cause: the
game's `hud._start_window()` (piece 259) grows the window to the display's usable area unless the
runner sets the `STARLIGHT_QA_GRABBER` marker. `tools/qa/windows/qa.ps1:51` sets it to `0` for every
entry; `run_suite.sh` did not. Gate 1 log proof:
`START_WINDOW before=1280x720 ask=(1920, 1044) got=1920x1044 ok=true screen=(1920, 1080) usable=(1920, 1044)`.
In a 1920x1044 window the canvas scale `look_window_scale()` is 1.6121 instead of 1.1111, so a real
injected mouse pixel turns 0.1919 deg instead of 0.2785 (bar 0.25, unchanged). Fix at the source in
`run_suite.sh`: `export STARLIGHT_QA_GRABBER="${STARLIGHT_QA_GRABBER:-0}"` (commit `67268d2`). Proof:
without the marker 594 reads 0.1919 and fails (`logs/rerun/594_without_grabber_marker.log`); with it
594 10/0 and 606 pass at window_scale 1.1111 (`logs/rerun/594.log`, `606.log`); in gates 4 and 5
every windowed entry logs `START_WINDOW skipped=qa window=1280x720`. No bar or tolerance changed.
The two probes were not reached again in a completed gate after the fix (the gates stopped at entry
23); the fix is proven by the solo runs and by the `START_WINDOW skipped=qa` line in the gate logs.

**Red 4: `roll_stand` (`qa_roll_stand.gd`, piece 688's probe) - open, not fixed, bars not changed.**
- In gate 1 (1920x1044 window) and gate 2 it missed the frame bars. With the 1280x720 window in the
  gate it still fails: gate 4 (ALONE: gate 2 and 3 were killed before it started) tick outside mean
  8.38 us (bar 8.0), back-face gap 0.04-1.02 m (bar 0.77-1.05), frames before_mean 21.87 ms, p95
  31.51 ms, 60 of 142 frames over 22.2 ms; gate 5: tick 4.24 us passes, gap 0.27-1.02 m fails,
  frames 21.80 ms mean, p95 31.90 ms, 59 of 142 over.
- Alone on the same tree, same command, same 1280x720 window, same marker: **5 of 6 runs pass 65/0**
  with frames 16.55-16.59 ms mean, p95 17.1 ms, 0 frames over, gap 0.82-1.02 m (r1, r3, r4 run 1 and
  2, r5). The sixth (r4 run 3) failed only the tick bar: outside mean 9.50 us because one of the 90
  samples took 450 us (the other runs: 4.2-5.8 us) - an OS preemption inside the mean of a ~5 us
  call. `logs/rerun/roll_stand_*.log`.
- What differs is the render rate: in the gate the game presented a frame every 21.8 ms (~46 fps) in
  all three 1280x720 gate runs; alone it presented every 16.6 ms (60 fps). The probe's own timing
  assumptions turn that into all three failures: its frame bars read vsynced presented frames
  (`await process_frame` deltas, so one missed vsync is 33.3 ms > 22.2), and the back-face gap is
  sampled on rendered frames while the stand tick that holds the child back also runs per rendered
  frame (`island.tick` from the frame), so at 46 fps the child overshoots to 0.04-0.38 m.
- What I ruled out as the harness cause of the 46 fps: window size (1280x720, `skipped=qa` in the
  log), env marker (set), a competing Godot/timeout/suite process (checked with `ps`: none), the
  shared user-data folder (settings `quality="low"`; r5 alone right after gate 5 gave 16.57 ms),
  background vs foreground launch (r5 was launched as a background command: 16.57 ms). What did
  differ: the game's own boot warm-up was slower in the gate (`PERF warm audio=177` against 5 in
  r1), and Freebuff (33% + 19% CPU) and the Radeon overlay (11%) run on this host all the time.
- Handoff: `roll_stand` belongs to 688, and `docs/qa/690-audit-688.md` is NO-GO on 688. The fix
  belongs to the 688/690 work (stand tick at physics rate; frame bars measured without vsync
  quantization or at a defined load) or to the host (quiet machine, power plan). 689a did not
  loosen, skip or delete this probe and did not change its bars. This record does not say 688 passes.
