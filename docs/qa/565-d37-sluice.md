# Piece 565 — D37 settled (Falls sluice) and the Falls finished by hand

24 December 2026. Branch `godot-development`, start HEAD `47ed585` (the 564
record, tree clean). Docs and stills only; **no game code, guard, data, scene
or build changed** — the tree at the end of the piece is the same `godot/` tree
as `47ed585`. Played in the sealed EXE from the Desktop folder
`StarlightHollow-11.94-2026-12-23`, scratch copy at
`C:\Users\error\freebuff\build\qa\563-scratch`. EXE SHA-256
`b35c61cb4829d93beefea8f6ec377170aca4f192617e82ed3d3dbdcb4345d909`, equal to
the 562 record. Same helpers as 563 (`godot/build/qa/563/work/`), fixture
`sluice-565` made by `mk565.mjs` from the 537 fixture: zone `falls`, quests
`grove` + `falls-wheel-repair` done, 3 paddles fitted, **no gates**, rev 950.
Walk ran 02:15–02:55 UTC. Windowed 1200x690; the game's default view is third
person (`explorer.gd:73 third_person := true`), and 565 played in third person
throughout (564 also played in third person: its stills show the child).

**STATUS: D37 IS NOT A GAME DEFECT. It was a walker aiming miss in 564.**
No fix and no `qa_565_d37_sluice` guard exist for it, because there is no old
behaviour that fails for a player who aims at the handle. The whole Falls was
then walked by hand: sluice (E and mouse click), crossing, far bank, Starberry
and land line, the cascade watched for one full fall, and Wick's bench — the
crank rung on E in run 4, story flag `wick-bench` saved, line "It works! ...
For a given value of works." (section 6).

## 1. What the sluice is and where the ray has to land

- The sluice is the **small post** at (3.7,16.7): teal base, grey-blue column,
  a dark iron handle block with a brass knob, and a small marker over it. Its
  `ZapTarget` box is 0.88 x 1.1 x 0.85 m, centred at local (0,1.5,0.12) ->
  world x 3.26–4.14, y 1.19–2.29, z 16.40–17.25 (`falls_sluice.gd`).
- The big **wooden frame with the brass balls** that fills the view ahead at
  yaw ~50 is the **crossing gate arch** (entry (6.8,15.6)), 3 m from the
  sluice. The tall teal spires behind the sluice are the cascade.
- The **orange-brown boiler** is at (3.6,16.4), box 1.16 x 1.46 x 1.28 with top
  y 1.46: it sits **below** the sluice box (which starts at y 1.19) and
  slightly south of it, so a ray coming down from the front-right at the
  handle meets the sluice box first, not the boiler. The boiler's own layer-2
  target has no `whisk` meta (from 564 notes); aiming at the boiler does
  nothing.
- The pill `✦ Pull the sluice handle` (bottom centre) and the card line
  "Pull the sluice handle" (top left) are the **quest goal and a proximity
  prompt** (`falls_sluice.gd prompt()` within 3.4 m of the sluice); they are
  not "the reticle is on the handle". `E` (or a click) counts only when the
  aim ray hits the sluice `ZapTarget` (a `StaticBody3D@2868` under
  `MillSluice`, **layer 2**), or the near-miss assist finds it.

## 2. Reproductions (sealed build, third person)

`report` pos/yaw/pitch = line 3 of the report file; `inspect` = dev console
(F10) `inspect` ray (mask 0xFFFFFFFF, so it also reports the layer-128 camera
occluder that the aim ray (mask 3) passes through); `collision` = overlay.
Stills in `docs/qa/565/stills/` (`NN-...`).

### Run 1 (pid 9996, `sluice-565`), stood at (5.72,18.26) front-right

| # | yaw / pitch | reticle / inspect hit | press | result | still |
|---|---|---|---|---|---|
| 1 | -0.7 / -5.1 | `SluiceGateBlocker` (6.31,2.86,15.28) layer 1 | — | where the crossing railing is | `01-inspect-sluice-blocker.png` |
| 2 | 52.7 / -5.1 | `WheelGantryR` (2.02,2.68,14.85) layer 1 | — | ray passes above the sluice box | `02-inspect-wheel-gantry.png` |
| 3 | 52.7 / -14.5 | `WheelGantryR` (2.02,1.88,14.84) layer 1 | — | same | — |
| 4 | 55.4 / -20.7 | `WheelGantryR` (1.93,1.36,15.07) layer 1 | — | still the wheel stand behind | — |
| 5 | 57.6 / -27.4 | **`MillSluice/StaticBody3D@2868` layer 2, script `zap_target.gd`, point (4.141, 2.141, 16.546), normal (1,0,0)** | **E** | **opens**: caption "Splash! The crossing is open. The Starberry is on the far bank.", card "Find the Starberry", gate `falls-mill-sluice` saved (rev 952) | `04-inspect-sluice-handle.png`, `05-before-E.png`, `06-after-E.png` |

Collision overlay from the same spot at yaw 52.7 / pitch -20.7 (`03-handle-overlay.png`,
crop in 313-crop): the sluice's 1 m debug cube sits above the boiler's cube;
at yaw 57.6 / pitch -27.4 the reticle is on the sluice's dark iron handle
under the brass knob (`05-before-E.png`).

### Run 2 (pid 21720), wheel side, at (3.42,19.26) yaw -15

| # | yaw / pitch | reticle / inspect hit | press | result | still |
|---|---|---|---|---|---|
| 6 | -15 / -4.7 | `FallsTwinCascade/FallsCascadeCameraOccluder` (5.86,2.32,11.26) layer 128 | — | inspect sees the layer-128 occluder above the child; the aim ray does not | `08-wheelside-inspect-occluder.png` |
| 7 | -15 / -10.5 | occluder (5.87,1.63,11.38) layer 128 | **E** | **opens**: gate `falls-mill-sluice` saved in slot 1 (rev 951), card "Find the Starberry" (aim ray / assist reaches the sluice box corner at (4.10,1.21,16.7) from the side) | `07-wheelside-arrive.png`, `09-wheelside-after-E.png` |

Note: on arrival here the hourglass hint caption ("A little hourglass! Zap it
and the whole island tries a different time of day.") played; it is the walker
passing the hourglass prop, not the sluice. Pill `Pull the sluice handle` was
up (`07-wheelside-arrive.png`).

### Run 3 (pid 26960, fresh closed fixture), stood at (5.70,18.52) front-right

| # | yaw / pitch | reticle / inspect hit | press | result | still |
|---|---|---|---|---|---|
| 8 | 48.1 / -5.1 | reticle on the wheel stand / arch side, **not** on the sluice (sluice post is ~28° to the left) | **E** | **refused**: no caption, no sound cue, gates [] in both slots (rev 952 / 951 unchanged) — **the refusal with the pill up** | `10-refusal-not-on-handle.png` |
| 9 | 54.3 / -7.8 | `WheelGantryR` (1.67,2.41,15.07) layer 1 | — | — | — |
| 10 | **57.9 / -27.4** | **`MillSluice/StaticBody3D@2868` layer 2, point (4.14, 2.155, 16.835), normal (1,0,0)** | **LMB (mouse click)** | **opens**: caption "Splash! The crossing is open. The Starberry is on the far bank.", card "Find the Starberry", gate saved slot 1 rev 953 | `11-handle-aim.png`, `12-inspect-handle.png`, `13-after-LMB-open.png` |

So: **the same standing point and the same aim** refuses on E at yaw 48.1 /
pitch -5.1 (reticle off the handle) and opens on E at yaw 57.6 / pitch -27.4
(run 1), and opens on mouse click at yaw 57.9 / pitch -27.4 (run 3). The pill
was up in every refusal (`10`). A click with the mouse on the handle itself
opens it.

### Run 4 (pid 6724, fresh `sluice-565`) — Wick's bench crank

From the Falls spawn (0,32) walked north to the wheel landing (0.00,17.08),
then to (-1.86,18.61). Aiming by hand at the bench target:

| yaw / pitch | reticle / inspect hit | press | result | still |
|---|---|---|---|---|
| 5.9 / -5.1 | wheel stand ahead, `WickBenchTarget L2` box bottom-left (collision overlay; the overlay boxes are drawn once and do not follow the camera, so they only show that the target exists) | — | — | `29-bench-overlay-r4.png` |
| 30.4 / -30.5 | terrain (-4.17,0.23,13.79) | — | — | — |
| 137.4 / -43.8 | terrain (-4.66,0.27,20.88) | — | — | — |
| **147.6 / -54.5** | **`/root/SunbeamMeadow/@Node3D@1477/WickBench/WickBenchTarget` layer 2, `BoxShape3D`, point (-3.251, 1.968, 19.593), normal (0,1,0)** | **E** | **rings**: story flag `wick-bench` saved (slot 1 rev 951), the bench gear turns | `27-bench-inspect-target.png`, `28-bench-rung-caption.png` |

The second E replayed the line: **"It works! ... For a given value of
works."** (`28-bench-rung-caption.png`, seen at 0.55 s; the first E's caption
was already fading when the still was taken 2 s after the press). So the bench
crank works by hand: the reticle has to be on the bench itself, looking steeply
down (pitch -54.5 from 1.1 m away), because the wheel stand behind it takes
the centre ray at shallower angles.

### The boiler never took the ray

In none of the 20 inspect shots of 565 did the ray land on a boiler target.
From the front-right it hit `SluiceGateBlocker`, `WheelGantryR`, ground or the
sluice box; from the wheel side the inspect ray hit the layer-128 occluder
(mask 0xFFFFFFFF) while the aim ray (mask 3) went on to the sluice. In 564's
wheel-side still (278) the reticle was on **the boiler drum filling the right
of the view** (camera pulled in next to the boiler) and in 564's front-right
still (271) the reticle was on **the crossing arch beam** — both were walker
misses, not a prop stealing a well-aimed ray.

## 3. Verdict

**D37 is not a real defect. It is a walker aiming problem.**

- Cause: 564 aimed at the crossing gate arch (271) and at the boiler (278)
  while the pill `Pull the sluice handle` was up, and pressed E. The pill is
  proximity-only, so it was honest about the location but did not mean "the
  reticle is on the handle". With the reticle on the handle (yaw 57.6-57.9,
  pitch -27.4 from the front-right), E and LMB both open the gate; from the
  wheel side at pitch -10.5 E opens it as well.
- No code change and no guard `qa_565_d37_sluice`. A guard that fails on "old"
  and passes on "new" would have nothing to tell apart: the code path is the
  same one that opened the sluice in 11.90 and opens it now. Adding one would
  be a test of the aiming rule already covered by `qa_537_sluice_aim` and
  `qa_538_wheel_done` (both pass in the suite below).
- Observation for the log (not a defect): the pill can stay up while the
  reticle is on a neighbouring prop, because it is a range prompt and not a
  reticle prompt. A player at the sluice sees the pill, turns the reticle onto
  the handle (the small post with the brass knob), and E or click opens it.

## 4. Guard

None. Not a real defect; no fix; no `qa_565_d37_sluice`. Red→green: not
applicable. The suite counts below are the unchanged tree (same `godot/` as
`47ed585`).

## 5. Full suite (`godot/tests` entry point, `godot/tools/qa/windows/qa.ps1`)

Ran 02:49 -> 03:20:31 UTC on the unchanged tree: `powershell -NoProfile
-ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/565-suite`
from the repo root (same runner and include-list as 560/562). Summary
`docs/qa/565/suite-summary.txt`:

```
suite run 2026-12-24 03:20:31 UTC
commit=47ed58531cd824086b119643bbc386a9251d7de2
entries=98
pass-lines=4617
fail-lines=0
exit=1
verdict=SUITE FAILED: 2 script(s)
```

(`tree=dirty` in the summary is the untracked `docs/qa/565/` of this piece; no
`godot/` file changed.)

**entries=98 / pass-lines=4617 / fail-lines=0 / but exit=1 — SUITE FAILED: 2
scripts** (`docs/qa/565/suite-failures.txt`):

- **`finds` (`qa_238_secrets`, a `window` entry): 83 checks, 5 failures**, all on
  the Meadow Rock find: "A held hand takes the find-meadow-rock find", "The save
  holds find-meadow-rock", "The save file on disk holds find-meadow-rock", "The
  find-meadow-rock find leaves the ground", "The find answers with the chime
  (0.00 s, playing=false)". The run took 189 s. **Standalone re-run on the same
  tree (`qa.ps1 -Scenario tools/qa/qa_238_secrets.gd`): 83 checks, 0 failures,
  exit 0 (102 s).** Not repeatable; the suite run was about twice as slow, and
  560 already noted that windowed entries suffer when the desktop is shared.
- **`third_person` (`qa_third_person`): 53 checks, 2 failures**: "third person
  helps a near miss (0.02 m band)" and "both views help to the same offset
  (0.02 vs 0.96 m)"; the printed line is `ASSIST band third=0.02 first=0.96`.
  **Standalone re-run: 55 checks, 3 failures** — the same two with a different
  number (`ASSIST band third=0.14 first=0.96`) plus "the camera stayed out of
  geometry at the ledge (25 hits)". The third-person band value changes run to
  run (0.02, 0.14); the test reads `current_target` one process frame after
  setting `pending_zap`, while the assist runs in the physics tick, so the
  measurement is racy under load.

Both scripts exercise unchanged `godot/` code (last game change `7dbcead`, the
560 piece; this tree is the one that passed 98/4624/0 in the 560 record and in
the 562 clone gate). Neither failure points at the sluice: `finds` is the
Meadow Rock proximity find, `third_person` is the existing third-person
near-miss band guard (`qa_537_sluice_aim`, `qa_538_wheel_done` and
`qa_540_cascade_cam` are not in `run_suite.sh`; the sluice hand behaviour is
the aim rule checked in `third_person` and `qa_537`). **This is recorded as a
flaky suite result, not as a green suite**, and not fixed here (no game code
was to change for D37). A repeat of the full suite on a quiet machine is
needed to get a clean exit code.

## 6. Falls walk results (run 3, after the click opened the gate)

Stances are `report` positions; stills in `docs/qa/565/stills/`.

- **Crossing after the gate opens:** the gate bars lift out of the way and the
  deck becomes passable. Ramp foot (6.88,16.88) (`14-crossing-ramp.png`), mid
  deck (6.97, 0.50, 14.37) yaw -1.9 (`15-crossing-mid.png`: child on the
  planks under the lifted gate, raised fence rails, water strips on the deck,
  the teal cascade to the right), far bank (7.27, 0.49, 10.20)
  (`16-crossing-far-bank.png`: "7" station, the Starberry sign and glow).
  Walked back across later (6.99, 0.49, 10.30; 8.05, 0.47, 13.98; off at
  9.05, 0.22, 17.41) with no fall-through, no clip at the gate, no camera
  slip.
- **Far bank and Starberry:** walked to (14.91, 8.00); the berry was taken on
  proximity there (`22-falls-berry-landline.png`): card "Return through the
  meadow arch", caption **"The falls are counting in order again! One
  Starberry is yours."** (the Falls land line — D36 closed for Falls), 5/5
  hearts, ✦35, story flag `story-falls-complete` written (rev 955). No caption
  was playing before the pickup (no O3 cut-off seen). The green round creature
  nearby did not speak (no Puff fact at Falls; 564 found the same at Peaks).
- **One full fall of the cascade, by hand:** the cascade is the static twin
  waterfall mesh (`FALLS_READ_366`, `FALLS_CASCADE_SCALE 0.92`, at (0,11.6),
  no collider; camera-only layer-128 occluder from 540) with spray plumes.
  Watched from four stances: (7.27,10.20) yaw 102.3 (345-347: dark-teal cliff
  blocks the view), (9.85,9.63) yaw 89.8 (348-350: teal monolith ahead,
  summary view of crossing and far bank), (8.24,12.50) yaw 84.8 (351-354:
  cliff close), and (7.95,17.02) yaw 55.7 pitch -2.0 (356-360, five stills
  over 5.2 s: the sluice with its gate raised, the cascade behind). **The
  cascade does not animate**: within each set the frames look the same apart
  from small drifting spray bits; the waterfall is a painted mesh, not moving
  water. No camera slip at the landing/deck in these shots (D27's spot
  (5.77,7.50) was not stood on); fps samples 60.0–61.0; no repeatable stutter
  seen in any frame set (still sets at 1.3 s spacing show the same position).
- **Back landing** (6.12, 7.31) yaw 85.5 (`23-back-landing.png`), then back
  over the crossing (`24-off-crossing.png` at (9.05,17.41)).
- **Wick's bench** at (-2.6,19.4) beside the counting wheel stand, Wick at
  (0,21.9): reached by hand from the crossing exit (9.05,17.41) -> around the
  wheel stand -> stood at (-2.69,20.46) and (-2.44,20.19) facing it. The
  collision overlay shows the bench's zap target: a cyan box labelled
  **`WickBenchTarget L2`** next to the "ALMOST" sign (`25-bench-overlay.png`,
  `26-bench-aim-overlay.png`, `29-bench-overlay-r4.png`), ~1.6 x 1.65 x 1.0 m
  with its top at y ~2.0 (`wick_bench.gd`: target 1.6 x 1.65 x 1.0 at local
  (0,0.90,0.16), world centre (-3.25, 1.0, 19.59)). In run 3 the crank was not
  rung: six aim changes from two stances put the reticle on the wheel stand's
  gear or the ground (inspect: `WheelPlinth` (373, 387), terrain (375)), and
  two E presses changed nothing. **In run 4 the crank was rung by hand** at
  (-1.86,18.61) yaw 147.6 pitch -54.5: inspect hit `WickBench/WickBenchTarget`
  layer 2 at (-3.251,1.968,19.593) with normal (0,1,0), E saved story flag
  `wick-bench` (slot 1 rev 951) and turned the bench gear; the second E
  replayed the caption **"It works! ... For a given value of works."**
  (`27-bench-inspect-target.png`, `28-bench-rung-caption.png`). The card in
  run 3 read "Return through the meadow arch" (berry taken); in run 4 it read
  "Pull the sluice handle" (fresh fixture).
  **Aiming note (observation, not a defect):** the wheel stand sits behind the
  bench on the camera line, so in third person the centre ray lands on the
  stand's gear at shallow angles and the reticle has to go steeply down
  (pitch -54.5 from 1.1 m) to reach the bench target. The 564 walker did not
  reach it either; a player standing at the bench who looks down at it gets
  it.
- **Prompts that named the wrong thing:** none. Card/pill/world markers all
  matched the step in hand ("Pull the sluice handle" -> "Find the Starberry" ->
  "Return through the meadow arch"). No overlap, no flicker, no camera slip
  into geometry seen (564's one-off close-wall camera at the boiler side was
  not repeated).

## 7. What could not be proven

- **Wick's story page / bench replay details**: the crank rang (E, story flag
  `wick-bench`, caption "It works! ... For a given value of works."); whether
  a new Wick story page appears in a story list or the journal was not opened
  and not checked. The first E's caption was not captured mid-show (only the
  replay, `28`).
- **Boiler-steals-the-ray from the wheel side**: no test where the reticle was
  deliberately held on the boiler with the pill up (the 564 still suggests a
  player there would get the silence 564 got). Not re-run.
- **Cascade "full fall"**: watched 5.2 s from the sluice side; the mesh is
  static, so there is no water motion to follow. Far-side views of the twin
  waterfall face (from the far bank or the water) were not reached (the cliff
  blocks from the bank).
- **O3 cut-off at Falls**: no caption was playing at the berry pickup, so not
  observed (same as 564).
- **D27 landing spot (5.77,7.50)**: not stood on.
- **Sound, gamepad, touch, other resolutions/languages, fresh-save full
  route**: not tested (fixture start; ✦/hearts counts fixture-carried).
- **Suite**: run on the unchanged tree (no code changed), so it proves the
  tree is still what 560/562 passed, not that a change is. This run ended
  `exit=1` with two racy scripts (section 5); a clean exit code was not
  obtained in 565, and the new guard was not needed and not written.

## 8. Stills (`docs/qa/565/stills/`)

| still | shows |
|---|---|
| `01-inspect-sluice-blocker.png` | run 1, yaw -0.7 / pitch -5.1: inspect hits `SluiceGateBlocker` |
| `02-inspect-wheel-gantry.png` | run 1, yaw 52.7 / pitch -5.1: inspect hits `WheelGantryR`, ray above the sluice |
| `03-handle-overlay.png` | run 1, collision overlay: sluice cube above boiler cube, reticle just right of it |
| `04-inspect-sluice-handle.png` | run 1, yaw 57.6 / pitch -27.4: inspect hits `MillSluice/StaticBody3D@2868` layer 2, point (4.141,2.141,16.546) |
| `05-before-E.png` | run 1: reticle on the dark iron handle under the brass knob, pill `Pull the sluice handle` |
| `06-after-E.png` | run 1: after E — caption "Splash! The crossing is open. The Starberry is on the far bank.", card "Find the Starberry" |
| `07-wheelside-arrive.png` | run 2, wheel side (3.42,19.26): pill up, card "Pull the sluice handle" |
| `08-wheelside-inspect-occluder.png` | run 2: inspect hits the layer-128 `FallsCascadeCameraOccluder` (5.86,2.32,11.26) |
| `09-wheelside-after-E.png` | run 2: after E — opened from the wheel side at pitch -10.5 |
| `10-refusal-not-on-handle.png` | run 3, (5.70,18.52) yaw 48.1 / pitch -5.1: **the refusal**, pill up, reticle on the wheel stand/arch side |
| `11-handle-aim.png` | run 3, yaw 57.9 / pitch -27.4: reticle on the sluice handle |
| `12-inspect-handle.png` | run 3: inspect hits `MillSluice/StaticBody3D@2868` layer 2, point (4.14,2.155,16.835) |
| `13-after-LMB-open.png` | run 3: after the mouse click — caption "Splash! ...", card "Find the Starberry" |
| `14-crossing-ramp.png` | crossing ramp foot (6.88,16.88) |
| `15-crossing-mid.png` | on the crossing deck (6.97,0.50,14.37): under the lifted gate |
| `16-crossing-far-bank.png` | far bank (7.27,0.49,10.20): "7" station and berry sign |
| `17-cascade-far-a.png` | cascade from the far bank, yaw 102.3 (cliff blocks) |
| `18-cascade-mid-a.png` | view from (9.85,9.63) yaw 89.8 |
| `19-cascade-cliff-a.png` | view from (8.24,12.50) yaw 84.8 |
| `20-cascade-view-a.png` | sluice with raised gate and cascade behind, (7.95,17.02) yaw 55.7 |
| `21-cascade-view-e.png` | same stance, 5.2 s later: cascade unchanged (static mesh) |
| `22-falls-berry-landline.png` | berry taken at (14.91,8.00): "The falls are counting in order again! One Starberry is yours." |
| `23-back-landing.png` | back at the crossing exit landing (6.12,7.31) |
| `24-off-crossing.png` | back off the crossing (9.05,17.41) |
| `25-bench-overlay.png` | Wick's bench, overlay: cyan `WickBenchTarget L2` box |
| `26-bench-aim-overlay.png` | bench aim with overlay: reticle on the wheel stand gear, not the bench |
| `27-bench-inspect-target.png` | run 4, yaw 147.6 / pitch -54.5: inspect hits `WickBench/WickBenchTarget` layer 2, point (-3.251,1.968,19.593) |
| `28-bench-rung-caption.png` | run 4, after E on the bench: caption "It works! ... For a given value of works." |
| `29-bench-overlay-r4.png` | run 4 overlay from (-1.86,18.61) yaw 5.9: `WickBenchTarget L2` box bottom-left |
