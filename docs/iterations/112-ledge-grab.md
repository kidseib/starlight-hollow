# 112 — one movement verb past the Grove: the Falls ledge

Date: 2026-12-09. Branch: main. Predecessor: note 111.

## Why the Falls, and why a ledge grab

The Falls is the first zone after the Grove and the first place the trail stops
asking the hands for anything; its ground is flat and walkable, so a shelf fits
where a slope or a gap would not. The verb is a grab-and-pull-up: the child
jumps at a stone lip and the hands catch it. No new button — jump and forward
are the two things a child already uses in the first minute.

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
- Press-to-catch latency: **102.7 ms** measured on the harness clock, **85.4 ms**
  reported inside the engine (jump press to the first hang frame).

Stills at 1600x900: `ledge-01-before`, `ledge-02-jump`, `ledge-03-after`.
The before still is a close-up of the shelf's face (flat grey fills the frame);
the after still is the view from the top. The shelf reads as a plain block from
2–3 m away; it needs shape work before it earns a place in a child's eye.

## Not done in this pass

- The suite, route probe, returns walk, ch1, ch2 and resume were **not** re-run
  on this tree. The bars are therefore unproven for this change.
- No stamped build. No README "what you'll notice" line.
- Part B (one W-09 landmark) not started.
- The harness places the child at the foot of the shelf instead of walking
  there: the walk-to-ledge approach in earlier probe runs drifted diagonally
  and steered the child past the shelf. Input is real from the jump onward; the
  approach itself is not yet proved by a walked path.
