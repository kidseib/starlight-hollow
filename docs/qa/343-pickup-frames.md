# 343 — Pickup frame time and the long frames at take

Branch `godot-development`, version `godot-alpha.11.66`. Start state: tree clean at
`c09343c` (`origin` = `HEAD` = `c09343c`). No version bump, no export, no seal folder
touched.

## Result

The pickup take path was doing two costs that have nothing to do with the game feel of a
pickup:

1. Two synchronous `print()` calls on the take frame (`_note_touch` TOUCH and the
   `FEEL331 TAKE` line) cost **1.2–1.5 ms each**, putting the `FunPass._take_pickup` call at
   **3.2–6.8 ms**. With the prints off the same call measured **0.43–0.64 ms**.
2. The HUD `_draw` of the star flight, the tally chip bump and the `"N in a row!"` pill
   rasterised **dynamic-font glyphs at a new size every frame**. HUD draw mean was
   **856 µs, max 3033 µs** before the fix, with **1170 µs** on star-flight frames and
   **1273 µs** on tally-bump frames. With the pickup glyph set drawn once during the
   existing handover-veil warm frame, HUD draw measured **607 µs mean, 976 µs max,
   633 µs flight, 745 µs bump** on the final tree.

In the matched slow host state (12 complete interleaved control/test pairs), the fix
measured **+0.69 fps mean at pickups** (43.15 → 43.84 fps, paired SE 0.21, t = 3.27) and
**−9.1 frames over 22.2 ms per 144–152-frame pickup window** (104.9 → 95.8 mean, paired
SE 2.9, t = −3.15; share 71.3 % → 64.0 %). The paired test host was also slightly faster
in idle (+0.45 fps idle), so this is a modest, consistent gain, not a removal of every
slow-state long frame. In the slow state the game still does not hold 45 fps at pickups
and about 64 % of pickup-window frames are still over 22.2 ms after the fix.

No fast-state matched comparison is possible from these runs: only `c1` was in the fast
state and the next run `t1` was already on a slower host (`idle 62.8` vs `53.9`); the host
never returned to the fast state. That pair is reported raw but excluded from the verdict.

## Commits and files

| Commit | Purpose |
| --- | --- |
| `d8a7801` | `343: add the pickup frame probe` — `godot/tools/qa/qa_343_pickup.gd` (+ `.uid`), clean measurement probe |
| `d8dd325` | `343: warm pickup HUD glyphs and silence take-frame prints` — game code fix, 3 files, 33 insertions, 1 deletion |
| this commit | `343: record pickup-frame evidence and report` — `docs/qa/343-pickup-frames.md`, `godot/build/qa/343/pickup-frames-ab.txt`, `godot/build/qa/343/pickup-frames-diagnosis.txt` |

Fix diff:

- `godot/ui/hud.gd`: adds `glyph_warm_pickup` and `warm_pickup_glyphs()` /
  `clear_warm_pickup_glyphs()`; while the flag is on, `_draw()` draws
  `"✦ 0123456789 in a row!"` at size 18 and sizes 22–40 in the existing warm frame.
- `godot/world/meadow.gd`: calls `hud.warm_pickup_glyphs()` before the existing
  `queue_redraw()` / `await get_tree().process_frame` in `_warm_hidden_views()`, clears it
  after; gates the `FEEL331 TAKE` print behind `STARLIGHT_QA_LOG_TOUCH=1`.
- `godot/world/fun_pass.gd`: gates `_note_touch`'s TOUCH print behind
  `STARLIGHT_QA_LOG_TOUCH=1`.

No effect was removed, hidden or slowed, and no take rule, reach, crouch, bridge, sign,
save, story line, input or UI layout was changed. Diagnostic output is still available
with `STARLIGHT_QA_LOG_TOUCH=1`; the A/B probe (`qa_331_perf.gd`) and the suite do not need
those prints.

## Method

- **Measurement:** the existing unchanged `godot/tools/qa/qa_331_perf.gd` (`Low`, 1920×1080
  window, warm cache, three pickups) was used for the A/B so the numbers line up with the
  342 audit. A separate clean probe `godot/tools/qa/qa_343_pickup.gd` records every frame
  in the pickup window (dt, HUD flight/tally/bump/streak state, burst/guide, take events)
  and was used for diagnosis; all temporary timing instrumentation was removed before the
  fix commit.
- **Order:** 30 runs alternating control and test, `c1, t1, c2, t2, …, c15, t15`, control
  tree `c09343c`, test tree `d8dd325`; each run checked out the run's commit with
  `dirty=0`; every run exited 0 with 6 checks / 0 failures.
- **Cache state:** every run reported
  `QA331_CACHE cold=false imported_files=16650 user_shader_cache_files=269`
  (table column `warm/269`).
- **Host capture:** for each run the runner recorded UTC start/end, Windows
  `Win32_Processor.LoadPercentage` sampled immediately before and after (`load %`),
  `FreePhysicalMemory/1024` (`free MB`), and process count (`procs`); there is a small
  pause between runs. Raw runner lines and the full per-run QA331 lines are committed in
  `godot/build/qa/343/pickup-frames-ab.txt`.
- **State split:** fast = idle fps ≥ 52 and relight fps ≥ 71; slow = idle fps < 47.3;
  anything else is excluded from matched comparison. `c1`/`t1` are fast-state runs but
  not matched to each other (host speed differed); `c2` (idle 47.5) and `c10` (idle 48.0)
  are excluded; `t10` is slow by idle (46.7) and is in the slow test set but has no
  complete control pair. The slow sets are control n = 12 and test n = 14; the complete
  interleaved pairs are 12 (`c3/t3`–`c9/t9`, `c11/t11`–`c15/t15`).
- **Folder note:** the evidence lives under the Godot project's `build/qa/343/`
  (`godot/build/qa/343/` in the repo). That folder is gitignored, so the two `.txt` files
  are force-added; they use `.txt` so they do not count as suite `.log` files. The suite
  itself also writes its 75 `.log` files and `suite-summary.txt` into that folder.

## Raw per-run table

`cache` = `cold=false, imported_files=16650, user_shader_cache_files=269` for all rows.
Times are UTC on 2026-12-15, `HH:MM:SS` start–end. `over22/frames` is frames over 22.2 ms
out of all frames in the pickup window.

| tag | tree | commit | UTC start–end | load % | free MB | procs | cache | idle fps | relight fps | pickup fps | over22/frames | state |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| c1 | control | c09343c | 20:55:32–20:56:03 | 25→41 | 4715→4810 | 264→264 | warm/269 | 62.8 | 96.7 | 63.8 | 0/218 | fast |
| t1 | test | d8dd325 | 20:56:05–20:56:37 | 46→26 | 4807→4795 | 264→264 | warm/269 | 53.9 | 75.3 | 51.8 | 1/177 | fast |
| c2 | control | c09343c | 20:56:45–20:57:18 | 23→17 | 4790→4782 | 265→265 | warm/269 | 47.5 | 66.2 | 45.2 | 72/154 | excluded |
| t2 | test | d8dd325 | 20:57:20–20:57:53 | 13→28 | 4783→4750 | 265→266 | warm/269 | 45.7 | 64.2 | 42.6 | 104/145 | slow |
| c3 | control | c09343c | 20:57:55–20:58:29 | 23→17 | 4751→4769 | 266→265 | warm/269 | 45.4 | 65.8 | 43.3 | 106/148 | slow |
| t3 | test | d8dd325 | 20:58:31–20:59:04 | 18→20 | 4778→4747 | 265→265 | warm/269 | 46.5 | 66.3 | 43.3 | 99/148 | slow |
| c4 | control | c09343c | 20:59:07–20:59:40 | 14→22 | 4749→4739 | 265→266 | warm/269 | 46.0 | 61.1 | 43.7 | 106/149 | slow |
| t4 | test | d8dd325 | 20:59:42–21:00:16 | 22→22 | 4739→4695 | 266→267 | warm/269 | 46.2 | 66.0 | 44.6 | 88/152 | slow |
| c5 | control | c09343c | 21:00:19–21:00:52 | 33→28 | 4699→4711 | 267→267 | warm/269 | 45.0 | 65.2 | 42.2 | 118/144 | slow |
| t5 | test | d8dd325 | 21:00:54–21:01:27 | 30→25 | 4717→4642 | 267→269 | warm/269 | 43.1 | 66.1 | 43.4 | 106/148 | slow |
| c6 | control | c09343c | 21:01:47–21:02:19 | 14→23 | 4646→4666 | 266→264 | warm/269 | 46.4 | 66.2 | 44.3 | 91/151 | slow |
| t6 | test | d8dd325 | 21:02:22–21:02:55 | 21→23 | 4659→4659 | 264→264 | warm/269 | 45.5 | 67.0 | 43.2 | 106/148 | slow |
| c7 | control | c09343c | 21:02:58–21:03:32 | 23→26 | 4661→4653 | 264→265 | warm/269 | 45.6 | 66.5 | 43.4 | 100/148 | slow |
| t7 | test | d8dd325 | 21:03:35–21:04:08 | 32→25 | 4652→4658 | 265→264 | warm/269 | 46.2 | 66.1 | 43.3 | 107/148 | slow |
| c8 | control | c09343c | 21:04:11–21:04:44 | 40→20 | 4657→4656 | 264→264 | warm/269 | 46.1 | 66.2 | 42.9 | 105/146 | slow |
| t8 | test | d8dd325 | 21:04:47–21:05:20 | 17→32 | 4657→4658 | 264→264 | warm/269 | 46.9 | 65.4 | 44.2 | 90/151 | slow |
| c9 | control | c09343c | 21:05:23–21:05:57 | 41→27 | 4662→4774 | 264→264 | warm/269 | 45.4 | 64.7 | 43.2 | 98/147 | slow |
| t9 | test | d8dd325 | 21:05:59–21:06:33 | 16→20 | 4773→4774 | 264→263 | warm/269 | 47.0 | 66.8 | 44.2 | 89/151 | slow |
| c10 | control | c09343c | 21:08:32–21:09:05 | 17→18 | 4768→4748 | 263→263 | warm/269 | 48.0 | 60.5 | 42.8 | 99/146 | excluded |
| t10 | test | d8dd325 | 21:09:07–21:09:41 | 28→34 | 4749→4755 | 263→267 | warm/269 | 46.7 | 59.1 | 44.6 | 86/152 | slow |
| c11 | control | c09343c | 21:09:43–21:10:17 | 32→26 | 4753→4756 | 267→266 | warm/269 | 45.0 | 66.3 | 43.2 | 108/147 | slow |
| t11 | test | d8dd325 | 21:10:19–21:10:53 | 28→33 | 4756→4747 | 266→267 | warm/269 | 46.0 | 66.7 | 43.9 | 96/150 | slow |
| c12 | control | c09343c | 21:10:55–21:11:29 | 36→21 | 4747→4789 | 267→267 | warm/269 | 42.1 | 65.6 | 43.0 | 104/147 | slow |
| t12 | test | d8dd325 | 21:11:32–21:12:05 | 32→26 | 4738→4713 | 267→269 | warm/269 | 45.2 | 65.9 | 44.1 | 91/150 | slow |
| c13 | control | c09343c | 21:12:08–21:12:41 | 31→40 | 4713→4717 | 269→268 | warm/269 | 46.8 | 64.2 | 43.1 | 103/147 | slow |
| t13 | test | d8dd325 | 21:12:44–21:13:17 | 17→21 | 4723→4717 | 268→267 | warm/269 | 45.8 | 66.5 | 44.0 | 87/150 | slow |
| c14 | control | c09343c | 21:13:20–21:13:53 | 10→33 | 4720→4721 | 267→267 | warm/269 | 44.9 | 64.6 | 43.2 | 105/147 | slow |
| t14 | test | d8dd325 | 21:13:56–21:14:29 | 25→24 | 4720→4712 | 267→267 | warm/269 | 45.7 | 66.0 | 44.2 | 90/151 | slow |
| c15 | control | c09343c | 21:14:32–21:15:06 | 25→26 | 4714→4702 | 267→267 | warm/269 | 45.8 | 65.8 | 42.3 | 115/144 | slow |
| t15 | test | d8dd325 | 21:15:08–21:15:41 | 32→19 | 4706→4700 | 267→268 | warm/269 | 45.8 | 63.5 | 43.7 | 101/149 | slow |

## Where the frame time went

All values below were measured with timers on the real pickup frame; raw lines are in
`godot/build/qa/343/pickup-frames-diagnosis.txt`.

### 1. Inside `FunPass._take_pickup` (synchronous, on the take frame)

Temporary timer around the call and around each step (pre-fix, warm cache; the trace
prints themselves add time, so the no-trace call values are the reliable total):

| Step | Measured time | What it is |
| --- | --- | --- |
| `note` (TOUCH print) | **1.51, 1.55 ms** (third 4.65 ms with print backlog) | `fun_pass._note_touch()` writing the TOUCH line to QA stdout |
| `answer` | **1.40, 1.49, 1.59 ms** total; of which chime 0.12–0.15, burst 0.12–0.15, feedback 0.01, tout 0.25–0.30 | `_on_answer` chime, 20-mote burst, flash/tween timing setup |
| `FEEL331` emit | **2.26, 2.59, 2.61 ms**; of which `hud.prize_flight` **0.03 ms**, print **1.17–1.39 ms** | `_on_fun_prize`: HUD call plus the synchronous `FEEL331 TAKE` print |
| `flash` | **0.08, 0.09, 0.11 ms** | world flash |
| `pop` | **0.05, 0.05, 0.06 ms** | tween pop |
| **whole `_take_pickup` call, prints on** | **3.24–6.83 ms** across `343-diag-baseA/baseB/prewarm-base2` | measured with `Timer` around the call |
| **whole call, prints off** | **0.52, 0.48, 0.49 ms** | same probe with the two prints silenced |
| **whole call, after fix commit** | **0.52, 0.45, 0.43 ms** (fast run), **0.64, 0.43, 0.61 ms** (idle 47.7 run) | diagnostic prints now opt-in |

So the largest single synchronous cost on the take frame was **the diagnostic print
statements** (2.7–2.9 ms together on the first two takes, 5.9 ms on the third with print
backlog), not any effect, node or mesh. That is still only a few milliseconds of a 22–25 ms
slow-state frame; the rest of the long frame is the slow host state's baseline frame, plus
the per-frame HUD draw below.

### 2. HUD `_draw` (per frame of the star flight and tally bump)

Timed inside `hud.gd` `_draw()` (temporary instrumentation, removed before the fix
commit). `mean_us` and `max_us` are over every frame in the pickup window; `flight` and
`bump` are the means on frames with a star in flight or a tally bump.

| Tree / host | HUD draw mean | HUD draw max | frames > 500 µs | flight frames mean (n) | bump frames mean (n) |
| --- | --- | --- | --- | --- | --- |
| pre-fix, slow (`343-prewarm-base2`, idle 45.1) | **856 µs** | **3033 µs** | 131 / 153 | **1170 µs** (61) | **1273 µs** (42) |
| pre-fix, glyph prewarm test (`343-prewarm-warm2`, slow) | **608 µs** | **913 µs** | 116 / 148 | **625 µs** (56) | **768 µs** (38) |
| final fix (`343-postwarmcheck`, idle 47.7) | **607 µs** | **976 µs** | 126 / 161 | **633 µs** (63) | **745 µs** (43) |

Cause: the HUD's default font is a dynamic font. The star flight draws at sizes
28–40 (changing size every frame), the tally chip at 22–34 (changing every frame), and
the `"N in a row!"` pill first appears at size 18. Each new size rasterises new glyphs
inside `_draw()`, producing the 1.5–3.3 ms spikes on the exact frames where the star is
moving and the tally is bumping. Drawing the whole pickup glyph set once under the
handover veil (the same covered warm frame the HUD already uses for task-card glyphs)
removes the raster from the flight/bump frames. The warm frame grew from 72 µs HUD
(581 ms total warmup, pre-fix slow host) to 223 µs HUD / 726 ms total warmup with the
same temporary timer (`343-postwarmcheck`), and 210 µs HUD / 678 ms total warmup
un-instrumented (`343-fixcheck`, fast host), still inside the existing 2,500 ms warmup
budget.

### 3. Known suspects checked one at a time

| Suspect | Measurement | Verdict |
| --- | --- | --- |
| Star arc and `"3 in a row!"` pill creating/freeing nodes | `hud.prize_flight()` synchronous call = **0.03 ms**; no node is created, freed, merged or reparented in `_take_pickup` / `prize_flight`; HUD draw cost is the text glyph raster above | **Not node allocation.** The cost was the dynamic-font glyph raster while drawing the flight/tally/pill text |
| Mesh / MultiMesh rebuild on pickup | No mesh or MultiMesh is rebuilt by `_take_pickup`, `_on_answer`, `_on_fun_prize`, or the HUD prize path; synchronous burst/flash/pop total below 0.5 ms | **Not the cost** |
| Relight ring and 20-mote burst | Relight path is not called by `_take_pickup` (no relight code in the take path); synchronous 20-mote burst = **0.12–0.15 ms**; `NO_343_BURST=1` screening run showed no drop outside host swing | **Not the long-frame cost** (0.12–0.15 ms) |
| Shader / material first use when an effect appears | Warm cache `cold=false`; first take call is not slower than later takes (`[0.52, 0.48, 0.49]` ms with prints off; e.g. `[3.10, 6.62, 6.17]` ms with prints on in an earlier run); no first-use spike measured on the take frame | **Not measured as a cost in warm cache.** Cold-cache/first-ever compile was not tested (see could-not-prove) |
| Tally UI redraw | HUD `_draw` mean 856 µs, max 3033 µs pre-fix; with `NO_343_HUD=1` (no star flight/tally) HUD draw dropped to 424 µs mean / 715 µs max, but single-run pickup fps did not drop outside host swing (43.6 fps idle 42.1 vs base 44.7 idle 48.2); the HUD's synchronous prize call is only 0.03 ms | **Real per-frame draw cost, attributed to dynamic-font raster; fixed by glyph warm.** Single-run A/B cannot prove the fps change alone; the matched A/B above does |
| Diagnostic prints (found while profiling) | TOUCH **1.51–1.55 ms**, `FEEL331 TAKE` **1.17–1.39 ms** on the take frame; whole call 3.2–6.8 ms → 0.43–0.64 ms when silenced | **Real take-frame cost; gated behind `STARLIGHT_QA_LOG_TOUCH=1`** |

Screening runs used to check suspects are in the diagnosis log; they were single runs on
varying host states and are not used as matched before/after evidence.

## Before and after in matched states

### Slow host state

| Metric | Control `c09343c` | Test `d8dd325` | Delta |
| --- | --- | --- | --- |
| Runs | 12 (`c3–c9, c11–c15`) | 14 (`t2–t9, t10–t15`) | — |
| Idle fps mean | 45.38 | 45.88 | +0.50 |
| Relight fps mean | 65.18 | 65.40 | +0.22 |
| **Pickup fps mean** | **43.15** (range 42.2–44.3) | **43.81** (range 42.6–44.6) | **+0.66** |
| Pickup fps SD | 0.56 | 0.58 | — |
| **Frames over 22.2 ms per pickup window** | **104.9** (range 91–118; 71.3 % of 147.1 frames) | **95.7** (range 86–107; 64.0 % of 149.5 frames) | **−9.2 frames** |
| Frames over 22.2 ms SD | 7.1 | 7.9 | — |

Complete interleaved pairs (`12` pairs; same runs as above without the extra test-only
`t2`/`t10`):

| Pair | Idle c→t | Pickup fps c→t | Δ pickup fps | over22 c→t | Δ over22 |
| --- | --- | --- | --- | --- | --- |
| c3/t3 | 45.4→46.5 | 43.3→43.3 | 0.00 | 106→99 | −7 |
| c4/t4 | 46.0→46.2 | 43.7→44.6 | +0.90 | 106→88 | −18 |
| c5/t5 | 45.0→43.1 | 42.2→43.4 | +1.20 | 118→106 | −12 |
| c6/t6 | 46.4→45.5 | 44.3→43.2 | −1.10 | 91→106 | +15 |
| c7/t7 | 45.6→46.2 | 43.4→43.3 | −0.10 | 100→107 | +7 |
| c8/t8 | 46.1→46.9 | 42.9→44.2 | +1.30 | 105→90 | −15 |
| c9/t9 | 45.4→47.0 | 43.2→44.2 | +1.00 | 98→89 | −9 |
| c11/t11 | 45.0→46.0 | 43.2→43.9 | +0.70 | 108→96 | −12 |
| c12/t12 | 42.1→45.2 | 43.0→44.1 | +1.10 | 104→91 | −13 |
| c13/t13 | 46.8→45.8 | 43.1→44.0 | +0.90 | 103→87 | −16 |
| c14/t14 | 44.9→45.7 | 43.2→44.2 | +1.00 | 105→90 | −15 |
| c15/t15 | 45.8→45.8 | 42.3→43.7 | +1.40 | 115→101 | −14 |
| **Mean paired delta** | **+0.45** | control 43.15 → test 43.84 | **+0.69** (SE 0.21, t 3.27) | mean 104.9 → 95.8 | **−9.1** (SE 2.9, t −3.15) |

Nine of the twelve paired pickup-fps deltas are positive, one is zero and two are
negative; ten of twelve over22 deltas are negative. The zero pair is `c3/t3` (pickup
43.3→43.3). The two negative pickup pairs are `c6/t6` (test 0.9 fps slower in idle,
pickup −1.10 fps) and `c7/t7` (test 0.6 fps faster in idle, pickup −0.10 fps, over22
+7), so `c6/t6` follows the host drift but `c7/t7` does not. The control/test idle
difference overall (+0.45 fps) means part of the +0.69 fps pickup gain is host drift, but
the over22 share (71.3 % → 64.0 %) and the paired t-values are consistent with a real
reduction in pickup-frame cost.

### Fast host state

Only one run per tree and not matched: `c1` idle 62.8 / relight 96.7 / pickup 63.8 fps /
0 over22 of 218; `t1` idle 53.9 / relight 75.3 / pickup 51.8 fps / 1 over22 of 177. No
fast-state matched comparison is claimed.

## Suite and required checks

Full suite command from the repo root:

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/343
```

Result on the fix tree (output in `godot/build/qa/343/`): **entries=75, pass-lines=3459,
fail-lines=0, exit=0, verdict=SUITE PASSED**; 75 `.log` files in the folder (the two 343
`.txt` evidence files do not count as logs).

Required checks verified from their logs:

| Check | Result |
| --- | --- |
| `game_feel` | 43 PASS / 0 FAIL (known teardown `2 resources still in use at exit` warning only) |
| `qa_340_crouch` (separate `-Scenario tools/qa/qa_340_crouch.gd -Out build/qa/343-crouch`) | **94 PASS / 0 FAIL**, `SCENARIOS PASSED`, exit 0 |
| reachability (`reachability.log`) | **128 PASS / 0 FAIL**; `REACH327_SUMMARY taken=126/126 failures=0` |
| `bridge_cross` | **8 PASS / 0 FAIL** |
| `version_stamp` | **9 PASS / 0 FAIL**, `godot-alpha.11.66` (version unchanged) |

No suite count changed.

## Could not prove

- **Fast-state before/after.** The host was in the fast state only for `c1`; `t1` was
  already much slower (idle 53.9 vs 62.8) and every later run was slow/intermediate, so
  there are no four matched fast-state runs on each side and no fast-state verdict.
- **Cold-cache / first-ever shader compile.** All A/B runs and all profiling runs were
  warm (`cold=false`, `imported_files=16650`, `user_shader_cache_files=269`). No cold-cache
  run was measured, so a cold first-use compile cost is not ruled out by these numbers.
- **Getting slow-state pickups to the 45 fps floor.** After the fix the slow state still
  measures 43.8 fps mean at pickups and 64 % of pickup-window frames over 22.2 ms; the
  remaining long frames are mostly the slow host baseline (idle ~45 fps, ~22 ms frames),
  not the pickup effect path. This fix removes measured pickup-path costs (2.7–2.9 ms
  synchronous prints on the first two takes, 5.9 ms on the third with print backlog; and
  1.5–3.3 ms glyph-raster spikes); it does not make the slow state
  hit 45 fps at pickups.
- **Attribution of every remaining millisecond.** The host load and free-memory samples
  swing (load 10–46 %, free 4642–4810 MB) and the control/test idle means differ by
  0.45 fps; the exact split between remaining over22 frames and background host load was
  not isolated.
- **Godot built-in profiler / GPU timing.** Diagnosis used script timers around the take
  path, HUD `_draw`, and per-frame probes, not the Godot editor profiler, and GPU frame
  time was not separated from CPU time on the pickup frame.
- **ROG Ally hardware.** All numbers are from this desktop host (Ryzen Z1 / Radeon
  integrated, D3D12 Forward+, 1920×1050 window). No ROG Ally run was made.
- **Visual/feel equivalence.** The effect code, shaders, timings and feel parameters were
  not edited; the change only pre-draws glyphs under the existing veil and gates QA prints.
  The suite's `game_feel` check passes, but no human visual review or child playtest was
  done for this piece.
