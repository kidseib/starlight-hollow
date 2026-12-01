# Curriculum map

What the game teaches, in what order, and how each idea is a verb in the world
rather than a question between worlds.

## Design rules

1. **Learning is the way through the world.** A gate opens because the child
   read, counted, matched or remembered — not because they finished a quiz.
2. **No wrong-answer punishment.** A miss narrows the choices and brings a hint.
3. **Pictures and speech carry the task.** Text mirrors speech; it is never
   required.
4. **The world remembers.** Knowledge that opens a place keeps it open.
5. **Age band 5–7.** Counting to 20, CVC decoding, rhyme, patterns, memory,
   simple adding and taking away. No worksheets, no timers, no scores.

## Reading and phonics

Sequence follows a synthetic-phonics order so blending works from the first set.

| Set | Graphemes | Words the child can decode |
|---|---|---|
| 1 | s a t p | sat, tap, pat, sap |
| 2 | i n m d | pin, tin, dad, man |
| 3 | g o c k | dog, cat, cot, gap |
| 4 | e u r h b f l | hen, bed, red, bug |
| 5 | ck ss ff ll | duck, mess, puff, bell |
| 6 | j v w x y z | jam, vet, wag, box |
| 7 | sh ch th ng | ship, chip, thin, ring |

Taught through play:

- **Phoneme identity** — hear /b/, find the stone that starts with it.
- **Blending** — gather sounds with the Leafwhisk and the word appears.
- **Segmenting** — clap or tap a word into its sounds.
- **Rhyme** — pair pictures that end the same.
- **Sight words** — the, and, I, to, go, see, my, you.
- **Print awareness** — signs in the world carry the same word the child just made.

**Critical:** letter sounds are recorded phonemes (/b/), never letter names read
by a speech engine (`docs/ADR-002-voice.md`).

## Lesson-story coverage

The Storykeeper's Tree (beta.46) and The Storykeeper's Library (beta.47) are
two lesson stories. Together they cover all 21 graphemes in sets 4–7, all eight
sight words, four bonds to twenty and three place-value pages:

- Tree: **h**, **ll**, **x** = /ks/, **sh**; **the**, **and**; 10 + 10, 12 + 8;
  one ten and four ones = 14.
- Library book one: **e, u, r, b, f, l, ck, ss, ff**.
- Library book two: **j, v, w, y, z, ch, th, ng**; sight word **I**.
- Library book three: **to, go, see, my, you**; 9 + 11 and 15 + 5; one ten and
  two/seven ones = 12/17.

Every page is heard as a whole sentence, every choice is a picture or a printed
word/number, and every success names the sound rather than reading a bare
letter's name.

## Mathematics

| Strand | 5-year-old | 6-year-old | 7-year-old |
|---|---|---|---|
| Counting | to 10, one-to-one | to 20, from any number | to 100 in tens |
| Quantity | more/less, same | compare two groups | compare with numerals |
| Number bonds | 1–5 | bonds to 10 | bonds to 20 |
| Adding | within 5, with objects | within 10, pictures then numerals | within 20, counting on |
| Taking away | within 5, objects | within 10 | within 20 |
| Pattern | AB, AAB | ABB, ABC | growing patterns |
| Shape | circle, square, triangle | rectangle, hexagon, 3D names | compose and decompose |
| Measure | longer/shorter, heavier | compare by direct comparison | non-standard units |
| Time | day/night, sequence | o'clock | half past |
| Money | coins as objects | 1p/2p/5p/10p | small totals and change |

## Activity families (M4)

Each family must be playable with bolt, whisk and gaze so every input path stays
valid, and each must change something in the world when solved.

| Family | Verb | Teaches | Example place |
|---|---|---|---|
| Sound painting | Gather phonemes, blend | Blending, segmenting | Grove river |
| Rhythm clap | Clap or tap a rhythm back | Syllables, listening | Glade amphitheatre |
| Air tracing | Draw a glyph with the reticle | Letter formation | Peaks sky shelf |
| Number crossing | Step stones in order | Counting, order | Falls lily path |
| Market maths | Buy with coins, make change | Money, adding | Momo's stall |
| Sun clock | Set the sky to a spoken time | Time | Meadow sundial |
| Measure bridge | Choose planks of the right length | Measure | Peaks ravine |
| Memory parade | Copy a creature's sequence | Working memory | Cove tidepool |

## Mapping to the world

| Place | Curriculum spine | Gate |
|---|---|---|
| Sunbeam Meadow | Shape, colour, pattern, time | Tutorial signs, sundial |
| Letterleaf Grove | Sets 1–3, blending, first words | Sleepy Bramble (read *moss*) |
| Tallybrook Falls | Counting, order, adding, taking away | Lily Crossing (count) |
| Pattern Peaks | Patterns, shape, memory, measure | Sky Stair (pattern) |
| Storysong Glade | Beginning sounds, rhyme, syllables, word building | Listening Path (match a call) |
| Pebblecount Cove | Quantity, numeral matching, compare, money | Great Shell (five) |
| Lantern Hollow | Free exploration, no assessment | Moonword (read *moon*) |

## Adaptive difficulty

Per subject, never global (`src/game/progress.js`). The six records are letters,
words, numbers, patterns, memory and time; `time` arrives with a default for old
saves. The level may change:

- how many misses before a wrong choice fades (1 / 2 / 3),
- how soon a hint arrives (1.9 / 2.7 / 3.6 s),
- **from M4:** which activity is offered next, and how much support is shown
  (ghost preview, count-along, modelled answer).

It must never change sparkles, stars, save keys, or another subject's record.

## What the game deliberately does not do

- No placement test, no grade, no comparison to other children.
- No streak, no daily lock, no energy.
- No reading required to progress.
- No assessment in Lantern Hollow: it is the place you go because it is lovely.
