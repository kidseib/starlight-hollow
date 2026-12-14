# 261 — the four stalls: what they cost, where they come from, and what stands in the way

Work toward 11.57. **No build was cut**, `godot/VERSION` is still
`godot-alpha.11.56`, `godot/build/windows-11.56-final/` was not opened, no save
key or format moved, the 2,500 ms veil ceiling, the 22.2 ms frame bar and the
`beat_over_budget <= 1` limit are byte-identical.

Start: `HEAD = origin = 1fcec06`, branch `godot-development`, tree clean.

Machine: AMD Ryzen Z1, AMD Radeon Graphics (integrated), Godot 4.7.2, OpenGL 3.3
compatibility, Windows, display 1920x1080 (usable 1920x1044). Desktop 1.9–2.1%
busy during the runs.

## Verdicts

| Job | Verdict |
| --- | --- |
| 1 — name the cost | **DONE to the batch level.** Every stall frame is the frame on which 283–403 meshes enter the camera's view for the first time. Script is 1.6–6.2 ms, render setup 0.6–0.7 ms, and the rest is inside the draw: first-time GPU setup for that geometry. Not a script loop, not physics, not a resource load, not a save, not the caption, not a screenshot. Which driver call it is (program link vs buffer/texture upload) is **not** named — see "Not proved". **Corrected by 262:** re-measured at **325 / 391 / 403–407** meshes and render setup **0.45–1.00 ms**, and the count is a frustum diff, not a first-draw test (below). |
| 2 — fix it or prove it cannot move | **NOT FIXED, and it cannot be moved under the current ceilings without paying the same bill in the entry.** The obvious warm is to render the walk's own views before the child walks them; that is 2–4× the entry's own first-draw cost (1,343–1,364 ms for 29 draws / 537k prims today) and the veil is at 1,805–2,109 ms of a 2,500 ms ceiling, with 1152x648 already 73 ms over it. Numbers below. |
| 3 — the clamp | **FIXED.** A clamped `start_window()` request now puts the old 1280x720 window back, as a refusal does. `docs/qa/259-start-window.md` updated. |

**The biggest finding is about the reading, not the game.** The route's frame
column is Godot's `_process` delta, and it **compresses a long frame**: the
freezes below are 217–1,207 ms on the wall clock and the route reports them as
132–146 ms. So 259's and 260's "4–7 frames over 100 ms, worst 143.4–150.0" is a
faithful reading of a column that is nearly five times too small on the worst
frame. `beat_gate_pass` is still false, and it is false for a bigger reason than
it says.

**Corrected by 262 — the cause of the compression is now named and measured.**
`application/run/delta_smoothing` is **true** (engine default, not set in
`project.godot`). A planted **700.5 ms** block reads **6.7 / 127.0 / 19.5 ms** in
the next three deltas (`tools/qa/qa_262_delta.gd`), so a long frame reaches the
column as about one fifth, then a fifth of that; the rest never appears. 262's
three clean traced runs price the stalls at **810.4–821.2**, **1,207.3–1,210.7** and
**1,184.5–1,195.2 ms**, within 3% of this piece's numbers. And this piece never
ran the route **untraced**: the three runs below are all `--qa-trace`, so the
trace's own cost was never measured here. 262 ran both, alternating on a quiet
machine: veil **1,802 / 2,101 / 2,125** plain against **2,112 / 2,338 / 2,103**
traced (medians 2,101 and 2,112), worst frame 144.4–150.0 against 143.4–145.9,
47 checks / 0 failures in all six — the trace is inside the spread.

## Job 1 — the cost of each stall frame

### A trace that can be trusted

`Performance.TIME_PROCESS` is a decaying average, which is why 259's note read
481.7 and 813.6 ms on 144 ms frames. It is not used here. `qa_first_five.gd` now
carries a trace that only measures with a clock:

- **`frame_us`** — the gap between two `_process` calls on an end probe at
  `process_priority = 1000`, i.e. the real wall time of the frame.
- **`script_us`** — the gap between a start probe at priority `-1000` and that end
  probe, i.e. every `_process` in the frame, the game's included.
- Draws, primitives, objects, video memory, node and resource counts,
  `RenderingServer.get_frame_setup_time_cpu()`, caption length and voice id beside
  it, so an upload, a new resource or a new view can be seen on the frame.
- `TRACE_MISMATCH` prints when the engine's `delta` and the wall clock disagree by
  more than 20 ms in the same call.

Off unless `--qa-trace` is passed. The trace's own screenshot (`_capture_spike`,
a viewport readback + PNG) is turned off in a trace run: it cost a **255 ms**
frame of its own in the first traced run, on the frame after the first
over-budget frame, which is measurement, not game.

`frame_trace.csv` in every traced run directory is the raw data.

### The four stalls, measured

One traced run with captions off (`build/qa/261/run-nocap-1920x1080-1`), where
the trace caught every freeze:

| Wall ms | At | Stage | Script ms | Setup ms | Draws | Prims | New meshes in view |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **217.2** | 15.00 | `golden_bud` | 2.1 | 0.74 | 545 | 670,289 | **283** |
| **795.1** | 30.94 | `physical_carry` | 4.8 | 0.64 | 618 | 675,328 | **325** |
| **234.4** | 31.19 | `physical_carry` | 6.2 | — | 594 | — | — |
| **1,207.1** | 37.03 | `second_pass_bud` | 1.8 | 0.74 | 1,591 | 865,625 | **391** |
| **1,170.7** | 41.21 | `second_pass_ring` | 1.6 | 0.70 | 841 | 715,101 | **403** |
| 26.8 | 11.33 | `mossy_vines` | 1.4 | — | 392 | — | — |
| 24.2 | 34.53 | `save_reload` | 1.3 | — | 193 | — | — |

The same run's route report reads `golden_bud 143.3`, `physical_carry 142.0`,
`second_pass_bud 146.2`, `second_pass_ring 142.4` — i.e. **the report shows about
one seventh of the `second_pass_bud` freeze**. A second traced run
(`run-trace2-1920x1080-1`, screenshot off, captions on) prints the same
disagreement in the same call:

**Corrected by 262:** "the same frame" is not exact. The call pairs the wall of
the frame that just took 785.6 ms with the **next** frame's smoothed delta; that
is what smoothing does, and it is why the freeze and the 139.2 ms never appear in
the same row. 262 also found that this run's CSV does not carry the 785.6 ms at
all (its largest row there is 242.9 ms), while 262's three clean traced runs do carry
the wall in `frame_ms`, matching the `at` step to the millisecond.

```
TRACE_MISMATCH at=30.764 delta_ms=139.2 wall_ms=785.6 stage=physical_carry
TRACE_MISMATCH at=31.013 delta_ms=141.9 wall_ms=241.9 stage=physical_carry
TRACE_MISMATCH at=40.253 delta_ms=10.6 wall_ms=1182.7 stage=second_pass_ring
```

### What it is not

- **Not script.** `script_us` (every `_process` in the frame) is 1.6–6.2 ms, and
  the marks inside the suspects are smaller still: `speak.voice` 0.8–1.6 ms,
  `hud.say` under 0.8 ms, `save.write` 1.3–4.7 ms, `lesson.complete` 2.5–5.3 ms,
  `lesson.finish_visuals` under 0.8 ms. Printed as `PERF_MARK` in the traced logs.
- **Not the caption.** One run with `STARLIGHT_QA_NO_CAPTION=1` (measurement only,
  default off) keeps every freeze and moves them: 795.1 @30.94, 1,207.1 @37.03,
  1,170.7 @41.21, all with `caption=0` in the trace.
- **Not the save.** Saves are 1.3–4.7 ms and the 1,207 ms freeze at 37.03 has a
  save 20 ms before it but the 1,170.7 ms freeze at 41.21 has no event at all.
- **Not the voice.** Every Meadow clip is preloaded at boot
  (`adventure_content._preload_voice()`), `speak.voice` is under 2 ms, and the
  driver runs `--audio-driver Dummy`.
- **Not render setup.** `RenderingServer.get_frame_setup_time_cpu()` is 0.6–0.8 ms
  on the freeze frames, so culling and the draw list are cheap.
- **Not an allocation the engine reports.** Video memory is 115.7–117.0 MB before,
  on and after every freeze; node count 3,093–3,129 and resource count 1,873 are
  flat across them.
- **Not the sprite warm or the window.** This piece changed neither, and the
  freezes are in the same places at both window sizes in 259 and 260.

### What it is

**Every freeze frame is the first frame that draws a large batch of the island
that the camera had not faced before.** The trace's frustum diff against the
stage's opening view reports **283, 325, 391 and 403 meshes** newly on screen on
the 217, 795, 1,207 and 1,171 ms frames, and no freeze in the run happens on a
frame without such a batch. Draws and primitives rise with them (545 → 1,591
draws on the 37.03 freeze).

**Corrected by 262 — the count is not that stable, and it is not a first-draw
test.** The counter (`qa_first_five.gd:1053`) compares every visible
`MeshInstance3D` whose **node origin** is in the frustum now against the set that
was in the frustum when the stage began. It has **no occlusion test and no AABB**,
it re-counts geometry drawn in an earlier stage, and it counts nodes, not draws.
Three clean traced runs on this tree read `second_pass_bud` **391** every time
and `second_pass_ring` **403–407**, but `physical_carry` read **325 / 325 / 102**
on freezes of 810–821 ms — and **0** in this piece's own `trace2` and in one run
of 262's first pass, on an 805 ms frame with ordinary draws. So the honest
line is "up to ~400 mesh nodes were in the frustum and not in the stage's opening
view", not "283–403 meshes first drawn". The 391-node bud frame adds ~1,050
draws, so the node count understates draws by about 2.5x.

That is the same work, and the same size, as the entry's own `turn` stage: 29
draws and 537,163 primitives cost **1,343–1,364 ms** of veil in the three traced
runs of this piece (1,349–1,841 ms in 262's six runs) (257 measured 1,386 ms at 24 more draws). The cost is inside
the draw call — first-time GPU setup for geometry whose shader variant or buffers
the driver has never seen — which is why script and render setup are both near
zero and why the frame takes a second.

The 10 ms order matches the run-to-run behaviour 259 recorded: the same three
stages, in the same order, because the walk turns through the same views in the
same order.

## Job 2 — can it move? No, not under these ceilings

The 215/257 recipe is to render the first-use behind the veil. The route already
tries: `_prewarm_route_visuals()` hides nothing, makes every hidden `Node3D`
visible, sweeps **8 points × 4 headings** (spawn, sapling, vines, every sunbeam,
every lesson, the sun clock, Honey) and warms the caption and the effects. That
warm is already inside the veil's 1,805–2,109 ms.

It does not cover the walk. The freezes are at `physical_carry` (which the warm
does visit) and at both `second_pass_*` stages after the disk reload rebuilds the
island, and each of them still meets **283–403 meshes it has never drawn**.

To warm them honestly you would have to stand where the walk stands, facing where
it faces — the route turns through the lesson, the stone, the fixture and the
ring at headings the sweep does not take — and the ones after the reload would
have to be warmed again after `_travel("meadow")`, because the rebuild creates
new nodes. A warm of that size is not 200 ms; the entry's single wide turn at
spawn is **1,343–1,364 ms**. Against a 2,500 ms ceiling with the veil already at
**1,805–2,109 ms** at the shipped start and **2,573 ms (73 ms over)** at
1152x648 in 257, that warm would have to cost under 400 ms to fit at all, and
there is no evidence it can: the four batches alone total 2–3.5 s of first-draw
work.

**So the honest answer is: the stalls cannot move behind the veil inside the
ceilings, and moving them into the player's hands is the same thing as leaving
them where they are.** What would actually remove them is less first-use geometry
in a view — fewer distinct meshes and materials per view, which 224 measured as
the only real lever and 223/225 rejected on look. That is a look/performance
decision, not a measurement one, and this piece did not take it.

**Numbers for the bar:** the route at the shipped start reads `physical_carry
142.0`, `second_pass_bud 146.2`, `second_pass_ring 142.4`, `beat_p95` 11.6–13.9 ms,
`beat_over_budget` 6–7 against 1, `beat_gate_pass` **false**, 47 checks, 0
failures.**

## Job 3 — a clamped start-window request puts the old window back

`VideoQuality.start_window()` asked for `min(usable, screen)` and returned
`ok = (got == want)`, but when the desktop **clamped** the request it left the
clamped size in place: a size the layout was never measured in. A refused request
kept the old window; a clamped one did not.

Now it does. The function records the window's size and position before the ask,
and if the answer is not what it asked for it restores both and reports the clamp:

```gdscript
if got != want:
	DisplayServer.window_set_position(before_position)
	DisplayServer.window_set_size(before)
	return {"ok": false, "ask": want, "got": DisplayServer.window_get_size(),
		"clamped": got, "screen": screen_size, "usable": usable.size}
```

`hud._start_window()` prints the clamp beside the rest of the boot line
(`START_WINDOW … ok=false … clamped=…`), so a clamp is visible in a log instead of
silent. Nothing else in the start-window code moved, and no other behaviour
changed: the skip paths, the retry and the reporting are as 259 left them.
`docs/qa/259-start-window.md` is corrected to match.

Not forced here either: this window manager accepted every request. The clamp
path is code plus the restored-size branch, not a measured clamp.

## Files

| File | Change |
| --- | --- |
| `godot/world/qa_first_five.gd` | `--qa-trace`: wall-clock frame trace (`frame_trace.csv`), script-span probes, `PERF_MARK` collection, `TRACE_MISMATCH`, `TRACE_SLOW` with the frustum diff. Screenshot capture off in a trace run. |
| `godot/world/meadow.gd` | `speak.voice` / `speak.chirp` marks |
| `godot/ui/hud.gd` | `hud.say` mark; `STARLIGHT_QA_NO_CAPTION` A/B switch (default off); the clamp field in the boot line |
| `godot/ui/video_quality.gd` | a clamped `start_window()` restores the old size and position and reports `clamped` |
| `godot/world/adventure/lesson_station.gd` | `pick_up`, `deposit`, `finish_visuals`, `complete` marks |
| `godot/world/adventure/adventure_save.gd` | `save.write` mark |

Every mark and both switches are prints and measurements; none changes route
behaviour. The only behaviour change in the tree is the clamp fallback.

## Verification

- **Route at the shipped start (1920x1080), three runs on this tree**:
  47 checks, **0 failures** each; veil 1,784 / 1,805 / 1,799 ms; `turn` 1,343 /
  1,364 / 1,352 ms; `beat_gate_pass` false in all three; worst frame as reported
  132.5–146.2 ms, which the trace shows is a 217–1,207 ms freeze (above).
  **Corrected by 262:** all three of these runs were **traced**; no untraced
  run was made. 262 ran both, alternating on a quiet machine: veil **1,802–2,125
  ms** plain and **2,103–2,338 ms** traced, `turn` **1,349–1,841 ms**, **47
  checks / 0 failures** and `beat_gate_pass` false in all six. This piece's
  1,784 / 1,805 / 1,799 sit inside that range. (262's first pass read 2,564–3,009
  ms because this piece's suite was still running on the machine; those runs are
  not used.)
- **1152x648: not run in this piece.** The stalls are the same ones 258/259/260
  recorded at both sizes, and this tree changed no drawing, no material and no
  loading; the one behaviour change is a start-window branch that a
  `--resolution` run skips entirely (`START_WINDOW skipped=runner sized it`).
- **Suite: started, not finished here — finished by 262.** `qa.ps1 -Out
  build/qa/261-suite` on this tree reached **25 log files, 659 `PASS:` lines, 0
  `FAIL:` lines** and no `suite-summary.txt` when this piece stopped. That is an
  unfinished suite, not a green one. **Corrected by 262:** this run was still
  alive and finished on its own at 02:28 UTC with **71 entries, 3,252
  pass-lines, 0 `FAIL:`, exit 0, `SUITE PASSED`** — but it recorded `tree=dirty`
  and it overlapped 262's first route runs. 262 then ran the whole suite on a
  quiet machine: **71 entries, 3,252 `PASS:` lines, 0 `FAIL:` lines, exit 0**, on
  `ae750d9` with no tracked file changed (`build/qa/262-suite`).

## Not proved

- **Which driver call owns the second.** The frame is dominated by first-time
  draws, but "program link" against "vertex buffer / texture upload" is not
  separated by anything this build exposes. That needs a GPU capture (RenderDocc
  or `--gpu-profile`) or a Tracy-enabled build; this one has neither.
- **Why a batch costs ~1.2 s here.** One integrated GPU, one driver, one day. The
  first-draw cost per draw (about 40–60 ms) is measured on this machine only.
- **A person did not play it.** Every input is injected; no child, no pad.
- **The clamp was not forced.** The path is code, not a measured clamp.
- **The delta compression is described here, explained in 262.** The engine's
  `delta` on the freeze frames reads 132–146 ms while the wall clock reads
  217–1,207 ms. 262 measured the rule: `application/run/delta_smoothing=true`, a
  planted 700.5 ms block reads 127.0 ms on the next delta and 19.5 ms after that.
