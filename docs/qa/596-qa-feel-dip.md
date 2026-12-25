# Piece 596 — `qa_feel` land dip on 11.102 (diagnosis and probe fix)

**Verdict: the camera did not change. The probe read its dip against a height the
camera had not settled to yet.** On 11.101 the pre-jump standing spot had a clear
camera boom, so the sampled height was the settled height. The 594 default mouse
sensitivity (1.0 -> 2.0) made `qa_feel`'s pad-turn step call `_look` with the
live sensitivity, turn twice as far (1.57 -> 3.13 rad), walk to another spot and
land there; at that spot the chase boom (`_cam_safe` 0.987) was still easing out
at the pre-jump read and extended to 1.000 while she was in the air. That boom
extension moved the camera's target up by 0.023 m during the jump and cancelled
0.026 m of a real 0.054 m dip in the probe's arithmetic. The real dip on the
current tree is **0.053–0.054 m**, the same as 11.101. The probe now reads the
dip against the settled camera height at the landing spot; the 0.03 m bar and
the check wording were not moved.

## 1. What `qa_feel` measures

`godot/tools/qa/qa_feel.gd`, land section:

- after the pad turn it stands for 0.8 s and reads `cam_rest = camera.y`;
- jumps, waits for the `landed` signal, then records one sample per
  `physics_frame` (150 max) and takes `cam_min` as the minimum camera y;
- `cam_dip = cam_rest - cam_min`; the check is `cam_dip > 0.03`;
- settle is the first sample `i > 6` with `|camera.y - cam_rest| < 0.02`.

So the dip is sampled at 60 Hz physics frames (`_update_chase_camera` runs in
`_physics_process`), one sample per tick. Per-frame decay is not the problem:
on 11.101 the trace shows the expected curve (dip set -0.085, decays 0.0075/tick,
camera y smoothed with `ky = 1 - exp(-delta*30)`), peak 0.054 at sample 3.

The problem is the **reference height**. `_update_chase_camera` builds the chase
target as `head + offset * _cam_safe` (`head = position + (0, 1.45 + landing_dip
+ pad_bob, 0)`). `_cam_safe` is pulled in at once when scenery crosses the boom
and eases back out at `CAM_EXTEND_RATE = 3.5/s`. A pre-jump `cam_rest` read while
the boom is still easing out is not the settled height, and the jump changes the
boom state: airborne, the cast clears and `_cam_safe` climbs to 1.0 before the
land.

## 2. Trace evidence

Traces are `trace_feel.gd`, a copy of `qa_feel.gd` with a per-frame `TRACE` line
(and a `STARLIGHT_QA_SENS` override for the controlled run). Logs in
`docs/qa/596/traces/`.

### Current tree, default sensitivity 2.00 (`head-trace2.log`, `head-trace3.log`)

- pad turn turns yaw to -1.056 rad; pre-jump stand at (-17.83, -1.083, 23.49),
  `cam_rest` 2.1398, `_cam_safe = 0.9870` (boom pulled in), settled target
  2.1671 -> `cam_rest` is **0.0257 m below** the settled height.
- landing tick: `_cam_safe` is 0.9999–1.0000 (extension during the jump).
- per-frame camera y minus `cam_rest` (trace2): post -0.0055, i0 -0.0194, i1
  -0.0259, i2 -0.0269 (peak), i3 -0.0245, ... -> `cam_dip=0.027`, 8 frames.
- `dip_min=-0.070`, `scale_min=0.890` (identical to 11.101).

### Same tree, sensitivity forced to 1.00 (`head-trace-s1.log`)

- pad turn turns yaw to 0.519 rad (1.57 rad, the 11.101 route); stand at
  (-22.48, -1.025, 26.21); `_cam_safe = 1.0000`, settled target = `cam_rest`
  2.2254 (gap 0.0000).
- per-frame camera y minus `cam_rest`: post -0.0311, i0 -0.0467, i1 -0.0531, i2
  -0.0541 (peak) -> `cam_dip=0.054`, 10 frames. **Exactly the 11.101 numbers on
  the same code**, so the camera code is unchanged and the reading moves with the
  route.

### 11.101 tree (`df66d9a`, same tree as the `af49b1e` stamp; `old-trace.log`)

- sensitivity 1.00, stand at (-22.39, -1.026, 26.23), `_cam_safe = 1.0000`,
  `cam_rest == want_rest` (gap 0.0000).
- `cam_dip=0.054`, 10 frames, `cam_end_err=-0.014`, `dip_end=-0.003`.

### Why the route moved

594 item 11 set `DEFAULT_SENSITIVITY := 2.0` in `godot/ui/hud.gd`, and
`Explorer._look` multiplies every look input by `sensitivity` (including the
pad call `_look(stick * delta * 2.1)` in `_physics_process`). `qa_feel`'s pad
turn sends the same `_look(Vector2((1/60)*2.1, 0))` call as a full right stick,
so at the new default it turns 3.13 rad, not 1.57 rad. The 0.8 s walk that
follows starts at a different yaw and stops at a different terrain spot: at the
new spot a prop is behind the boom, pulling `_cam_safe` to 0.987. That is the
whole difference between the two builds' `cam_dip` readings.

### Side observation (not changed here)

Because `_look` scales pad and touch input too, the 594 default also doubles the
default full-stick pad look rate (2.1 -> 4.2 rad/s) and touch drag look. That is
game behaviour from piece 594, outside this piece, and no pad/touch look probe
failed; recorded here so it is not lost.

## 3. Probe fix (before/after)

`godot/tools/qa/qa_feel.gd` (no bar change, no check-message change):

- the land loop now records `camera.y` and the time since `landed` for every
  physics sample, and stops once `landing_dip == 0`, `i > 6`, and five
  consecutive samples differ by less than 0.0002 m;
- `cam_rest_land` is the last recorded camera y (the settled height at the
  landing spot);
- `cam_dip = cam_rest_land - cam_min`; settle is still the first sample `i > 6`
  within 0.02 m of that rest;
- the line prints `cam_rest_pre`, `cam_rest_land` and `samples` beside the old
  fields;
- the pad-turn line prints the yaw actually turned (`abs(angle_difference)`) and
  the live `sensitivity`, instead of the 1.57 rad input sum.

Before (old probe) and after (new probe), each run alone, one at a time,
windowed 1280x720 on the real GPU:

| tree / probe | run | checks / failures | exit | cam_dip | settle_ms / frames | cam_rest_pre -> cam_rest_land |
|---|---|---|---|---|---|---|
| current `b3a5abd` (was `165f65e` + fixes), old probe | 1 | 13 / **1** | 1 | 0.028 | 136 / 8 | - |
| current, old probe | 2 | 13 / **1** | 1 | 0.027 | 146 / 8 | - |
| current, old probe | 3 | 13 / **1** | 1 | 0.027 | 144 / 8 | - |
| 11.101 `df66d9a`, old probe | 1 | 13 / 0 | 0 | 0.054 | 180 / 10 | - |
| 11.101, old probe | 2 | 13 / 0 | 0 | 0.054 | 181 / 10 | - |
| 11.101, old probe | 3 | 13 / 0 | 0 | 0.054 | 189 / 10 | - |
| current, new probe | 1 | 13 / 0 | 0 | 0.053 | 187 / 10 | 2.1966 -> 2.1968 |
| current, new probe | 2 | 13 / 0 | 0 | 0.054 | 176 / 10 | 2.1432 -> 2.1716 |
| current, new probe | 3 | 13 / 0 | 0 | 0.054 | 163 / 10 | 2.1398 -> 2.1665 |
| 11.101, new probe | 1 | 13 / 0 | 0 | 0.053 | 163 / 10 | 2.2227 -> 2.2221 |
| 11.101, new probe | 2 | 13 / 0 | 0 | 0.053 | 173 / 10 | 2.2222 -> 2.2215 |

The old fail line is `FAIL: the chase camera dips 0.027 m on a land`; the bar is
still `> 0.03 m`. Full logs: `docs/qa/596/probes/`. The 11.101 runs used a
detached `git worktree` of `df66d9a` with the main engine binary; the worktree was
removed afterwards.

## 4. Open item from 595: `qa_571_l1_words_pills` stderr (944 B)

Reproduced on the current tree before any change (`words571-before.log`):
15 checks / 0 failures, exit 0, four
`ERROR: Condition "!is_inside_tree()" is true` from
`_warm_hidden_views (res://world/meadow.gd:891)` (in the 11.102 tree line 891 is
`var at := label.global_position`; current line numbers 885–896).

**Not an exit-time bug and not harmless-forever:** the log shows the probe's
travel to Storysong Glade and its first PASS lines while `PERF warm labels...`
and `PERF warmup total=5447` were still coming out. The probe travels to Words
during the Meadow warmup; the travel rebuilds the island, detaching/freeing the
old `Label3D` nodes, and the warmup label loop then read `label.global_position`
and wrote `label.text` on labels that had left the tree. It is a real unguarded
use in a cosmetic warmup loop (engine ERROR lines; no gameplay, state or check
was affected, checks 15/0 exit 0). It cannot happen in play because the child
does not get control or an arch before the warmup hands over, but it is a real
defect in the guard and it was fixed.

Fix in `godot/world/meadow.gd` `_warm_hidden_views`: skip a label when it is not
valid or not inside the tree (before use), and restore `label.text` only when
the label is still valid and inside the tree after the frame await.

After, same probe alone (`words571-after.log`): **15 checks / 0 failures, exit 0,
0 ERROR lines**, 24 s.

## 5. Targeted probes after the changes (one at a time, windowed unless noted)

| probe | checks | failures | exit | errors |
|---|---|---|---|---|
| `qa_491_3p_aim` (aim) | 41 | 0 | 0 | 0 |
| `qa_579_aim_quest_objects` (aim) | 21 | 0 | 0 | 0 |
| `qa_579_vines_pointer` (pointer) | 12 | 0 | 0 | 0 |
| `qa_327_reach` (reach) | 128 | 0 | 0 | 0 |
| `qa_545_press_tolerance` (click) | 32 | 0 | 0 | 0 |
| `qa_548_d1_double_zap` (click) | 13 | 0 | 0 | 0 |
| `qa_540_prompt_order` (click/prompt) | 24 | 0 | 0 | 0 |
| `qa_552_d8_third_person_prompt` (click/prompt) | 11 | 0 | 0 | 0 |
| `qa_316_reach` (reach) | exit 0, no QA line (script test) | 0 | 0 | 0 |
| `qa_541_cam_occluders` | 11 | 0 | 0 | 0 |
| `qa_556_d33_small_solid` (headless, as in 595) | 20 | 0 | 0 | 0 B stderr |
| `qa_571_l1_words_pills` | 15 | 0 | 0 | 0 before fix -> 0 ERROR after fix |
| `qa_feel` (new probe) | 13 | 0 | 0 | 0 (3 runs, see §3) |

Note: `qa_556_d33_small_solid` run **windowed** via `qa.ps1 -Scenario` gave
20 checks / 1 failure (`D33 berry marked prop: the centre ray meets the marked
prop first`), unlike its intended headless run. That windowed failure is
recorded in `qa_556_windowed.log`; the suite and 595 run this probe headless and
it is 20/0 there.

## 6. Full suite, clean tree

Run from `godot/` with
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1 -Out build/qa/596-suite`
at commit `b3a5abd5d97a2ce46b0adbf8bdb81c975a6a21e8`, launched with a clean tree
and no untracked record file present when it finished.

```
suite run 2026-12-25 20:26:35 UTC
commit=b3a5abd5d97a2ce46b0adbf8bdb81c975a6a21e8
tree=clean
entries=119
pass-lines=4976
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Same 119 entries, 4,976 PASS lines and 0 FAIL lines as the 594/595 gate suite.
The suite log and summary are in `docs/qa/596/suite/`. `qa_feel`, `qa_541` and
`qa_556` are not suite entries; they were run alone as listed in §3 and §5.

## 7. Files and commits

- Game code: `godot/world/meadow.gd` (`_warm_hidden_views` label guard only).
  `godot/player/explorer.gd` was not touched; 591's `landing_dip` dedent is
  unchanged. No camera parameter changed.
- Probe: `godot/tools/qa/qa_feel.gd` (land measurement + pad-turn print).
- Commits on `godot-development`, pushed:
  - `b3a5abd` "Measure qa_feel land dip at the settled landing spot and guard the
    warmup label loop" (code + probe).
  - record commit (this file and `docs/qa/596/*`).
- No `godot/VERSION` change, no stamp, no build, no Desktop change.

## 8. Not proven

- **The sealed 11.102 EXE was not re-run.** No build or stamp was allowed in this
  piece, so the fixed probe is proven on the main tree only. The sealed EXE's
  red `qa_feel` is explained by the same trace mechanism (its `cam_dip=0.027`
  reproduces exactly on the current tree: 0.027/0.027/0.028), but a new EXE
  carrying the fixed probe has not been built.
- **No hand walk.** All runs are injected-input probes at 1280x720 on this
  machine's GPU; no person played.
- **The 594 side effect on pad/touch look speed** (both scale with comfort
  sensitivity, default pad stick rate 2.1 -> 4.2 rad/s) was observed in code and
  the probe log, not measured by a pad or touch hardware test, and was not
  changed here.
- **`qa_556_d33_small_solid` windowed failure** was seen once; it was not
  diagnosed because the probe's intended mode is headless, where it passes 20/0.

## 9. Time and state

- Started 19:09 UTC 25 Dec 2026; suite launched 19:45 UTC; record written after
  the suite finished. Under the 100-minute cap.
- HEAD = origin after the record commit; worktree clean; the `df66d9a` scratch
  worktree and `godot/build/qa/596*` scratch removed after the record.
