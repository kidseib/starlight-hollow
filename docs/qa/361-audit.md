# 361 — Independent audit of piece 360 and the 60.5 Hz cap

Date: 16 December 2026  
Branch: `godot-development`  
Start HEAD = origin: `ce139f2` (clean), version `godot-alpha.11.67`.  
Audited commits: `73a913f` (guard), `ba2be2e` (sea shader, credits, probes),
`1ac5f4a` (third_person stamp), `ce139f2` (record + checkpoints).  
Audited record: `docs/qa/360-guard-and-sea-look.md`.  
No artifact was changed, nothing was moved, no ceiling was raised, no version
bump, export or seal. All numbers below are from this audit's own runs; 360's
numbers are quoted only as claims to test.

**Method.** The clean-tree suite ran once through the Windows runner on
committed `ce139f2` before any audit file was added (`godot/build/qa/361-suite/`,
console at `build/qa/361-suite-console.log`). Fresh windowed runs used the same
runner on committed HEAD with audit probes added under `godot/tools/qa/`:
`qa_361_vsync_diag.gd`, `qa_361_input_diag.gd` (with an external PowerShell
`SendInput` helper) and defeat fixtures `qa_361_fixture_{stamp_then_crash,
allow_then_crash,helper_crash,allow_branch_crash}.gd`. All logs and stills are
in ignored `godot/build/qa/361-*`; helper files in
`C:/Users/error/AppData/Local/Temp/361/`. Host: ASUS ROG Ally RC71L, AMD Radeon
Graphics driver 32.0.32015.14001, 1920×1080 panel reporting 120 Hz, AC connected
(battery 73%), power scheme "Silent".

## Verdicts

| # | Claim | Verdict |
| --- | --- | --- |
| 1 | Universal completion guard, fixture in suite, opt-outs listed, wording fixed | **PASS WITH CORRECTION** — the mechanism, both fixtures, the suite entry and the opt-outs are real and behave as claimed; but "universal" is overstated: a crash inside an awaited helper, or after `_complete()`/`_allow_early_exit()`, still reaches the stamp and reads `ok`/exit 0. The two opt-out branches hide crashes in their awaited work. |
| 2 | Sea look restored toward 356, fog/exposure unchanged | **PASS** — own frozen stills: sea means within 1.8% red / 0.5% green / 0.3% blue of 356, `changed >24 = 0` at all three stands; fresh still diff 0.06–0.28%; fog affects only the far band, exposure 1.50 affects 100%; looks like 356. |
| 3 | Cost N/C/H, no measurable added cost, shore above 75 fps | **PASS WITH NOTE** — own cycle: N 8.822, C 8.258, H 8.223 ms; C−H **+0.035 ms** [−0.018, 0.088] floor 0.073, 4/6; N−C +0.563 [0.499, 0.628] 6/6; 6/6 accepted first try; shore 121.1 fps. Our C is only **+0.041 ms** over 359's 8.217, so the added ripple/swell/glint has no measurable cost and 360's +0.108 ms is run noise. |
| 4 | Nothing else moved, tree green, numbers real | **PASS WITH CORRECTION** — own clean suite 76 / 3,461 / 0 / exit 0, separate checks match, positions diff 0, GLBs and pins unchanged, record numbers match logs; one wording error in the 360 record ("24 suite probes call `_complete()`" is 23 + the unguarded fixture) corrected. The 60.5 Hz cap is real and hits the game on this host; cause narrowed to AMD Radeon Chill 60/60, exact trigger not proven. |

---

## 1. Completion guard

**What is true.** `godot/tools/qa/qa_base.gd` (SHA-256
`301ce12bd0032859361dbdffb87f87cc3201d85ec5b3db481794956f462f5f54`) starts
`completed = false` and `early_exit_allowed = false`; `_complete()` sets the
stamp, `_allow_early_exit()` the opt-out; `_scenario_completed()` returns
`completed or early_exit_allowed`; `_run()` calls `_check(false, "the probe
reached its own end (no script error aborted it)")` when false, and exits 1 on
any failure. In the tree, **24 suite entries extend `qa_base.gd`**: 23 real
probes all end `_scenario()` with `_complete()` as the last statement, and the
24th is the unguarded crash fixture, which must not stamp. (360's record says
"All 24 suite probes ... call `_complete()`"; corrected below.) `qa_340_crouch`
(not a suite entry) also stamps. The other 182 scripts that extend `qa_base.gd`
are ad-hoc non-suite probes and are unstamped; they now fail loud until stamped
or opted out, as the record says, and include the two intentional unguarded
fixtures (`qa_359_fixture_unguarded.gd`, `qa_360_fixture_unguarded.gd`).

**Proof, both ways (own runs, fresh processes).**

| Probe | Direct headless | Runner (`qa.ps1 -Scenario`, windowed) |
| --- | --- | --- |
| `qa_360_fixture_unguarded.gd` (no stamp, null call) | 3 checks / **1 failure** / **exit 1**; `SCRIPT ERROR` + `ERROR: FAIL: the probe reached its own end` | `FAIL ... (exit=1, 1 failure(s))`, `SCENARIOS FAILED: 1`, **exit 1**, no `ok` |
| `qa_360_fixture_early_exit.gd` (`_allow_early_exit()` then return) | 2 / 0 / exit 0 | `ok`, `SCENARIOS PASSED`, exit 0 |
| `qa_359_fixture_guarded.gd` (own override still present) | 3 / 1 / exit 1 | — |
| a probe with a parse error | `SCRIPT ERROR: Parse Error ...`, **exit 1** | — |

Headless and window behave the same; the guard is in GDScript, not the renderer.
Every stamped suite probe reached its real end in the own clean-tree suite
(below), and `third_person` is 53/0; 360's own first-suite failure log
(`360-suite/third_person.log`) really shows 54 checks / 1 failure and the guard
line, and `360-crouch` 95/1 vs `360-crouch2` 94/0 (`qa_340_crouch`) matches the
record.

**Defeats found (own fixtures).** The guard only sees a crash that aborts the
direct body of `_scenario()` before its last line. In GDScript a runtime error
inside an awaited function ends that function and **resumes its caller**, so
`_scenario()` continues to `_complete()`.

| Defeat fixture | What it does | Result (direct) | Runner |
| --- | --- | --- | --- |
| `qa_361_fixture_stamp_then_crash.gd` | `_complete()` then null call on a later line | `SCRIPT ERROR`, 2 / **0 failures**, **exit 0**, no guard FAIL | `ok` |
| `qa_361_fixture_allow_then_crash.gd` | `_allow_early_exit()` at top, then real work and a null call | `SCRIPT ERROR`, 2 / 0, exit 0 | `ok` |
| `qa_361_fixture_helper_crash.gd` | `await _inner()` where `_inner` crashes; `_scenario` prints "continued after awaited helper crash" and calls `_complete()` | `SCRIPT ERROR`, 2 / 0, **exit 0**, stamp accepted | `ok` |
| `qa_361_fixture_allow_branch_crash.gd` (mimics `qa_238_secrets` RESUME: `await _branch_work(); _allow_early_exit(); return`) | awaited helper crashes, branch still opts out | `SCRIPT ERROR`, 1 / 0, exit 0 | — |

So a probe that dies part-way **can** still stamp it and read clean whenever the
crash is inside an awaited helper (all suite probes `await` base helpers such as
`_frames`, `_go`, `_seconds`, and `qa_360_look.gd` awaits `_stand_loop()` before
`_complete()`), and any code after `_complete()` can crash unnoticed. The two
opt-outs hide paths they should guard: `qa_238_secrets.gd` calls
`_allow_early_exit()` **after** `await _resume_check()` / `_glide_measure()` /
the stills loop, and `qa_197_settings.gd` calls it after `await _sample(...)` and
`await _finish_now()`; a crash in any of those awaited helpers still opts out
and exits 0. **Next fix:** make the guard see engine script errors (for example
an engine error counter/logger read in `_run()`, or a wrapper that fails on any
`SCRIPT ERROR` in the run) rather than relying only on an end-of-body stamp; move
the opt-out call before the awaited work or tie it to a returned completion
token; add the helper-crash, post-stamp and opt-out-branch fixtures to the
suite.

**Wording.** In `docs/qa/360-guard-and-sea-look.md` §1 "All **24** suite probes
that extend `qa_base.gd` now call `_complete()`" is corrected to **23** real
probes plus the unguarded fixture; a 361 note records the helper-crash limit.
The Cove check header and `docs/qa/358-cove-fix.md` §3 wording was already
correct in 360.

## 2. Sea look

Own fresh windowed run (`qa_360_look.gd`, 35/0, exit 0,
`godot/build/qa/361-cove/look/`), same probe/design as 359 and 360, 1280×720,
frozen same-process stills; masks and means by `godot/tools/qa/359/pixel_audit.ps1`
and `band_audit.ps1`; threshold sum |ΔRGB| > 24:

| Stand | Sea mask px | Current RGB | 356 RGB | Δ R, G, B | Changed >24 | Mean abs |
| --- | ---: | --- | --- | --- | ---: | ---: |
| shore | 125,777 (13.65%) | 150.3, 223.8, 213.6 | 148.3, 225.0, 213.6 | +1.35%, −0.53%, 0.00% | **0 (0.0%)** | 0.0 |
| strand-east | 77,607 (8.42%) | 119.2, 204.0, 202.9 | 117.3, 203.5, 202.5 | +1.62%, +0.25%, +0.20% | **0 (0.0%)** | 0.0 |
| strand-west | 98,976 (10.74%) | 132.5, 207.6, 206.6 | 130.1, 206.4, 206.0 | +1.84%, +0.58%, +0.29% | **0 (0.0%)** | 0.0 |

360's claim (shore +1.3/−0.5/0.0, east +1.6/+0.2/+0.1, west +1.8/+0.5/+0.3,
changed 0 at all three) is confirmed within the tiny mask difference
(125,777/77,607/98,976 px here). The 356 column is the exact 356 lit shader
inlined by the probe and rendered in the same process. `changed >24 = 0` is a
threshold, not byte identity: the largest channel difference is 1.84% (red at
strand-west).

Fresh separate-process stills (`qa_356_cove_views.gd`, 11/0, exit 0,
`godot/build/qa/361-cove/views/`) compared with 359's 356-after stills
(`godot/build/qa/359-cove/views-after356/`, same rule):

| Stand | changed >24 |
| --- | --- |
| arrival | 562 px (0.06%) |
| harbour | 1,233 px (0.13%) |
| shore | 537 px (0.06%) |
| strand-east | 2,117 px (0.23%) |
| strand-west | 2,580 px (0.28%) |

These are smaller than 360's 0.85/0.90/1.06% because animation phase between
runs dominates that comparison; both are far below 358's 10.11/7.50/9.06%. The
reliable sea isolation is the frozen same-process result above. Animation
baseline here: 0 px at arrival, shore, east and west; 96 px (0.01%) at harbour
(non-sea; `shader_look` changed the same 96 px). Arrival `hide_sea` 432 px
(0.05%, bbox 1021,372..1271,379), unchanged.

**Fog and exposure.** Own probe log: Cove environment `fog=true density=0.0005700
fog_sky=0.100 exposure=0.9600 tonemap=0 ambient=0.5600` before/after, and 360
changed no Environment or render-style file. Pins in
`godot/tests/art_style_smoke.gd` are unchanged (GL 0.86/0.0010, Forward+
0.96/0.0015; suite `art_style` 44/0). On sea pixels: fog off changes only the
far band — 28.5% (shore), 33.6% (east), 31.4% (west) of far-band pixels, or
8.9%, 13.2%, 13.4% of all sea pixels (356: 28.9/34.2/32.0% of far); near and
mid bands 0%. Exposure 1.50 changes 100% of sea pixels with mean abs delta
28.9 / 32.4 / 31.1 (356: 27.5 / 32.6 / 32.5; shore 356 band deltas 23.6/29.1/34.8
vs current 23.0/30.4/34.9). So the unshaded sea still receives fog and
tonemap/exposure, matching 356. No fog or exposure regression.

**Look, opened stills.** Own frozen stills were opened at the three sea stands
(current and 356): the shore frame shows pale foam at the plateau foot, bright
shallow turquoise, teal-to-deep blue horizon and crossed ripple glints; strand
east and west show the same bands, foam line and glints. Current and 356 pairs
are visually near-identical at 1280×720. Colour classes in the sea mask: shore
foam 71,639 / shallow 54,138 / deep 16,801; east 27,404 / 50,203 / 20,404; west
39,121 / 59,855 / 20,799. **Verdict: look restored.** This is an adult's read of
stills, not a child or human playtest.

## 3. Cost

Own fresh run of the committed cycling probe with the same command and tags
(`qa.ps1 -Out build/qa/361-cove/cycle -Scenario tools/qa/qa_360_sea_cycle.gd`,
6 checks / 0 failures, exit 0, 110 s; analysis by
`godot/tools/qa/360/analyze_cycle.cjs`): one process, shore stand, Low preset,
1920×1080 window, 120 frames per sample, vsync disabled and `max_fps=0`
re-asserted before each sample, one discarded warm-up sample per mode plus one
discarded warm-up round, then six rounds, one per permutation. Pre-registered
cap/outlier rule as 359 Addendum 2. Cache: `cold=false
imported_files=17504 user_shader_cache_files=279`; host CPU load before/after
every sample 10–32%, static memory 353 MB. Result: **6/6 rounds accepted first
try, 0 rejects, 0 invalid samples, 24 samples.**

| Mode | fps mean (range) | ms mean (range) | draws | prims |
| --- | --- | --- | --- | --- |
| N = 356 lit shader | 113.38 (111.7–115.8) | 8.822 (8.64–8.96) | 86 | 673,030 |
| C = 360 shader | 121.12 (120.2–122.3) | 8.258 (8.18–8.32) | 86–87 | 673,030–673,606 |
| H = sea hidden | 121.60 (121.0–122.3) | 8.223 (8.18–8.27) | 85–86 | 672,358–672,934 |

| Pair (positive = first slower) | Mean ms [95% CI] | SD / 80% floor | First slower |
| --- | --- | --- | ---: |
| N − C | **+0.563 [0.499, 0.628]** | 0.062 / 0.088 | 6/6 |
| C − H | **+0.035 [−0.018, 0.088]** | 0.051 / 0.073 | 4/6 |
| N − H | **+0.598 [0.482, 0.714]** | 0.111 / 0.157 | 6/6 |

360's recorded numbers (N 8.843, C 8.325, H 8.240; N−C +0.518; C−H +0.085
[−0.029, 0.199]; N−H +0.603; 6/6 first try; cache 17,326/279) match its own
log (`360-cove/logs/cycle.log` and `cycle-analysis.txt`). Our run differs by
run noise: N 8.822 vs 8.837 in 359 (359's recorded N/C/H: 8.837/8.217/8.255).
**Answer:** the two ripples + swell + glint cost nothing measurable: C−H is
+0.035 ms, CI crosses zero and is below the 0.073 ms 80% floor (4/6), and our C
(8.258) is only +0.041 ms over 359's one-ripple C (8.217) and −0.067 ms under
360's C (8.325) — cross-run, not paired, all within the same noise band. 360's
"+0.108 ms slower than 359's C" is true of the two recorded logs, not a
reproducible penalty (our difference is 0.041 ms in the same direction, with N
and H nearly equal to 359). The shore is safely above 75 fps: C mean 121.12 fps
(8.258 ms), slowest C sample 120.2 fps / 8.32 ms — about 45 fps of headroom
over the 75 fps gate and far above the 45 fps floor. Still one host, one warm
cache, one stand, no GPU timer.

## 4. Nothing else moved, green tree

**Own clean-tree suite** on committed `ce139f2` (started before any audit file
was added; `tree=clean`): `godot/build/qa/361-suite/suite-summary.txt` —
`entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`, `SUITE PASSED`.
Recount of the 76 logs: 3,461 `^PASS`, 0 `^FAIL`; the only log with
`SCRIPT ERROR` is `guard_fixture.log` (the designed crash). Runner line:
`ok   guard_fixture (expected loud crash: exit=1 failures=1)`. Subtotals:
`art_style` 44/0, `game_feel` 43/0, `reachability` **128/0**
(`REACH327_TABLE rows=126`, `REACH327_SUMMARY taken=126/126 failures=0`; 126
items + boot + summary = 128 checks), `bridge_cross` 8/0, `ground_sites` 50/0,
`version_stamp` 9/0, `third_person` 53/0.

**Separate runs on HEAD** (own, windowed via `qa.ps1 -Scenario`):
`qa_356_cove_check` **90/0, exit 0** (`COVE356_SHADOW geometry_nodes=9
mesh_nodes=3 multimesh_nodes=6 all_shadow_off=true`, bbox and wording unchanged);
`qa_340_crouch` **94/0, exit 0**; `qa_356_cove_positions` **11/0, exit 0**,
**199 `POS356_*` lines**, diff against 359's clean `after358` log **0 lines**
(so the same positions as 356 and 358, including `children=47`, RNG
`-2905092805382076337`, sea-glass find `(14, 6)`, dark lantern `(0, 36)`,
lighthouse `(0, 14)`); `qa_356_cove_views` **11/0, exit 0**.

**Files and assets.** `git diff --name-status 01c2ffc..ce139f2` changes no
runtime file except `godot/world/cove_sea.gdshader` and one comment in
`godot/world/adventure/island_runtime.gd`; `godot/assets/**`,
`content.json`, `render_style.gd`, `art_style_smoke.gd`, `VERSION`
(`godot-alpha.11.67`) and `docs/licence-audit.md` are untouched. `check_glb.cjs`:
all nine Cove GLBs match SHA-256, bytes, triangles, credits row and 356-doc row;
total **5,814 tris / 496,908 bytes**; builder SHA-256 `e1fb6f68…`; shader
SHA-256 `f4ef6600…` (356 `669463e1…`, 358 `3ebda8b6…`). No version bump,
export or seal folder in the diff; the tree had no tracked changes before this
audit's files.

**Record-number check.** 360's pixel table, band table, classes, fog/exposure
percentages, views-compare numbers, cycle table, guard fixture logs, third_person
first-suite failure and crouch 95/1→94/0 all match the logs left by 360. One
wording error found and corrected: "All 24 suite probes ... call `_complete()`"
(should be 23 real probes + the unguarded fixture). Also corrected the guard's
"dies part-way never stamps it" phrasing with a 361 note (see §1).

---

## 5. The 60.5 Hz cap — narrowed to AMD Radeon Chill 60/60

**Tools.** `qa_361_vsync_diag.gd` (8 states × 180 frames, percentiles +
histogram, read-only toggles of vsync/window mode/size) and
`qa_361_input_diag.gd` (idle1 → real OS input → idle2, 180 frames per phase)
with `C:/Users/error/AppData/Local/Temp/361/send_input.ps1` sending real
`SendInput` relative mouse motion (about 90–118 moves per active phase through
the Windows input stack into the focused, captured game window). Commands:
`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1
-Out build/qa/361-cap/<tag> -Scenario tools/qa/qa_361_<diag>.gd`; input runs set
`STARLIGHT_QA_361_MARKER`. READ-ONLY registry/process polls ran alongside.

**Result: the cap is real, intermittent, and severe when present.** Across 14
fresh runs today, 2 were capped and 12 uncapped. Capped states (two independent
runs, identical):

| Run | State | fps / ms | p50 / p95 / max ms | over22 | vsync/max_fps/focus |
| --- | --- | --- | --- | ---: | --- |
| vsync2 | default (untouched) | 60.56 / 16.513 | 16.65 / 16.97 / 17.45 | 0 | 1 / 0 / true |
| vsync2 | off windowed 1920×1080 | 60.54 / 16.517 | 16.68 / 17.00 / 17.14 | 0 | 0 / 0 / true |
| vsync2 | off reassert | 60.56 / 16.512 | 16.67 / 16.95 / 17.33 | 0 | 0 / 0 / true |
| vsync2 | borderless fullscreen | 60.55 / 16.517 | 16.67 / 16.98 / 17.50 | 0 | 0 / 0 / true |
| vsync2 | exclusive fullscreen | 60.57 / 16.509 | 16.66 / 16.95 / 17.15 | 0 | 0 / 0 / true |
| vsync2 | windowed 1280×720 | 60.56 / 16.513 | 16.68 / 17.07 / 17.24 | 0 | 0 / 0 / true |
| vsync2 | on windowed 1920×1080 | 60.56 / 16.512 | 16.65 / 16.99 / 17.43 | 0 | 1 / 0 / true |
| input4 | idle → **real input held** → idle | 60.54 / 16.517 → **60.54 / 16.518** → 60.55 / 16.515 | 16.66–16.67 / 16.96–17.05 / 17.32–17.78 | 0 | 0 / 0 / true |

The capped histogram is a single tight peak at the 60 Hz frame: 2 frames <8 ms,
1 at 14–15.5 ms, **144 at 16.0–16.8 ms, 33 at 16.8–18 ms**, none elsewhere.
Frame-time max 17.14–17.78 ms (`over22 = 0`), min ~0.9–1.1 ms. In the same
probe/runs uncapped, default is 113–124 fps (8.1–8.8 ms; p95 10.6–12.4 ms),
windowed 1280×720 reaches 188.5 fps (5.3 ms) and exclusive fullscreen 127.3 fps
(7.85 ms). Example uncapped run input5 (immediately after the capped input4):
idle 114.89/8.704, active 114.29/8.750, idle 119.85/8.344; input6/7/8: 114.7,
123.7, 113.4 idle and 116.4, 122.5, 115.8 active.

**What the cap is not.** Not vsync (all vsync states and `Engine.max_fps=0`),
not window size or mode (capped in windowed 1280×720, 1920×1080, borderless and
exclusive fullscreen), not focus (`focus=true` in every sample), not the project
or game settings (no vsync/max_fps override; the same probe and tree gives 114–
188 fps most of the time), not CPU load (host CPU 5–35% in both capped and
uncapped samples, memory 352 MB), not real-input idle (the cap stayed at 60.54
fps while 118 real mouse moves were held for the whole active phase), and not
the display mode: Windows `EnumDisplaySettings` and Godot both report
1920×1080@120 Hz in capped and uncapped runs.

**What was found (read-only).** The AMD adapter key
`HKLM\SYSTEM\CurrentControlSet\Control\Class\{4d36e968-e325-11ce-bfc1-08002be10318}\0000`
carries a 60 FPS limiter configuration: `KMD_ChillEnabled=1`,
`KMD_ChillMinFps=60`, `KMD_ChillMaxFps=60` (Radeon Chill enabled, min = max =
60), `KMD_FRTCInitialStatus=1`, `Gmx_FRTCFrameRateTarget=60` (global FRTC
disabled, `Gmx_FRTCEnabled=0`), `KMD_MaxFrameRateRequested=1000`,
`KMD_RadeonBoostEnabled=0`. These values were identical before, during and
after capped and uncapped runs (polled every ~0.7 s for 230 s and 100 s across
several runs, including display refresh and foreground window). The ~60.5 fps
flat cap and tight 16.5 ms pacing fit a 60 FPS Radeon Chill/FRTC driver limiter.
Radeon Software 10.26.20224.0, AMDRSServ, Armoury Crate SE 3.1.7, asus_framework,
LosslessScaling (idle), wallpaper64, syncthing, Cloudflare WARP and RustDesk are
running. Radeon's game databases (`gmdb.blb`, `gmrevert.blb`, `cmdb.blb`,
`GExDb.blb`, `RGStats.db`) contain **no Godot/Starlight entry** (only a Blender
profile under the project `.toolchain`), and Radeon did not add one while the
game ran; the cap still hit some runs. Windows power scheme is "Silent"
(GUID `64a64f24-65b9-4b56-befd-5ec1eaced9b3`), AC connected, battery 73%. The
cap state changed between adjacent fresh runs minutes apart (input4 capped at
16:49:57 UTC, input5 uncapped at 16:50:48; vsync2 capped at 16:39, input3
uncapped at 16:40) with no registry/display/power change seen.

**Answer to the brief's questions.**
- Real active input held: **tested; it does not lift the cap** (60.54 fps during
  118 real mouse moves, same as idle).
- Frame-time distribution / present mode: capped = tight 16.5 ms peak at ~60.5
  fps with 17–18 ms max; uncapped = broad 8–9 ms peak with 10–12 ms p95;
  identical cap in windowed, borderless, exclusive and all vsync modes, so it
  is a frame-rate limiter, not present-pacing/vsync.
- Does it follow the game window or the whole desktop: inside the game it hits
  every window state and size; the Windows display mode stays 120 Hz. We could
  not measure a second 3D app during a capped run, so we did not prove whether
  it would hit other apps at the same moment.
- Nothing else running: **not tested** — we did not stop RadeonSoftware,
  Armoury Crate, LosslessScaling, Wallpaper Engine, syncthing, WARP, RustDesk
  or Freebuff, and did not toggle Radeon Chill.
- What could not be touched: we did not change any system/game/driver setting.
  Radeon Chill 60/60 is the leading cause and the only 60 fps limiter configured
  on the machine, but causality is circumstantial because the same registry
  values were present in uncapped runs and Radeon does not list Godot as a game;
  the exact trigger (likely Radeon Software's overlay/game-detection latching
  onto the Godot window intermittently) is not proven.

**What is needed from the owner.** In Radeon Software, open Gaming → Graphics
(or the global profile) and check **Radeon Chill** (currently 60–60) and
**Frame Rate Target Control** (target 60). With the owner's consent: turn Chill
off, run the same diag a few times (also check Armoury Crate SE per-game
profiles/FPS limiter if present), and see if the 60.5 cap stops returning. Also
test on the exported Windows build with a real desktop session.

---

## Could not prove

- No child/human playtest and no numeric readability score; look is an adult's
  read of frozen stills.
- One host, one warm cache (17,504 imported / 279 shader-cache files), Low
  preset, shore stand only, one process per cycle; no GPU timer, no cold cache,
  no other stands/preset/hardware.
- No shadow-map render; the shadow check still reads `cast_shadow` only.
- No export, packed build, seal, version bump or audio listen.
- Guard defeats are proven with fixtures; current suite probes all pass and
  reach their ends, but the guard cannot be said to catch every crashed probe
  until awaited-helper/opt-out crashes are covered.
- 60.5 Hz cap: 2 capped runs out of 14 fresh runs today; cause narrowed to the
  AMD Radeon Chill 60/60 configuration, trigger not proven; no second-app test
  during a capped run, no "nothing else running" test, no setting changed.

## Top two next fixes

1. **Close the completion-guard gaps.** Fail a run on any engine script error
   (including inside awaited helpers) and on work after `_complete()`, move the
   `_allow_early_exit()` opt-out before awaited branch work or tie it to the
   branch return, and add the helper-crash, post-stamp and opt-out-branch
   fixtures to the suite. Today a probe that crashes in an awaited helper still
   prints `ok` and exits 0.
2. **Settle Radeon Chill on the ROG Ally.** The adapter key has Radeon Chill
   enabled at 60/60 and the cap hits the game intermittently on every window
   mode and vsync state; with the owner, turn Chill off in Radeon Software and
   re-run `qa_361_vsync_diag.gd` several times, and check Armoury Crate SE game
   profiles. It hides half of the 120 Hz headroom for the child while active.
