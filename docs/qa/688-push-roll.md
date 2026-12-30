# 688 — push-roll: the round stone (Grove stand only)

Date: 2026-12-30. Branch `godot-development`, on top of `ae0e352` plus Max's `fbd6f0f` (687 plan), `d5a97e6` (685 audit) and
`1a1ad2e` (689 audit of 686, which landed while this piece ran). No build, no export, `godot/VERSION` untouched. Max's files untouched.
Elapsed: the 110-minute cap was passed (see "What is not proven"). The record follows
`docs/qa/687-fun-plan.md` §2, §2.1, §4; every difference from the plan is listed in §3.

## 1. What was built

| File | Change |
|---|---|
| `godot/world/roll_stand.gd` (new) | `RollStand`: `Ball` (mesh only, **no collider**), trough (rails, bed, end stops; fixed blocks in 3 MultiMeshes: stone, moss, gold), `Ring`, `Nook` with `Gate` (slab + gold seam, `StaticBody3D` layer 1 mask 0) + `NookWalls` (3 wall boxes, layer 1 mask 0), a gold floor ring and pedestal seed inside. `tick(delta, explorer)`. Group `roll_stands`. |
| `godot/world/adventure/content.json` | `"rolls"` array in `grove` (`grove-roll`, `placed: true`, at `[34,0,4]`, dir `[0,-1]`, length 9.0, nook `[31.4,0,-5]`, kind `root-ball`), `peaks` (`peaks-roll`, `placed: false`), `words` (`words-roll`, `placed: false`). Stations and puzzles untouched. |
| `godot/world/adventure/island_runtime.gd` | `roll_stands` array; `_add_roll_stands()` at build line 583 (after `_add_finds()`); `_tick_roll_stands(delta, explorer)` in `tick()` line 1026 (after `_tick_finds(explorer)`). |
| `godot/world/adventure/adventure_save.gd` | `story_ids["roll-grove"]`, `["roll-peaks"]`, `["roll-words"]` = true (lines 100–102). |
| `godot/tools/qa/qa_roll_stand.gd` (new) | Probe: real W key only, no roll function called; reads the stand from the `roll_stands` group. |
| `godot/tools/qa/run_suite.sh` | Entry `roll_stand|window|tools/qa/qa_roll_stand.gd` (line 41). |
| `docs/qa/688/` | `scripts/` (scans, debug, smoke runner), `logs/`, `stills/`. |

## 2. Clearance scan and site (`docs/qa/688/logs/scan_roll.log`, `scan_roll2.log`)

Headless scan on a throwaway data root, Grove loaded, real colliders (layer 1, plus masks 2/16/128).

| measure | value |
|---|---|
| trough line (plan candidate) | `(34, 4)` → `(34, -5)`, 9.0 m, ring at `(34, -5)` |
| ground along the line, 10 samples | 0.37 → 0.31 m, **spread 0.06 m** (flat) |
| layer-1 bodies inside the corridor box x 32.0–38.6, z −6.4–5.4, 8 m high | **1**: a tree trunk, cylinder r 0.31, h 3.1, at `(35.7, 0.4, -3.1)`, 1.7 m east of the trough line |
| masks 2 (ZapTarget), 16, 128 in the same box | 0 / 0 / 0 |
| other trunks near (2 m grid x 28–42, z −11–7) | `(43.6, 0.6, 5.7)` r 0.45 (9.6 m east) |
| ground at start / ring / nook candidate | 0.37 / 0.31 / 0.37 m |
| from trough mid `(34, -0.5)`: portal `meadow` | 57.6 m |
| stations / puzzles (nearest) | `grove-bramble` 14.7, `grove-f` 21.1, `grove-m` 23.7, `grove-sun` 39.2, `grove-sounds` 53.8, `grove-b` 62.2, `grove-cat` 63.4 |
| secrets (nearest) | `grove-book` 20.8, `grove-between-bell` 30.9, `grove-mushroom` 61.0 |
| nearest ambient-life home | 43.4 m (6 hare homes, 4 bird homes) |
| 686 glide gap | at `(-18.0, -0.4, -10.0)`, 52.9 m from mid |
| spawn → ring / spawn → mid / centre → mid | 50.2 / 47.0 / 34.0 m |
| arrival view | 46.3° off the spawn→centre line at 47.0 m (out of the first view) |

**One change from the plan's candidate, because of the scan:** the east nook `(36.6, -5)` sits 2.1 m
from the trunk at `(35.7, -3.1)`, so the nook was moved to the **west side of the ring, `(31.4, -5.0)`**,
gate facing the ring. The 2 m grid and the probe found no body on that side. The trough line is kept
as planned. Probe re-measure of the whole trough segment (the stone's entire reach) to the nearest
of each: station/puzzle **10.3 m** (`grove-bramble`), portal **54.0 m**, story prompt **16.4 m**
(`grove-book`), glide gap **52.2 m**, ambient-life home **41.1 m**, hourglass **34.3 m**; and 0
non-stand layer-1 colliders in the trough corridor (1.8 × 9.4 m, 1.3 m above ground) and in the
nook interior (1.7 × 1.7 m). Rules checked: station ≥ 8, arch ≥ 6, story prompt ≥ 10.5, glide gap ≥ 6,
ambient home ≥ 4, hourglass ≥ 4.

## 3. Numbers chosen (and where they differ from the plan)

| number | value | why / measured |
|---|---|---|
| trough length | 9.0 m | plan; rails 1.5 m apart (inner clear 1.5 m), rail height 0.14 m (visual only, no collider) |
| ball radius | 0.55 m (diameter 1.10 m) | fits the 1.5 m trough with 0.2 m each side; ring inner radius 0.62 m |
| push speed cap `MAX_PUSH` | 2.6 m/s | plan; measured steady speed **2.37–2.38 m/s** average from hold to 2.5 m (ramp at touch) |
| push rule | the child's own movement along the trough, only when the stone's centre is ahead of her (or behind her when she pushes back) by > 0.30 m | sideways contact does not push it; walking back pushes it back |
| back-face hold | the stand holds the child at `BALL_R + CHILD_R + 0.07` = 0.95 m from the stone's centre while it moves ahead of her (or in front of her when pushing back) | **change from the plan** (the plan let her walk through the stone's spot): with the hold the push is one continuous push, not 2–4 bumps. Measured back-face gap 0.82–1.02 m, never 0.77 m or less; sideways motion stays free, so she walks round it |
| `COAST` | 12 m/s² | not in the plan: the stone stops in ≤ 0.22 m after she lets go, so "stops when she stops" holds; measured s 3.245 → 3.245 over 0.6 s |
| seat radius `SEAT_R` | 0.25 m | measured ring distance at lighting **0.000 m**; the stone snaps to the ring centre |
| gate sink `GATE_SINK` / `GATE_TIME` | 1.65 m / 0.9 s | measured **918 ms** from lighting, drop **1.650 m**; layer goes 1 → 0 halfway; one step (1 frame) under reduced motion |
| tick range | 25 m of the trough mid | measured outside mean 5.93 µs, inside mean 13.67 µs |
| materials | 3 shared: stone `#8a7658`, moss `#6f9a52`, gold `#ffd489` (glow 0.85) | 0 textures, 0 lights |
| ring lit look | ring scales 1.16× in place (same gold) | judged modest — see §7 |
| reduced motion | travel, seat, gate all unchanged; roll spin is a slide (ball rotation stays 0); gate opens in one frame | measured spin 6.22 rad → 0.000 rad, same travel 3.770 m in 1.4 s, gate open in 1 frame |
| sound | **not built** | the plan's soft creak on first touch and chime on seat were not added: no audio clip exists for them, and new clips were outside this piece. The stand only emits `seated` |
| Peaks / Words | rows written, `placed: false` | not built, not scanned |

## 4. Probe: red, then green

`godot/tools/qa/qa_roll_stand.gd`, run headless with throwaway data roots (`docs/qa/688/logs/`).

| run | log | result |
|---|---|---|
| **red**: HEAD content without the `rolls` rows (piece absent) | `probe_red.log` | **3 PASS / 1 FAIL**, exit 1 — `FAIL: The Grove roll stand is in the world (group roll_stands)` after "The child is in control" and "Letterleaf Grove is loaded" passed. Fails for the right reason: no stand exists |
| green, headless | `probe_green.log` | **58 PASS / 0 FAIL**, exit 0 |
| green, windowed, green-noon stills (clean: nothing else ran) | `probe_win_green.log` | **69 PASS / 0 FAIL**, exit 0 |
| windowed, dusk stills | `probe_win_dusk.log` | **67 PASS / 2 FAIL** — both are frame-timing checks, because this run shared the CPU with the smoke batch (see §6); all 67 other checks passed and the 4 dusk stills were saved |

Every check is in the probe; the measured lines it prints (`ROLL688`, `COST688`):

- wrong-side push (walks into the stone from the ring side): stone stays at the trough head (min s 0.000, end s 0.000), 0.0000 m off the line, child held at gap 0.83 m; ring dark, gate shut.
- closed gate: walks straight at the nook, closest 1.48 m from its centre; open gate: walks in to 0.46 m from the centre. Nook holds a pedestal with a gold seed and a gold floor ring (`nook_gold`).
- walk-in push from behind: first move at **0.10 s**; to 3.0 m in one hold (t25 at 1051 ms); 0.0000 m off the line; spin 5.52 rad; back-face gap 0.82–1.02 m; ring still dark mid-trough.
- stop and leave: s 3.245 → 3.245 over 0.6 s after she stops; still 3.245 after she walks 5 m away and waits 1 s.
- back behind it, push to the ring: seats and lights at **2.14 s**; ring distance at lighting 0.000 m (≤ 0.25); gate open fraction at the lit frame 0.000; lit once; ring distance at rest 0.000 m; gate starts at the same millisecond as the light or later; gate open in 918 ms, drop 1.650 m, layer 0.
- reduced motion: normal 3.770 m vs calm 3.770 m in 1.4 s; spin 6.22 → 0.000 rad; seats, ring distance 0.000 m at lighting, gate shut at the lit frame, open in 1 frame, drop 1.650 m, layer 0.
- save: `story["roll-grove"]` true after seating; a fresh `AdventureSave` read from disk keeps it; reload with the flag rebuilds the stone seated, ring lit, gate open and passable; reload with no flag gives a fresh stand.

## 5. Save rule

The save keeps **one thing**: `story["roll-grove"] = true` (the homed flag), allowlisted in
`adventure_save.gd` (`roll-grove`, `roll-peaks`, `roll-words`).

- Before homing, nothing about the stone is saved. Its resting spot between the trough head and the
  ring is not kept: measured — rolled to 3.63 m, left, reloaded → stone back at the trough head (s 0.000),
  ring dark, gate shut.
- After homing, a reload puts the stone seated at the ring, the ring lit, the gate fully down and
  passable. A reload never animates: the gate is already open.

## 6. Cost, measured against the budgets

Clean windowed run, 1280×720, D3D12 on AMD Radeon Graphics, nothing else running (`probe_win_green.log`):

| item | budget | measured | ok |
|---|---|---|---|
| stand meshes | ≤ 10 draws, ≤ 1,600 tris | **8 draws, 1,296 tris** | yes |
| shared materials | ≤ 3 | **3** (stone, moss, gold); 0 textures, 0 lights | yes |
| same view, stand on minus off (child on the path north of the trough, looking down it; 12 on/off pairs, 4 frames apart) | +≤ 10 draws, +≤ 2,000 prims | **+7.75 draws, +1,196 prims** | yes |
| tick inside 25 m, stone live (n = 90) | mean ≤ 50 µs | **mean 13.67 µs, worst 29 µs** | yes |
| tick outside 25 m (n = 90) | 0 stand work | **mean 5.93 µs, worst 11 µs** — the range test and the timing call only | yes |
| frames around the ring lighting and gate sinking (173 windowed frames from the start of the final push) | p95 ≤ 22.2 ms, no new frame over 22.2 ms | before mean **16.54 ms**, lit frame **18.33 ms**, after mean **16.66 ms**, p95 **16.99 ms**, max **18.33 ms**, **0** frames over 22.2 ms | yes |
| gate sink | one-off | lights once (`lit_count` 1, flag saved), gate sinks 1.65 m in 918 ms; the lit frame is **+1.8 ms** over the frames before it and +1.7 ms over the frames after — a small one-off on the lighting frame, **no repeatable spike** | yes |

The dusk windowed run printed p95 28.25 ms, 31 frames over 22.2 ms (before mean 12.06 ms, 222 frames):
that run ran alongside the smoke batch on the same machine, so those numbers are **not clean and
not used**; only the green-noon numbers above are frame claims.

## 7. Stills and the human look

`docs/qa/688/stills/` — windowed D3D12, 1280×720, HUD hidden. `01` is the first-run state (stone at
the trough head); `02`–`04` are the homed state. Stills viewed downscaled to 960 px.

| still | line | verdict |
|---|---|---|
| `688-green-noon-01-trough-from-path.png` | green noon: child on the grass 3.4 m behind the trough head; the big brown root-ball sits in the near end of a straight mown strip with two brown rails; a pale-gold ring glows at the far end, the brown nook box beside it | **reads**: ball ahead, rails lead the eye to the ring |
| `688-green-noon-02-stone-at-ring.png` | green noon, from the same spot: the ball gone from the head, seated in the ring at the far end; the nook beside it shows its dark opening | reads: the ball has travelled to the ring; the distance travelled is obvious |
| `688-green-noon-03-ring-lit.png` | green noon, 3.4 m behind the ring: the ball in the ring, the gold ring brighter and larger around it (1.16×); the open nook doorway on the left, the trunk 1.7 m right | reads: ball in the ring, ring lit; the lit change is modest |
| `688-green-noon-04-gate-open-nook.png` | green noon, 2.1 m in front of the nook: open doorway, the gate slab sunk into the ground, gold floor bars and the gold seed on the pedestal inside | reads: a door that opened; interior is small and plain |
| `688-dusk-01-trough-from-path.png` | dusk: same view; the ball is a dark round silhouette at the near end, the pale-gold ring glows clearly at the far end | reads: the ring carries the eye; the ball is dark but still the only round thing in front of her |
| `688-dusk-02-stone-at-ring.png` | dusk: ball at the ring 9 m ahead, ring lit, nook box on the left | reads: the ball has left the head; the bright ring marks the spot |
| `688-dusk-03-ring-lit.png` | dusk, close: ball in the bright gold ring, open nook on the left | reads: lit ring, seated ball |
| `688-dusk-04-gate-open-nook.png` | dusk, close to the nook: open doorway with the gold seed and floor glowing inside | reads: open, with something warm inside |

**Human look (plain words).** Standing where the child stands in `01` (the path a child walks to
the Grove: the grass north of the trough, the ring in sight), yes — a child who has never read
anything would walk into that stone within a second or two. It is directly in front of her, the only
round thing in the frame, and the two rails run straight from it to the glowing ring, so the ring
reads as where the stone goes without a word. What is weaker: at dusk the stone is a dark blob and
the ring does the telling, not the stone; the moment the ring lights is a modest change (it grows
1.16× in the same gold), and with no chime the seat has no sound to mark it; the opened nook is a
plain box with a little gold in it. Verdict: the push reads; the ring-lit moment and the missing
chime are the named gaps. This is one adult's read of stills from this machine, not a child's test.

## 8. Smoke

Logs: `docs/qa/688/logs/smoke-*.log`, `smoke-summary.txt`, `sum-fix.txt`, `sum-fix2.txt`. Every run used its own
throwaway data root; the headless ones ran while other smoke runs shared the machine, so these are counts,
not frame claims. No full gate was run.

| check | result |
|---|---|
| headless boot `--qa-build-170` | ok=true, **37 checks / 0 failures**, exit 0 |
| windowed D3D12 boot `--qa-build-170` | ok=true, **38 checks / 0 failures**, exit 0 |
| `qa_first_five` (windowed) | **48 PASS / 0 FAIL**, exit 1 — `beat_gate_pass: false` (the beat frame gate, as in 686); this run shared the CPU with the smoke runs |
| `qa_third_person` headless | **54 / 0**, exit 0 |
| `qa_third_person` windowed | **56 / 0**, exit 0 |
| `island_hours_smoke` headless | **290 PASS / 0 failure(s)**, exit 0 |
| `movement_smoke` headless | **17 PASS / 0 failure(s)**, exit 0 |
| `movement_feel_smoke` headless | **16 PASS / 0 failure(s)**, exit 0 |
| `qa_pad_arc` headless | **30 / 0**, exit 0 |
| `qa_touch_arc` headless | **16 / 0**, exit 0 |
| `collision_smoke` (Grove colliders) headless | **103 PASS / 0 failure(s)**, exit 0 |
| `collision_audit` headless | **0 failure(s)**, exit 0 |
| `qa_327_reach` (Grove reachability) headless | **128 / 0**, exit 0 (226 s) |
| `qa_238_secrets` (windowed; Grove sparkle homes and finds) | **83 / 0**, exit 0 (126 s) |
| `qa_ground_sites` headless | **50 / 0**, exit 0 |
| `roll_stand` probe: headless / windowed green-noon | **58 / 0** and **69 / 0** (see §4) |

First smoke attempt: the boot and first-five entries were started with `--script` against scripts that are
not `SceneTree`s, and with a POSIX data path; three entries failed at once with no checks run. They were
re-run the documented way (`--qa-build-170` / `--qa-first-five` with `--qa-out`) and the numbers above are
from that re-run.


## 9. Commits

One commit on `godot-development`, parent `1a1ad2e` (Max's 689 audit of 686, which landed while this piece ran). Files: `godot/world/roll_stand.gd`, `godot/tools/qa/qa_roll_stand.gd`, `godot/world/adventure/content.json`, `godot/world/adventure/island_runtime.gd`, `godot/world/adventure/adventure_save.gd`, `godot/tools/qa/run_suite.sh`, `docs/qa/688-push-roll.md`, `docs/qa/688/` (scripts, logs, stills), `MISSION_STATE.md`. Commit subject: `688: push-roll — Grove root-ball stand, probe, record`. Not pushed by Max's work; this commit is pushed to `godot-development`.

## 10. What is not proven

- No child has tried it. The human look is one adult's read of eight stills and the windowed runs on this machine; the noticing question is still the son's to answer.
- No sound: the plan's creak on first touch and chime on seat are not built.
- The ring-lit change is modest (scale 1.16×, same gold); a child not looking at the ring at that instant may not see it "light".
- The dusk windowed frame numbers are not clean (they ran with the smoke batch); only the green-noon frame numbers are frame claims.
- The push was driven with the W key only. Pad and touch use the same movement stick (`pad_arc`, `touch_arc` pass), but pushing with the pad or touch stick was not driven through this probe.
- Peaks (`peaks-roll`) and Words (`words-roll`) rows are written with `placed: false`; neither site is scanned and no stand is built there.
- No full gate, no full campaign, no build, no export were run.
- The 110-minute cap was passed: the pieces that took the extra time were the windowed cost and still runs, the two smoke runs (the first smoke script was pointed at a POSIX data path and failed three entries, which were then re-run correctly) and the dusk run sharing the CPU.
