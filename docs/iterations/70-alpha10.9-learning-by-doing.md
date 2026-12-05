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

- Carry stones ring the clearing at 4.8 m in a 60° fan; the hollow is in front of
  the dais at 2.55 m. The gap is larger than the pickup (0.95 m) plus the
  deposit reach (1.35 m), so walking to the hollow cannot pick up and deliver a
  stone in the same step. The first build placed the centre stone at 4.1 m and
  three of the five carry lessons completed themselves on the approach; the
  audit caught it and `physical_lessons_smoke` now asserts the gap.
- The glyph is a camera-facing billboard, so it never turns its back while the
  stone bobs.
- Step stones sit in a 50°–130° fan to the right of the booth, outside the
  walk-up line. A child arriving at the sign cannot answer by accident.
- The shape tutorial uses the same side fan and carries the shape itself on the
  eye-height marker; the first capture showed plain coloured dots, which made
  the three stones indistinguishable.
- The carried stone is held low and to the right at 52% scale. The first capture
  had it filling the centre of the screen, which hid the hollow the child needs
  to walk toward.

## Review fixes

- **Carry geometry.** The loose stones moved from a 3.55 m fan to a 4.8 m ring,
  and the centre stone is beyond the hollow rather than between the child and
  it. The regression checks every stone's flat distance from the hollow and
  walks the arrival line before touching a stone.
- **Checking your work.** Stepping back onto a letter that is already part of
  the word no longer resets it. `S`, step off, back onto `S` keeps progress at
  one; the test does exactly that before `U` and `N`.
- **One wording, one source.** The shape prompt now says *wake the meadow* (the
  old line said *blaster*, and the physical lesson does not use a tool). The new
  clip is baked, and `lesson_budget_smoke` asserts that `meadow_shape.tres` and
  `content.json` agree on choices, answer, caption and clip.
- **Campaign gate.** The final walk now faces the tree and clears the arrival
  velocity first, and the scenario asserts the walk instead of silently placing
  the explorer. The placement remains only as a labelled fallback if a future
  fence dodge fails.

## The first release job and the Grove B move

The first `[release]` push (`68850bf`) failed in the Windows preview job. The
headless campaign's `used_practice` assertion found `grove-b` solved even though
the script never visits a practice sign. The B nook at `(-18, 16)` had its carry
ring across the path to the S letterling at `(-19, 9)`, so the walk picked up the
centre B stone and delivered it to the hollow in passing. The windowed run had
not hit it; the CI's fixed-fps route did.

The nook moved to `(-24, 22)`, west of the S route, and the exact CI command
(`--fixed-fps 60`, headless) now passes 103/0 with the walk assertion. The B, D
and P stones still read from the path, but the route no longer touches the ring.
This is a content-layout fix, not a test exemption: the campaign assertion is
unchanged and still fails on any solved practice station. The Windows artifact
was rebuilt after the move and the packaged smoke repeated; the workstation
suite was rerun as `alpha10.9-c` (31/0).

The corrected `[release]` commit published as `godot-alpha.10.9` at `24a808c`
(run `47482547824`): windows-preview green with the 29 suite gates it ran plus
the cinematic and campaign checks; `arrival_view` and `storage_recovery` passed
locally and were added to CI in the follow-up commit. 62 release assets, Windows
zip 116,426,454 bytes, 54 captures and `SHA256SUMS.txt` verified through the
GitHub API. The tag was created only after the fixed commit passed; no tag was
moved.

## Budget and the next slice

`lesson_budget_smoke.gd` is the honest count: 22 of 29 stations are still
quiz-shaped, and 14 staged puzzles still carry `pick`/`sequence` (nine of them
are answer rows; five are already crossings). The numbers only fall. The next
slice converts Falls with the wheel and sluice that already exist, then Peaks
with the song-stones.

## Verified

- Full headless suite, fresh `-Out build/qa/alpha10.9-a`: **31 scripts, 0
  failures**, including the new budget and physical-lesson gates. The suite is
  re-run on the release commit after the review fixes.
- `qa_complete_campaign`: **103 checks, 0 failures** in
  `build/qa/alpha10.9-campaign6/`, including `The player walks from the meadow
  arch to the Star Tree`. Campaign5, without the clean meadow re-entry, failed
  that walk after 46 dodges; the avatar was moving, not frozen, so this is a
  harness pathing state, not a proven player lock. The scenario now re-enters
  the meadow first, asserts the walk and only then uses a labelled placement
  fallback.
- `adventure_smoke` (full campaign and finale), `quest_smoke` and
  `quest_campaign_smoke`: 0 failures.
- Native capture of the shape stones, colour stones, carrying, the colour solve,
  the Grove spelling lesson and the Grove B stone; the captures are stored under
  `godot/build/qa/physical2/`.
- **Not verified:** human listening of the 14 new Kokoro clips, a physical
  controller/touch pass, a child session, and the packaged EXE after the version
  bump. Those remain open evidence gaps, not claims.
- The independent audit's first pass found the carry overlap, the step-back
  reset and the *blaster* wording; all three are fixed above and covered by
  assertions. Its suggestions to split `lesson_station.gd` and share the step
  helper are recorded for 11.x, not done inside a release fix.
