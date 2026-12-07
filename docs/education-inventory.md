# Education inventory — 11.15 Learning by Doing

Every learning stop is classified by the action it asks for. **Kind** is the
shipped `kind` field; **verb** is what the child actually does in the world.
A stop is only "physical" when the answer is an action, not a row of cards.

The gate for this file is `godot/tests/lesson_budget_smoke.gd`: it reads the
shipped content, counts the quiz-shaped stations and staged puzzles, and fails
if Meadow or Grove keeps a quiz row or if the counts rise above the current
budget (12 station quiz lessons, 14 staged `pick`/`sequence` puzzles).

## Station lessons (29)

| Zone | Lesson | Kind | Teaches | Verb now | Reward |
|---|---|---|---|---|---|
| Meadow | `meadow-shape` | step | shapes | **Step on the triangle stone** among three shape stones (0.9). Zap remains as an accessibility alternative, but the cards are gone | 6 |
| Meadow | `meadow-color` | carry | colours | **Carry the blue star** from a loose rune stone to the star hollow | 6 |
| Grove | `grove-b` | carry | letter sounds | **Carry the B stone** to the hollow (B, D, P on loose stones) | 6 |
| Grove | `grove-f` | carry | letter sounds | **Carry the F stone** to the hollow | 6 |
| Grove | `grove-sun` | step | spelling | **Step S, then U, then N** on three letter stones | 6 |
| Grove | `grove-m` | carry | letter sounds | **Carry the M stone** to the hollow | 6 |
| Grove | `grove-cat` | carry | listening | **Carry the T stone** to the hollow | 6 |
| Falls | `falls-count` | carry | numbers | **Carry the five-berry stone** to the counting hollow (4, 6, 5 loose stones) | 6 |
| Falls | `falls-add` | carry | numbers | **Carry the five-berry stone** after counting two and three | 6 |
| Falls | `falls-more` | carry | numbers | **Carry the seven-berry stone**, the larger of two groups | 6 |
| Falls | `falls-order` | step | numbers | **Step 1, 2, 3, 4** on four numbered pads | 6 |
| Falls | `falls-sub` | carry | numbers | **Carry the three-berry stone** left after five take away two | 6 |
| Peaks | `peaks-ab` | pattern | patterns | Proposed: step the song-stones in the AB pattern | 6 |
| Peaks | `peaks-aab` | pattern | patterns | Proposed: step the song-stones in the AAB pattern | 6 |
| Peaks | `peaks-memory3` | memory | memory | Proposed: follow the three-stone song after it plays | 6 |
| Peaks | `peaks-shape` | pick | patterns | Proposed: carry the circle rune to the spire socket | 6 |
| Peaks | `peaks-memory4` | memory | memory | Proposed: follow the four-stone song after it plays | 6 |
| Words | `words-sound` | pick | letters | Proposed: carry the /s/ object to the Sound Arch | 6 |
| Words | `words-rhyme` | pick | words | Proposed: balance the matching rhyme stones on the see-saw | 6 |
| Words | `words-cat` | sequence | words | Proposed: build C-A-T with tiles on the stage | 6 |
| Words | `words-clap` | pick | words | Proposed: clap or stomp the syllable count | 6 |
| Words | `words-animals` | memory | memory | Proposed: lure the animal puppets in the heard order | 6 |
| Words | `words-dog` | sequence | words | Proposed: build D-O-G with tiles on the stage | 6 |
| Cove | `cove-count` | carry | numbers | **Carry the five-shell stone** to the tide hollow (4, 5, 6 loose stones) | 6 |
| Cove | `cove-add` | carry | numbers | **Carry the five-shell stone** after counting two and three | 6 |
| Cove | `cove-take` | carry | numbers | **Carry the three-apple stone** left after five take away two | 6 |
| Cove | `cove-match` | carry | numbers | **Carry the five-fish stone** matching the numeral on the sign | 6 |
| Cove | `cove-more` | carry | numbers | **Carry the seven-crab stone**, the larger group | 6 |
| Cove | `cove-memory` | memory | memory | **Kept as a row:** the sea friends must light up in a demonstrated order; the existing carry/step verbs would turn recall into an undemonstrated sequence. This is the one justified row in the two lifted zones | 6 |

**Counts after 11.15:** 29 stations, 12 quiz-shaped, 17 physical. The 10.9
slice left 22 quiz / 7 physical; the 11.15 Falls and Cove slice converted ten.
Before 10.9 all 29 were quiz-shaped (19 `pick`, 4 `sequence`, 2 `pattern`,
4 `memory`).

## Staged puzzles (18)

`pick`/`sequence` is the shipped kind; **row?** says whether the staging still
amounts to an answer row or already asks the body to do something.

| Zone | Puzzle | Kind | Mechanism | Row? | Next verb |
|---|---|---|---|---|---|
| Grove | `grove-bramble` | pick | word | **yes** | Carry the moss word-stone into the bramble's hollow |
| Grove | `grove-sounds` | sequence | blend | **yes** | Carry the three sound stones to the arch sockets |
| Falls | `falls-steps` | sequence | crossing | no — walk the stepping route | keep |
| Falls | `falls-twenty` | sequence | crossing | no — walk the twenty-step crossing | keep |
| Falls | `falls-spouts` | sequence | spout-ladder | no — climb and redirect the spouts | keep |
| Falls | `falls-fives` | sequence | crate-ferry | no — load and ride the crate ferry | keep |
| Falls | `falls-bridge` | pick | count | **yes** | Carry the right number of planks to the bridge |
| Falls | `falls-cairn` | pages | number-cairn | no — turn the cairn's pages | keep |
| Peaks | `peaks-bridge` | sequence | measure-bridge | no — carry the measured planks | keep |
| Peaks | `peaks-lift` | sequence | pattern | **yes** | Step the lift pads in the pattern |
| Words | `words-cat` | sequence | hollow-tree | **yes** | Carry letter tiles up the story tree |
| Words | `words-path` | pick | sound | **yes** | Walk the sound path to the matching echo |
| Words | `words-rhythm` | rhythm | rhythm-glade | no — clap and stomp the beat | keep |
| Words | `words-story` | pages | story-tree | no — turn the story pages | keep |
| Words | `words-library` | pages | story-tree | no — turn the library pages | keep |
| Cove | `cove-pebbles` | pick | add | **yes** | Carry pebbles between two tide pools |
| Cove | `cove-tide` | sequence | tide-pool | **yes** | Release the shells in the tide's order |
| Hollow | `hollow-moon` | pick | word | **yes** | Carry the moon word-stone to the lantern socket |

**Counts:** 18 puzzles, 14 with a `pick`/`sequence` field, 9 of those still
answer rows. The five crossings and the rhythm/pages puzzles are already
physical and are not counted against the row budget.

## 10.9 slice (done)

- Seven station lessons converted: both Meadow stations and all five Grove
  stations. No answer row remains on the opening path.
- The budget gate is live in the suite and reads `content.json`.
- New physical verbs share one implementation: `carry` (walk over a loose stone,
  carry it, deliver it to the hollow) and `step` (stand on the stones in order).
  Both keep the existing save id, definition, reward and completion signals.
- A wrong move never loses progress: the stone returns, the hint is spoken, and
  the lesson waits.

## 11.15 slice (done)

- Falls: all five stations converted — four carry-and-place, one ordered step
  circuit. The wheel/sluice vocabulary is present in the surrounding zone; the
  lesson itself reuses the shared carry/step bodies rather than adding a fourth
  lesson implementation.
- Cove: five of six converted — five carry-and-place. `cove-memory` stays a row
  because its objective is remembering a demonstrated sequence, not decoding a
  static question.
- Every converted station keeps its original id, sign, choices, answer, spoken
  prompt and hint, reward, and completion signal.
- The budget gate now enforces 12 quiz stations and 17 physical stations.
- Each lifted zone has one post-star return reason, not a new system: the Falls
test flight (`falls-test-flight`) and the Cove review stand
(`cove-review-stand`). Each is built only when the zone's star was already in
the save at island load, moves Wick or Admiral Pinch to the new prop, and pays
exactly one Story page on the first zap; a repeat zap retells without paying.
- The hero mill wheel and lighthouse were already authored in 11.3. These are
second authored landmark/character anchors in each zone. They occupy reserved
empty patches; they are additions and are not counted in W-09. The separate
W-09 slice replaces the repeated portal arch, moving the count to **6/10**. The
moon observatory is a bonus sixth landmark kind outside the recorded ten and is
not counted.

## Next slice

1. Peaks: `peaks-ab`, `peaks-aab`, `peaks-memory3` with the existing song-stones.
2. Words: `words-sound`, `words-rhyme`, `words-clap` with the existing story
   stage and sound props.
3. Lower `STATION_QUIZ_BUDGET` and `PUZZLE_QUIZ_BUDGET` in
   `lesson_budget_smoke.gd` in the same commit as the conversion, never before.
