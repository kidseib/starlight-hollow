# 549 — why `qa_falls_wheel_capture` is red (diagnosis only)

23 December 2026. Branch `godot-development`, start HEAD `f79e33a` (pulled,
tree clean). Read only: no game code, scene, prompt, probe, test or version was
edited; no export, no build stamp; `godot/VERSION` stays `godot-alpha.11.75`.
Only this record, `HANDOFF.md` and `MISSION_STATE.md` are written.

Sources read: `godot/tools/qa/qa_falls_wheel_capture.gd`,
`godot/tools/qa/qa_base.gd`, `godot/player/explorer.gd`,
`godot/world/adventure/wick_bench.gd`, `island_quest.gd`, `quest_rules.gd`,
`counting_wheel.gd`, `zap_target.gd`, the 548 log
`godot/build/qa/548-p-falls_wheel/qa_falls_wheel_capture.log` (54 checks,
16 failures, exit 1, 47 s), and the 466/469 records of the same probe.

## Verdict

**All 16 red checks are probe-side: 14 stale, 2 setup limits, 0 real defects.**
A player can still activate Wick's bench and still fit the three paddles and
repair the Falls wheel with one normal press each, in the default third-person
view, on this tree (proven below). A build can go ahead.

## The one root cause of the 13 new failures

`qa_falls_wheel_capture.gd` is a windowed capture probe from before piece 491.
It aims with `qa_base._aim_at()`, which sets the child's **head** yaw and pitch so
the head ray points at the target. That was the third-person aim ray until piece
491 (`b6122e7`, 20 Dec); since 491 the third-person aim ray is the **chase camera
centre ray** (`explorer.gd:1091-1105`, `_update_chase_camera` at `:1671-1736`).
The chase camera sits 4 m behind, 1.8 m up and 0.85 m to the side (`CAM_DISTANCE`
4.0, `CAM_HEIGHT` 1.8, `CAM_SIDE` 0.85) and looks at a focus 16 m along the
child's look line (`AIM_REACH`). Its centre ray is therefore offset from the
child's head ray at short range, and it eases toward its orbit position after a
turn or teleport (`pos.x/z = lerp(..., k)`, `k = 1 - exp(-delta*18)`).

So in third person the probe's press does not land on the target the probe
aimed at. `_aim_shot_at()` (`qa_base.gd`, added in 497) is the helper that solves
the child pose for the chase-camera reticle; the probe never calls it.

The 545/546 bench move makes the bench case worse: the bench walk now ends on
the raised mill landing (probe log PASS "walk … to Wick's bench"; the walker
stops at `(-0.49, 1.41, 21.56)` on the landing shelf, 1.1 m above the grass
bench). From there the child looks steeply down (pitch -0.54 rad). At the
probe's check (`:58-59`) the easing camera happens to put the crank under the
ray, so "The bench crank is visible from its ordinary approach" PASSes; two
frames later, at the tick that handles the E press, the camera has drifted and
the ray is on `Walkable_col` with `aim_blocked = true`, so the press is dropped.

Scratch diagnostics (git-ignored `godot/build/qa/549-work/`, windowed, same
flags as `-Scenario`, HEAD `f79e33a`, clean):

- `diag2.log` lines 144-148, probe timings at the bench:
  `probe press frame target=WickBenchTarget blocked=false collider=WickBenchTarget`,
  then `probe held frame 0 target=<null> blocked=true collider=Walkable_col`
  → `A earned=false hits=0 buffer=0.000`. The press was dropped because the
  reticle left the crank while the camera was still easing.
- `diag2.log` lines 156-160, the wheel view: after the teleport the eased ray
  settles on `WheelDisc` with `blocked=true` (missed the 2.2 m target box);
  the probe's `_zap_at` then does nothing.
- `diag1.log` lines 175-183: same pattern on the paddle/wheel teleports.

Two checks that were already red on the old tree (`466-tally-wheel.md` §3.3 and
`469-audit.md` §4: 54 checks, 3 failures on `1931a17` / `e6d6997`) are
unchanged:
- "Wick's bench line plays on the voice channel with its exact caption" and
  "The Last Drop found line is captioned" are voice/caption checks that do not
  pass in the windowed dummy-audio `-Scenario` run (`--audio-driver Dummy`);
  they failed at 466/469 when the bench zap still worked.
- "the probe reached its own end (no script error aborted it)": the probe ends at
  `:191` and **never calls `_complete()`** (`qa_falls_wheel_capture.gd:191-193`),
  so `qa_base._run()` (`qa_base.gd:112`) fails the completion stamp added later.

## The 16 failing checks, one by one

| # | probe line | check (log line) | class | reason |
|---|---|---|---|---|
| 1 | `qa_falls_wheel_capture.gd:61` | "The bench flips to WORKS*, shows its page and lights its lamp" | stale | Probe aims with `_aim_at` (head ray); at the press tick the easing chase-camera ray is on `Walkable_col`, `aim_blocked=true`, the press is dropped. Predates 491; 545/546 moved the bench beside the raised landing so the walk ends on the shelf and the look is steep. Proven in `diag2.log:144-148`. |
| 2 | `:63` | "Wick's bench line plays on the voice channel with its exact caption" | setup limit | Pre-existing windowed dummy-audio caption/voice failure (also red at 466/469 with the bench working). |
| 3 | `:64` | "The bench earns its Codex Story page" | stale | Cascade of #1: the bench never activated, so no page was earned. |
| 4 | `:114` | "The counting wheel accepts paddle 1" | stale | Paddle 1 was picked up (#PASS at `:111`), but the fit press at `wheel_view` misses the wheel target (eased chase ray on `WheelDisc`/terrain, blocked). Same `_aim_at` cause. |
| 5 | `:111` | "The interaction ray collects paddle 2" | stale | Cascade of #4: paddle 1 is still in hand, so `_take_item` refuses every pickup ("hand full"). |
| 6 | `:114` | "The counting wheel accepts paddle 2" | stale | Cascade of #4/#5. |
| 7 | `:111` | "The interaction ray collects paddle 3" | stale | Cascade of #4/#5. |
| 8 | `:114` | "The counting wheel accepts paddle 3" | stale | Cascade of #4/#5. |
| 9 | `:115` | "The counting wheel is repaired through normal interaction" | stale | Cascade: only paddle 1 was fitted (not accepted), so the quest never completes. |
| 10 | `:116` | "The repaired mill fills its flume" | stale | Cascade of #9. |
| 11 | `:118` | "The repaired mill wheel turns" | stale | Cascade of #9. |
| 12 | `:152` | "The Last Drop found line is captioned" | setup limit | Pre-existing windowed dummy-audio caption check (also red at 466/469; the discovery, voice, ledger, rebuild and Codex checks all PASS). |
| 13 | `:179` | "A reload keeps Wick's bench page" | stale | Cascade of #1: the page was never earned. |
| 14 | `:181` | "A rebuilt Falls keeps the bench working, signed, paged and lit" | stale | Cascade of #1. |
| 15 | `:191` | "A fresh boot keeps Wick's bench working, signed, paged and lit" | stale | Cascade of #1. |
| 16 | `:191-193` / `qa_base.gd:112` | "the probe reached its own end (no script error aborted it)" | stale | The probe never calls `_complete()`; its last statement is the `:191` `_check`, then the function ends. |

Classes: **stale 14**, **setup limit 2**, **real defect 0**.

Nothing in the log is a script error; the last FAIL is only the missing
completion stamp.

## Owner's question: one normal press on bench and wheel

**Yes.** A player in the default view (`third_person := true`) can activate
Wick's bench and repair/capture the Falls wheel with one normal press each.
Proof: scratch diagnostic `godot/build/qa/549-work/diag3.gd` (windowed, same
flags as `-Scenario`, HEAD `f79e33a`, clean tree, log `diag3.log`, 15 s). It
aims the way a player does — the **reticle** (camera centre ray), solved with
`_aim_shot_at()`, waits for the first frame with the target under the reticle
and no blocked line, then sends one `E` tap through the ordinary input path:

- Bench: `aligned_frame=0 target=WickBenchTarget blocked=false`, one tap →
  `bench activated first=true n=1`, `earned=true sign=WORKS* page=true
  lamp=1.00 hits=1 page_flag=true` (`diag3.log:167-170`).
- Wheel: all three paddles collected and fitted, one tap each, reticle on the
  target every time (`aligned_frame=0`, `blocked=false`):
  `placed={ "falls-paddle-one": true, "falls-paddle-two": true,
  "falls-paddle-three": true }`, `wheel complete=true flume=true`
  (`diag3.log:171-190`).

The 545 press-tolerance window and the 548 buffer fix did not break the
one-press path: each press fired exactly once.

## What this does and does not prove

- Proven: the red checks are probe-side (stale third-person aim helper, missing
  `_complete()`, pre-existing dummy-audio caption checks); bench and wheel
  activate with one injected `E` press at the reticle in the default
  third-person view on this tree, in the same windowed run mode.
- Not proven: a real hand-and-mouse press (the press is injected `KEY_E` through
  `Input.parse_input_event`, the same path the probes use); no stills were
  reviewed for this piece; no hand walk to the bench.
- What would prove the probe itself green again (future piece, not done here):
  aim with `_aim_shot_at()` and wait for the reticle to be on the target, add
  `_complete()` at the end, and decide the two caption checks under dummy audio
  (or run them with real audio). None of that is a game change.
- Not fixed here, per the piece rule: the probe, the caption checks and any code
  were left untouched.
