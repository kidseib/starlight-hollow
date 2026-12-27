# Piece 631 — the tap-landing camera check, and the bare `pending_jump`

Start HEAD `6d7cbd5` (`godot-development`, clean except the three untracked
`.uid` probe files left alone). No build, no export, `godot/VERSION` stays
`godot-alpha.11.75`, Desktop untouched. Record: this file. Evidence:
`docs/qa/631/third_person.log`, `docs/qa/631/qa_feel.log`,
`docs/qa/631/qa_629.log`; scratch diagnostic `godot/build/qa/631/diag_tap.log`
(untracked).

**I did not watch or play this by hand.** Everything below is measured from
the real game code and the probes.

## 1. The check (Part 1)

`godot/tools/qa/qa_third_person.gd` is a gate entry (`third_person` in
`godot/tools/qa/run_suite.sh`); the other third-person camera checks live
there. It runs headless in the gate and the new block adds 58 physics ticks
(under 1 s; the whole probe ran 29 s on this machine). One new check was
added; no existing check, bar or tolerance was changed.

What it does, in the existing jump/land section at the open spawn stand:

- waits for the camera to hold still, then records 30 ticks as the settled
  baseline (largest one-tick vertical move of the settled camera);
- makes a **tap** jump: a bare `pending_jump = true` with no held jump action
  (a one-frame tap, not a full hold). Measured apex 0.985 m, 58 ticks to
  settle;
- records the camera's `global_position.y` every physics tick from the tap
  until the child has landed, `landing_dip` is 0 and the last 6 ticks moved
  less than 0.0002 m;
- measures **dip** = settled camera y after the landing minus the lowest
  camera y in the window; also prints the largest one-tick downward step in
  the window (`tick_drop`) and the settled baseline step.

Line printed (from `docs/qa/631/third_person.log`):

    TAP631 dip=0.0253 tick_drop=0.0903 settled_step=0.00000 settled_y=2.3796 apex=0.985 ticks=58

Check:

    PASS: the chase camera dips 0.025 m across a tap landing (bar 0.05 m, tick drop 0.090 m, settled step 0.00000 m)

A scratch diagnostic on the same tree at the same spawn stand printed the
same numbers (`diag_tap.log`: settled baseline 40 ticks, span 0.00000 m,
max step 0.00000 m; tap dip 0.0253 m, 39 ticks to land, 58 to settle). The
`tick_drop` 0.0903 m is the camera following the child's fall on the landing
tick (the fall is about 0.10 m per tick); it is not the dip. The dip is the
landing's own vertical move.

### The measured value, the bar, and why

- Measured on today's tree: tap-landing camera dip **0.0253 m** (two runs, the
  scratch diagnostic and the gate probe, agree to 4 decimals).
- Bar: **0.05 m** (`TAP631_BAR`). Today's normal held-jump landing dip is
  **0.053 m** (`qa_feel` on the same tree, `FEEL ... cam_dip=0.053`). The bar
  sits about twice the measured tap dip and just under the normal land dip:
  a tap landing is the softer move and must not move the camera vertically
  more than the normal landing already does.
- It does not pass a bad dip: the 624d bridge camera drop was **0.73 m in one
  tick** (`docs/qa/624d`); any tap dip over 0.05 m fails this check. The check
  is red only when the dip is too large; it has no minimum (the `> 0.03 m`
  minimum stays in `qa_feel` for the normal land).
- On today's tree the check is green: 0.0253 m against 0.05 m.

## 2. The bare line in `qa_feel.gd` (Part 2)

`qa_feel.gd:217` was `ex.pending_jump = true` in the "Jump reads: apex, air
time, landing clip" block: a one-frame tap with no held jump action. After
piece 629's jump cut that reads a short hop (about 1.0 m apex), not the
normal held jump the rest of `qa_feel` measures with `_normal_jump()`; the
print said `FEEL jump` without saying which jump it was. **Fixed:** the block
now presses the `jump` action and holds it 32 frames, releasing after the
apex, the same stimulus as `_normal_jump()`; a comment next to it says so.
No check, print name or bar changed. The run now prints the normal jump:
`FEEL jump apex=1.75 air=1.02s lag_max=0.123 lag_apex=0.123 clip=land`.

## 3. Probe counts (run on the edited tree, one at a time)

| Probe | Mode | Checks / failures | Exit | Notes |
|---|---|---|---|---|
| `qa_third_person.gd` | headless | **54 / 0** (was 53 / 0) | 0 | `TAP631 dip=0.0253 tick_drop=0.0903 settled_step=0.00000`; 29 s |
| `qa_feel.gd` | windowed D3D12 | **13 / 0** | 0 | 37 s; `FEEL jump apex=1.75 air=1.02s`, land dip 0.053 m, turn settle 50 ms (approx.), land settle 180 ms (approx.), `start_ms=83 stop_ms=67 stop_dist=0.12 m` |
| `qa_629_movement.gd` | headless | DONE, exit 0 | 0 | `START top 6.80 t90 83 ms`; `JUMP hold 500 ms peak 1.747`; `COYOTE 11 frames / 200 ms`; `BUFFER 150 ms`; 70 `M629` lines |

The `qa_feel` timings move a few ms run to run; read 50 ms and 180 ms as
approximate. The full suite was not run; only the gate probe that changed and
the two probes the change could disturb were run.

## 4. Not proven

- No hand play: nobody felt or watched a tap landing on screen.
- No ROG Ally, no real gamepad, no real touch run.
- The new check was only run headless; the dip was not observed live.
- The full 124-entry gate was not re-run; `qa_third_person` was run alone.
- The check's red case was not produced on the game tree; it rests on the bar
  (0.05 m) against the measured values and the arithmetic above.
