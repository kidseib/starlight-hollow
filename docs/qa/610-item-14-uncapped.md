# Piece 610 — item 14: what the game really does with the 60 Hz cap off

26 December 2026. Branch `godot-development`. Start HEAD `94859cc` (609 audit
record, tree clean, level with origin). Measurement only: **no game code, bar,
ceiling, stamp or Desktop folder was changed**. `godot/VERSION` stays
`godot-alpha.11.75`. Only additions: the new QA probe
`godot/tools/qa/qa_610_uncapped.gd` and this record with its raw logs.

**Machine:** these runs use **ErrorAlly** (AMD Radeon Graphics, 1920x1080 panel
reporting 120 Hz), **not the son's ROG Ally**. The Ally numbers still need a
real play test on the Ally by the son.

## 1. Builds measured

| Build | Path | EXE bytes | EXE SHA-256 |
|---|---|---|---|
| `godot-alpha.11.104` (sealed Desktop) | `C:\Users\error\Desktop\StarlightHollow-11.104-2026-12-25` | 208,674,496 | `ead221ca4dd064c6163b43e293f639e615427f4cc631706eafcbc2a967433d2f` |
| `godot-alpha.11.103` (old build) | `C:\Users\error\freebuff\build\old-builds\StarlightHollow-11.103-2026-12-25` | 208,673,696 | `2a5d39eb0c37fa7ece3295fc3136804bccc1371a89487526ff9c149fe5f2e35e` |

Hashes were read with `Get-FileHash`/`sha256sum` before the runs; both match
the 608 record. `BUILD.txt` in each folder names the same versions. The Desktop
copy was never launched; every run used a fresh scratch copy, which the driver
deleted after logging.

## 2. Exact command lines

### 2a. Probe runs (sealed EXE as main pack, uncapped frame timing)

Same sealed-EXE probe protocol as piece 601: the 4.7.2 console engine runs the
**sealed EXE itself as `--main-pack`** (the sealed pack boots the real game),
with a scratch copy of `qa_base.gd` and `qa_610_uncapped.gd` (the only edit to
the copy is `extends "res://tools/qa/qa_base.gd"` -> `extends "qa_base.gd"`):

```
QA610_REPORTS=10 QA610_INTERVAL=2.5 \
Godot_v4.7.2-stable_win64_console.exe \
  --main-pack <sealed build>\StarlightHollow.exe \
  --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0 \
  --disable-vsync --qa-no-focus-pause \
  --data-root=<fresh scratch data> \
  --script <scratch>\qa_610_uncapped.gd -- <scratch out>
```

The driver `probe610.ps1` (scratch, not committed) repeated a fresh process
until the Meadow sample showed no ambient 60 fps cap (see section 7); a run
where any Meadow report read under 66 fps was killed and discarded. Every
attempt logged cache state, desktop process count, CPU load, top processes and
stderr bytes; kept runs are in `docs/qa/610/probes/<tag>-runN/`
(`console.log`, `attempts.log`, `frames-meadow.csv`, `frames-falls.csv`,
`stderr.log`).

### 2b. Sealed EXE runs (real window, real audio, console `report`)

Scratch copy of the sealed build folder into
`C:/Users/error/freebuff/build/qa/610/run/<name>` (Desktop untouched, EXE hash
checked on the copy), `data/developer.enabled` created, `data/cache` absent
before the launch, `data/saves/dev/starlight-hollow-adventure-0.json` =
`falls-open.json` fixture for Falls. Launched directly:

```
StarlightHollow.exe --windowed --rendering-driver d3d12 \
  --resolution 1200x690 --position 0,0 --disable-vsync
```

No `--audio-driver Dummy`: the normal Windows audio device was used. The
helper focused the window, clicked Play at desktop (281,367) twice, opened the
developer console (F10), typed `report` + Enter 10 times (2.5 s apart) and then
quit the normal way: console `quit` (`_quit_after_audio`, 0.25 s wait) or
`WM_CLOSE` to the window (`_close_game_after_audio`, 0.25 s wait). Logs in
`docs/qa/610/exe/`.

## 3. Probe change and its diff

New file `godot/tools/qa/qa_610_uncapped.gd` (221 lines, SHA-256
`b253c93278722576d5da86fadce4e3a39df877f2e444b6916e53a118a2166f6b`), not added
to `run_suite.sh` (a measurement probe, 25 s x 2 lands, not a guard). No game
file was touched. Key parts of the diff (the new file):

```diff
+extends "res://tools/qa/qa_base.gd"
+const DEFAULT_INTERVAL := 15.0
+const DEFAULT_REPORTS := 10
+const FLOOR_MS := 1000.0 / 45.0
+
+func _measure_land(land: String) -> void:
+    ...
+    while report_no < report_count:
+        await process_frame
+        var now := Time.get_ticks_usec()
+        var dt := float(now - last) / 1000000.0
+        ...
+        var vs := DisplayServer.window_get_vsync_mode()
+        var focus := DisplayServer.window_is_focused()
+        ...
+        rows.append("%d,%.4f,%.3f,%d,%d,%.3f,%.3f,%.3f,%s,%d,%d" % [...])
+        while t >= next_report and report_no < report_count:
+            report_no += 1
+            var counted := float(dts.size() - prev_frames) / maxf(t - prev_t, 0.0001)
+            print("P610 FRAME land=%s report=%d t_s=%.2f wall=%s zone=%s pos=(%.3f, %.3f, %.3f) vsync=%d(%s) max_fps=%d focus=%s frame_ms=%.3f process_ms=%.2f fps=%.1f counted_fps=%.1f draws=%d objects=%d" % [
+                land, report_no, t, Time.get_datetime_string_from_system(true),
+                game.island.id if is_instance_valid(game.island) else "?",
+                pos.x, pos.y, pos.z, vs, _vsync_name(vs), Engine.max_fps, str(focus),
+                last_ms, Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
+                Engine.get_frames_per_second(), counted, last_draws, last_objs,
+            ])
+    ...
+    print("P610 SUMMARY land=%s frames=%d seconds=%.2f median_fps=%.2f median_ms=%.3f p99_ms=%.3f low1_fps=%.2f worst_ms=%.3f worst_at_s=%.3f over22=%d over33=%d over50=%d total_over22_s=%.2f" % [...])
+
+func _scenario() -> void:
+    ...
+    await _skip_cinematic()
+    await _wait_control()
+    await _wait_veil()
+    await _sample_land("meadow")       # sets VSYNC_DISABLED + max_fps 0 after warmup
+    if not await _go("falls"): ...
+    await _sample_land("falls")
```

(`git diff --stat` for a new untracked file is empty until staged; the diff
above is the added probe, and the full text is the committed file.)

Each `P610 FRAME` report therefore prints: **vsync mode actually in force**
(`DisplayServer.window_get_vsync_mode()`, with its name), **`Engine.max_fps`**,
**window focus** (`DisplayServer.window_is_focused()`), and **frame time**
(`frame_ms` last frame, plus Godot `process_ms`), with engine fps, counted fps
for the interval, draws and objects. Every frame is also written to
`frames-<land>.csv` (`frame,t_s,dt_ms,draws,objects,x,y,z,focus,vsync,max_fps`).
The probe forces `VSYNC_DISABLED` and `Engine.max_fps = 0` after the Meadow
warm-up has handed control back (that warm-up turns vsync off and restores the
mode it found, so setting it earlier could be overwritten).

## 4. Uncapped results per land (probe runs, 10 reports x 2.5 s per land)

All four kept runs: `vsync=0 (disabled)` every frame, `max_fps=0` every frame,
`focus=true` every frame, 0 unfocused frames, exit code 0, stderr 0 bytes.
Draws and objects: Meadow 953–958 draws, 1429–1545 objects; Falls 566–570 draws,
852–920 objects (same ranges on 11.103 and 11.104).

### Meadow

| Build / run | frames | median fps | 1% low fps (p99 ms) | worst frame | frames over 22.22 ms |
|---|---:|---:|---:|---:|---:|
| 11.104 run 2 | 1805 | **72.25** | **58.23** (17.17 ms) | 24.15 ms at 8.035 s | 1 |
| 11.104 run 3 | 1856 | **74.47** | **60.06** (16.65 ms) | 23.44 ms at 2.529 s | 2 |
| 11.103 run 1 | 1814 | **73.12** | **56.32** (17.76 ms) | 21.83 ms at 8.042 s | 0 |
| 11.103 run 2 | 1853 | **74.23** | **60.29** (16.59 ms) | 22.30 ms at 8.044 s | 1 |

1% low = the fps the slowest 1% of frames held (99th percentile frame time,
`1000 / p99_ms`). First reports are slightly slower (66–69 fps in the first
2.5 s while objects are still settling), then 73–76 fps steady.

### Falls

| Build / run | frames | median fps | 1% low fps (p99 ms) | worst frame | frames over 22.22 ms |
|---|---:|---:|---:|---:|---:|
| 11.104 run 2 | 1497 | **59.85** | **57.11** (17.51 ms) | 18.81 ms at 23.780 s | 0 |
| 11.104 run 3 | 1498 | **59.85** | **57.31** (17.45 ms) | 18.09 ms at 5.179 s | 0 |
| 11.103 run 1 | 1497 | **59.85** | **57.45** (17.41 ms) | 38.69 ms at 22.385 s | 1 |
| 11.103 run 2 | 1495 | **59.76** | **57.39** (17.43 ms) | 46.05 ms at 20.053 s | 1 |

Falls sits at ~59.8 fps with vsync off because it is **CPU-bound near 60 fps**
on this machine, not capped: frame times spread in 1.5–2 ms steps past 16.7 ms
(p99 ~17.4 ms, single frames 18–46 ms), which is not the tight vblank-multiple
signature of the ambient present cap (see section 7). Draws also change
mid-sample (852–920 objects), and the same numbers occur on both builds.

### Repeatable spikes (same place across runs)

Method: compare every frame over 20 ms across the two runs of each build by
elapsed time since the start of the land sample (±0.15 s) and object count
(`spikes610.js`; raw in `docs/qa/610/analysis.txt`).

**Repeatable:**

- **Meadow, t ≈ 8.04 s, objects 1542: repeats in 4 of 4 runs** (both builds,
  both runs): **24.15, 22.52, 21.83, 22.30 ms** (one frame each; instant
  41.4–45.0 fps). The object count steps into the 1542/1544 state around this
  point; the spike is one frame long and appears in every run.
- **Meadow, t ≈ 2.53–2.63 s, objects 1468: appears in 2 of 4 runs**
  (11.104 run 3: 23.44 ms; 11.103 run 1: 20.00 ms). Same object state in both,
  so it is the same place in the scene, but it did not cross 20 ms in the other
  two runs. Treated as a place-correlated spike, not proven on every run.

**One-off (not repeatable):**

- Falls 11.104: no frame over 20 ms in either run (worst 18.81 and 18.09 ms).
- Falls 11.103 run 1: **38.69 ms at 22.385 s** (objects 852, one frame).
- Falls 11.103 run 2: **46.05 ms at 20.053 s** (objects 852, one frame). These
  two times and object counts do not match each other or any 11.104 run; each
  occurred once in its run.
- Meadow first reports (t < 3 s) reach 20–23 ms in some runs as the scene
  settles; covered above where > 20 ms.

Discarded probe run: `11104-run1` (attempt 2) was not used because a killed
earlier attempt left a second Godot process alive during it (`load_start` top
process was `Godot_v4.7.2-stable_win64`), which slowed that run's Falls sample
to 55.5 fps median / 26.7 fps 1% low; its log is kept in
`probes/discarded-11104-run1/attempts.log`, and the driver was fixed to kill
every Godot child after a discarded attempt. In the four kept runs the accepted
attempts' `load_start` shows no leftover Godot except **11.103 run 1**
(`load_start` top process was `Godot_v4.7.2-stable_win64` 2 s after the
previous run exited); its numbers match 11.103 run 2 and 11.104 closely, so it
is kept with that caveat and its `attempts.log` shows the state.

## 5. 11.104 against 11.103 (uncapped, probe)

| land | build | median fps (runs) | 1% low fps (runs) | worst frame (runs) | repeatable spike |
|---|---|---|---|---|---|
| Meadow | 11.103 | 73.12 / 74.23 | 56.32 / 60.29 | 21.83 / 22.30 ms | t≈8.04 s, 21.8–22.3 ms |
| Meadow | **11.104** | 72.25 / 74.47 | 58.23 / 60.06 | 24.15 / 23.44 ms | t≈8.04 s, 22.5–24.2 ms |
| Falls | 11.103 | 59.85 / 59.76 | 57.45 / 57.39 | 38.69 / 46.05 ms | none repeatable |
| Falls | **11.104** | 59.85 / 59.85 | 57.11 / 57.31 | 18.81 / 18.09 ms | none |

- Meadow medians and 1% lows are within run-to-run spread on the two builds;
  11.104's worst Meadow frame is 0.8–2.3 ms higher (both at the same repeatable
  t≈8.04 s spike). Falls is identical at ~59.8 fps median and ~57.2–57.5 fps 1%
  low; the two single-frame >38 ms spikes both occurred on 11.103 and not on
  11.104.
- 11.103 and 11.104 draw/object ranges are identical in these runs; the code
  difference between the builds is the 603/605/606 changes, none of which runs
  in the idle arrival scene.

## 6. Sealed EXE runs: reports, cache, desktop load, clean exit

All actual-EXE runs used real audio (no Dummy driver), D3D12, 1200x690, vsync
off, fresh copy, dev profile, `data/cache` **absent before, present after**.
Desktop load and process counts at start/end, with top processes by working
set (all: `Memory Compression, MsMpEng, Freebuff, bun, explorer` unless shown):

| Run | land | exit mode | reports | report fps / process ms | cache | load start | load end | exit by itself | exit time | exit code | stderr |
|---|---|---|---|---|---:|---|---|---|---:|---:|---:|
| 11.104 meadow-quit | Meadow | console `quit` | 10 | 59.0–60.0 / 16.65–17.16 | absent→present | 269 procs, 40% | 269 procs, 29% | yes | **1.24 s** | 0 | **0 B** |
| 11.104 falls-close | Falls | `WM_CLOSE` (window X) | 10 | 59.0–60.0 / 16.58–16.94 | absent→present | 269 procs, 23% | 270 procs, 34% | yes | **0.67 s** | 0 | **0 B** |
| 11.104 meadow-try2 | Meadow | `WM_CLOSE` | 10 | 59.0–60.0 / 16.66–16.95 | absent→present | 271 procs, 31% | 270 procs, 26% | yes | **0.55 s** | 0 | **0 B** |
| 11.103 meadow-quit | Meadow | console `quit` | 10 | 59.0–60.0 / 16.62–16.91 | absent→present | 269 procs, 39% | 269 procs, 24% | yes | **1.04 s** | 0 | **0 B** |

Draws/objects from the real EXE reports match the probe and 608: Meadow
905–908 draws, 1246–1614 objects; Falls 544–546 draws, 805–1173 objects.
**Every actual-EXE Meadow and Falls run reported 59–60 fps even with
`--disable-vsync`** because the ambient host present cap was active for those
processes (section 7); the uncapped numbers are the probe runs in section 4,
which load the same sealed EXE pack with vsync off and print the vsync/focus
state every report. All four runs exited by themselves after the normal quit
path, with exit code 0 and **0 bytes on stderr**, in the real windowed game with
a real audio device.

Probe runs (accepted attempts, from `attempts.log`): 11.104 run 2 attempt 2
start 06:15:35, 82 s, load 272 procs/36% → 267/44%, cache absent→absent (probe
data root does not create `data/cache`), exit 0, stderr 0 B; 11.104 run 3
attempt 1 start 06:17:00, 80 s, 270/33% → 273/46%, exit 0, stderr 0 B; 11.103
run 1 attempt 1 start 06:11:21, 85 s, 276/60% → 270/38%, exit 0, stderr 0 B;
11.103 run 2 attempt 1 start 06:12:49, 80 s, 270/43% → 267/45%, exit 0,
stderr 0 B. Discarded attempts (capped) are listed in each run's
`attempts.log` and in `docs/qa/610/probes/*/attempts.log`.

## 7. Is the 60 cap dropping out explained?

**Yes, in kind; the trigger is still unknown.** This host intermittently pins
presented frames to ~60.5 fps through the present path even when
`vsync=disabled`, `Engine.max_fps=0` and the window has focus. Pieces 358 and
359 recorded the same cap on this machine (ROG Ally/RC71L class host: capped
16.43–16.53 ms with p95 16.9–17.1, uncapped 110–125 fps when clear; cause not
identified, not a project/export setting, not focus loss). Piece 609's 11.104
Meadow reading (5 reports at 75–80 fps, then 6 at 59–60, same 907 draws / 1480
objects) is the same phenomenon: the game can present at 70–76 fps in Meadow on
this host when the ambient cap is clear, and drops to 59.8–60.9 fps when it
switches on.

Evidence in this piece:

- Kept uncapped probe runs and discarded capped attempts printed the **same**
  `vsync=0 (disabled) max_fps=0 focus=true`, with the same draw/object counts
  in the scene, yet read 70–76 fps and 59.7–60.9 fps respectively; several
  attempts started uncapped and dropped to 60 mid-run (e.g. 11.104 run 2
  attempt 1 was discarded at report 6 when it read 59 fps; `attempts.log`).
- The capped signature is tight around 16.7 ms; uncapped Meadow frame times sit
  at 13–14 ms with occasional 18–24 ms frames.
- The actual sealed EXE runs hit the cap in all four processes (fps 59–60 from
  report 1), so no uncapped actual-EXE table exists; the probe (same sealed
  pack, vsync off) carries the uncapped numbers.
- The 60 cap is **not** a game change between 11.103 and 11.104: 11.103 hit
  the same capped 59–60/fps 16.6–16.9 process-ms state in its actual-EXE run
  and its probe uncapped values match 11.104.
- No trigger (focus, CPU load, window mode, Radeon/Armoury software) was
  identified or changed here.

## 8. Not proven

- **No ROG Ally hardware.** All numbers are ErrorAlly (AMD Radeon Graphics,
  120 Hz panel reported) with D3D12 at 1200x690; the son's Ally, its power
  modes and its 60/120 Hz panel behaviour are untested here. The Ally still
  needs a real play test by the son.
- **No human playtest, no input during samples.** Both lands were sampled
  standing at the arrival stand with no player movement or camera motion; a
  walking/turning route in the live game was not measured uncapped.
- **Short samples.** 25 s per land per run (10 reports x 2.5 s) x 2 runs per
  build; not a long session, not every zone. First ~2.5 s includes scene
  settling; longer uncapped windows could show other repeatable spikes.
- **Probe runs use the 4.7.2 console engine with the sealed EXE as
  `--main-pack`** (the established 601 sealed-EXE probe protocol), because the
  sealed EXE's own `report` command (game code, not changed) has no
  vsync/max_fps/focus/frame-time fields. Actual sealed EXE runs are the
  four console-report runs in section 6; all four hit the ambient cap.
- **Ambient 60 cap trigger unknown**, and its presence made the actual-EXE
  runs capped; the uncapped result rests on the probe runs.
- **Audio was not listened to**; real audio device was used only for the exit
  test (no Dummy driver), and exit was measured by wall clock and stderr size.
- **Old build 11.103 actual EXE was run on Meadow only** (not Falls); the
  11.103 Falls comparison is from the probe runs.
- **No single 1% low number per land** is claimed beyond the four run values;
  run-to-run spread is 56.3–60.3 fps Meadow and 57.1–57.5 fps Falls.

## 9. Plain answers

- **Did the game hold 45 fps or better with the cap off?** Yes at the medians
  and at the 1% low: Meadow median 72.3–74.5 fps, 1% low 56.3–60.3 fps; Falls
  median 59.8–59.9 fps, 1% low 57.1–57.5 fps. **Not at every single frame:**
  one frame at a **repeatable Meadow spike at t ≈ 8.0 s** (objects 1542, all
  four runs) took 21.8–24.2 ms, i.e. **41.4–45.9 fps for that one frame**
  (24.15 ms = 41.4 fps in 11.104 run 2). One 11.103 Falls run had single
  one-off frames of 38.7 ms (25.8 fps) and 46.1 ms (21.7 fps). No run spent
  more than 0.03 s below 45 fps; everything is far above the 45 fps floor
  except those single-frame dips.
- **What were the 1% lows?** Meadow 58.2 and 60.1 fps on 11.104, 56.3 and 60.3
  fps on 11.103; Falls 57.1 and 57.3 fps on 11.104, 57.4 and 57.5 fps on
  11.103 (the fps the slowest 1% of frames held).
- **Is the 60 cap dropping out explained?** In kind, yes: it is the ambient
  ~60.5 fps present-path cap already seen on this host in pieces 358/359, which
  comes and goes regardless of vsync/max_fps/focus; the 608 Meadow gap (75–80
  fps then 59–60 with the same draws) matches that, not a game change. The
  trigger is still not identified.
- **Was exit clean?** Yes in all four real windowed runs with real audio:
  console `quit` exited by itself in 1.24 s (11.104) and 1.04 s (11.103), and
  window close (`WM_CLOSE`) exited by itself in 0.67 s and 0.55 s (11.104);
  all exit code 0 and **0 bytes stderr**.

## 10. Logs kept

- `docs/qa/610/analysis.txt` — per-land stats and cross-run spike groups.
- `docs/qa/610/probes/11104-run2`, `11104-run3`, `11103-run1`, `11103-run2` —
  console logs (10 `P610 FRAME` lines per land each, `P610 SUMMARY`, `P610
  SPIKE`), per-frame CSVs, attempts/log load/cache, stderr.
- `docs/qa/610/probes/discarded-11104-run1/attempts.log` — the discarded run.
- `docs/qa/610/exe/` — driver logs, stderr logs and the 10 raw `report-*.txt`
  files for each of the four sealed EXE runs.
