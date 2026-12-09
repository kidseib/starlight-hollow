# 112 — one movement verb past the Grove: the Falls ledge

Date: 2026-12-09. Branch: main. Predecessor: note 111.

## Why the Falls, and why a ledge grab

The Falls is the first zone after the Grove and the first place the trail stops
asking the hands for anything; its ground is flat and walkable, so a shelf fits
where a slope or a gap would not. The verb is a grab-and-pull-up: the child
jumps at a stone lip and the hands catch it. No new button — jump and forward
are the two things a child already uses in the first minute.

## Shelf position and shape (second pass)

The shelf moved to `(4.2, 24)`, clear of the Falls plumb-frame prop that used
to sit right behind it. Its top is 3.19 m over the ground (base 0.34 m). The
collision is still one box, 2.05 x 2.9 x 1.85, and the catch and pull-up are
unchanged. The visible face is four upright stone slabs of different widths,
depths and tints, a warm lip band 0.28 m tall that stands proud of the face, a
pale band under it, moss on the lip and down the joints, two fallen chunks and
a rounded stone at the foot, and a worn line of flat stones that leads in from
the Falls trail at x=0. None of the added pieces carry collision, so they cannot
become steps to the top.

## What is in the tree

- `godot/world/ledge_shelf.gd`: a sheer stone shelf 2.9 m over the Falls ground,
  with a warm lip, moss and two low stones at its foot. It exposes `can_grab`,
  `hang_point` and `top_point`.
- `godot/player/explorer.gd`: while airborne, the child within 0.45–2.35 m of
  the face and whose hands (feet + 1.35 m) are within 0.95 m of the lip catches
  it; 0.14 s hang, then a 0.42 s smoothstep pull-up onto the top. `pulled_up`
  signal. `STARLIGHT_QA_NO_LEDGE=1` disables the catch so the check can prove
  the beat fails without the verb.
- `godot/world/adventure/content.json`: `falls-ledge-stone`, a warm stone
  floating above the back edge of the top (`[6.5, 3.69, 22.85]`), paid on
  proximity like every other hidden find. It cannot be paid from the ground:
  the jump's feet peak 2.31 m over the ground and the stone sits 1.18 m over
  the top, 1.15 m in from the front edge.
- New line `secret-ledge-4b7e2a19` ("Up on the ledge! A warm stone was waiting
  there for you."), baked to `godot/assets/adventure_voice/secret-ledge-4b7e2a19.ogg`
  (29,426 B, SHA-256 `b0f814f4e85f08dd2bb22f529e249ef1e3414f122da95cc38ec0ca35cf02fd69`),
  preloaded with the rest of the manifest.

## The check, and what it measured

`godot/tools/qa/qa_ledge_beat.gd`, 11 checks, 0 failures, 71 s
(`build/qa/19.ledge10`):

- The shelf's top is 3.17 m over the ground; the four approaches are flat
  (0.32 m base).
- Verb off: the same real SPACE jump peaks at 2.08 m, never catches the lip and
  never pays the stone.
- Verb on: the same jump catches the lip, the pull-up lands the child on the
  top (feet 3.19), the stone pays and its caption plays.
- Walk in: the child walks from the Falls landing `(0, 32)` to the shelf foot
  with forward and turn input only (no placement, no drag): 9 m in **3,110 ms**,
  ending **0.45 m** from the seat.
- Verb off, running jump at the shelf: peak **2.11 m**, no catch, no pay.
- Verb on, the same running jump: catch **222.5 ms** after the press (**211.9 ms**
  inside the engine), pull-up to feet **3.21 m** (top 3.19), stone paid, caption
  played.
- 13 checks, 0 failures, 61 s (`build/qa/20.ledge6`).

Stills at 1600x900, same trail-side camera at 4 m and 8 m:
`ledge-01-before-4m`, `ledge-01-before-8m`, `ledge-03-after-4m`,
`ledge-03-after-8m`, plus `ledge-03-after-top` from the child's eyes on the
top. The 8 m shot shows the shelf on the trail with the water wheel behind the
left shoulder; the 4 m shot shows the cracked face and the warm lip.

## Latency: the press is the catch

The first version only caught on the airborne pass, so a run at the wall
answered 219 ms after the press. The catch now starts on the press itself:
within 1.45 m of the face the child rises into a 0.24 s catch, hangs 0.08 s,
then pulls up for 0.42 s. `qa_ledge_beat` measures **10.0 ms** from the press
to the catch (the engine reports 0.0: the same frame), and the child stands on
the 3.19 m top for 98 physics frames and is still there after 0.8 s. The reach
and the catch now share one face (`face_out`) and one set of constants; the
catch keeps an outward bound of 2.35 m, and the probe checks that a body 3 m
out at lip height is not caught. The far catch (0.45-2.35 m, hands at the
lip) stays for running jumps. The verb-disabled run still peaks 2.09 m, never
catches and never pays.

`qa_ledge_beat.gd` is now entry `ledge_grip` in `tools/qa/run_suite.sh`; it
sets `capture_enabled = false` under headless, so the suite runs the same 13
checks without a window.

## The hop after the pull-up

The press that started the catch stayed `pending_jump` for the whole grab,
because the grab path returns before the input flag is cleared. When the pull
ended, the flag re-armed the jump buffer and the child hopped off the top about
12 frames later. The catch and the end of the pull now clear `pending_jump` as
well as `jump_buffer`, and a 0.15 s grace covers the landing. The probe now
checks both the frames on top and the settled feet after 0.8 s: 15 checks, 0
failures, 98 frames on top, settled 3.21 m on a 3.19 m top.

## Not done in this pass

- Every gate ran on the final tree (`build/qa/20.*`): suite `SUITE PASSED`,
  48 scripts, 2,574 PASS lines, 0 FAIL; chapter 1 `qa_opening_loop` 85.4 s, 13
  interactions, 9.1/min, payoff frame 16.97 ms, 0 over of 1,482 (its 8 failures
  are the known-broken chapter-2 tail, the same ones note 111 recorded);
  chapter 2 32/0 (ask 11.9, hint 19.5, payoff 22.4, 10.7/min, 16.22 ms, 0 over
  of 196); resume 8/0 in 30 s; route 39/0 in 94 s; returns walk 44/0 in 186 s,
  reload `paid=3 discoveries=3`.
- Stamp `builds/2026-12-09_0050_11.24-ledge3-dev/` (197,532,928 B, SHA-256
  `b11a1712cdce0ce227d1eade3744a668cfe04ba33b84f74180bcaf90de90818a`), code
  `4ada09a`, five stills and seven logs. One independent audit ran; its
  findings were fixed: the HANDOFF/MISSION_STATE history was restored, the new
  clip is now in `preload.txt` (voice preload smoke passes), dead shelf fields
  and the stale probe header are gone, and the probe re-ran 13/0 after those
  edits.
- Part B (one W-09 landmark) not started.
- The walk in is driven by the QA harness's own turn-and-forward loop, which is
  the same input path a child uses but not a child's hands. The path from the
  landing to the shelf crosses open grass and no collider; a human should walk
  it once with a controller.
