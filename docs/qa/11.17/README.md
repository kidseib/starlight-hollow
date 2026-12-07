# 11.17 evidence — Hollow chapter, three packaged routes, old-save proof

Date: 7 December 2026
Build: `godot-alpha.11.17`, final EXE
`197,395,184` bytes, SHA-256
`4b4e3112d6540733005be7a96616cec1838a8c0d7b5c5e71d710795f264998eb`

All three packaged routes ran on that same EXE with fresh data roots at
1920×1010 on AMD Radeon Graphics.

## Packaged Hollow finale

`hollow-finale-1920x1080.json` / `.txt`; wrapper
`godot/tools/qa/windows/hollow_finale.ps1`.

- **39/39 checks, 0 failures, 0 soft locks, 0 look/move fallbacks**
- real title Play button and cold open
- walks through the Meadow arch into the Hollow
- lights the welcome lantern with a real look-and-E zap
- walks onto all three bell stones; each writes its gate
- walks the authored moon → star → moth pads, with a neutral return between
  each step so no wrong pad is touched by accident
- the pattern wakes the moon-lantern target; the wish is completed by a real
  look-and-E zap
- saves, reloads the disk object, rebuilds the Hollow, shows the celebration
  book, and a second zap pays no additional gate or sparkle
- opens the celebration book and closes it back to player control
- input: **98 turn / 6 pitch injections, 0 look / 0 move fallbacks, 0
  teleports**
- **114.1 fps mean, 8.77 ms mean, 8.33 ms median, 10.72 ms p95, 12.47 ms
  p99, 145.67 ms max**, 5,003 frames / 56.9 s, **15 frames over 22.2 ms**,
  draws mean **428**, max **1,050**. Content evidence, not the frame gate.
- `hollow-finale-route.log` is the wrapper output.

## Packaged Grove/Peaks route

`new-beats-1920x1080.json` / `.txt`; wrapper
`godot/tools/qa/windows/new_beats.ps1`.

- **32/32 checks, 0 failures, 0 soft locks, 0 look/move fallbacks**
- real title Play button and cold open
- walks Meadow → Grove, earns `grove-bramble-nap`, second zap pays no page,
  writes the disk save, reloads that object in-process, rebuilds Grove and zaps
  again with no second page
- walks Grove → Meadow → Peaks, earns `peaks-warm-inside`, proves the same save,
  reload and no-second-payout path
- **119.2 fps mean, 8.39 ms mean, 7.58 ms median, 10.97 ms p95, 13.33 ms p99,
  150.00 ms max**, 5,454 frames / 68.9 s, **20 frames over 22.2 ms**, draws
  mean **214**, max **1,086**. Content evidence, not the frame gate.
- `new-beats-route.log` is the wrapper output.

## First-five frame gate (same final EXE)

`first-five-1920x1080.json` / `.txt`; wrapper
`godot/tools/qa/windows/first_five.ps1`.

- **46/46 checks, 0 failures, 0 soft locks, 0 input fallbacks**
- **145.0 fps mean, 6.90 ms mean, 6.67 ms median, p95 10.00 ms,
  p99 11.67 ms, max 12.61 ms**
- **0 frames over 22.2 ms**, process/physics mean **9.18 / 3.48 ms**,
  draws mean **222**, max **1,147**
- real Play button, cold open and both authored lines, walking and zapping,
  the Meadow color lesson, its gold replay ring, practice round, no second
  page/star, disk reload and a reloaded replay ring

## Suite and parse gate

- `suite.log`: **41/41 scripts PASS, exit 0**, including the new `old_save`
  and `hollow_chapter` scripts.
- `parse_gate.log`: **152 scripts, 3 shaders, 0 broken**.

## Hollow chapter

- `hollow-lantern-pattern`: step moon, star, moth
- `hollow-wish-count`: carry the four stone
- `hollow-moon-word`: step moon from a heard word
- `hollow-lantern-count`: two lanterns plus one, carry three
- `hollow-bell-sequence`: step low, middle, high
- `hollow-moth-word`: carry the moth stone
- `hollow-starwell` and `hollow-paper-boat`: two new proximity finds
- Moon Observatory: one new spoken wonder line

All 19 new lines are baked Kokoro clips and listed in
`godot/assets/adventure_voice/preload.txt`. The body verbs use `LessonStation`;
the lantern rows, bell posts, moth, Starwell and Paper Boat are authored code
props. Credits are in `godot/ASSET_CREDITS.md`.

The lantern pattern is the final key: after the three festival bells the
Wishing Lights objective and guide send the player to the lantern pattern, and
the wish target stays off until `hollow-lantern-pattern` is solved. The third
bell now names that remaining key instead of telling the child to touch a dark
lantern.

Focused `hollow_chapter` is **0 failures**; it builds the real island, steps and
carries all six new lessons, finds both new secrets, and reloads the disk save.
`lesson_budget` and `lesson_conversion` are green at **33 stations (29 physical,
4 memory)**, **20 staged: 11 body-verb, 3 page, 1 rhythm, 5 Falls crossing**.

## `words-cat` old-save proof

No migration shipped. `docs/qa/11.17-words-cat-risk.md` records why the old
key cannot identify whether the saved row was the C-A-T station or the Word
Tree, and why every mapping loses or invents progress.

The new `godot/tests/old_save_smoke.gd` writes two literal 11.16-era saves: a
small Words save and a completed campaign. It loads, writes and reloads both:

- the small save keeps its `words-cat` and Meadow solves, discovery, story flag,
  basket, learning record and zone;
- the completed save keeps all five stars, the ending, every pre-Hollow lesson,
  its five return lights and every quest;
- neither save invents any of the six new Hollow lesson ids or a finished Hollow
  festival;
- both second loads keep the same ledgers and pay no additional reward.

**Known limit:** that save's one `words-cat` key still matches both the station
and the Word Tree (6 + 8); with the old Meadow solve it reads 20 sparkles. The
test records this rather than claiming it fixed. This is the pre-existing
collision, not a new 11.17 grant; fixing it would require a history signal that
does not exist, as the risk document explains.

## What is not evidence

The route reload checks are in-process disk loads that rebuild the island, not
fresh EXE cold-start runs. The three route runs use a seeded ending for
navigation; the Hollow welcome, bells, pattern, wish and book are earned on
foot through the real player surface.

No human, child, controller or touch review. The route is automated Windows
content evidence; it is not a hardware FPS pass. No audio was listened to.
