# 683 — the Meadow lesson reach (why the carry lesson sometimes did not count)

Date: 2026-12-30. Branch `godot-development`. No build, no export, `godot/VERSION` untouched.
Commits (on top of the 681 build `c53d014`): `4e16ba1` (probe print only), `ea3b7db` (the fix),
`7edb804` (probe prints the live reach; still probe + runners). Max's files untouched.

## 1. Reproduction at HEAD (before the fix)

Commit `4e16ba1` = 682's HEAD content + one diagnostic print (`ROUTE_HOLLOW`, probe only, no check
changed). Runner `docs/qa/683/scripts/first-five-683.sh`, windowed D3D12 1200x690, `--qa-first-five
--qa-first-five-budget=240`, fresh data root each run, logs `docs/qa/683/logs/ff-pre-run1..6.log`.

**6 runs: 4 pass / 2 fail** (`first-five-683.txt`). A pass = 0 `^FAIL:` lines; every run exits 1
because the non-gate `beat_gate_pass` is false on both commits (unchanged from 680/681).

| run | child stop dist from hollow | deposit reach | right stone | solved | FAIL lines |
|---|---|---|---|---|---|
| 1 | 0.862 m | 1.35 m | index 0, in hand → delivered | true | 0 |
| 2 | 1.176 m | 1.35 m | index 1 | true | 0 |
| 3 | 1.176 m | 1.35 m | index 1 | true | 0 |
| 4 | 1.176 m | 1.35 m | index 1 | true | 0 |
| 5 | **1.386 m** | 1.35 m | index 2, carrying=2, stone at (11.04, 22.08) = 0.54 m from hollow centre | **false** | 6 |
| 6 | **1.386 m** | 1.35 m | index 2, carrying=2, stone 0.54 m from hollow centre | **false** | 6 |

Failing run 5 and 6 fail the same six checks: `The physical lesson is solved on foot`, `writes its
save flag`, `solved board wears its gold replay ring`, `Zapping the gold-ringed sign starts
practice`, `survives a disk reload`, `reloaded board is still solved and still offers its replay
ring`. Child (11.16, 22.92), hollow (10.97, 21.54), `dy` 0.05.

## 2. Which side was wrong: the game reach (a), not the probe path

- Probe path: `qa_first_five.gd` walks to `fixture + (0, 0.15, 1.1)` with tolerance 0.45 → it stops
  anywhere from 1.10 to 1.55 m from the hollow. That is a child walking straight up to the bowl and
  stopping a step short; all three stopping points (0.86, 1.18, 1.39 m) are normal stand spots.
  `qa_full_campaign.gd` walks to +0.6 (stops 0.6–1.05 m), which is why the full campaign never
  showed this.
- Game reach: the old deposit reach was 1.35 m from the **child's body centre**. Hollow rim radius
  0.76 m, child capsule radius 0.33 m (`godot/player/explorer.tscn`) → touching the rim puts the
  centre at 1.09 m. 1.35 m was 0.26 m beyond touching, less than one child step (0.45 m). In the
  failing runs the child held the right stone at 0.54 m from the hollow's centre — over the mouth
  of a 0.76 m rim — and nothing counted, because the check only looked at her body centre, 3.6 cm
  outside 1.35 m.
- Prompt: the opening-arc cue (a warm gold glow on the right loose stone, shown when the child walks
  up, `prompted=true` in the stills) tells the child "this stone"; the hollow's sockets show where
  it goes. Nothing visual marks a 1.35 m ring; the bowl is touched at 1.09 m. So the counted reach
  disagreed with what the child sees. The probe path was left alone.

## 3. The change (one rule, `godot/world/adventure/lesson_station.gd`, `_tick_carry`)

`reach = rim radius + child body radius + one child step`

| | before | after |
|---|---|---|
| deposit reach from the hollow centre | 1.35 m (`< 1.35`) | `DEPOSIT_REACH = 0.76 + 0.33 + 0.45 = 1.54 m` |
| pickup reach from a loose stone | 0.95 m | `PICKUP_REACH = 0.34 + 0.33 + 0.45 = 1.12 m` |
| constants | hard numbers in `_tick_carry` | `CHILD_STEP`, `CHILD_BODY_RADIUS`, `HOLLOW_RIM_RADIUS 0.76`, `STONE_RIM_RADIUS 0.34` |
| `physical_lessons_smoke.gd` | `gap > 2.30` hard | `gap > PICKUP_REACH + DEPOSIT_REACH` (= 2.66; stronger), 24 PASS / 0 failures |

Invariant held: nearest loose-stone home is 2.80 m from the hollow > 1.12 + 1.54 = 2.66 m, so a stone
cannot be picked up and delivered in one step; the smoke test still shows stones at 4.18, 2.80,
4.18 m and a child at 3.6 m picks up nothing.

## 4. Other stands

- All **27** `"physical": "carry"` lessons in `godot/world/adventure/content.json` (including
  `meadow-color` and the other opening-arc carry lessons) run through `_tick_carry` → they shared
  the fault and get the new rule in the same change. The constants appear in no other live file
  (other hits are old scratch under `godot/build/qa/`).
- **13** `"physical": "step"` and **2** `"physical": "echo"` lessons do not use the hold reach: they
  count when the child stands within 0.78 m of a pad centre (`_tick_step`, `_tick_echo`, unchanged).
  They do not share the hollow/deposit fault and were left alone.
- The other 8 non-physical lessons are untouched.

## 5. Proof

### 6 runs on the fixed tree (commit `7edb804`, fix in `ea3b7db`)

Logs `ff-fix-run1..6.log`; 0 `^FAIL:` lines in all six, `solved=true`, `reach=1.54`.

| run | stop dist | reach | answer | solved | FAIL |
|---|---|---|---|---|---|
| 1 | 1.176 m | 1.54 | 1 | true | 0 |
| 2 | 0.862 m | 1.54 | 0 | true | 0 |
| 3 | **1.386 m** | 1.54 | 2 | **true** | 0 |
| 4 | 1.176 m | 1.54 | 1 | true | 0 |
| 5 | 0.862 m | 1.54 | 0 | true | 0 |
| 6 | 0.862 m | 1.54 | 0 | true | 0 |

Run 3 stopped at the exact pre-fix failing stand (1.386 m, same coordinates) and solved; its
practice walk stopped at 1.374 m (also past the old 1.35) and solved.
Smoke `first_five` (windowed): dist 0.862, solved, FAIL=0.

### Pre-fix runs

The six `pre` runs above are at `4e16ba1` (old 1.35 reach): 4 pass / 2 fail, the same two at
1.386 m failing the same six checks (runs 5, 6) — more than the 3 required.
(An earlier post-fix try of 6 runs had run 1 fail a *different* check — `The route reached the
lesson with injected mouse and W input`, `beat_frames_over_budget: 169`, p95 33 ms — while my
stills probes ran at the same time on the same machine; the lesson itself solved at 0.902 m in that
run. Kept in `docs/qa/683/logs/firsttries/`. The clean six were then run with nothing else
running.)

### Stills: the stand, the prompt and the child at 1.386 m, two hours

Probe `docs/qa/683/scripts/qa_683_reach_still.gd` (windowed D3D12 1200x690, third person, HUD on,
zone caption card held off for framing as in the 680 stills; a new caption still appears by
itself). Child placed at hollow + (0.19, 1.38) normalised x 1.386 = (11.16, 22.92), facing the
hollow; loose stone `blue` (index 1) put in her hand 0.7 s later, no walking. Logs
`reach-fixed-*.log` (tree `7edb804`), `reach-prefix-*.log` (clone at `4e16ba1`).

| still | what it shows | counts? |
|---|---|---|
| `stills-before/reach-dawn-stand.png` | dawn, child 1.386 m from the hollow, right stone glowing gold (the cue), old reach 1.35 | not yet (empty hands) |
| `stills-before/reach-dawn-carry.png` | same spot, stone in her hand, nothing happens, no card, `carrying=1 solved=false` | **no** |
| `stills-before/reach-green-noon-stand.png` | green noon, same stand, same cue | not yet (empty hands) |
| `stills-before/reach-green-noon-carry.png` | green noon, stone in hand, `carrying=1 solved=false` | **no** |
| `stills-after/reach-dawn-stand.png` | dawn, same stand, same cue, new reach 1.54 | not yet (empty hands) |
| `stills-after/reach-dawn-carry.png` | dawn, stone gone from hand, "You did it! First sign solved" card + gold ring, `solved=true ring=true` | **yes** |
| `stills-after/reach-green-noon-stand.png` | green noon, same stand, same cue | not yet (empty hands) |
| `stills-after/reach-green-noon-carry.png` | green noon, "You did it! First sign solved" card + gold ring | **yes** |

In the solved stills the "You did it!" caption card overlaps the child's body (the hat shows above
it); the card is the game's own confirmation. Probe: pre-fix 4 checks / 1 failure each hour (the
counted check), fixed 4 checks / 0 failures each hour.

## 6. Smoke (fixed tree `7edb804`, `docs/qa/683/scripts/run-683.sh`, logs `docs/qa/683/logs/`)

| check | result |
|---|---|
| headless boot `--qa-build-170` | ok=true, **37 checks / 0 failures**, exit 0 |
| windowed D3D12 boot | ok=true, **38 checks / 0 failures**, exit 0 |
| `qa_first_five` (windowed) | FAIL=0, lesson solved at 0.862 m, reach 1.54, exit 1 (beat gate false, as before) |
| `qa_third_person` headless | **54 / 0**, exit 0 |
| `qa_third_person` windowed | **56 / 0**, exit 0 |
| `island_hours_smoke` headless | **290 PASS / 0 failure(s)**, exit 0 (stderr: existing `LandmarkArt: KINDS.book must declare rotor_rest` push_error, not from this change) |
| `physical_lessons_smoke` headless | 24 PASS / 0 failure(s) |

No full gate was run.

## 7. Not proven

- No human walked it; the stands are probe placements and probe walks on one machine (AMD Radeon
  Graphics, D3D12, 1200x690).
- Only one screen size; ultrawide/phone framing of the cue and the cards was not checked.
- Only the Meadow colour carry stand was walked and stilled; the other 26 carry lessons share the
  `_tick_carry` rule by code, not by a run each.
- The step (13) and echo (2) pad reaches were not measured; they use a different rule (0.78 m from
  the pad centre) and were not changed.
- The reach is a circle around the hollow; the child can now deposit from up to 1.54 m even with
  the hollow to her side, not only in front.
- `qa_first_five` still exits 1 on `beat_gate_pass=false` (host frame-time beat, non-gate, same on
  the 681 build).
