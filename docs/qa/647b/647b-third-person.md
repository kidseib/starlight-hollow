# 647b — `qa_third_person`: the near-miss band in third person

Tree: main, branch `godot-development`, HEAD `5610474` (unchanged from `a9e35ca` in game code).
No VERSION bump, no export, no build. **No game file changed this turn.**

## 1. What was reported

At a9e35ca the 647 suite ran `qa_third_person` 54 checks / 2 failures:

- `third person helps a near miss (0.04 m band)` (bar > 0.25)
- `both views help to the same offset (0.04 vs 0.96 m)` (bar difference <= 0.10)

The 646 gate at `432ceb2` read `ASSIST band third=0.92 first=0.96`, 54 checks / 0 failures.
The only printed difference: `AIM283 ... view_pitch=1.1666` (647) vs `1.1786` (646).

## 2. Reproduction (same launch as the suite)

The suite entry is `"third_person||tools/qa/qa_third_person.gd"` (run_suite.sh line 43): no `window` flag, so
qa.ps1 runs it **headless**:

```
Godot_v4.7.2-stable_win64_console.exe --headless --audio-driver Dummy --qa-no-focus-pause \
  --path <main>/godot --script res://tools/qa/qa_third_person.gd
```

`docs/qa/647b/logs/`:

| launch | tree | view_pitch at AIM283 | third band | first band | checks | result | log |
|---|---|---|---|---|---|---|---|
| headless (suite launch) | a9e35ca | 1.1666 | 0.04 | 0.96 | 54 | 2 failures | `repro-headless-head.log` |
| headless (suite launch) | bf82444 (pre-fix) | 1.1786 | 0.92 | 0.96 | 54 | 0 failures | `repro-headless-old.log` |
| windowed `--resolution 1280x720` | a9e35ca | 1.1322 | 0.14 (3 runs: 0.14, 0.14; diag 0.18) | 0.96 | 56 | 2 failures | `repro-head.log`, `repro-head2.log`, `diag/diag1.log` |
| windowed `--resolution 1280x720` | bf82444 (pre-fix) | 1.1312 | 0.14 | 0.96 | 56 | 2 failures | `repro-old.log` |

- The headless runs match the suite numbers exactly: a9e35ca gives `third=0.04`, `view_pitch=1.1666` (the 647
  suite log); bf82444 gives `third=0.92`, `view_pitch=1.1786` (the 646 gate log). So in the suite launch the
  red is tied to the a9e35ca code change and reproduces every time.
- In the windowed launch the **same red reproduces on the pre-fix tree too** (0.14 on bf82444, 0.14 on
  a9e35ca). The 56 vs 54 checks are the two `... keeps the body on screen` checks, which run only when
  `DisplayServer.get_name() != "headless"`.

## 3. Cause (print-only copy of the probe, `scripts/make_diag2.sh`)

Diagnostics: `logs/diag/diag-headless-head2.log` (a9e35ca), `diag-headless-old2.log` (bf82444),
`diag/diag1.log` (windowed, a9e35ca; `scripts/make_diag.sh` prints per step of `_assist_band`).

1. **The pitch at the measurement is not steep down.** `_steep_down_look` leaves `look_pitch = -1.143`.
   `AIM283` is printed right after it: `view_pitch=1.1666/1.1786` is the **chase camera** pitch at that
   moment. The band scan then calls `_aim_at(clean)` (0.6 rad up from the head) and `_assist_band` aims the
   look at the clean target ± d m: the measured look pitch is **+0.600 rad** at every step, in both trees
   (chain to the first aimed step only differs by the camera's eased state).
2. **The near-miss cone has no pitch band.** `Explorer._assist_target()` (third person) uses
   `_look_dir()` (yaw and clamped look pitch only) and `Basis.looking_at(dir, UP)`; the fan is
   `[0.0, 0.42, 0.86, 1.22]` m at the 16 m endpoint with the same 9 offsets in both views. No threshold,
   band or angle in it reads pitch. `explorer.gd` was not touched in a9e35ca.
3. **What cuts the third-person scan short: the centre ray lands on another zap target.**
   In third person the aim ray starts at the **camera** (piece 491). At the Grove stand
   (26.635, 0.160, 13.207) the chase camera is pulled in behind her (safe 0.594, 2.6 m). A FunPass orb,
   `FunPass/FunPickup26`, sits at (28.185, y, 13.207), 1.55 m behind the player, 1.0 m ZapTarget box,
   bobbing ±0.11 m at 2.7 rad/s (`fun_pass.gd` `_create_pickup`). The camera eases after the look snap
   (x 29.0 → 29.19, y 1.24 → 1.15, z 12.68 → 12.73); its ray enters the orb's box front face at
   y ≈ 1.66–1.76 while the box top sweeps 1.65–1.87, so hit or miss depends on the bob phase.
   - a9e35ca headless: d=0.02, 0.04: `hit=-`, assist runs, `assisted=true`. **d=0.06: `hit=FunPass/FunPickup26/@StaticBody3D@4897` (ZapTarget) at (28.339, 1.663, 12.729)**, camera (29.157, 1.170, 12.708) → `current_target` = the orb → the tick's `if not target and aim_assist and not using_whisk and pending_zap:` skips `_assist_target()` → `assisted=false` → scan stops, edge = 0.04.
   - bf82444 headless: d=0.02 hits the orb (camera (28.795, 1.396, 12.710), 0.54 m away); from d=0.04
     on the ray clears the box during the scan → the assist runs → edge 0.92.
   - windowed a9e35ca: the camera settles at (29.19, 1.15, 12.77); from d=0.20 the ray hits the same orb
     (the settled ray grazes its top), so the band reads 0.14–0.18 on both trees.
4. **When the ray is clear, third person helps to the same offset**: bf82444 headless, `hit=-` across the
   scan: third 0.92 vs first 0.96. First person always 0.96 (the ray starts at the eye; the orb behind
   her is not on it).

So the pitch difference (1.1666 vs 1.1786) is a marker of how far the chase camera had eased at the
steep-down look; the flip from 0.92 to 0.04 comes from a few cm of camera position deciding whether the
camera ray clips the bobbing FunPass orb behind the player. The near-miss helper does not read pitch and
is not meant to run when the centre ray is on a zap target: the orb is what the reticle is on (the shot
is cast along the camera's forward ray through the middle of the screen, piece 491). The 646 gate's
0.92 was the same phase luck.

## 4. What I did not change, and why

No game code changed:
- The cone has no pitch-dependent band to fix.
- Making the ray ignore a ZapTarget between the camera and the head would change piece-491 shot targeting
  (a pickup under the reticle would no longer be zapped) — that is a targeting rule, not an aim-assist
  defect, and it is for the user to rule on.
- The probe was not changed (no aim, no bar, no band).

## 5. Proposed probe intent change (for the user to rule on; NOT applied)

Stated intent: "the clean target is the only zap target in the third-person centre ray during the band
scan". One-line candidate in `qa_third_person.gd` `_scenario`, before `var third_band := await _assist_band(clean, side)`
and restored after the first-person scan:

```gdscript
for z: ZapTarget in game.find_children("*", "ZapTarget", true, false):
    if z != clean:
        z.collision_layer = 0
```

(restore `z.collision_layer = 2` after the scan). This leaves the helper, the aims and the bars as they
are, and removes the orb from the scan. Not tried: the suite run took the remaining time.

## 6. Hand check at two pitches

Not done. The two diag logs give first person 0.96 and third person 0.92 (ray clear) at look pitch
+0.600 only. A level (0.0) and a steep-down hand check in both views was not run.

## 7. Suite result

See `logs/gate-summary.txt`, `logs/gate-exit.txt`, `logs/gate-*.log`.

Full suite (`scripts/gate-647b.sh`, main tree at `3c44f93` = game code of `a9e35ca`, started 14:43 UTC, ended 15:28:47 UTC):
`entries=125`, `pass-lines=5156`, `fail-lines=0`, `exit=1`, `verdict=SUITE FAILED: 1 script(s)`.
The one failed entry: `third_person` — 54 checks, 2 failures: `third person helps a near miss (0.04 m band)`,
`both views help to the same offset (0.04 vs 0.96 m)`; `AIM283 ... view_pitch=1.1666`, `ASSIST band third=0.04 first=0.96`
(`logs/gate-third_person.log`). No other entry changed against the 647 run (same counts: 125 / 5156 / 1 script).
The suite's `--import` rewrote `.import` files; restored with `git checkout -- godot/assets/models/` after the run.

`qa_opening_loop` at 1200x690 and 1280x720 was NOT re-run this turn (no game code changed since the 647 runs, but
the re-run asked for was not done: the suite took 46 min of the 70 min cap).
