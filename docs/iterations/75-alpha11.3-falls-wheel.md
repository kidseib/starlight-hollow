# Iteration 75 — Alpha 11.3: The Mill Turns

**Date:** 5 December 2026
**Milestone:** 11.3 Faces and Places — second slice, shipped on `godot-development`
**Code checkpoint:** `fcecd25`
**Records:** `d7b4e5d` (the cycle-pin correction follows it)
**Cycle:** started 10:50:36; **114 min 01 s** to the records commit
**Tags:** no new tag. `godot-alpha.11.3` remains the first-slice tag at `00a640e`
(tag object `df94d11`); 11.0, 11.1 and 11.2 are unchanged.

## What is playable

Tallybrook Falls now has a real mill wheel behind the counting-wheel repair
stand. It is a braced oak frame on a stone plinth, with a twelve-bucket wheel,
iron tyres, a brass hub and a small mill lantern. The wheel does not move while
the counting wheel is broken; after the repair it turns continuously. Reduced
motion holds it at its current angle instead of freezing it back to a rest pose.

At dusk and night a **Last Drop** waits at the mill's south foot:

> A Last Drop! It got tired of falling and decided to stay. Very sensible.

It uses the ordinary proximity path. Walking into it removes the drop, captions
and voices `secret-falls-lastdrop`, raises the Codex treasure total to 20 and
the found count by one, and the find survives a reload. The Codex now says
`Treasures 1 / 20` after the first find and leaves the shelf keepsakes separate.

## The structure

`island_runtime.gd` no longer owns landmark art. All six kinds — book, wheel,
spire, stage, lighthouse and moon — moved to
`world/adventure/landmark_art.gd`, which exposes:

- `KINDS`, the registry: builder name plus the local ray-target size and centre;
- `target(kind)`, the one owner of that target geometry;
- `build(landmark, kind, accent, cold)`, which returns only the references the
  runtime animates: water group, storybook leaves, wheel rotor, beacon lens,
  beam and light.

The runtime now does placement, wonder targeting and beacon warm/cold state.
The Grove book, Peaks spire, Words stage, Cove lighthouse and moon reproduce
their existing geometry and collision; only the wheel gained authored art and
collision. `_build_beacon()` and `_storybook_model()` were removed from the
runtime rather than duplicated.

## The art

`godot/tools/build_falls_wheel.py` builds the model from scratch in Blender
4.5.3. Static timber, stone, brass and moss merge by material; the turning parts
merge by material under one `WheelRotor` empty. The finished GLB is **11 meshes**
(7 static, 4 rotor), **1,624,508 bytes**, SHA-256
`0e269378411c1b176889b162186ccf826254914cb83838550cbe4cf59b5c97d6`, with
**28,168 triangles / 45,116 vertices**.
The near shroud is smaller than the far one so the buckets read from the
landing path instead of the wheel looking like a ship's wheel. The lantern sits
proud of the near post, and a warm spill light crosses the wheel face at night.

The GLB bounds are **4.70 m wide, 3.19 m deep and 3.24 m tall** (including
the feeder gantry) before the landmark's 1.35 scale. The flume water stays procedural because the
runtime toggles it with the repair quest. Collision covers the plinth, the two main posts, the two rear gantry posts and
a thin wheel disc; the route around both sides stays open.

## Verification

- Full gate `godot/build/qa/alpha11.3-wheel-gate5/`: **suite 32/0; campaign
  105/0 in 351 s** (suite portion 173 s; 547 s from the first suite log to
  the campaign exit),
  **504 turn / 49 pitch injections**; exit 0.
- `island_hours_smoke`: **140 PASS / 0 FAIL**, including the authored wheel,
  measured 11 meshes, six collision bodies, a turning wheel that stays on its
  axle, still-broken/turning/reduced-motion behaviour, the dusk/night window,
  shipped clip, walk-in, removal, reload and ledger increment.
- Native `qa_falls_wheel_capture`: **39 checks / 0 failures in 55 s**
  (`godot/build/qa/alpha11.3-wheel9/`), broken and repaired turning-wheel
  stills, day and night wheel stills, all three paddles collected and fitted
  through the ordinary interaction ray, the Last Drop walked into through
  proximity, the voice channel checked, the caption checked, a real island
  rebuild proving the drop does not respawn or pay twice, the Codex opened at
  `1 / 20` after it, and the save reloaded. The stills were inspected; this is
  not a human visual review.
- The existing `qa_moonribbon_capture` still passes **16/0 in 36 s** after the
  extraction (`build/qa/alpha11.3-moonribbon-check/`), so the book did not
  change behaviour.
- Focused `collision_smoke` **103/0** and `quest_smoke` **77/0** passed before
  the full gate.

## What this cycle did not do

- Eight of W-09's ten placeholder targets remain: Peaks spire, Words stage,
  Cove lighthouse, and the repeated island props.
- No draw-call or frame-time measurement was taken for this landmark; the
  recorded asset facts are 11 meshes, 28,168 triangles, 1,624,508 bytes and
  two OmniLight3D nodes.
- No human listening, child-paced, controller, touch or human visual pass.
- The wheel turns only after the repair and has no separate sound cue; the mill
  lantern is a light, not a new audio source.
- `godot-alpha.11.3` was not re-tagged. This slice ships on the branch; a new
  consolidated prerelease can carry it when the next milestone gate is ready.
