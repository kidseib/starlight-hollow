# Education inventory — 11.18 Fun Pass

Every learning stop is classified by the action it asks for. **Kind** is the
shipped `kind` field; **verb** is what the child actually does in the world.
A stop is only "physical" when the answer is an action, not a row of cards.

The gate for this file is `godot/tests/lesson_budget_smoke.gd`: it reads the
shipped content, counts the quiz-shaped stations and staged puzzles, and fails
if Meadow or Grove keeps a quiz row or if the counts rise above the current
budget (**2 station quiz lessons, 5 staged `pick`/`sequence` puzzles**).

## Station lessons (33)

| Zone | Lesson | Kind | Teaches | Verb now | Reward |
|---|---|---|---|---|---|
| Meadow | `meadow-shape` | step | shapes | **Step on the triangle stone** among three shape stones | 6 |
| Meadow | `meadow-color` | carry | colours | **Carry the blue star** from a loose rune stone to the star hollow | 6 |
| Grove | `grove-b` | carry | letter sounds | **Carry the B stone** to the hollow (B, D, P on loose stones) | 6 |
| Grove | `grove-f` | carry | letter sounds | **Carry the F stone** to the hollow | 6 |
| Grove | `grove-sun` | step | spelling | **Step S, then U, then N** on three letter stones | 6 |
| Grove | `grove-m` | carry | letter sounds | **Carry the M stone** to the hollow | 6 |
| Grove | `grove-cat` | carry | listening | **Carry the T stone** to the hollow | 6 |
| Falls | `falls-count` | carry | numbers | **Carry the five-berry stone** to the counting hollow | 6 |
| Falls | `falls-add` | carry | numbers | **Carry the five-berry stone** after counting two and three | 6 |
| Falls | `falls-more` | carry | numbers | **Carry the seven-berry stone**, the larger of two groups | 6 |
| Falls | `falls-order` | step | numbers | **Step 1, 2, 3, 4** on four numbered pads | 6 |
| Falls | `falls-sub` | carry | numbers | **Carry the three-berry stone** left after five take away two | 6 |
| Peaks | `peaks-ab` | carry | patterns | **Carry the triangle stone** to the hollow; the AB pattern card stays above the question | 6 |
| Peaks | `peaks-aab` | carry | patterns | **Carry the star stone** to the hollow; the AAB pattern card stays visible | 6 |
| Peaks | `peaks-memory3` | memory / echo | memory | **Watch three lights, then walk the same three stones** in order; the demonstration still plays, but the answer is a body path | 6 |
| Peaks | `peaks-shape` | carry | patterns | **Carry the circle rune** to the spire socket | 6 |
| Peaks | `peaks-memory4` | memory | memory | **Kept as a row:** the four-light demonstration is the objective | 6 |
| Words | `words-sound` | carry | letters | **Carry the sock stone** to the sound hollow (moon, sock, dog) | 6 |
| Words | `words-rhyme` | carry | words | **Carry the hat stone** to the rhyme hollow (hat, sun, dog) | 6 |
| Words | `words-cat` | step | words | **Step C, then A, then T** on three letter pads | 6 |
| Words | `words-clap` | carry | words | **Carry the three-clap stone** to the syllable hollow | 6 |
| Words | `words-animals` | memory / echo | memory | **Watch the animals light up, then walk the same animal stones** in order | 6 |
| Words | `words-dog` | step | words | **Step D, then O, then G** on three letter pads | 6 |
| Cove | `cove-count` | carry | numbers | **Carry the five-shell stone** to the tide hollow | 6 |
| Cove | `cove-add` | carry | numbers | **Carry the five-shell stone** after counting two and three | 6 |
| Cove | `cove-take` | carry | numbers | **Carry the three-apple stone** left after five take away two | 6 |
| Cove | `cove-match` | carry | numbers | **Carry the five-fish stone** matching the numeral on the sign | 6 |
| Cove | `cove-more` | carry | numbers | **Carry the seven-crab stone**, the larger group | 6 |
| Cove | `cove-memory` | memory | memory | **Kept as a row:** the sea friends must light up in a demonstrated order; the demonstrated memory objective is the lesson | 6 |
| Hollow | `hollow-lantern-pattern` | step | patterns | **Step moon, star, moth** on the three lantern stones | 6 |
| Hollow | `hollow-wish-count` | carry | numbers | **Carry the four-wish stone** to the wish hollow | 6 |
| Hollow | `hollow-moon-word` | step | words | **Step on moon** after hearing mmm-ooo-nnn | 6 |
| Hollow | `hollow-lantern-count` | carry | numbers | **Carry the three-lantern stone** after two lanterns and one more | 6 |

**Counts after 11.18:** 33 stations, **2 quiz-shaped, 31 physical**. The two
survivors are the authored memory demonstrations `peaks-memory4` and
`cove-memory`. 11.18 converts `peaks-memory3` and `words-animals` to the shared
echo verb: the lights still demonstrate, then the child walks the same stones
in order. Every one keeps its prompt, hint, reward, save id and demonstrated
sequence. Before 10.9 all 29 original station rows were quiz-shaped; 10.9
converted seven, 11.15 converted ten, 11.16 converted eight, 11.17 added four
physical Hollow rows, and 11.18 converts two memory rows.

## Staged puzzles (20)

`pick`/`sequence` is the shipped kind. **Eleven rows now use a body verb;**
**fifteen are not answer rows** (those eleven, plus three `pages` and one
`rhythm` performance). The five remaining Falls rows are the authored
rising-bridge mechanisms, where the answer row is what makes each bridge piece
rise in turn.

| Zone | Puzzle | Kind | Mechanism | Row? | Verb now / why kept |
|---|---|---|---|---|---|
| Grove | `grove-bramble` | carry | word | **no** | Carry the **moss** word-stone to the bramble hollow |
| Grove | `grove-sounds` | step | blend | **no** | Step **S, U, N** on the arch sound stones; the arch still rises on completion |
| Falls | `falls-steps` | sequence | crossing | **kept** | The five rising stones are the crossing; replacing them with free-standing pads would remove the authored bridge |
| Falls | `falls-twenty` | sequence | crossing | **kept** | Same rising-crossing mechanism, teen sequence |
| Falls | `falls-spouts` | sequence | spout-ladder | **kept** | Each answer wakes a spout used to climb |
| Falls | `falls-fives` | sequence | crate-ferry | **kept** | Each answer loads a crate onto the ferry |
| Falls | `falls-bridge` | pick | count | **kept** | The counted lily answer is what raises the bridge span |
| Falls | `falls-cairn` | pages | number-cairn | no — turn the cairn's pages | keep |
| Peaks | `peaks-bridge` | step | measure-bridge | **no** | Step the **three** then **five** plank pads; the bridge opens on completion |
| Peaks | `peaks-lift` | step | pattern | **no** | Step **star, moon, star**; the lift opens on completion |
| Words | `words-cat` | step | hollow-tree | **no** | Step **C, A, T**; the hollow tree opens on completion |
| Words | `words-path` | carry | sound | **no** | Carry the **frog** stone to the echo hollow |
| Words | `words-rhythm` | rhythm | rhythm-glade | no — clap and stomp the beat | keep |
| Words | `words-story` | pages | story-tree | no — turn the story pages | keep |
| Words | `words-library` | pages | story-tree | no — turn the library pages | keep |
| Cove | `cove-pebbles` | carry | add | **no** | Carry the **five** pebble stone between the tide pools |
| Cove | `cove-tide` | step | tide-pool | **no** | Step **f, i, sh**; the pool opens on completion |
| Hollow | `hollow-moon` | carry | word | **no** | Carry the **moon** word-stone to the lantern socket |
| Hollow | `hollow-bell-sequence` | step | sequence | **no** | Step **low, middle, high** on the three bell stones |
| Hollow | `hollow-moth-word` | carry | word | **no** | Carry the **moth** word-stone to the glowing hollow |

`cove-tide` deliberately becomes a fixed fan of f/i/sh step pads. Its learning
objective is the letter sequence; the old drifting answer target was the
presentation of that row, not a separate mechanic. The `moving` flag remains on
the station as zone dressing, and `moving_targets_smoke` now pins the deliberate
static-pad conversion by id instead of silently accepting any targetless lesson.

**Known id collision.** The Words `words-cat` station at `(-3, 0, -8)` and the
Words Word Tree puzzle at `(-11.97, -25.65)` share the same solved key,
`checkpoint.solved["words-cat"]`. Solving either can make the other look solved
on a later load. This is pre-existing and was deliberately not renamed in 11.16
because a safe fix needs a save migration; the capture filters by subject and
the tests name the station explicitly. It remains an open identity issue, not a
conversion count. The 11.17 analysis in `docs/qa/11.17-words-cat-risk.md` shows
why a migration cannot recover which row an old key meant; the code is unchanged.

**Counts:** 20 puzzles, **5 `pick`/`sequence` rows remain**, all five in the
Falls crossing family. The other 15 are already physical verbs, pages or rhythm.
The total honest quiz count across both ledgers is **7 of 53 learning stops**
(2 station memories + 5 staged Falls bridges), down from 26 before 11.16.
