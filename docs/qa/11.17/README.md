# 11.17 evidence — Hollow chapter, packaged Grove/Peaks route, `words-cat` risk

Date: 7 December 2026
Build: `godot-alpha.11.17`

## Packaged route

`new-beats-1920x1080.json` / `.txt` — the final Windows EXE, fresh data root,
1920×1010 window, AMD Radeon Graphics.

- **32/32 checks, 0 failures, 0 soft locks, 0 look/move fallbacks**
- real title Play button and cold open
- walks Meadow → Grove, earns `grove-bramble-nap`, second zap pays no page,
  writes the disk save, reloads that object in-process, rebuilds Grove and zaps
  again with no second page
- walks Grove → Meadow → Peaks, earns `peaks-warm-inside`, proves the same save,
  reload and no-second-payout path
- `new-beats-route.log` is the wrapper output; the report is copied by
  `godot/tools/qa/windows/new_beats.ps1`

**Performance is reported but not gated by this route:** 119.1 fps mean, median
7.58 ms, p95 10.61 ms, p99 11.97 ms, max 149.73 ms, draws mean ~215. There are
20 frames over 22.2 ms, all during island loading; the largest single spike is
the load itself. These numbers come from a content route that crosses three
islands, not the first-view slice. The first-five route remains the 75 fps /
22.2 ms gate.

## First-five frame gate (same final EXE)

`first-five-1920x1080.json` / `.txt` — 1920×1010, AMD Radeon Graphics.

- **46/46 checks, 0 failures, 0 soft locks, 0 input fallbacks**
- **144.8 fps mean, 6.91 ms mean, 6.94 ms median, p95 10.00 ms,
  p99 11.67 ms, max 12.51 ms**
- **0 frames over 22.2 ms**, process/physics mean **9.20 / 3.52 ms**,
  draws mean **218**, max **1,147**
- real Play button, cold open and both authored lines, walking and zapping,
  the Meadow color lesson, its gold replay ring, practice round, no second
  page/star, disk reload and a reloaded replay ring

The stale packaged-route process left by the interrupted runner was stopped
near the end of the suite and before this gate. An earlier content-route run,
made while that stale process was still burning CPU, reported 44.3 fps; the
clean content run reports 119.1 fps.

## Suite and parse gate

- `suite.log`: **40/40 scripts PASS, exit 0** (one stale `voice_preload`
  assertion updated for the new 19-clip Hollow preload; focused test green)
- `parse_gate.log`: **150 scripts, 3 shaders, 0 broken**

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

The lamp pattern is now the final key: after the three festival bells the
Wishing Lights objective and guide send the player to the lantern pattern, and
the wish target stays off until `hollow-lantern-pattern` is solved. An already
completed save still loads as completed.

Focused `hollow_chapter` is **0 failures**; it builds the real island, steps and
carries all six new lessons, finds both new secrets, and reloads the disk save.
`lesson_budget` and `lesson_conversion` are green at **33 stations (29 physical,
4 memory)**, **20 staged: 11 body-verb, 3 page, 1 rhythm, 5 Falls crossing**.

## `words-cat`

No migration shipped. `docs/qa/11.17-words-cat-risk.md` records why the old
key cannot identify whether the saved row was the C-A-T station or the Word
Tree, and why every mapping loses or invents progress. Old saves keep loading
exactly as before, including the existing double count.

## What is not evidence

The route reload checks are in-process disk loads that rebuild the island, not
fresh EXE cold-start runs. No packaged route visits Lantern Hollow; the Hollow
proof is the focused headless chapter test, which places the explorer on the
authored pads rather than walking a route.

No human, child, controller or touch review. The route is automated Windows
content evidence; it is not a hardware FPS pass. No audio was listened to.
