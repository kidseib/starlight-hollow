# Backlog

Ordered by what unblocks the most. IDs are stable; reference them in commits and
iteration notes. Sizes: S ≤ 1 day, M ≤ 3 days, L ≤ 1 week, XL > 1 week.

## Godot native track — after Alpha 4

The native game is the active product. Alpha 4 is a checkpoint; these items
carry the complete game from a strong first meadow to a finished adventure.

| ID | Item | Size | Done when |
|---|---|---|---|
| G-01 | Movement quality: acceleration, turn response, camera recovery and equal keyboard/mouse/touch/pad feel | M | A child crosses the meadow and returns without fighting the camera; every input path is playable |
| G-02 | Comprehensive environmental collisions for every authored tree, rock, station, gate, lantern, water edge and island boundary | L | No visible prop is walk-through and no fall leaves the playable island |
| G-03 | Authored Mossy, Honey and vine character models, materials and idle/turn/react/greet animation | L | Characters read without text at 1280×720 and on a phone; calm motion stops animation |
| G-04 | Layered island music, transitions, ducking under speech and a human listening pass | M | Music never fights a spoken objective; every sound has a stable authored source |
| G-05 | **Done in Alpha 6.** Exploration and story pass: one return reason, spoken landmark and story beat per island | L | A child asks to visit the next island |
| G-06 | Apply the Alpha 4 production standard to every island: title, objective, dressing, save/reload proof, four inputs, calm motion and screenshots | XL | No island is a prototype behind the meadow |
| G-07 | Windows, Android and child playtest record for the next checkpoint | M | Hardware and child sessions recorded; limitations named honestly |
| G-08 | Promote a stable Godot build only after the signed playtest record | S | Playtest record signed and release checklist complete |

## P0 — release blockers (M1–M2)

| ID | Item | Size | Depends | Done when |
|---|---|---|---|---|
| B-01 | Voice library: `src/dialogue.js`, bake pipeline, manifest test (`docs/VOICE.md`) | L | — | 100% line coverage gate green; no TTS needed to play |
| B-02 | Phoneme pack: 44 recorded sounds + CVC word bank | M | B-01 | Listening panel signs off; `grove-b` teaches /b/ |
| B-03 | Replace runtime TTS in `voice.js` with the clip player; keep TTS fallback behind a flag | M | B-01 | Full sign solve with zero TTS voices installed |
| B-04 | **Implemented in beta.9; real kill/device proof open.** Save durability: dual-key write + export/import; fuzz 1,000 saves | M | — | Dropped/truncated writes and 1,000 hostile saves pass in `save-durability.test.js`; a real process kill on hardware is still unverified |
| B-05 | **Implemented in beta.9; device proof open.** Android lifecycle: pause/resume, `visibilitychange`, `AudioContext` resume, speech re-arm | S | — | Unit tests pass; audio surviving background/resume needs a physical device |
| B-06 | Android flicker: reproduce with logcat, fix cause, replace the global 1.25 ratio with device tiers | M | device | 30 min with no flash on the reporting device |

## P1 — experience (M3–M5)

| ID | Item | Size | Depends | Done when |
|---|---|---|---|---|
| B-07 | Title as a guided demo: Pip speaks, a 3-second hands-off demo, one giant Play | M | B-01 | 9/10 children press Play unaided |
| B-08 | **Done in beta.39.** HUD reduction: max 4 chips, progress shown as growing objects not `0/13` | M | — | Four chips render; a child can name every chip's meaning (still needs a child) |
| B-09 | Pad art through the shape painter — remove emoji from all pads and market cards | M | — | Identical art on Windows, Android, web |
| B-10 | **Done in beta.40.** Spoken market: jars you zap, prices spoken, no text grid | M | B-01 | Browser purchase completed with no reading; child acceptance still open |
| B-11 | Sound painting family (blending) | L | B-01 | Playable on 4 inputs; opens a world gate |
| B-12 | Number crossing family | L | — | Same |
| B-13 | **Done in beta.44.** Rhythm clap: copy Starberry in three beats, Starlight Hollow in four | M | audio | Browser copied both rounds with a wrong-drum retry; child acceptance still open |
| B-14 | **Done in beta.45.** Air-trace letter formation | L | — | The Sky Writer traces capital L then T on four inputs; a browser formed both and recovered from a wrong direction, but a child forming it without reading is still the acceptance |
| B-15 | **Done in beta.48.** Sun clock + time activities | M | — | The meadow sundial sets sunrise, midday and sunset with the existing held-zap control; the sun gate opens onto a terrace with a Sunstone discovery and the existing 8-sparkle reward, then replays without paying twice. Browser-completed through the shared held-trigger path; a child with captions off, a touchscreen and a controller still need a session |
| B-16 | **Done in beta.42.** Market maths: coins and change | M | B-10 | A purchase needs counting; browser exact and overpaid purchases completed, child acceptance still open |
| B-17 | **Done in beta.43.** Measure bridge | M | — | A crossing needs the right length; browser completed both spans with a wrong retry, child acceptance still open |
| B-18 | **Done in beta.47.** Curriculum coverage: sets 4–7, sight words, bonds to 20, place value | XL | B-11…B-14 (all done) | `docs/CURRICULUM.md` fully covered. The Storykeeper's Tree (beta.46) and Library (beta.47) teach every set 4–7 grapheme once, all eight sight words as whole words, four bonds to 20 and three place-value pages. Child acceptance with captions off still needs a child session |

## P1 — reliability

| ID | Item | Size | Depends | Done when |
|---|---|---|---|---|
| B-19 | Extract `game.js` subsystems (aim, puzzles, market, garden, hollow) behind the existing pure modules | L | — | No file over 60 kB; behaviour unchanged; tests green |
| B-20 | Device-tier render policy replacing the fixed Android pixel ratio | M | B-06 | Low tier hits p95 ≤ 33 ms; high tier renders sharper |
| B-21 | Frame-pacing instrumentation in the perf hook (p50/p95, jank count) | S | — | Numbers readable on device via `window.__starlight.perf` |

## P2 — together, grown-ups, polish (M6–M9)

| ID | Item | Size | Depends | Done when |
|---|---|---|---|---|
| B-22 | Pip helper-mode co-op (second controller/touch) | L | B-03 | Sibling joins in one tap; Pip can point, gather, cheer |
| B-23 | Three child profiles, isolated saves | M | B-04 | Profiles never share progress |
| B-24 | Grown-up dashboard: per-subject progress, session length reminder, export | M | B-23 | Parent can read progress without a manual |
| B-25 | Accessibility: text scale, caption size, colour-blind palettes, one-switch | M | — | All five verified on device |
| B-26 | Creature behaviours: reactions, names, running gags, humour pass | L | — | Every creature does something a child can trigger |
| B-27 | Art pass: one landmark per island, one vertical route, lighting | XL | — | No repeated hero asset within an island |
| B-28 | Audio pass: layered music, transitions, ducking curves | M | B-01 | Music never fights speech |
| B-29 | Lantern Hollow act two: a second reason to return | M | — | A child asks to go back |

## Engineering debt

| ID | Item | Size |
|---|---|---|
| B-30 | Split `docs/GAME_DESIGN.md` §9 (stale "no Android build" claims) and keep design docs current | S |
| B-31 | Move per-iteration notes into `docs/iterations/` (this iteration starts it) | S |
| B-32 | Save migration tests: 0.1.0 → current, one per published shape | M |
| B-33 | Add per-zone lazy loading if the voice budget needs it | M |
