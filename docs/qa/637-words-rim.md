# Piece 637 — bring the Words sky lantern payoff inside the playable rim

Branch `636-onboarding` off `cb1e407`, worktree `build/worktrees/636-onboarding`.
No build, no export. `godot/VERSION`, `MISSION_STATE.md`, `docs/qa/build-*`
untouched. Main tree untouched (High is building 11.111 there).
Evidence: `docs/qa/637/` (`stills/`, `logs/`).

## 1. The problem (piece 636 evidence)

- The child walked the Words waypoints and stopped at `(-36.99, -0.72, -28.46)`,
  0.44 m in front of `RimWall/RimWall_col` at `(-37, 0, -29)`.
- The Words rim outline (96 points, `RIM_WALL_ZONES`) has its nearest point to
  the old lantern ground point `(-38, -38)` **7.50 m** away, at `(-35, -31)`;
  `(-38, -38)` is outside the rim.
- `starlight_lantern.gd:_check_route` lights the lantern at a gap under
  **5.0 m** from `DEST`. So the payoff could not be reached on foot.

## 2. What I chose and why

**Moved the payoff point and the plinth inside the rim** (`DEST` from
`(-38, -38)` to `(-34, -27)`). The rim wall is **not opened**.

- Why this and not opening the rim: an opening needs new floor, step or rail
  geometry and a change to the walkable collision at a cliff edge, which is the
  exact place piece 241 built the wall to stop a fall. Moving the point is one
  constant: the rim wall, the walkable mesh, the collision layers and the
  fall-out protection stay exactly as they were.
- Why this point: `(-34, -27)` is on the straight walk from the Words arrival
  toward the lantern (the old waypoint line was `(-34, -16)` then south), 11.70 m
  from the old point, and **2.83 m inside the rim outline** (the rim chamfer
  runs along `x + z = -66`), so the 2.65 m plinth base fits inside the rim.
  Ground there: island `_ground_at` -0.33 m, world `height_at` -0.85 m.
- The look: the sky lantern and its pylon stay at `SKY (-38, 34, -38)`, so the
  landmark in the sky does not move. The plinth (gold socket dais, deco only,
  no collider) now stands on the grass ahead of the lantern column, where the
  child walks. Same trigger radius (5.0 m), same `star-lantern-lit` flag, same
  payoff (ring, sparkles, beam, `opening-lantern-lit` line), same sound.

One constant changed in `godot/world/adventure/starlight_lantern.gd`:
`const DEST := Vector2(-34.0, -27.0)` (was `(-38.0, -38.0)`). Every use reads
`DEST`: the plinth position, `_check_route` gap and the 17.0 m near line,
`destination_ground()`.

Probe changes:
- `qa_opening_loop.gd`: the last walk leg now goes to
  `game.star_lantern.destination_ground()` (the payoff point) instead of the old
  ground point `(-38, -35)`, which the rim wall makes unreachable. The look
  target `DESTINATION (-38, 34, -38)` is unchanged.
- `qa_opening_loop.gd`: added `_complete()` at the end of `_scenario()`. It never
  called it, so its own end guard always failed — the same probe bug as
  `qa_first_fifteen.gd` in 636; the second of the two 636 reds was this, not an
  abort.

## 3. Walk proof (`qa_637_words_rim.gd`, `logs/walker-637.log`, 13 / 0)

The probe starts where the Words arch drops the child, `(0, 0, 32)`, with the
wick in the save (the Grove half is walked with real input by
`qa_opening_loop`), and holds real forward input to the payoff:

- Walk from Words arrival to the payoff: **11.3 s**, 66.7 m of path, stopped at
  `(-33, 0, -26)`.
- **Final gap to the lantern heart (DEST): 1.45 m** — inside the 5.0 m reach.
  `star-lantern-lit` set on the walk, no button. (The other run: 11.8 s, same
  1.45 m.)
- Smallest rim gap along the whole walk: **3.34 m** (607 samples, never
  outside the rim).
- Plinth at `(-34, -1, -27)` rounded, **2.83 m inside the rim**.
- Push test at the payoff point: 2.5 s holding W straight at the old point
  `(-38, -38)` over the rim. The child stopped at `(-35, -31)`, rim gap 0.33 m,
  **never outside**, minimum y -0.66 m against plinth y -0.33 m, on the floor
  all 150 frames. The rim wall holds.
- `RIM_WALL island=words points=96 walls=1`; sky lantern still at
  `(-38, 34, -38)`.

**Can a child still fall out near the fix?** No. The rim wall and the walkable
mesh are untouched, there is no opening, and the push test shows the wall holds
a child running straight at the old spot. The only new thing at the payoff is
the plinth (no collider, no hole). Before this piece the child could not get
there at all; now the walk stays at least 3.34 m from the rim.

## 4. Stills (1920x1050, same pose)

`docs/qa/637/stills/637-payoff-before.png` and `637-payoff-after.png`.
Pose: child at `(-34, 0, -18)`, looking at `(-36, 2.5, -31)` (child placed at
one fixed pose so the camera is identical). Logs: `logs/still-before.log`,
`logs/still-after.log` (`plinth=(-38, 1, -38)` before, `(-34, -1, -27)` after,
`sky=(-38, 34, -38)` in both).

Seen in the downscaled previews: the lantern column, the sky and the HUD are the
same in both. After, the plinth's gold socket ring stands on the grass ahead of
the lantern column (a small gold ring just above the caption card); before, that
spot is empty grass and the plinth sat beyond the rim behind the pedestal.
Limits: the plinth reads small at that distance; an earlier pair looking steeply
up at the lantern showed no visible difference and was dropped. Only these two
stills were viewed.

## 5. Checks (all in `docs/qa/637/logs/`)

| Check | Result | Notes |
|---|---|---|
| `qa_637_words_rim.gd` (new) | **13 / 0** | walk 11.3 s, gap 1.45 m, min rim gap 3.34 m, push held |
| `qa_637_still.gd` (new) | **1 / 0** | before and after stills |
| `qa_first_fifteen.gd` | **20 / 0** | unchanged |
| `qa_495_first_guide.gd` | **91 / 0** | unchanged |
| `qa_579_vines_pointer.gd` | **12 / 0** | unchanged |
| `qa_327_reach.gd` | **128 / 0** | `REACH327_SUMMARY taken=126/126 failures=0` |
| `qa_541_cam_occluders.gd` | **11 / 0** | refresh scheduled (never `STARLIGHT_QA_NO_MERGE=1`) |
| `qa_636_first_fifteen.gd` | **11 / 0** | unchanged |
| `island_hours_smoke.gd` (headless) | **290 pass / 0 failure** | matches baseline |
| `qa_opening_loop.gd` | **4 runs: 36/12, 35/11, 25/5, 35/12** | see below |

### Where the 2 reds of `qa_opening_loop` now stand

- (a) `The measure walks the last open path to the sky lantern` — **PASS in all
  four runs**. The walk reaches the payoff: `LANTERN_AT_DEST ... lit=true
  payoff=true ... player=(-33.9, -0.3, -25.4)`; cold start to payoff 95.3 s,
  97.1 s, 111.8 s (was 95.3 s in 636 at the abort).
- (b) `the probe reached its own end` — **PASS**. It was the probe's own missing
  `_complete()`; added. No expectation was relaxed.
- With the abort gone the probe now runs further than any run since 11.19 and
  shows reds that were hidden behind the early return:
  - `The destination is projected on screen at the first third` and `... at the
    second third`: **pre-existing probe drift on an unchanged sky target**, not
    637: the 636 after log (`docs/qa/636/logs/after-opening_loop.log`) has the
    same numbers (`screen=(344,743) rect=false`) for the unchanged sky target
    `(-38,34,-38)`. 11.19 had them true. Left red; the tolerance was not tuned.
  - `PAYOFF_COST audio=1133.7 / 1259.7 / 1757.4 ms` and payoff frames of
    1159 / 1287 / 1811 ms in every run: the host is running two other Godot
    builds (High's 11.111, 0.8–1.3 GB). Other frames stalled 0.6–5.5 s. This is
    the host, not a 637 change (the audio step is untouched); **not re-measured
    on a quiet host**. **The payoff frame-budget and payoff audio-step numbers
    in these runs are not usable because two Godot builds were running; they
    will be re-measured on a quiet host after 11.111 is sealed.**
  - Chapter 2 (Meadow's return lantern): the ask/hint captions are overwritten
    by ambience lines under the stalls, and the probe still expects the old
    "press e" and a single zap while the game's hint now reads `Point at the
    little lantern and hold E. Keep your hand there until it catches.`
    **Stale probe against the hold-E lantern** (also hidden behind the abort in
    636). Fixed in the follow-up patch below.
  - Run 3 aborted the chapter-2 walk back under a stall; runs 1 and 4 reached
    chapter 2.

So after 637, chapter 1 of `qa_opening_loop` is green (walk, payoff, handoff,
reload, route ledger); the probe as a whole is still red on its chapter-2 and
projection sections and on the host-hitched frame-budget check.

## 6. Not proven

- No person has played this; no hand or ear check. One walker run each
  (two for `qa_637_words_rim`), one still pair.
- `qa_opening_loop` did not get a clean quiet-host run; chapter-2 reds are not
  separated from the stale "press e" / single-zap expectation.
- The plinth's look at the new spot was judged from one downscaled 1920x1050
  pair, not in motion and not from other approaches.
- The old diagnostic `qa_636_words_walk.gd` still measures against the old point
  `(-38, -38)`; it is the 636 artifact and was not re-run.
- Pad and touch paths were not re-run for the payoff (no input change made).

## 7. Files changed

- `godot/world/adventure/starlight_lantern.gd` — `DEST` moved to
  `(-34.0, -27.0)` with the 637 comment.
- `godot/tools/qa/qa_opening_loop.gd` — last walk leg uses
  `destination_ground()`; `_complete()` added.
- `godot/tools/qa/qa_637_words_rim.gd`, `qa_637_still.gd`, `qa_637_scan.gd` —
  new probes.
- `docs/qa/637-words-rim.md`, `docs/qa/637/`.

## 8. Follow-up patch: the `qa_opening_loop` chapter-2 pin (not re-run yet)

**The stale pin was hiding a real gameplay change.** The chapter-2 lantern in
`meadow_lantern.gd` no longer pays on a single zap: it is a **hold** — aim at
the paper and keep the zap button down for `HOLD_TIME` 1.1 s while the ember
climbs; a tap sparkles and does nothing (`zapped` is not connected). The payoff
then sends a flame across the meadow for `FLIGHT_TIME` 1.8 s and the first
sleeping return lantern wakes on arrival, not on the press. The probe still
tapped E once, expected the caption to say `press e`, and read `awake` on the
frame after the tap. So "a single zap pays off the second ask" could never
pass on the current game, and it was not a 637 regression.

What the probe checks now (`godot/tools/qa/qa_opening_loop.gd`, parse-checked
with `--headless --check-only`, exit 0):

- Ask caption pinned to `game.hud._device_words(lantern.ASK_LINE[1])`; hint
  caption pinned to `game.hud._device_words(lantern.HINT_LINE[1])`
  (`Point at the little lantern and hold E. Keep your hand there until it
  catches.`, through the same HUD device-word helper as `qa_495`, so a pad or
  touch read goes through it too — the helper leaves `E` as it is). Both use a
  bounded wait for the caption to show the queued line instead of reading on
  the trigger frame.
- The hint must equal the device-word hint line and differ from the device-word
  ask line (the escalation check, kept).
- The payoff step is a real hold: `_real_hold_at()` keeps KEY_E down for
  `HOLD_TIME + 0.5` s with the aim on the paper, up to 6 attempts.
- The sky-lamp check waits up to 300 frames for the flame to land
  (`has_meta("awake")`), then checks the lamp count: 2 sleeping return
  lanterns, exactly 1 awake.
- Every old check is kept: ask triggered, ask visible, hint arrived without a
  second action, hint visible and not the ask, payoff, first sky lamp awake,
  story flag, disk checkpoint, reload keeps it, a lit lamp cannot pay twice.
  The payoff check text now says "A real hold pays off the second ask".

Not run at that commit: `qa_opening_loop` itself. It needs the quiet host; run
it after High's 11.111 build stops. Everything in section 5 about the loop
probe stays as measured on the loaded host. The quiet-host run is in section 9.

## 9. Quiet-host run of `qa_opening_loop` (27 December 2026)

Run once, alone, on `636-onboarding` at commit
`08e6b3543854433548a562ecb87fdcecf3489d6d` (the tree with the re-pinned
chapter-2 probe and the hold-E lantern code). Checked first: `tasklist
/FI "IMAGENAME eq Godot*"` reported no Godot task running. The sealed 11.111
build, the Desktop and the stamped clone were not touched.

- Started about 20:27 UTC, finished **2026-12-27 20:30:01 UTC**, 165 s wall
  (probe self-report 160 s).
- Exact command (windowed, D3D12, 1200x690, Dummy audio driver):
  `STARLIGHT_QA_TAG=after637 /c/Users/error/freebuff/projects/StarlightHollow/.toolchain/Godot_v4.7.2-stable_win64_console.exe --audio-driver Dummy --rendering-driver d3d12 --windowed --resolution 1200x690 --qa-no-focus-pause --path /c/Users/error/freebuff/projects/StarlightHollow/build/worktrees/636-onboarding/godot --script res://tools/qa/qa_opening_loop.gd`
- Log: `logs/opening_loop-quiet-host.log`, summary
  `logs/opening_loop-quiet-host-summary.txt`.
- Result: **exit 1, 36 checks, 4 failures** (32 `PASS:` lines, 4 `ERROR: FAIL:`
  lines). Log line: `QA qa_opening_loop: 36 check(s), 4 failure(s), 160 s`.

### What passed now

- Chapter 1 is green: popup, walk, payoff without a button
  (`LANTERN_AT_DEST ... lit=true payoff=true player=(-33.89, -0.31, -25.38)`),
  payoff +5 s handoff (3 checks), disk checkpoint (2 checks), cold-start
  chapter-1 time **85.8 s** (`OPENING_LOOP_SIM seconds=76.7 wall=85.8 gap=9.1`),
  route checks (14 interactions, max step 0.11 m, 0 fall rescues, 0 forced
  frames).
- The re-pinned chapter-2 section passes its hold and payoff half:
  `Approaching the little lantern triggers the second ask` PASS;
  `Standing at the lantern escalates to a hint without a second action` PASS;
  hint caption pinned and equal to
  `Point at the little lantern and hold E. Keep your hand there until it catches.`
  PASS; `A real hold pays off the second ask` PASS; first sleeping sky lantern
  awake PASS; `awake 1 of 2` PASS; story flag, disk checkpoint, reload and
  "cannot pay twice" PASS. `CHAPTER2: seconds=136.5 ask=true ask_visible=false
  hint=true hint_visible=true payoff=true`.
- `The destination is projected on screen at spawn`: **PASS**,
  `DESTINATION_SPAWN: visible=true screen=(336,76) rect=true frustum=true
  behind=false occluded=false`.
- `The probe reached its own end` / route ledger pass (no abort).

### The 4 remaining reds (measured, left red, no tolerance tuned)

1. **Projection at the first and second third** (pre-existing drift on the
   unchanged sky target, same as section 5):
   - first third: `DESTINATION_ONE-THIRD_GROVE: visible=false screen=(320,757)
     rect=false frustum=false behind=false occluded=false` — red.
   - second third: `DESTINATION_TWO-THIRDS_WORDS: visible=false
     screen=(319,759) rect=false frustum=false behind=false occluded=false` —
     red.
   - Both points project at y ≈ 757–759, below the 690-pixel-high window, so
     they are off screen at those checkpoints. The probe still expects them on
     screen; `destination={"one-third Grove":false,"spawn":true,"two-thirds
     Words":false}`. Same red as 636, not caused by 637.
2. **Chapter-2 ask caption**: `The second ask is visible in words on screen`
   FAIL — after the bounded 300-frame wait the caption read
   `Choose a glowing arch. Each one leads somewhere new.` instead of
   `This little lantern is dark too. Point at it and hold, and its light will
   climb up to the sleeping one.` The ask itself fired (`asked_once=true`) and
   the hint later showed and escalated; only the ask text was not on screen
   when the probe looked (an ambience line took the caption). Left red.
3. **Payoff frame budget**: `The lit payoff has no frame over budget (max
   660.1 ms)` FAIL — `PAYOFF_FRAME max=660.13 over_budget=3 samples=624`, with
   `FRAME_SLOW ms=660.13 process=15.80 draws=121 ... zone=words lit=true
   payoff=true`. Budget is 22.2 ms (45 fps). This is now a quiet-host
   measurement, so the number is usable: the payoff frame really is 660 ms, and
   3 lit frames are over budget.

### Payoff audio-step number on the quiet host (usable, still red)

`PAYOFF_COST write=1.88 lit=0.19 audio=635.44 line=1.67 guide=0.03 ms`;
`PERF payoff total=641.0 write=1.9 lit=0.2 audio=635.4 line=1.7 guide=0.0
ring=1.8`. With no other Godot build running, the audio step is still
**635.4 ms** of the 660 ms frame — the same shape as the 11.22 stall that
prewarming the Words theme and ambience fixed (was 583.8 ms then, brought to
0.4 ms). So the payoff number is usable and **still red**; the budget was not
tuned and no code was changed. It was not investigated further in this turn.

### Device paths the 1.1 s hold covers

- **Keyboard: proven by this run.** The probe holds real `KEY_E` for
  `HOLD_TIME + 0.5` s on the paper and the lantern paid.
- **Pad and touch: not proven.** No controller or touch input was used. The
  probe drives the keyboard path only; the pad/touch hold path was not run.

## 10. Payoff audio and chapter-2 ask fixes, quiet-host re-run (27 December 2026)

Tree: `636-onboarding`, base `40c89df` plus the changes listed below (this
commit). Run once, alone, on the quiet host (`tasklist` showed no Godot process),
windowed D3D12 1200x690 Dummy audio, same command as section 9. Finished
**2026-12-27 20:51:29 UTC**, 161 s wall. Log:
`logs/opening_loop-quiet-after-fix.log`, summary
`logs/opening_loop-quiet-after-fix-summary.txt`.

### Counts before and after

| | Section 9 (`08e6b35`) | §10 (this commit) |
|---|---|---|
| Checks / failures | **36 / 4** | **36 / 3** |
| `PASS:` lines | 32 | 33 |
| Payoff max frame | 660.13 ms | **26.70 ms** |
| Lit frames over 22.2 ms | 3 (624 samples) | **2** (`26.7`, `23.6`) |
| Payoff audio step | 635.44 ms | **0.77 ms** |
| Payoff total (script) | 641.0 ms | **8.7 ms** |
| Chapter-2 ask caption read by the probe | `Choose a glowing arch. Each one leads somewhere new.` (FAIL) | `This little lantern is dark too. Point at it and hold, and its light will climb up to the sleeping one.` (**PASS**) |
| `CHAPTER2:` | `ask=true ask_visible=false hint=true hint_visible=true payoff=true` | `ask=true ask_visible=true hint=true hint_visible=true payoff=true` |

`PAYOFF_COST write=2.67 lit=0.35 audio=0.77 line=4.13 guide=0.02 ms`;
`PERF payoff total=8.7 write=2.7 lit=0.4 audio=0.8 line=4.1 guide=0.0 ring=0.8`.
`PAYOFF_FRAME max=26.70 over_budget=2 over=[26.7, 23.6] samples=631`.

### Red 1 (payoff freeze): the audio stall is fixed, the budget bar is NOT met

- **Audio: fixed.** 635.44 ms -> **0.77 ms**. `_light_lantern` calls
  `game.sound.set_zone("wishing-lights")`; that 19.2 s theme and 7 s ambience
  were synthesized sample by sample on the payoff frame. `meadow.gd` now calls
  `sound.prewarm_themes(["wishing-lights"])` when the Words island is loaded, so
  the synthesis happens on the Words landing behind the travel veil. The payoff
  frame no longer builds any audio.
- **Payoff ring:** now drawn at a thousandth of its size from boot (same trick
  as the sleeper halo) so it is not first-drawn at the payoff.
- **Still red: 2 lit frames over 22.2 ms**, measured on the quiet host:
  - **26.70 ms** at game clock 86.48 (`draws=122`, `process=15.75`), the payoff
    frame itself. Its script cost is now 8.7 ms. The probe's deferred report
    names 22 new materials / 51 new meshes on this frame: the sky lantern, its
    pylon batches and the two next-want lanterns are first drawn on the reveal
    turn after the payoff (they were never in the camera frustum in Words before
    that).
  - **23.64 ms** at game clock 87.06 (`process=24.24`), 0.58 s later, during the
    turn/pitch to the lit lantern.
  - **Bar 1 is not met.** The audio stall (the 660 ms freeze) is gone, but the
    frame budget is still red by 4.5 ms on the payoff frame and 1.4 ms on the
    next. What is left: warm the sky lantern view and its lit materials in Words
    before the payoff (for example a covered warm camera pose toward `SKY` at
    the Words landing behind the travel veil), and find the cost of the 23.64 ms
    frame 0.58 s after the payoff. That was not done in this turn because the
    time box ran out; no tolerance, window or check was changed.

### Red 2 (ask caption): fixed in the game, and the real cause was found

The ask was not being pushed out by the arch line in Meadow: it had **already
fired in Words**. The narration log of the section 9 run shows
`meadow-return-ask ... zone=words` at 126050 ms, then `travel to meadow`
cancelled it at 130371 ms, and the ask was never spoken again in Meadow
(`asked_once` was already true). `meadow_lantern.gd` runs in every zone (the node
hangs under the game root) and did not check its island; in Words the explorer's
coordinates pass within `ASK_RADIUS` 7.5 m of the lantern's Meadow position
`(-6.5, 0, 24)` because both islands share the origin area.

Two game fixes:

1. `meadow_lantern.gd`: the chapter-2 lantern now does nothing unless
   `game.island.id == "meadow"` (no ask, no hint, no hold, no zap target in
   other zones). The ask now fires where the child can see the lantern.
2. `meadow.gd` caption queue: the chapter-2 ask and hint (`meadow-return-ask`,
   `meadow-return-hint`) are **owed action prompts**. Scenery lines (the arch
   line, the hourglass line, Honey's quips) are dropped while a prompt is
   playing or waiting (`SPEECH388 drop ... why=owed_prompt`), and a prompt cuts
   a scenery line instead of queueing behind it; a scenery line the prompt cuts
   is dropped, not replayed after the prompt. A prompt still waits behind a
   story line. The probe was not relaxed: it still waits 300 frames, pins the
   ask and hint to the device-word lines, and keeps "the hint must differ from
   the ask".

The probe now reads the ask line as shown in the table above; hint check still
passes; the hold, payoff, 1-of-2 lamps, story flag, checkpoint, reload and
"cannot pay twice" checks still pass.

### The two projection reds (left red, untouched)

- first third: `DESTINATION_ONE-THIRD_GROVE: visible=false screen=(320,757)
  rect=false frustum=false` — red.
- second third: `DESTINATION_TWO-THIRDS_WORDS: visible=false screen=(319,759)
  rect=false frustum=false` — red.
Same numbers as section 9; not tuned.

### Checks run this turn

- `tests/narration_lifecycle_smoke.gd` headless: 0 failures.
- `--headless --check-only` on the four changed scripts: exit 0.
- `tools/qa/qa_chapter_two.gd` does not load in the tree as it stands
  (`_wait_control` signature mismatch with its base class, pre-existing); it was
  not run and nothing in it was changed.
- The probe's frame report now also prints lit frames over 22.2 ms and the
  `over=[...]` list (print only; no check, window or budget changed).
- Still not proven: pad and touch hold (no controller used; keyboard only), and
  no quiet-host run of the full loop after the remaining sky warm is added
  because that warm is not done.

### Files changed in this commit

- `godot/world/meadow.gd` — prewarm `wishing-lights` at Words landing; owed
  prompt protection in `_queue_or_record`, `_record`, `_speak`, `_capture_cut`;
  `_is_owed_prompt_clip`, `_prompt_on_channel`.
- `godot/world/adventure/meadow_lantern.gd` — Meadow-only gate.
- `godot/world/adventure/starlight_lantern.gd` — payoff ring warmed at boot.
- `godot/tools/qa/qa_opening_loop.gd` — diagnostic print of over-budget frames.
- `docs/qa/637-words-rim.md` §10, `docs/qa/637/logs/opening_loop-quiet-after-fix*`.

## 11. Sky payoff warm, `qa_chapter_two` fix, quiet-host re-runs (27 December 2026)

Tree: `636-onboarding`, `cb0c111` + code commit `fd5f82c`. Two quiet-host runs
(no Godot process before each), windowed D3D12 1200x690 Dummy audio, same
command as §9: **20:59:22 UTC** (164 s) and **21:03:26 UTC** (164 s). Logs:
`logs/opening_loop-quiet-skywarm-run1.log`,
`logs/opening_loop-quiet-skywarm-run2.log`.

### Counts before and after

| | §10 (`cb0c111`) | §11 run 1 | §11 run 2 |
|---|---|---|---|
| Checks / failures | 36 / 3 | **36 / 3** | **36 / 3** |
| `PASS:` lines | 33 | 33 | 33 |
| Payoff max frame | 26.70 ms | **23.05 ms** | **25.22 ms** |
| Lit frames over 22.2 ms | 2 (`26.7`, `23.6`) | **1** (`23.1`) | **2** (`25.2`, `24.1`) |
| Payoff audio step | 0.77 ms | 0.68 ms | 0.58 ms |
| Payoff script total | 8.7 ms | 5.6 ms | 8.1 ms |
| Ask caption read | ask line (PASS) | ask line (PASS) | ask line (PASS) |
| `SKY_WARM` (behind travel veil) | — | 367 ms | 436 ms |

`CHAPTER2: seconds=138.4 ask=true ask_visible=true hint=true hint_visible=true
payoff=true` in run 2 (same in run 1). Hint caption still
`Point at the little lantern and hold E. Keep your hand there until it catches.`
The two projection reds are unchanged (`DESTINATION_ONE-THIRD_GROVE
screen=(320,757)`, `DESTINATION_TWO-THIRDS_WORDS screen=(319,759)`, both
`visible=false rect=false`) and were not touched.

### What changed

- `starlight_lantern.gd`: new `warm_payoff_view()`. One 320x180 SubViewport
  render (same pattern as `_warm_words_far_view`) from the payoff spot toward
  `SKY (-38, 34, -38)` with the lit look applied for that covered frame only:
  lit body/halo/beacon/beam/socket materials, motes, the full-size payoff ring,
  the pylon batches and the two next-want lanterns. Then the dark look is
  restored. `_apply_lit()` no longer frees the carried wick (its callers already
  do), so the warm does not remove the wick from the child's hand.
- `meadow.gd`: `_load_island` calls `warm_payoff_view.call_deferred()` when
  Words loads with the lantern unlit. It ran behind the travel veil
  (`SKY_WARM ms=367/436`, before `TRAVEL_VEIL down zone=words`).
- Result: the 26.70 ms first-draw frame and the 23.64/26.41 ms frame 0.6 s later
  are gone as first-draw stalls. The remaining over-budget frames are:

  - **Payoff frame** (game clock 86.3): **25.22 ms** run 2 / **23.05 ms** run 1.
    Its script is 8.1 / 5.6 ms: save write 2.2-2.5, `_record` voice + caption
    1.4-4.2, ring tween ~1.0, audio 0.6-0.7, lit swap 0.1. The rest is the base
    frame (~17 ms, 122 draws in the Words view). Lit swap, motes, ring and the
    sky materials were drawn in the warm.
  - **Frame 0.58 s later** (game clock 86.9): **24.10 ms** run 2 (129 draws,
    `process=24.83`), 0.58 s after the payoff during the turn/pitch to the lit
    lantern. It did not appear in run 1 (max was 23.05, one frame over).
  - The probe's `FRAME_NEW_MATERIALS 22 / FRAME_NEW_MESHES 51` on the payoff
    frame is the probe's own frustum bookkeeping (it scans with the explorer
    camera; the warm render is a SubViewport), not a claim that those meshes
    were never drawn.

**Bar 1 is NOT met.** The 660 ms audio freeze is gone and the first-draw of the
sky view is warmed, but one or two frames stay over the 22.2 ms budget by
0.85-3.0 ms (23.05-25.22 ms). Nothing was hidden: the window, the budget and
the checks are unchanged; the clock was not stopped. What is left is the payoff
frame's own script (save write + caption/voice + ring) on a ~17 ms base frame,
and the turn/pitch frame 0.58 s later.

### `qa_chapter_two.gd`

The `_wait_control` signature mismatch with `qa_base.gd` is fixed:
`_wait_control() -> void` now stores the result in `control_ok`, and `_scenario`
checks it after the await. Same waits (120 + 1200 frames), same check text
("The cold open hands control to the explorer"), no assertion changed.
`--headless --check-only` exit 0. A headless run was started once: it printed 5
PASS lines (the gate checks) and then sat at `ROUTE_RUN reset` for more than 4
minutes with no progress, so I stopped it (log
`logs/chapter_two-headless.log`). It needs a windowed run later; its counts are
not known.

### Still not proven

- No frame over 22.2 ms inside the payoff window on a quiet host: not reached
  (23.05 / 25.22 ms, 1-2 frames over).
- `qa_chapter_two.gd` loads and parses; it has not completed a run.
- Pad and touch hold: keyboard only, no controller used.

## 12. Deferred save, prepared lit line, owed-prompt exemption, device wording; quiet-host run at `15ea9d8` (27 December 2026)

Run: `qa_opening_loop` on the quiet host (`tasklist` showed no Godot),
windowed d3d12 1200x690, Dummy audio, at commit **`15ea9d8`**, 21:30:55 UTC,
160 s. Log `logs/opening_loop-quiet-afterjobs-run3.log`.

### Counts

- **37 checks, 3 failures** (`exit=1`): the payoff budget bar and the two
  projection reds. §11 had 36 checks, 3 failures (same three).
- `OPENING_LOOP: seconds=86.4 fun=9 story=5 interactions=14 per_minute=9.7`
- `CHAPTER2: seconds=136.3 ask=true ask_visible=true hint=true hint_visible=true payoff=true`
- The two projection reds are unchanged:
  `DESTINATION_ONE-THIRD_GROVE: visible=false screen=(320,757) rect=false`
  and `DESTINATION_TWO-THIRDS_WORDS: visible=false screen=(319,759) rect=false`.

### Payoff frame (bar NOT met)

- `PAYOFF_FRAME max=24.37 over_budget=1 over=[24.4] samples=631`
- Budget 22.2 ms; the one over-budget frame inside the payoff window is the
  payoff frame itself at game clock 85.49 (samples=613): **24.37 ms, 2.17 ms
  over**. It is the only frame over inside the window.
- Its script is **5.3 ms** (`PERF payoff total=5.3 write=0.0 lit=0.1 audio=0.5
  line=4.0 guide=0.0 ring=0.9`; `PAYOFF_COST write=0.01 lit=0.05 audio=0.45
  line=3.95 guide=0.01 ms`). The rest, **~19.1 ms**, is the base frame of the
  lit Words view (129 draws on that frame, setup_cpu 0.40 ms); that part is not
  split further.
- **`line` (3.95 ms) is not voice or caption this time.** On the payoff frame
  the lit line arrives while `opening-lantern-near` still plays, so it is
  parked (`SPEECH388 park clip=opening-lantern-lit playing=opening-lantern-near`);
  no stream starts and no caption is set. The timed stretch holds the two
  `_record` calls and `_protect_handoff`; the `SPEECH388 park` print is inside
  it. The stretch was not split further, so the print's share is suspected, not
  measured. Across the four runs this turn `line` was 1.1, 1.85, 3.95 ms with
  the same code path.
- Frames over 22.2 ms after the payoff (outside the window, for the record):
  24.89 ms at 85.81 (turn/pitch), 24.98 ms at 87.64 (lit line playback begins:
  `SPEAK_COST len=0.00 voice=0.71 hud=0.20 ms`), 23.07 ms at 89.18, then the
  known travel hitches (302 ms at 90.55, etc.).
- `SKY_WARM ms=309` (behind the travel veil).

### Save-flush timing

- On the payoff frame: `write=0.01 ms`; the story flag is set in memory and
  `payoff_save_due = 2` (two `_process` ticks later). `_exit_tree` flushes at
  once if the node leaves before that.
- `PAYOFF_SAVE after_payoff_ms=33.5 write_ms=1.81`: the disk write landed
  33.5 ms after the payoff frame's mark, costing 1.81 ms on that later frame.
- Disk proof still passes in the same run: `The disk checkpoint, not only
  memory, contains the lit lantern`, `The disk checkpoint keeps the collected
  star wick`, `The permanent payoff is saved on the star-lantern-lit flag`,
  `The second payoff reaches the disk checkpoint`.
- Quit-within-a-second before the flush was not exercised by a run; it rests
  on `_exit_tree`.

### Voice/caption preparation

- `opening-lantern-lit` and `opening-lantern-next` have `get_length()` called
  at Words load (behind the veil). First real playback reports
  `SPEAK_COST len=0.00 voice=0.71 hud=0.20 ms` (was `get_length` inside
  `_speak` on first use, 1.4-4.2 ms in §11). That playback now happens at
  game clock 87.64, about 2.1 s after the payoff, because the lit line is
  parked behind the near line.

### Owed prompts (job 3)

- `meadow.gd`: `_record` parked-story drop and `_speak` parked-story drop now
  exempt owed prompts (`_is_owed_prompt_clip`), and `_speak` no longer clears
  `queued_recording` for an owed prompt.
- No dedicated run reproduced a parked story line behind a non-story clip with
  an owed prompt this turn. What ran: `narration_lifecycle_smoke` (0 failures)
  and this probe, whose ask and hint caption checks pass.

### Device wording (job 4)

- `hud.say` runs `_device_words` on every caption; `_device_words` maps
  `hold E` to `hold X` on pad and `hold ✦` on touch (keyboard unchanged).
- Probe pinned to the same helper and now also checks all three:
  `PASS: The hint wording follows the device (pad='Point at the little lantern
  and hold X. ...' touch='Point at the little lantern and hold ✦. ...'
  keyboard='Point at the little lantern and hold E. ...' on screen='... hold E ...')`.
  The ask and hint caption checks pass with keyboard `hold E` in this run.
- The spoken clip still says the baked words ("hold E"); only the caption is
  device-worded.

### Notes on the runs before `15ea9d8`

- A first quiet-host run (21:20:52 UTC) hit sustained host contention right
  after the payoff (a 152 ms frame then 25-30 ms frames for >5 s; the top CPU
  process afterwards was only the chat client). Discarded as a measurement:
  `logs/opening_loop-quiet-afterjobs-run1-hostload.log`.
- A second run (21:25:59 UTC) started with the explorer in touch mode because
  the host reported a touchscreen. In touch mode a key hold does not zap
  (`explorer.gd` `is_zapping`), so the second-payoff checks failed; the hint
  caption read `hold ✦` through the helper. Payoff max was 23.11 ms (one frame,
  0.91 ms over), save flush 32.9 ms / 2.06 ms. Log:
  `logs/opening_loop-quiet-afterjobs-run2-touchmode.log`.
- Fix in the probe, not the game: `qa_opening_loop` pins
  `explorer.touch_mode = false` at the start (same as `qa_340`), because this
  probe drives the keyboard and mouse path. No check was loosened.

### `qa_chapter_two` windowed run

Command: `--audio-driver Dummy --rendering-driver d3d12 --windowed --resolution
1200x690 --qa-no-focus-pause --script res://tools/qa/qa_chapter_two.gd`;
log `logs/chapter_two-windowed.log`. It loaded and ran, 33 s:
**18 checks, 4 failures, did not finish.**

- 14 PASS: play button leaves the title; the cold open hands control to the
  explorer; before chapter 1 the lantern does not ask and has no live zap
  target; the fresh-save-base note; the three baked clips (ask, hint, lit);
  the ask visible and spoken; the hint names the key and verb; the hint is not
  the ask repeated; the hold reads the shared zap input; releasing early
  cools the hold.
- FAIL `The paper sits on the real aim ray` (`qa_chapter_two.gd:197`) after 8
  `_aim_at` attempts (`TURN_INJECTION current=0.983 want=0.628`,
  `PITCH_INJECTION current=0.000 want=0.098`).
- FAIL `A tap does not pay it: holding is a different verb (hold=0.00)`, while
  `The hold reads the shared zap input (explorer.zap_held)` and `Releasing
  early cools the hold` pass.
- FAIL `Holding on the little lantern pays it off`, then the probe aborted at
  `qa_chapter_two.gd:214` and the base guard reported `the probe reached its
  own end` as the fourth failure.
- It stopped at the hold section: no payoff, flight, wide view, reload or
  ledger result.
- Probe edit: `_complete()` added at the end of `_scenario` (the probe never
  stamped its end; no assertion changed).

### Still not proven

- No frame over 22.2 ms inside the payoff window on a quiet host: not reached
  (one frame, 24.37 ms, 2.17 ms over; script 5.3 ms on a 19.1 ms base).
- The `line` 3.95 ms was not split; the diagnostic print is suspected.
- Quit within a second of the payoff before the deferred flush: not run.
- `qa_chapter_two` does not finish: stopped at the aim ray and hold checks.
- Owed prompt vs parked story: code change only, no dedicated failing-then-
  passing run.
- Pad and touch: checked through `_device_words` text only; no controller or
  touch screen was used.

## 13. Payoff `line` split, ring tween, `qa_chapter_two` aim fix (27 December 2026)

Code commit **`39b7815`** on `636-onboarding` (`bd70c72` plus the changes in
`39b7815`). Quiet host (`tasklist /FI "IMAGENAME eq Godot*"` showed no Godot
before each run), windowed d3d12 1200x690, Dummy audio, same command as §9.
Three opening-loop runs, then the windowed `qa_chapter_two` run.

### Payoff frame: split, move, result

| Run | UTC | Tree | Checks / failures | `PAYOFF_FRAME` max | Over |
|---|---|---|---|---|---|
| A (split) | 22:24:59 | `bd70c72` + aim fix + timing marks | 37 / 3 | 22.24 ms | 1 (`22.2`, 0.04 over) |
| B (print deferred) | 22:29:36 | A + deferred park print | 37 / 3 | 23.51 ms | 2 (`22.8`, `23.5`) |
| C (final) | 22:34:47 | `39b7815` | **37 / 2** | **22.08 ms** | **0 (`[]`)** |

Runs A and B were drafts of `39b7815`; their scratch logs in
`build/qa/637/opening_quiet/` were overwritten by the next run. The measured
lines are quoted below. Run C log:
`logs/opening_loop-quiet-afterjobs-run4.log` (summary
`logs/opening_loop-quiet-afterjobs-run4-summary.txt`).
**Correction (audit):** run C's summary line records `commit=bd70c72...`
because that was HEAD when the run started. The working tree held the changes
committed in `39b7815`; that is the tree the run measured. The summary file is
left as written.

**What was inside `line` (run A).** That run `line` was 0.97 ms (not 3.95 ms;
the stretch varies with frame noise on the same path: 1.1, 1.85, 3.95, 0.97
ms across this and the last turn). The split:

- `rec1=0.93 ms` (the `opening-lantern-lit` `_record`): of that the
  `SPEECH388 park` print was **0.84 ms** (`park_total=0.84`,
  `park_print=0.84`); the `SpeechPolicy.parse` was 0.01 ms; the rest ~0.08 ms.
- `rec2=0.05 ms` (the `opening-lantern-next` `_record`, queues behind).
- `handoff=0.00 ms` (`_protect_handoff`).

So the park print was about 87% of the timed stretch. Run A payoff frame:
22.24 ms at game clock 86.99, `draws=129 process=15.49 setup_cpu=0.41`;
`PERF payoff total=2.3 write=0.0 lit=0.1 audio=0.5 line=1.0 guide=0.0 ring=0.8`.

**What changed in `39b7815` (game side):**

- `meadow.gd` `_park_story_line`: the `SPEECH388 park clip=... playing=...`
  line is now printed on the next idle through `_print_park_line.call_deferred`.
  Same text, same order relative to the other speech lines, but after the
  `PAYOFF_COST` / `PERF` lines. **Correction (audit): the deferred print's own
  cost was never measured.** The `park_print=1.23` (run B) and `park_print=0.98`
  (run C) values in those `PERF` lines were stale readings from an earlier
  deferred print, not this payoff's print. The field is removed from `PERF` in
  the follow-up. The only measured park-print cost is run A's 0.84 ms, on the
  payoff frame, when the print was still synchronous.
- `starlight_lantern.gd`: `payoff_tween` was built and paused at setup in
  `39b7815`. **Correction (audit): this gave no measured saving.** The ring
  step measured 0.8 ms in run A (on-frame `create_tween`) and 4.1 ms in runs B
  and C; the prebuild is reverted in the follow-up. No ring saving is claimed;
  the deeper ring and base-frame split is must-fix 4 of the audit and is left
  alone.
- `PERF payoff` now carries the split: `rec1 rec2 handoff parse park_total
  park_print celebrate effect set_zone cheer`; `_light_lantern` marks the audio
  step's four parts. Diagnostics only, no behaviour change.

**Run C result (bar met).**

- `PAYOFF_FRAME max=22.08 over_budget=0 over=[] samples=631` — no lit frame
  over 22.2 ms in the payoff window; the max is **22.08 ms, 0.12 ms under**.
- `PAYOFF_COST write=0.01 lit=0.06 audio=0.55 line=0.11 guide=0.01 ms`;
  `PERF payoff total=4.9 write=0.0 lit=0.1 audio=0.6 line=0.1 guide=0.0
  ring=4.1 rec1=0.08 rec2=0.02 handoff=0.00 parse=0.01 park_total=0.01
  park_print=0.98 celebrate=0.37 effect=0.03 set_zone=0.04 cheer=0.12`.
  The `park_print=0.98` field in that log line is stale (see correction above);
  the deferred print cost is unknown. The rest of the frame, ~17.2 ms, is the
  base lit Words view (not split).
- The `ring` step measured **0.8 ms in run A and 4.1 ms in runs B and C**: the
  pre-built paused tween did not lower it, so **no ring saving is claimed**.
  The step holds `ring.visible`, `ring.scale`, `ring.transparency` and the
  tween start; it is not split further (must-fix 4 left alone).
- Unmentioned in the first draft of this section: one frame over 22.2 ms just
  outside the measured window: `FRAME_SLOW ms=23.18 process=15.73 draws=126
  setup_cpu=0.34 game_clock=87.23 samples=632` — the turn/pitch frame 0.57 s
  after the payoff, sample 632 against a window read at sample 631
  (`PAYOFF_FRAME samples=631`). It is **0.98 ms over**; it is outside the bar
  window but is recorded here.
- `SKY_WARM ms=353`, `PAYOFF_SAVE after_payoff_ms=33.5 write_ms=2.05`,
  `SPEAK_COST len=0.00 voice=0.84 hud=0.22 ms`,
  `OPENING_LOOP: seconds=87.3 fun=9 story=5 interactions=14 per_minute=9.6`,
  `CHAPTER2: seconds=137.6 ask=true ask_visible=true hint=true hint_visible=true
  payoff=true`.
- 37 checks, **2 failures**: the two unchanged projection reds
  (`DESTINATION_ONE-THIRD_GROVE screen=(320,757)`,
  `DESTINATION_TWO-THIRDS_WORDS screen=(319,759)`, both `visible=false`).
- Run B's two over frames, for the record: the payoff frame at 22.80 ms
  (`draws=122 process=15.65`, script 5.0 ms of which ring 4.1) and the
  turn/pitch frame 0.57 s later at 23.51 ms (`draws=129 process=21.72`).

**Limits of this result:** it is one run, and the margin is 0.12 ms. Run B had
the same script shape and reached 22.8 ms on the payoff frame, so a repeat can
tip over on host noise. The ring step and the ~17 ms base frame are not split.

### `qa_chapter_two`: probe bug, not a game bug

Proof line from the finished run:
`AIM2 third_person=true attempt=1 dot=1.0000 aim_hit=true collider=@StaticBody3D@2492`
(the lantern's zap target) — the paper sits on the real aim ray on the first
try once the probe aims the game's shot ray.

- **Cause.** `qa_chapter_two` overrode the base `_aim_at` with a copy that
  aimed the child's head (`_turn_to` / `_pitch_to`) and then read the camera's
  forward. The default view is third person (`explorer.third_person := true`),
  where the game's shot runs along the chase camera's centre ray, focused 16 m
  ahead of the head, with the camera 4 m behind, 1.8 m up and 0.85 m to the
  side (`explorer.gd`, piece 491). The head aim leaves that camera ray below
  and beside the paper, so `explorer.aim.get_collider()` was never the target
  and `hold` stayed 0.00. In the §12 failing run `explorer.zap_held()` passed,
  so touch mode was not what blocked the hold there.
- **Fix (probe only, no assertion changed).** `_aim_at` now calls
  `qa_base._aim_shot_at()` in third person (the 497 solver for the chase ray),
  waits 6 physics frames for the camera snap, prints the `AIM2` line; first
  person keeps the head aim. The scenario also pins `explorer.touch_mode =
  false` at the start, like `qa_opening_loop` and `qa_340`, so a host that
  reports a touchscreen cannot flip this keyboard-driven run. No game aim code
  was changed.

**Windowed run** at 22:25:55 UTC, 36 s, tree `bd70c72` + the `qa_chapter_two`
and park-print changes of `39b7815`. Log
`logs/chapter_two-windowed-run2.log`. **32 checks, 1 failure** (31 PASS):

- PASS: title screen, cold open hands control, before chapter 1 the lantern
  does not ask and has no live zap target, fresh-save note, 3 baked clips, ask
  visible in words and spoken, hint names key and verb, hint is not the ask
  repeated, paper sits on the real aim ray, a tap does not pay (`hold=0.55`),
  the hold reads the shared zap input, early release cools (`hold=0.00`), flame
  leaves the post on the paid frame, flame in the air `39.2 m left`, flame
  lands and wakes the first sleeper, story flag, disk checkpoint, payoff still
  holds post `(578,445)` and sky `(607,295)`, sleeper on camera and not hidden,
  lit post stays lit, reload keeps `meadow-return-lit`, reloaded lantern is
  paid / does not ask / has no second target, route reaches payoff in `19.3 s`
  (< 120 s), 4 real interactions.
- FAIL (its own measured value): `The chapter 2 payoff has no frame over budget
  (max 25.4 ms over 161 paid frames)` — `CHAPTER2_OVER ms=25.41 waking=true
  t=32680` (the payoff frame, 3.21 ms over) and `CHAPTER2_OVER ms=24.60
  waking=false t=34507` (1.8 s later, arrival, 2.40 ms over).
  `CHAPTER2_WIDE max=21.39 over=0 samples=99` (reported apart, under budget).
  `CHAPTER2_LEDGER ask=15.7 hint=16.5 payoff=19.3 gap_ask_hint=0.8
  gap_hint_payoff=2.8 interactions=4 fun=0 per_minute=12.5
  payoff_frame_max=25.41 payoff_over=2 paid_samples=161`.
- The chapter-2 frame budget was not part of this job and was not tuned or
  investigated; it is left red at 25.41 / 24.60 ms.

### Checks run this turn

- `--headless --check-only` exit 0 on `starlight_lantern.gd`, `meadow.gd`,
  `qa_chapter_two.gd` (after each edit).
- `tests/narration_lifecycle_smoke.gd` headless: exit 0, 0 failures.

### Still not proven

- One quiet-host opening-loop run only; 0.12 ms margin; a repeat can tip over.
- The ring step (4.1 ms) and the ~17 ms base frame are not split.
- The chapter-2 payoff frame is 25.41 ms / 2 frames over (3.21 and 2.40 ms).
- Pad and touch hold were not used; `qa_chapter_two` and `qa_opening_loop`
  drive the keyboard path only.
- No person played any of this.

## 14. Audit GO follow-up: pad/touch/keyboard holds, device words, chapter-2 deferred write (27 December 2026)

Tree: `636-onboarding`, `90677e3` plus the changes committed in `5bed0a1`.
The quiet-host loop summary line records `commit=90677e3...` because that was
HEAD when the run started; the measured tree is `5bed0a1`. No merge, no
`godot/VERSION`, no main tree, no `models-art`. Audit must-fix 4 (deeper ring
and base-frame split) and the two projection reds were left alone.

### Must-fix 1: pad, keyboard and touch holds on one host

`explorer.gd`:

- Boot is `touch_mode = OS.has_feature("mobile")`; a touchscreen Windows host
  no longer boots in touch mode.
- `_input` sets `input_device` and `touch_mode` from the last real input:
  ScreenTouch/ScreenDrag -> touch; pad button or a pad axis past 0.35 -> pad;
  key -> keyboard; real (non-emulated) mouse button/motion -> keyboard/mouse.
  Emulated mouse events from a touchscreen (`InputEvent.DEVICE_ID_EMULATION`)
  never take ownership, so a tap or drag stays touch.
- Leaving touch mode in play restores mouse capture (with the usual one free
  motion event).
- Held zap is per device: `zap_key_held`, `zap_pad_held`, `zap_mouse_held`,
  set from `event.is_action("zap")` for real key / pad / non-emulated mouse
  events, cleared in `set_active`. `zap_held()` is now `active and
  (zap_finger >= 0 or zap_key_held or zap_pad_held or zap_mouse_held)`, so a
  pad X hold or a key E hold works while the touch controls are on screen.

`hud.gd`: a touch event sets `pad_active = false`, so after a pad press the
touch words still win; `pad_active` is false for key/mouse as before.

**New probe `qa_637_pad_touch_hold.gd`** (windowed, D3D12 1200x690, Dummy
audio, log `logs/pad_touch_hold-run1.log`, 22:57:47 UTC, **30 checks, 0
failures, 16 s**). It injects the input events through the engine's normal path:

| Path | Injected event | Result |
|---|---|---|
| Pad | `InputEventJoypadButton` X (button 2), held | `zap_held=true`, device `pad`, `touch_mode=false`, `pad_active=true`; `hold=1.00`; lantern paid; flag written; disk checkpoint |
| Touch | `InputEventScreenTouch` at the drawn zap control, held | `zap_finger=0`, `zap_held=true`, device `touch`, `touch_mode=true`, `pad_active=false`; `hold=1.00`; lantern paid; flag written; disk checkpoint |
| Keyboard | `KEY_E`, held | `zap_held=true`, device `keyboard_mouse`, `touch_mode=false`; `hold=1.00`; lantern paid; flag written; disk checkpoint |

The pad and key presses were each made while `explorer.touch_mode = true` was
set by hand, which is the old touchscreen-host boot state. The probe also
checks the words: pad `hold X`, touch `hold ✦`, keyboard `hold E`; after a
touch, one key press brings back `hold E` and `Press Q` (`HOLD637_WORDS_AFTER_KEY
touch_mode=false device=keyboard_mouse pad_active=false`).

**What it proves:** the pad X event, the touch on the drawn star, and the E key
each set the shared zap input, keep the hold climbing and pay the chapter-2
lantern (flag and disk), with the device words switching with the input used.
**What it cannot prove:** no real controller and no real finger were used; the
events were injected. This host reports `touchscreen=false`
(`HOLD637_BOOT touch_mode=false touchscreen=false mobile=false`), so the
touchscreen-host boot was reproduced by setting `touch_mode = true`, not
observed on touch hardware.

### Must-fix 2: sticky device words and the two `Press Q` captions

- `hud._device_words`: pad maps `Press Q` -> `Press B`; touch maps `Press Q` ->
  `Press ↻`. Touch and keyboard words now follow the last input because
  `touch_mode` resets on a key/pad/mouse event.
- The two old captions go through that helper: the Star Seed caption
  (`meadow.gd`, via `hud.say`) and the Grove rescue hint
  (`grove_story.gd RESCUE_HINTS`, via narration -> `hud.say`). The probe checks
  pad `Press B` / touch `Press ↻` for both, and keyboard `Press Q` again after
  the key press.

### Must-fix 3: chapter-2 payoff write deferred

`meadow_lantern.gd`: `_pay` sets `meadow-return-lit` in memory and
`save_due = 2`; `_process` flushes two frames later and prints
`CHAPTER2_SAVE after_payoff_ms=... write_ms=...`; `_exit_tree` flushes if owed.

`qa_chapter_two` windowed at 22:59:32 UTC, 36 s, log
`logs/chapter_two-windowed-run3.log`: **32 checks, 1 failure** (31 PASS).

- Paid payoff frame: **`paid_frame=19.38 ms`** (under 22.2).
- `CHAPTER2_SAVE after_payoff_ms=33.1 write_ms=2.88`; the disk checkpoint check
  passes (`The payoff reaches the disk checkpoint`).
- The one failure: `The chapter 2 payoff has no frame over budget (max 25.3 ms
  over 160 paid frames)`. The over paid frame is `CHAPTER2_OVER ms=25.27
  waking=false t=34448` — **3.07 ms over**, after the flame arrived, during the
  probe's pitch to the midpoint (the `PITCH_INJECTION` line just before it), not
  the payoff frame. `CHAPTER2_WIDE max=23.68 over=1 samples=99` is a wide-walk
  frame reported apart (1.48 ms over). `CHAPTER2_LEDGER ... paid_frame=19.38
  payoff_frame_max=25.27 payoff_over=1 paid_samples=160`.
- Everything else passes: aim ray on the first try (`AIM2 third_person=true
  attempt=1 dot=1.0000 aim_hit=true`), tap/release/hold, flame, arrival, flag,
  disk, stills, reload, route, interactions.

### Must-fix 4: corrections to section 13 (also patched in place there)

- **`park_print=0.98` (run C) and `1.23` (run B) were false.** The park print
  runs deferred, so those values were stale readings from an earlier deferred
  print. The deferred print's own cost was never measured; the field was removed
  from `PERF payoff`. Only run A's synchronous 0.84 ms is measured.
- **Ring cost: 0.8 ms in run A, 4.1 ms in runs B and C. No saving is claimed.**
  The paused-tween prebuild did not lower it and is reverted in `5bed0a1`
  (back to the on-frame `create_tween`). The deeper ring and base split is left
  alone (audit must-fix 4).
- **Run C summary names `bd70c72`.** That was HEAD at run start; the tree held
  the changes committed in `39b7815`. The summary file is unchanged; the record
  states the measured tree.
- **Unmentioned 23.18 ms frame in run C** (outside the window): `FRAME_SLOW
  ms=23.18 process=15.73 draws=126 setup_cpu=0.34 game_clock=87.23 samples=632`,
  0.98 ms over, the turn/pitch frame 0.57 s after the payoff; sample 632 is one
  past the window read (`PAYOFF_FRAME samples=631`).

### Quiet-host `qa_opening_loop` run on `5bed0a1`

Run once, alone (`tasklist` showed no Godot), windowed D3D12 1200x690 Dummy
audio, finished **2026-12-27 23:03:06 UTC**, 164 s. Log
`logs/opening_loop-quiet-afterjobs-run5.log`, summary
`logs/opening_loop-quiet-afterjobs-run5-summary.txt` (records `commit=90677e3`,
HEAD at run start; tree = `5bed0a1`).

- **37 checks, 3 failures** (34 `PASS:` lines): the payoff budget and the two
  unchanged projection reds (`DESTINATION_ONE-THIRD_GROVE screen=(320,757)`,
  `DESTINATION_TWO-THIRDS_WORDS screen=(319,759)`, both `visible=false
  rect=false`).
- **Bar NOT met this run:** `PAYOFF_FRAME max=22.99 over_budget=2
  over=[23.0, 22.8] samples=631`. Anything over 22.2 ms with its cost:
  - **Payoff frame, 22.99 ms** at game clock 86.55 (`draws=122 process=15.63
    setup_cpu=0.37`), **0.79 ms over**. Script 5.0 ms: ring 4.2, audio 0.6
    (celebrate 0.40, effect 0.03, set_zone 0.04, cheer 0.14), line 0.1
    (`rec1 0.11, rec2 0.03, handoff 0.00, parse 0.01, park_total 0.01`), lit
    0.1, write 0.0. The rest, about 18.0 ms, is the base lit Words frame.
    `PAYOFF_COST write=0.01 lit=0.07 audio=0.61 line=0.13 guide=0.01 ms`;
    `PERF payoff total=5.0 ... ring=4.2`.
  - **Turn/pitch frame, 22.76 ms** at game clock 87.14 (`draws=129
    process=15.63 setup_cpu=0.43`), 0.59 s after the payoff, **0.56 ms over** —
    the probe's turn and pitch to the destination after the payoff.
  - **Outside the window (recorded):** `FRAME_SLOW ms=22.68 process=15.63
    draws=126 setup_cpu=0.36 game_clock=87.46 samples=632` — **0.48 ms over**,
    one sample after the window read at sample 631.
- Other numbers: `SKY_WARM ms=341`; `PAYOFF_SAVE after_payoff_ms=38.6
  write_ms=2.42`; `SPEAK_COST len=0.00 voice=0.59 hud=0.28 ms`;
  `OPENING_LOOP: seconds=87.0 fun=9 story=5 interactions=14 per_minute=9.7`;
  `CHAPTER2: seconds=137.5 ask=true ask_visible=true hint=true hint_visible=true
  payoff=true`; `CHAPTER2_SAVE after_payoff_ms=33.1 write_ms=2.81`.
- Device wording check and `A real hold pays off the second ask` both PASS.
- So the 22.08 ms / 0 over result of run C (`39b7815`) did **not** repeat on the
  follow-up tree: the same script shape (ring 4.2) landed at 22.99 ms on a
  ~18 ms base frame. No tolerance, window or check was changed.

### Checks run this turn

- `--headless --check-only` exit 0 on `explorer.gd`, `hud.gd`,
  `meadow_lantern.gd`, `starlight_lantern.gd`, `meadow.gd`,
  `qa_chapter_two.gd`, `qa_637_pad_touch_hold.gd`.
- `tests/narration_lifecycle_smoke.gd` headless: 0 failures.
- Windowed runs: `qa_637_pad_touch_hold` 30/0; `qa_chapter_two` 32/1;
  `qa_opening_loop` 37/3.

### Still not proven

- No real controller and no real finger: the pad, touch and key events were
  injected; the touch run used the drawn zap control's window position.
- The touchscreen Windows boot was not observed on a touchscreen host (this
  host reports `touchscreen=false`); the old state was reproduced by setting
  `touch_mode = true` before the pad and key holds.
- The 22.2 ms payoff bar is red in this run (22.99 and 22.76 ms inside the
  window; 22.68 ms just outside). The ring step (4.2 ms) and the ~18 ms base
  frame are not split.
- The chapter-2 paid payoff frame is 19.38 ms, but one later paid frame is
  25.27 ms (3.07 ms over) and a wide-walk frame is 23.68 ms.
- The two projection reds are unchanged and left red.
- No person played any of this.
