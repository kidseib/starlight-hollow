# Iteration 70 — Alpha 10.9: Learning by Doing

## What was wrong

The opening path taught every subject the same way: three cards floated above a
sign, and the child zapped the card that matched the spoken prompt. Shapes,
colours and letter sounds are not zapping subjects. The first fifteen minutes
were a quiz between two pieces of world, and the "hands-on" promise of the game
started only after the Grove.

## What changed

- **`world/adventure/lesson_station.gd`** is now the home of two physical verbs.
  `carry` places loose rune stones on plinths around the booth and a hollow with
  dimmed sockets in front of it. Walking onto a stone picks it up; walking to
  the hollow delivers it. The right stone fills the socket, the wrong one returns
  with the spoken hint. `step` places letter stones in a fan beside the booth and
  asks for them in order. Neither path calls `select()`, and both keep the same
  save id, definition, reward and `completed` signal.
- **No answer row remains in Meadow or Grove.** `meadow-shape`,
  `meadow-color`, `grove-b`, `grove-f`, `grove-sun`, `grove-m` and `grove-cat`
  were converted. The old floating cards and posts are gone; the booth, sign
  lantern and replay target stay.
- **`world/shape_station.gd`**: the tutorial's three cards became three stepping
  stones on the ground with eye-height shape markers. Standing on the triangle
  solves it. The `pads`/`pad_nodes`/`select` API is unchanged, so zapping remains
  an accessibility alternative and the old retry gate still runs.
- **`world/meadow_shape.tres`** and **`content.json`** carry the new prompt and
  hint ids and the physical definitions.
- **`tools/voice/extra_lines.json`** adds 14 clips (eight prompts and six hints
  are new; two hints re-use the shield lesson wording). The bake is incremental
  and all 150 lines are present.
- **`tests/lesson_budget_smoke.gd`** reads the shipped content and enforces the
  budget: 22 station quiz lessons, 14 staged `pick`/`sequence` puzzles, seven
  physical stations, no quiz row in Meadow or Grove, and a shipped clip for
  every prompt and hint.
- **`tests/physical_lessons_smoke.gd`** walks the explorer onto a loose stone,
  carries it to the hollow, refuses the wrong one, solves the blue star, steps
  N (reset), then S-U-N, and stands on the shape tutorial. It never calls
  `select()`.
- **`tools/qa/qa_physical_tour.gd`** captures the new stops on the native
  renderer.
- `adventure_smoke`, `quest_campaign_smoke`, `slice_smoke` and `facing_smoke`
  now drive the physical path instead of zapping a row.

## Why carry and step

A five-to-ten-year-old learns a letter sound by moving a thing that carries the
sound, not by pointing at a card. Carry also gives the world a reason to be
walked: the stones sit in a fan around the booth, so the child crosses ground,
looks at the glyph, and brings it back. Step is the cheapest physical verb that
already exists everywhere in the game — the Peaks remembering stones and the
Hollow festival bells both use it — and it fits spelling order exactly: S, then
U, then N.

Both verbs are deliberately loss-free. A wrong delivery is a spoken hint and a
stone that walks itself home. No timer, no score, no failure state.

## Layout and readability

- Carry stones sit on short plinths in a 56° fan around the booth; the hollow is
  in front of the dais. The glyph is a camera-facing billboard, so it never turns
  its back while the stone bobs.
- Step stones sit in a 50°–130° fan to the right of the booth, outside the
  walk-up line. A child arriving at the sign cannot answer by accident.
- The shape tutorial uses the same side fan and carries the shape itself on the
  eye-height marker; the first capture showed plain coloured dots, which made
  the three stones indistinguishable.
- The carried stone is held low and to the right at 52% scale. The first capture
  had it filling the centre of the screen, which hid the hollow the child needs
  to walk toward.

## Budget and the next slice

`lesson_budget_smoke.gd` is the honest count: 22 of 29 stations are still
quiz-shaped, and 14 staged puzzles still carry `pick`/`sequence` (nine of them
are answer rows; five are already crossings). The numbers only fall. The next
slice converts Falls with the wheel and sluice that already exist, then Peaks
with the song-stones.

## Verified

- Full headless suite, fresh `-Out build/qa/alpha10.9-a`: **31 scripts, 0
  failures**, including the new budget and physical-lesson gates.
- `adventure_smoke` (full campaign and finale), `quest_smoke` and
  `quest_campaign_smoke`: 0 failures.
- Native capture of the shape stones, colour stones, carrying, the colour solve,
  the Grove spelling lesson and the Grove B stone; the captures are stored under
  `godot/build/qa/physical2/`.
- **Not verified:** human listening of the 14 new Kokoro clips, a physical
  controller/touch pass, a child session, and the packaged EXE after the version
  bump. Those remain open evidence gaps, not claims.
