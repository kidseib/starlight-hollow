# 283 — the third-person aim measured, and why build 11.57 is not cut

**The aim gap is real and measured. The fix the owner described works and breaks
the steep looks, so it is reverted and nothing is shipped on it. The suite is
running on this tree; the build waits for it.**

## 1. The aim ray, measured before anything was touched

`qa_third_person.gd` now prints the gap between the aim ray and the view. On the
shipped ray, at the steep up-look the test uses:

```
AIM283 gap=0.21794 rad view_pitch=1.0939 ray_pitch=1.2087
```

**So the ray and the crosshair are 0.218 rad apart at that look**, not 0.456: the
0.456 figure belongs to a different pitch. Below the chase limit the gap follows
the head-versus-camera offset; above it, the view clamps and the ray keeps going.

## 2. The fix, tried and reverted, with its numbers

Ray rebuilt from the camera: `aim_dir = -camera.global_basis.z`, origin on the
camera's forward line 0.45 m past the head (so `AIM_REACH` 16 m and the
`LOOK_PITCH_LIMIT` 1.32 rad clamp are untouched).

```
AIM283 gap=0.00000 rad view_pitch=1.0939 ray_pitch=1.0939
```

**The gap closes to nothing and the run goes 51 pass / 4 fail:**

- `FAIL: the steep up-look finds the golden bud first (<null>)`
- `FAIL: the steep down-look finds the hour stand first (<null>)`
- `FAIL: third person helps a near miss (-1.00 m band)`
- `FAIL: both views help to the same offset (-1.00 vs 1.04 m)`

**Why it fails:** the chase view clamps at **1.094 rad** where the look reaches
**1.32 rad**. Pointing the ray along the view therefore throws away the top
0.226 rad of the child's look — exactly the band where the golden bud and the
Falls hour stand live, and the band pieces 253 and 257 were opened up to reach.

**Closing that needs the camera to tilt further at steep look, which is a camera
change.** The owner's rule for this piece was: if the fix needs more than a small
change, stop and say why; do not rewrite the camera. **So it is reverted**, and
`qa_third_person` is back to **55 pass / 0 fail** on the shipped ray, with the new
check guarding the measured gap (`<= 0.50 rad`) and printing it every run.

**What a later piece would have to do:** raise `CHASE_ORBIT_LIMIT` toward
`LOOK_PITCH_LIMIT` (or add the same over-limit tilt the view already uses at the
top of the range), then point the ray at the view. Two numbers, one camera test,
and `qa_third_person` already measures the result.

## 3. Dead code out of the shipping path

`explorer.gd` no longer carries `begin_hold`, `_hold_tick`, `_end_hold`,
`hold_time`, `hold_target`, `hold_beat`, `hold_started_msec`, `hold_cap_msec`,
`hold_input_at_start`, `hold_jump_at_start` or `signal hold_finished`; the hold
gate at the top of `_physics_process` is gone with them. `meadow.gd` no longer
carries the disabled bud block — the comment says where the hold went and why.
`tools/qa/qa_280_stills.gd` is deleted with the hold it shot. The QA probes that
remain (`STARLIGHT_QA_RING_PROBE`, `STARLIGHT_QA_CLOCK`, `STARLIGHT_QA_NO_HANDOVER_VEIL`)
all default off.

## 4. The market still: not taken

The desktop was never free in this piece: `qa_third_person` was re-run three times
to land the aim question. `qa_276_market.gd` was not run. **There is still no
confirmed market still.** 282's attempt (225,506 B) remains an empty field.

## 5. Build 11.57: not cut, and why

The suite was started on this tree (`build/qa/283-suite`) and **had not finished
when the piece stopped**. Cutting a build without a green suite on its own tree
would break the one rule that has held since 270 (green at 282: 71 entries, 3,252
passes, 0 failures, exit 0), so **11.57 is not sealed**. Nothing was stamped, no
folder was packed, the sealed 11.56 folder was not touched.

**Exact next step:** let `build/qa/283-suite` finish; if it reads 71 / 3,252 / 0 /
exit 0, cut 11.57 with the seal already used for 11.56, take the nine stills from
the packed tree, and record zip size and sha256.

## 6. Numbers on this tree

| reading | value |
|---|---|
| aim ray vs view gap | **0.21794 rad** (measured, steep up-look) |
| `qa_third_person` | **55 pass / 0 fail** |
| `physical_carry` | under 100 ms (from the route runs of 282, unchanged code) |
| `beat_gate_pass` | 22.2 ms / 1 bar, untouched |
| bud frame / ring frame | ~1,000 ms / ~1,000 ms — **uncovered known limits**, clock-driven, ~35 s and ~40 s |

**Targets unchanged and not raised. The two stalls are still uncovered known
limits and the bar was not moved.**
