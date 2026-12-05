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
- **Checking your work is allowed.** Once a letter is part of the word, walking
  back over that stone leaves the word alone. A child who goes back to check
  the S after S-U does not lose it.
- **The stones ring the clearing.** They sit 4.8 m out, and the hollow sits in
  front at 2.55 m, so the blue star cannot be picked up and delivered by the
  same walk. The child has to go to a stone, pick it up, and bring it back.
- **The shape stones show their shapes.** The first build used plain coloured
  dots for the markers, which made the three stones indistinguishable at a
  distance. They now carry the shape itself at eye height, and the dais is no
  longer the brightest thing in the frame. The prompt asks the child to step on
  the triangle to *wake the meadow*, not to wake a tool the lesson never uses.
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

## The Grove B nook moved

The first release job of this milestone failed its own campaign gate. The B practice
nook's carry ring reached the path to the S letterling, so the headless
campaign picked up the B stone in passing and delivered it to the hollow: the
run solved a practice lesson without meaning to. The nook moved west, away from
the Sun Arch path, and the headless campaign is now 103 checks / 0 failures. The
B, D and P stones still read from the path, but the route no longer touches
them.

## Note on the first release attempt

The first `[release]` push (`68850bf`) failed in the Windows preview job before
any tag was created. The cause was the accidental Grove B solve above, which
only appeared under the CI's fixed-fps headless route. No version was published
and `godot-alpha.10.9` stayed free. This build is the fix: the nook moved, the
CI test list now runs `lesson_budget` and `physical_lessons` too, the full suite
is re-run, the Windows artifact is rebuilt and the packaged smoke is repeated.

## Published

Published as a pre-release on 5 December 2026 from tag `godot-alpha.10.9`
(`24a808c`), run `47482547824`. The release has 62 assets: the 116.4 MB Windows
zip, 49 captures, `SHA256SUMS.txt`, `ASSET_CREDITS.md`, `START-HERE.txt` and the
portable-save and developer-console guides. The first attempt failed before any
tag existed; the corrected run passed and published.

## Verified

- Full headless suite, fresh output directory (`build/qa/alpha10.9-c`): **31
  scripts, 0 failures**, including `lesson_budget` and `physical_lessons`.
- The exact CI headless campaign (`--fixed-fps 60`): **103 checks, 0 failures**,
  including the arrival walk.
- `adventure_smoke` (full campaign and finale), `quest_smoke` and
  `quest_campaign_smoke`: 0 failures.
- `qa_complete_campaign`: **103 checks, 0 failures**, including the arrival walk
  to the Star Tree and the key scene after it. The scenario re-enters the meadow
  first so a chapter card or queued recording left by the test's forced
  collection cannot make the walk fail; the walk assertion itself is not
  bypassed.
- Native capture of the shape stones, colour stones, carrying, the colour solve
  and the Grove spelling and B lessons.
- Windows export: `StarlightHollow.exe`, **192,464,704 bytes**, version
  `godot-alpha.10.9`, rebuilt at 05:04 UTC after the Grove B move. The packaged
  smoke exits 0 and reports **118.0 FPS mean / 8.36 ms p95**, **784 mean draw
  calls** and 124 MB video memory on the development Radeon. This is one machine,
  not a hardware matrix.

## What this build does not contain

- Human listening or loudness balance across the four Kokoro voices, controller
  and touch play, and child reaction: still none. The 14 new clips are checked
  for presence, identity and duration, not for how they sound together.
- Falls, Peaks, Words and Cove station lessons are still quiz-shaped (22 of 29).
  The Falls wheel and sluice conversion is the next slice, not this one.
- The per-island lighting pass, the original Blender replacement pass and the
  draw-call reduction are untouched roadmap items.
