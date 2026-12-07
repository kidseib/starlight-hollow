# 11.16 — Seven character beats, nine quiz rows left

Date: 7 December 2026

## Character beats

The last two resident beats are in their own corners:

- **Bramble Puff's Quiet Dell** in Letterleaf Grove. A low bramble bed, moss
  mattress, an absurdly small pillow, three fireflies, a real “SHHH… INSPECTING
  EYELIDS” board and one ordinary layer-2 target. First zap plays the baked
  `story-grove-bramble-nap` line, flips the board to “THE THOROUGH NAP”, lights
  the practical, lifts a cream Story page and makes the fireflies drift. The
  second zap retells with `story-grove-bramble-nap-repeat` and pays nothing.
- **Snow Puff's Warm Spot** on Pattern Peaks. A six-stone hearth, copper bowl,
  tripod, two cups, scarf and a “COLD OUTSIDE / WARM INSIDE” board. First zap
  plays `story-peaks-warm-inside`, lights the brazier, starts the steam, flips
  the board to “WARM INSIDE: CONFIRMED” and pays one Story page. The repeat
  line is `story-peaks-warm-inside-repeat`.

Both are scenery, not landmarks or lessons. They use the existing
`Scenery`/`ZapTarget`/Story-page/voice seams, the ordinary walk-up/E surface,
and one save writer in `IslandRuntime`. The resident is the friend already in
that corner: `Friend3` (Bramble Puff) and `Friend0` (Snow Puff). Reduced motion
holds the fireflies, blanket, flame and scarf while keeping the earned page,
light and board.

The two code-authored props are drawn during the loading-veil preview on every
boot, including saves that start in another island. Both baked clips are decoded
there too. This completes the shipped character-beat inventory at **7/7**:
Honey's nest, Wick's bench, Page Puff's ending, Wick's test flight, Admiral
Pinch's review stand, Bramble Puff's nap and Snow Puff's warm spot.

`godot/tests/character_beats_smoke.gd` exercises all seven in one save. Every
page is counted before and after a second trigger; the two new beats are solved
by walking into range, moving the view through injected mouse-look events and
pressing E, and a rebuilt Grove/Snow visit restores the earned state without
paying twice. The final run logged **247 mouse-look moves, 0 direct-look
fallbacks**.

## Learning conversion

**25 of 29 station rows are now physical; 4 remain.** The survivors are the four
demonstrated memory rows:

- `peaks-memory3`
- `peaks-memory4`
- `words-animals`
- `cove-memory`

A carry/step body would replace a heard demonstration with a labelled choice, so
those four keep their answer rows, prompts, hints and saves.

The nine staged rows below the Falls crossing family also became body verbs:

- `grove-bramble` — carry the moss word-stone
- `grove-sounds` — step S, U, N
- `peaks-bridge` — step three, five
- `peaks-lift` — step star, moon, star
- `words-cat` — step C, A, T
- `words-path` — carry the frog stone
- `cove-pebbles` — carry the five stone
- `cove-tide` — step f, i, sh
- `hollow-moon` — carry the moon word-stone

Five staged rows remain, all the Falls rising-bridge family: `falls-steps`,
`falls-twenty`, `falls-spouts`, `falls-fives` and `falls-bridge`. Their answer
rows are what make the authored bridge pieces rise in sequence; replacing them
with free-standing pads would remove the crossing. Pages and rhythm are staged
performances, not answer rows.

**Honest total: 9 quiz-shaped learning stops out of 47** (4 station memories +
5 staged Falls bridge rows), down from 26 before this pass. The station ledger is
25 physical / 4 quiz; the staged ledger is 13 physical / 5 quiz.

One engine change was required: `LessonStation` previously returned before
building the pattern card for a physical lesson. The pattern is the question, so
the card is now built for both body and answer-row lessons. Without it the Peaks
pattern conversion would have been an unanswerable guess.

The 17 changed rows (8 stations, 9 staged puzzles) keep every id, sign,
prompt, hint, reward and save.
The conversion test walks a real letter sequence and carries a real shape to a
hollow; it also asserts the four memory survivors and five Falls bridge
survivors are exactly the intended set.

## Evidence plan

- `lesson_budget` reports 29 stations (4 quiz / 25 physical), 18 staged puzzles
  (5 quiz).
- `lesson_conversion`, `character_beats` and `moving_targets` are 0 failures.
- **Full suite: 39/39 PASS, exit 0** (`docs/qa/11.16/suite.log`).
- **Parse gate: 148 scripts, 3 shaders, 0 broken.**
- Windowed loading-veil pass: **character beat previews built = 1**, **153
  clips decoded**, capture 0 failures (`docs/qa/11.16/warmup_capture.log`).
- **Two packaged 1920×1080 first-five routes: 46/46, 0 failures, 0 soft
  locks, 0 input fallbacks, 0 frames over 22.2 ms**; 132.67 / 134.40 fps mean,
  7.54 / 7.44 ms mean, 14.58 / 14.38 ms worst.
- Stamped build `builds/2026-12-07_0256_11.16/`, 196,516,848 bytes, SHA-256
  `a212541d284fd6ca62795121d1bf7d22197d2ef52b8a9c940064bcdc5e1040cf`.
- Before/after stills are in `docs/screenshots/11.16-character/`; evidence is
  indexed in `docs/qa/11.16/README.md`.

## Still open

- The five Falls rising-bridge rows are the last explicit quiz-shaped staging.
- The deeper non-beat character arcs (Honey's evolving scheme, the two
  supernatural encounters, postgame relationships) remain open.
- No human, child, controller or touch review has been done.
- The new beats have automated and preview evidence only; they have not been
  played by a child.
- The Words step-pad still is a composition record, not a clear read of all
  three letter faces; the C-A-T circuit itself is proved by
  `lesson_conversion`.
