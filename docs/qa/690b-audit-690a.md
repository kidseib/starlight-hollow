# 690b — read-only audit of Max's 690a push-roll fix

Date: 2026-12-30. Branch `godot-development`, HEAD and origin `5359ee9` (the 690a gate3 record commit; the audited code commit is `c91d90d`, its parent). Start chain under it: `b209d4b` (690a fix), `4cc7d9b` (awning/ring follow-up), `2c76074` (record), `c91d90d` (bar change), `5359ee9` (record), then `ae5c189` (689a), `7195438`/`110e969` (690 audit), `798d54e` (688).

This is an audit only. No game code, no probe code, no test bar was changed. No game run, no probe run, no gate run, no build, no export; `godot/VERSION` untouched. Every number below is read from the tree at `5359ee9`, from `docs/qa/690a/` (records, logs, stills, live stills), or from `git diff ae5c189..HEAD -- godot/` (only `godot/world/roll_stand.gd` and `godot/tools/qa/qa_roll_stand.gd`; no other game file changed).

## Verdict

**NO-GO.** Two things block a build, plus the record must be corrected before it is cited.

### Blockers (in what a child would feel first)

1. **Noticing is still unproven (the plan's own exit gate).** No human and no child has walked to the stand and pushed it. The "2-minute live look" is a scripted adult run with W-key input and turned facing; the record itself says it does not prove a child would push the stone. The stand is 47.0 m from spawn and 46.3° off the arrival line (`content.json`/688 scan), and the trail-arch sign at `(18, 12)` hides it from the trail elbow; the first view is from 4 m past the arch. The 690 audit said "Before this goes into a build, someone must walk to it on the build (or check the arrival view) and report." That walk has not happened. The son's test can be that walk, but then say so; do not call noticing fixed.
2. **The seat-frame bar was weakened to make the gate pass (standing rule: a bar is never moved to make a run pass; fix at the source).** The plan bar `p95 ≤ 22.2 ms` and `0 frames over 22.2 ms` was replaced by `lit ≤ 2 × slower side mean + 1 ms` and `after mean ≤ before mean + 1 ms`; `p95`, `max` and the count over 22.2 ms are printed only. The new bar passes a lit frame of up to ~34 ms alone (base ~16.5 ms) or ~45 ms inside the gate (base ~22 ms), a one-off 40–50 ms frame on any non-lit frame, and a sustained +1 ms on every frame of the gate sink. Gate3 itself passes with `p95 31.54 ms, max 33.42 ms, 62 of 151 frames over 22.2 ms` printed as "info". The cause of the gate's 22 ms (44 fps) frame time is still unknown. The old bar's failure in the gate was real (`before`/`after` means 22.1–22.5 ms), but the fix must be the gate cause or an absolute measure of the seat's own cost, not a looser bar.
3. **Record numbers are wrong in several places** (docs only, fast to fix; §5): stills and most "1280×720" runs were actually 1920×1044; mesh tris are 1,308 not 1,296; the committed stills logs do not match the §3 table; "gate 899 ms in every run" (gate3 916) and "push 2.61 m/s in every run" (seat line 2.67 in gate3, 2.55 gate2, 3.87 headless); roof/lintel widths; `MISSION_STATE.md` "117/0", "06 first person", "no bar raised". Do not put these into a build record as they stand.

Not blockers: see §6.

## 1. Gate logs against the claim

| gate | summary file | commit | tree | entries | pass-lines | fail-lines | exit | verdict |
|---|---|---|---|---|---|---|---|---|
| gate1 | `docs/qa/690a/logs/gate1/suite-summary.txt` | `b209d4b` | `dirty` | 127 | 5339 | 0 | 1 | SUITE FAILED: 1 script(s) |
| gate2 | no summary (run stopped at entry 24; only `gate2-roll_stand.log`) | — | — | — | — | — | — | not finished; `roll_stand` 111 checks, 3 failures |
| gate3 | `docs/qa/690a/logs/gate3/suite-summary.txt` | `c91d90d` | `dirty` | 127 | 5341 | 0 | 0 | SUITE PASSED |

Recounts made here:
- gate3: 127 `ok`/`FAIL` lines in `gate3-run.txt`; 5341 `^PASS` lines across `gate3/*.log`; 0 `^FAIL`; 0 `ERROR: FAIL` lines (the only `ERROR` load is the expected `guard_fixture.log`); `roll_stand` `QA qa_roll_stand: 111 check(s), 0 failure(s), 100 s`; `child_model`, `audit594_look`, `audit606_look` all `ok (0 failures)`.
- gate1: 127 entries; 5339 `^PASS`; `roll_stand` `111 check(s), 2 failure(s)` (the two seat frame checks); `child_model`, `audit594_look`, `audit606_look` `ok`.

So the claim **holds**: gate3 on `c91d90d` is `SUITE PASSED`, 127 entries, 5341 PASS lines, 0 FAIL lines, exit 0, with those four entries ok. Plain notes on the claim:
- **The gate3 tree was `dirty`** (untracked files present), not clean. Both gate1 and gate3 record `tree=dirty`; commit `c91d90d` is right, `5359ee9` is the record commit after it (HEAD and origin are `5359ee9`, not `c91d90d`).
- **`fail-lines=0` is not a failure count.** `run_suite.sh` counts lines starting `^FAIL`; probes print `ERROR: FAIL:`, so gate1 also reports `fail-lines=0` while `roll_stand` had 2 real failures. The verdict line and the `N failure(s)` string are the truth.
- gate2 has no summary and never finished; it must not be cited as a gate result.

## 2. The two bar changes

### 2.1 Seat frame bar: **WEAKER THAN THE REQUIREMENT**

**Does the printed data show the old bar measured the host? In part, yes.**
- In gate1/gate2/gate3 the frames *before* the lit frame (the push, before the seat event happens) already mean 22.49 / 22.12 / 22.11 ms, and 62–68 frames of 145–151 are over 22.2 ms; the after means are 22.69 / 22.51 / 21.59 ms. The seat event had not happened yet in the `before` window, so the old bar was failing on pre-seat frames too.
- The same 1280×720 launch run alone right after gate1 (`logs/probe_gateway.log`, `START_WINDOW skipped=qa window=1280x720`) reads 16.57 ms before / 16.71 after with 0 over 22.2. The stand's own tick is 2–4 µs (0.004 ms), so the extra ~6 ms per frame in the gate is not the stand's tick.
- That supports "the old bar was reading a host-level slowdown whose cause is unknown". It does not prove presentation: vsync is off and the gate frames scatter (p95 31.5, max 33.4), and the cause of the 44 fps present rate was never found. The window in the gate is 1280×720; most standalone runs that read 11–17 ms were **not** 1280×720 (see §5: `win1..3`, `win7`, `win8`, stills and the live look all grew to 1920×1044), so the 1280×720-vs-1920×1044 comparison is not like for like.

**Does the new bar still fail when the seat really costs something?** Only for large, sustained costs. From the probe source (`qa_roll_stand.gd::_frame_report`):
- `lit ≤ 2 × max(before, after) + 1.0 ms`: allows the lit frame to cost up to the whole baseline again plus 1 ms. Solo at 1280×720 (base 16.5 ms) that is **34.1 ms**; solo at 1920×1044 (base 11.2–13.0 ms) it is 23.4–27.0 ms; in the gate (base 22 ms) it is 45 ms. The old bar was 22.2 ms. A 25–33 ms seat frame passes now where the old bar failed it. The record calls this "one frame over its neighbours"; 2× the mean is a doubling, not "one frame over".
- `after ≤ before + 1.0 ms`: allows a sustained **+1.0 ms on every frame** of the 0.9 s gate sink (plus 10 frames). A single one-off spike on a non-lit frame is spread over the ~40–65 after frames: a 40–50 ms frame adds 0.6–1.0 ms and **passes**; a 60–70 ms one fails. Other outlier frames in the window are not bounded at all.
- Gate3 itself passes with `p95 31.54 ms, max 33.42 ms, 62 over 22.2 ms`; the old plan bar (690 audit point 4: "p95 ≤ 22.2 ms and no frame over 22.2 ms") would fail it.

**What to do instead.** Restore the plan bar in the seat window (`p95 ≤ 22.2 ms` and `0 frames over 22.2 ms`) and fix the gate source of the 44 fps baseline: find why the same 1280×720 window reads 22.1–22.5 ms for the whole window inside `run_suite.sh` and 16.57 ms alone (entry isolation, anything left running, CPU/GPU state), or run `roll_stand` when the host holds 60 fps and do not weaken the bar. If a measurement of the seat's own cost is wanted, add an absolute bench in µs like `bench_tick` (time the seat's own work: `_seat()` + `_apply_lit_look()` + the `place` sound call) with a hard cap; keep a delta check only as an **extra** check, never as the replacement.

### 2.2 Tick bench (`3 × 90` → `3 × 1000` calls): **SOUND**

- The bar is the same: `outside < inside` on best-batch mean, plus absolute caps inside ≤ 50 µs and outside ≤ 8 µs (unchanged). The probe checks `ins.n == 1000`.
- The larger sample makes the measurement stricter, not looser: the check is "the stand does no work outside 25 m", and the outside `tick()` still early-returns at the range test before any stand work. Both sides get the same 1000-call tight loop; a real cost cannot hide in a larger n where it could hide in a smaller one.
- The old 90-call mean was genuinely too noisy for a ~1 µs gap: a single 50 µs preemption moves a 90-call mean by 0.56 µs; gate2 flipped to inside 0.89 vs outside 1.34. At 1000 calls win7 reads 1.82/3.17 µs, win8 1.73/3.25, gate3 1.31/1.98; the 3 batch means spread 0.19–0.49 µs, well under the 0.67–1.5 µs gap. No evidence of hidden work.
- Small caveats, not weakenings: the "noise ~0.05 µs" figure in the record is not measured by any log (the printed batch spreads are 0.2–0.5 µs); and the bench runs hot-cache back-to-back, not per frame. Both are acceptable for this check.

## 3. The nook from the chase camera (geometry + stills 06)

**Geometry in `godot/world/roll_stand.gd` at `5359ee9` (checked against the code):**
- Awning: `2.80 × 0.22 × 1.05` at local `z +0.55`, y 1.90–2.12, turned with `_yaw_nook` (it spans z 0.025..1.075, so the front half from z 0 to the doorway is open). It rests on the side-wall tops (walls are 1.90 high and run z ±1.125) and on the back wall; it overhangs 0.15 m each side. No floating.
- Lintel: `2.50 × 0.16 × 0.22` at local `z −1.06`, y 1.88–2.04, turned with the nook; it sits on the two posts (top 1.95, overlap 0.07) and its ends meet the side walls. Its bottom is 1.88 m above the floor; the child capsule is 1.5 m high (`explorer.tscn`), so no collider is needed for it.
- Colliders: unchanged — `NookWalls` has the three wall boxes (back + two sides), each `cs.rotation.y = _yaw_nook`; `GateBody` fills the doorway closed and its layer goes 0 when open. Roof, lintel and posts have no collider, which is correct (decorative, above head height). Gate3 probe lines confirm: `nook_walls back=["NookWalls"] left=["NookWalls"] right=["NookWalls"] inside=[] door_closed=["GateBody"]`; nook interior clear; walk-in reaches 0.03 m from the centre and 0.65 m past the door line; side walls block at 1.58 m.

**Stills `06` (both hours; viewed at 1:1 crop from the 1920×1044 PNGs):**
- Noon and dusk: the chase camera sits behind the child at the open doorway looking down into the nook. Visible in both: the pedestal, the bright gold seed on it, the four gold floor bars forming a square ring round the pedestal, and the nook floor. The awning covers the back half only; the lintel crosses the upper-left of the view and does not hide the pedestal, seed or floor ring. The lit ring and seated stone are bottom-left.
- **Yes, a child at the doorway can see the pedestal, the seed and the floor ring with the normal camera at both hours.** The ring of bars is a square, not a circle (the record says so too).

## 4. The unlit ring at 9 m, and the lit step (stills 01, 02, 05)

All stills are **1920×1044** PNGs (not 1280×720; `START_WINDOW ask=(1920, 1044) got=1920x1044` in `stills-green-noon.log` and `stills-dusk.log`). I viewed 960-px copies and 1:1 crops of the far end.

- **Stills `01` noon (from the arrival spot, ~9 m):** the far ring is visible as a thin gold loop lying across the trough bed in front of the nook box, about 50 px wide in the 1920 image. It reads as a hoop at the far end, but it is not "bold"; the big brown stone at the near end is the dominant target. Verdict: reads, weakly.
- **Stills `01` dusk:** the ring is a dim rust-orange arc against the dark trough; visible in a 1:1 crop only if looked for, easy to miss at normal viewing size. The record's "a pale gold hoop at dusk" and "clear gold hoop at 9 m" overstate it. Verdict: does not reliably read at dusk at 9 m.
- **`02` vs `05` (2.6 m, ring side):** clear at both hours. `02`: bare bed, unlit ring a thin gold hoop, nook closed (gold gate seam) with the inside gold glimpsed. `05`: seated stone in a thick bright cream-white ring (1.22×), open nook with glowing floor bars and seed. The lit step is unmistakable at noon and at dusk.

## 5. Number corrections (recounted from the logs and the code)

### 5.1 Numbers that hold
- **Gap 0.89–1.02 m:** every log (side 0.89–0.93, diagonal 0.92–1.02, push_back 0.89–0.96, push_a 0.930–1.020, seat 0.89–1.02, touch 0.93–1.02, pad 1.00, reduced 0.93; headless too).
- **Drop 1.800 m** and `GATE_SINK = GATE_H 1.75 + 0.05 = 1.80`, "open gate top 0.05 m below the nook floor": every windowed, headless and reduced run; probe PASS line prints 0.05.
- **Seat emission 1.38 on Forward+:** code `emission_energy_multiplier = GOLD_GLOW 1.6 × RenderStyle.FP_LAMP_ENERGY 0.86 = 1.376`, printed 1.38; 1.6 on other renderers; probe PASS lines print 1.38 in gate1, gate2, gate3. (The emission colour is `GOLD_COLOR` lerped 0.45 to `FP_LAMP_CREAM`, and the lit albedo is `GOLD_COLOR.lightened(0.12)`, so "lit `#ffd489`" is approximate.)
- **Check counts:** 111 windowed without stills (win1–8, probe_gateway, gate1–3), 118 with stills (111 + 7 saves, both hours), 103 headless; no check dropped.
- **Push (first push, `push_a`):** `steady_speed=2.61` in every log (gate1, gate2, gate3, win1–8, stills, headless); reduced-motion PASS line prints 2.61.
- **Tick tables:** §3 win1–3 (3 × 90) matches the logs; win7/win8 (3 × 1000) match; gate3 1.31 < 1.98 µs matches.
- **Smoke:** boot 37/0 and 38/0 exit 0; first_five 48 `^PASS` / 0 `^FAIL`, exit 1, `beat_gate_pass: false`, `beat_frames_over_budget 118`, `beat_p95_ms 22.03`, `beat_max_ms 148.57` (the whole-run `frames_over_budget` is 150; the 118 is the beat gate's).
- **Scan:** Peaks secret 9.22 (< 10.5), drop 0.29 m, corridor 0; Words trunk at `(36.9, 0.3, -2.7)` 0.9 m off the line, drop 0.31 m, other bars ok.
- **Live look events:** seat lit 46.1 s (green) / 46.2 s (dusk), gate open 47.9 s, in nook 55.2 / 55.3 s, 120 s mark 120.7 / 120.8 s, `QA qa_690a_look: 14 check(s), 0 failure(s), 135 s` both hours; distances/angles at spawn (47.0 m, 4.3°), arch (21.8 m, 0.7°), near stone (6.7 m, 23.7°), behind (5.7 m, 5.5°) all match.

### 5.2 Corrections

| where | record says | logs / code say |
|---|---|---|
| 690a §3 "Frame window, 3 runs (1280×720 …)" and the Gate1 table "window 1280×720" | win1–3, win7, win8 at 1280×720 | `START_WINDOW … got=1920x1044` in `win1/2/3/7/8.log`; only `win4/5/6`, `probe_gateway` and the gate entries are `skipped=qa window=1280x720` |
| 690a §4 stills / §5 live look | windowed 1280×720; live JPEGs "converted to JPEG q3 at 1280×720" | window 1920×1044, PNGs 1920×1044, live JPEGs 1920×1044 (`START_WINDOW got=1920x1044` in both stills and both look logs) |
| 690a §3 "7 alone runs: 11.66–16.57 ms, p95 15.1–17.5" | min 11.66 ms; p95 15.1–17.5 | win1–8 read 11.18–16.57 ms, p95 14.86–17.37; 8 win runs + probe_gateway + 2 stills; win1–3/7–8 are 1920×1044 and win4–6/probe_gateway 1280×720 |
| 690a §3 frame table, `stills-green-noon.log` row | 265 frames, 12.16 / 17.83 / 11.62, p95 14.76, max 17.83 | log: 255 frames, 12.67 / 18.00 / 12.07, p95 15.53, max 18.00 |
| 690a §3 frame table, `stills-dusk.log` row | 235 frames, 13.59 / 17.95 / 13.58, p95 16.87, max 17.95 | log: 248 frames, 12.93 / 21.20 / 12.69, p95 16.26, max 21.20 |
| 690a §3 "lit frame … +1.7 to +8 ms in all five runs … 195–286 frames" | +1.7 to +8 ms; 195–286 frames | with the committed logs: +3.4, +4.7, +8.0, +5.3, +8.3 ms; frames 194 (win4) to 286 |
| 690a §2 item 1 and gate3 row | "Mesh budget unchanged (8 draws, 1,296 tris, 3 materials)" | on `c91d90d` 8 draws, **1,308 tris** (the lintel adds 12 tris: 1296 + 12); gate2, win5–8, stills and gate3 log 1308; still under 1,600 |
| 690a §1 and §6 "win4..6 re-runs after the 690a follow-up" | all three after the ring change | `win4.log` reports tris=1296 (pre-ring); post-ring stand-alone runs are win5, win6, win7, win8 and the 2 stills runs |
| 690a §2 item 9 "seats and lights at 2.15–2.17 s" | 2.15–2.17 | logs: 2.15–2.19 (gate3 2.19, headless 2.18) |
| 690a §2 item 9, §3, §4, §6, 688 addendum "gate open 899 ms in every run / in all" | 899 ms everywhere | 899 in win1–8, stills, gate1, gate2; **900** headless; **916** gate3 (the gate3 row and the tick/speed table say 899–916/916) |
| 690a §3 "Steady push 2.61 m/s in every run" | 2.61 everywhere | `push_a` 2.61 in every log; the **seat** segment prints 2.61 (win/gate1), **2.67** (gate3), 2.55 (gate2), **3.87** (headless); 2.67 is over the 2.66 bar used for push_a and is not checked there |
| 690a §2 item 8 "(2.0 m in 50 steps × 1/60 s)" | 50 steps | t05 250 ms → t25 1017 ms = 767 ms = **46 steps**; 2.0 / 0.7667 = 2.609 m/s |
| 690a §2 follow-up roof | "was 2.32 × 0.22 × 2.32"; "now 2.32 × 0.22 × 1.05" + lintel "2.32 × 0.16 × 0.22" | code (`b209d4b` and `4cc7d9b`): old roof **2.80 × 0.22 × 2.80**; awning **2.80 × 0.22 × 1.05**; lintel **2.50 × 0.16 × 0.22** |
| 690a §2 line 40 "117 with stills" | 117 | 118 (111 + 7 stills) |
| 690a §3 frames cause table "The bars are unchanged: p95 ≤ 22.2 ms…" and the gate1 section "No bar was changed in 690a" | no bar changed | contradicts the later "Two bars changed in 690a" and `c91d90d`; two bars changed |
| 690a §6 "tick inside 3.16 / 3.17 / 4.09 µs (follow-up 2.53–3.x µs)" | 2.53 µs in the follow-up runs | 2.53 is `probe_gateway` (pre-ring, tris 1296); post-follow-up runs read 2.91–3.10 µs; and the current probe uses 3 × 1000 |
| 690a §7 corrections table "690a measured 3.72 m with the new hold ring" | one value | the normal W push before reload varies: 3.68 (gate1), 3.72 (win2/win3), 3.81 (win1), 3.94 (gate3); 3.77 is the 688 `probe_green.log:343` value |
| `MISSION_STATE.md` | "117/0 with stills"; "06 first person in the nook"; "p95 14.76–17.37 ms, max 19.90 ms, 0 over 22.2 ms in 5 clean runs"; "tick … 90 × 3 batches (inside 3.16–4.09, outside 1.81–2.22)"; "899 ms"; "unlit `#a9894f`"; "no bar raised, no tolerance widened, no check dropped"; "Not proven: … nook interior from the chase camera (roof hides it), unlit ring faint at 9 m"; header gate log `logs/gate1/` | 118/0; **06 is the chase camera at the doorway, 07 is first person**; committed solo logs read p95 14.86–17.37, max 15.52–21.20 (stills-dusk 21.20); the current tick bench is 3 × 1000 (gate3 1.98/1.31; win7/8 3.17/1.82, 3.25/1.73); gate open 916 in gate3; first-pass colour is `#a9894f`, follow-up `#d6ae58`; **two bars were changed**; the later follow-up sentence fixes the roof/ring, but the dusk read is still weak (§4); the green gate is `logs/gate3/` |
| 688 addendum | "gate open 899 ms" | 899 solo/gates 1–2, 900 headless, 916 gate3; the rest of the addendum numbers (1.38 = 1.6 × 0.86, r 0.67, 1.80 m, 0.05 below floor, gap 0.89–1.02, 2.61, 37/0, 38/0, 48/0) hold |
| scan wording (690a §7, 688 addendum, MISSION_STATE) | Words "not clean" | the scan log prints `ROLLSCAN zone=words … all_ok=true` (its `all_ok` ignores corridor bodies) while also printing `corridor_bodies=1` at `(36.9, 0.3, -2.7)`; the record's "not clean" rests on that body, not on the script's verdict line |

### 5.3 Numbers not backed by any log or still
- **"noise ~0.05 µs"** for the 1000-call tick bench: no log prints a noise estimate; the three batch means spread 0.19–0.49 µs (win7/win8/gate3) and the best-batch means vary 0.08–0.32 µs between runs. The separation is still 2–5× the spread.
- **"the window presents at 44 fps"**: derived (1000 / 22.1–22.5 ms); the logs print the means, not a measured fps.
- **"add_prims +4.75/+591.5, +6.42/+853.3, +6.08/+1096.2"** match win1–3, but win1–3 ran at 1920×1044, and later runs read 431.7–1415.3; the budget claim holds, the numbers are not comparable across window sizes.
- **"2.31 m/s with the ring at 0.95 m"** is cited from `trace_body*.log`, not recounted here.
- **"0.05 m below the nook floor"** is backed by the probe PASS line (it prints 0.05), not by an independent height measurement in a log.
- **The 690a §1 "111/0 … re-runs after the 690a follow-up (`win4..6`)"** is wrong as a set (§5.2).
- **The "same launch alone 16.57 ms"** is backed (`probe_gateway.log`, 1280×720), but the claim that it is the "same window" as the 1920×1044 win1–3/win7–8 runs is not.

## 6. Open items: does each block the build?

| open item | state | blocks the build? |
|---|---|---|
| Peaks and Words stand rows `placed: false` | no stand is built in either zone; both sites are not clean (Peaks secret 9.22 m < 10.5 and 0.29 m ground drop; Words trunk r 0.29 at 0.9 m off the line leaves the stone (r 0.55) ~0.06 m clearance and a 0.31 m ground drop) | **No.** The rows are off and the Grove stand is unaffected. They must stay `placed: false` until the sites move. Do not carry a claim that Peaks/Words are ready. |
| Unknown cause of the 44 fps (22 ms) gate presentation | not found; same 1280×720 launch alone reads 16.57 ms, 7 other solo runs read 11.2–16.6 ms (most at 1920×1044) | **Not for the player; yes for the probe.** It is the reason the seat bar was weakened. Until it is found, the seat-frame bar cannot be restored honestly, so the gate's green does not prove the seat frame cost. |
| No physical pad on this host | `Input.get_connected_joypads()` empty; the pad stick path is proved as the shared `move` vector through the `forward` action at 0.35 and 1.0, and touch through injected `InputEventScreenTouch`/`InputEventScreenDrag` | **No, with a named gap.** The stand reads only `explorer.global_position`; the pad feeds the same vector. A real stick's axis deadzone/curve and a real finger are unproven, not broken. |
| No child / no human look | the 2-minute look is scripted; stills are one adult's read; the son has not played | **Yes, for a build that claims noticing is solved.** The plan's own exit gate and the 690 audit asked for a walk before the build. If the next build is the son's test, that test is the walk; say so and keep the claim open. |

## 7. What is still not proven

- That a child walking in from the trail notices the stand and pushes the stone with no words. The stand is off the arrival line (47.0 m, 46.3° off; hidden behind the arch sign until 4 m past the arch). The 2-minute live look is a scripted adult run.
- That the seat frame cost is within the plan's frame budget: the new bar cannot show it (a lit frame up to 2× base + 1 ms and one-off 40–50 ms frames pass), and the 44 fps gate baseline cause is unknown.
- That the unlit ring reads at 9 m at dusk: my read of still 01 is weak (dim rust arc, visible only in a 1:1 crop); noon reads but thin.
- The nook from the chase camera after the awning change in the **live walk**: the live stills 09–11 were taken before the awning change and still show the old roof from above; only probe still 06 (one pose at the doorway, both hours) shows the new inside.
- A physical gamepad stick and a real finger on the thumb pad (shared move vector proven, real events injected).
- The 1200×690 plan size: the gate ran at 1280×720 and the standalone stills/look/smoke runs at 1920×1044.
- Peaks and Words stand sites (not clean; rows off).
- The 2.6 m/s cap depends on the hold ring staying 0.12 m outside body contact (ball r 0.55, child r 0.33, run 6.8 m/s, 1.00 m ring): changing walk speed, capsule radius or `HOLD_EXTRA` moves it.
- The stills/live resolution and the §5 corrections are not fixed in the 690a record yet; this audit does not edit Max's files.
- No build, no export, no campaign, no Desktop; `godot/VERSION` untouched.

## 8. Commit

Audit only: this file (`docs/qa/690b-audit-690a.md`), one commit on `godot-development`, pushed to origin. No game code, probe code, bar or other record changed.
