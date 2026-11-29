# Iteration 41 — The Twin Spouts: skip counting by twos

Date: 29 November 2026. Release: **v0.1.5-beta.22**.

## Why this iteration

HANDOFF named B-12 growth: a skip-counting seam in the falls. The Counting
Steps teaches one-to-one counting on flat stones; this station had to teach the
*pattern* of counting by twos without becoming the same station with new
numbers painted on it.

## What a child does

At the top of Tallybrook Falls, five spouts climb a rock face, each fed by two
springs. Pip gives the objective once — “two, four, six, eight, ten!” — and the
station speaks the same five numbers after the sentence ends, so the pattern is
heard as instruction and again as demonstration.

Each stone a child zaps speaks its number. The right next multiple of two opens
one spout: a jet of water appears, the bowl beneath it glows, and it stays open.
A wrong stone says its own number; Pip counts by twos again and names the next
one; a second miss dims the odd distractor. Nothing ever closes a spout.

At ten, all five jets pour, the flume fills with light, and a little leaf boat
with a lantern sails down the flume into a glowing pool. The reward is motion
the child caused — water and a boat — not a number changing colour.

## Why it is not Counting Steps again

| | The Counting Steps (`falls-steps`) | The Twin Spouts (`falls-spouts`) |
|---|---|---|
| Interaction | zap 1–5 in counting order | zap 2, 4, 6, 8, 10 in twos |
| Silhouette | flat brook, sleeping stones | cliff of five shelves with jets |
| Progress cue | a stone rises per count | a spout pours and its bowl glows |
| Completion | stones form a walkable path | flume fills, lantern boat sails into a pool |
| World change | the crossing becomes ground | water moves and lights the pool downstream |

They share the sequence/progression/save/input plumbing (`sequence`,
`patternComplete`, `applyStep`, `activeChoices`), and the new kind `skip` uses
the same stones, saves and four input paths. The mechanism is selected by
`def.mechanism === 'spout-ladder'`.

## Educational accuracy

- `skipOrder(2, 5)` is exactly `['2','4','6','8','10']`, the same list as
  `SKIP_BY_TWOS`; every value is the next multiple of two and every value has a
  baked number word (0–10 are in `NUMBER_WORDS`).
- The spoken demonstration and each step use `countWord`, the same baked words
  the Counting Steps uses — no re-recorded or synthesised numbers.
- The one distractor is `skipDistractor`, which walks the odd numbers and
  returns the first unused one (3 here). A distractor can never be a multiple of
  two, so no wrong choice can teach a false step.
- Progress is forward-only: `skipIsNext` accepts only the next number, and the
  gate never removes an open spout.

## Voice and wiring

New lines: instruction, hint, success, wrong, and the travel line, baked through
the existing Kokoro script set. `game.js` now treats `skip` like `crossing` for
speech and for the after-instruction demonstration (`_demoSounds` waits on
`voice.busy`), so the numbers are never spoken over Pip's sentence.

## Measured release

- Run **46276587262**, published
  [v0.1.5-beta.22](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.22)
  at 16:11:52Z from attempt 2. Attempt 1 failed the boot-and-play gate; the same
  commit passed it when the failed job was re-run (93 draw calls, no console
  errors), so the first failure was environmental, not a code failure. Nothing
  was published from the failed attempt.
- Clean downloads, `sha256sum -c SHA256SUMS.txt`: both **OK**.
- APK 11,539,171 B; Windows ZIP 236,889,734 B; portable exe 118,367,239 B;
  asar 20,467,720 B.
- **564 clips in the APK and 564 in the asar** (+6 on beta.21), voice library
  6,944,150 B: 10 puzzle-instruction, 10 puzzle-hint, 10 puzzle-success,
  20 puzzle-wrong, 10 travel-puzzle, 43 phoneme, 10 blend-word, 11 number-word,
  76 call-site, 29 station-prompt, 110 market-poor.
- 156 tests, build green, 950.2 kB JS / 258.0 kB gzip (budget 1,050/300).

## Still open

- Nobody has listened to any clip. The six skip-count lines are the newest
  unverified audio; number words, the cat gate, phonemes and invented names are
  still unheard.
- No hardware playtest: the spout jets and the boat sailing have not been seen
  on a phone or a TV.
- The boot-and-play gate failed once on CI infrastructure; a retry on the same
  commit passed. Watch for a repeating pattern rather than assuming it is fixed.
- Next task: **B-12 growth — a group-of-five crossing** (count 5, 10, 15 in a
  crossing whose stones rise in fives), then B-08/B-09 HUD and pad art.
