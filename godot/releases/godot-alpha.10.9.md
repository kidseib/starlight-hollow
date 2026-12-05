# Alpha 10.9 · Learning by Doing

The first lessons stop being quizzes. In Sunbeam Meadow and Letterleaf Grove you
learn a letter sound by carrying the stone that has it, and learn a word by
walking its letters in order.

## The opening path has no answer row

Seven stops were three floating cards and a zap. They are now things to walk to:

- **Carry.** A loose rune stone stands on a plinth beside the booth. Walk onto
  it and you pick it up; the glyph rides low at your side while you walk. Bring
  it to the hollow in front of the dais and it settles into the socket. The right
  stone opens the lesson; the wrong one walks itself home and Honey says what to
  look for. Nothing is lost, timed or scored.
- **Step.** In the Grove spelling lesson and the Meadow shape tutorial, the
  answers sit on the ground as stones. Step on them in order. S, then U, then N
  makes SUN. Standing on the triangle wakes the shape dais. A wrong stone resets
  the sequence with a spoken hint, not a fail state.
- **The shape stones show their shapes.** The first build used plain coloured
  dots for the markers, which made the three stones indistinguishable at a
  distance. They now carry the shape itself at eye height, and the dais is no
  longer the brightest thing in the frame.
- **The carried stone is held low and to the right.** At full centre-screen
  scale it hid the hollow the child needs to walk toward. It is 52% scale and
  offset now, so both the glyph and the destination stay readable.

The stops converted in this build: `meadow-shape` (step), `meadow-color`
(carry), and `grove-b`, `grove-f`, `grove-sun`, `grove-m`, `grove-cat`
(carry/step). Save ids, definitions, rewards, replay and completion signals are
unchanged, so an existing save keeps every solved lesson solved.

## The count is now a gate

`docs/education-inventory.md` classifies all 29 station lessons and 18 staged
puzzles by the action they ask for. `tests/lesson_budget_smoke.gd` reads the
shipped content and fails if the opening path grows a quiz row again or if the
quiz count rises above this milestone's budget: **22 station quiz lessons, 14
staged pick/sequence puzzles, 7 physical stations.** It is a ratchet: later
milestones lower it, never raise it.

Nine staged puzzles are still answer rows (the five Falls/Peaks crossings and
the rhythm and pages puzzles are already physical). They are named in the
inventory and queued behind the remaining Falls and Peaks station lessons.

## Under the hood

- `lesson_station.gd` owns both verbs: plinth stones, the hollow, sockets, the
  side-fan step stones, the carried item, and a loss-free wrong-answer path.
  Physical lessons reject `select()` entirely.
- Step stones sit at 50°, 90° and 130° to the right of the booth, outside the
  approach corridor, so arriving at a sign cannot answer by accident.
- `shape_station.gd` keeps its `pads`/`select` API for the zap/touch
  alternative, but its stones and markers are physical.
- 14 new Kokoro clips (prompts and hints) are baked and shipped; the voice
  manifest is 150 current clips.

## Verified

- Full headless suite, fresh output directory: **31 scripts, 0 failures**,
  including the new `lesson_budget` and `physical_lessons` gates.
- `adventure_smoke` (full campaign and finale), `quest_smoke` and
  `quest_campaign_smoke`: 0 failures.
- Native capture of the shape stones, colour stones, carrying, the colour solve
  and the Grove spelling and B lessons.
- Windows export and packaged smoke: see the release log for this build.

## What this build does not contain

- Human listening or loudness balance across the four Kokoro voices, controller
  and touch play, and child reaction: still none. The 14 new clips are checked
  for presence, identity and duration, not for how they sound together.
- Falls, Peaks, Words and Cove station lessons are still quiz-shaped (22 of 29).
  The Falls wheel and sluice conversion is the next slice, not this one.
- The per-island lighting pass, the original Blender replacement pass and the
  draw-call reduction are untouched roadmap items.
