# 163 — the shelf pad moved off the trail walk

11 December 2026. One placement. No movement constant, no shelf height, no wind
value and no other art changed.

## What was wrong

`pad-shelf-south` stood at (4.2, 26.35): **0.95 m** from the stone shelf's grab
stand at (4.2, 25.4), on the worn stones a child walks up, and inside the pad's
own 1.02 m trigger. So the walk in to the shelf ended in a launch onto the 3.19 m
top, the pull-up was never reached, and the ledge stone was paid from the pad
alone. Two probes were red for that one cause: `ledge_grip` 3 of 15 and
`third_person` 6 of 36.

## What changed

The pad now stands **east of the shelf at (7.0, 24.0)**, on the ground at 0.26 m.
It is the one line of product code in this iteration, in
`godot/world/adventure/island_runtime.gd` `_add_move_toys`.

| Distance | Value |
|---|---|
| To the trail walk line (x = 4.2) | 2.80 m (1.78 m clear of the trigger) |
| To the grab stand (4.2, 25.4) | 3.13 m |
| To the shelf's east face (x = 5.225) | 1.78 m; the 1.15 m leaf bed stops 0.62 m short |
| To the wind column (11, 24) | 4.00 m |

The shortcut survives: she walks at the shelf, the pad fires 1.02 m out, she
crosses the east face about 1.4 m above the top without touching it, lets go at
the lip, and one step puts her down at 3.21 m, 0.42 m from the top's centre; she
stays 40 frames and the pull-up verb is never used. Peak 5.21 m.

The step is part of the verb, and the note must not pretend otherwise: the arc
alone does not end on the shelf (a let-go drops her on the grass 0.8 m east of
the rock; holding forward carries her over the top). No loss either way.

## Verification

- `qa_bounce_pad` **31/0** — identical numbers in three separate runs
  (`peak=5.21 … landed_y=3.21 on_top=true frames=40 grab=0`), so the shortcut is
  deterministic.
- `ledge_grip` **15/0** (was 3): verb off peaks 2.10 and the stone stays unpaid;
  verb on catches in 20.7 ms, 98 frames on top, the caption plays.
- `third_person` **44/0** (was 6).
- `qa_wind_lift` **25/0**, `qa_touch_arc` **16/0**.
- Full suite: see `MISSION_STATE.md`; both runs of this tree are recorded there.
- One new still, `docs/qa/162-move-toys/162-04-pad-and-shelf.png`, from the
  child's own camera at (4.6, 28.2) with the pad at (7.0, 24.0) and the shelf at
  (4.2, 24.0) in the same frame, 1920×1080.

## What the probe now does differently

`qa_bounce_pad._shortcut` places her and turns her once; `_turn_to` can stop
~0.3 rad short in a headless run, which threw the run off the shelf. It now walks
her in at the shelf from the pad's far side, which corrects its own heading every
frame. Not one check was added, removed or relaxed. The probe also prints the
launch and landing points and can print the flight trace under
`STARLIGHT_QA_FLIGHT_TRACE=1`.

## Audit

One independent audit pass on `95dd2b6` (the placement commit). Its findings
fixed here: the false "the east face stops her rise" claim, a hand-written "2.1 m
east" in the code comment (the real distance is 2.8 m), an over-precise landing
claim, and the unstated fact that the shortcut needs the step. Its open item:
**the shortcut is proven for the let-go-and-step pattern only**; a child's two
natural extremes are arithmetic, not measured, and a spot where the arc alone
lands her on the top would put the 1.15 m leaf bed inside the stone.

## What is not proven

- No child, pad, touch or human play. The still is a still.
- Nothing here is hardware or Windows-runtime evidence.
