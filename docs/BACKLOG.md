# Backlog

Ordered by what unblocks the most. IDs are stable; reference them in commits and
iteration notes. Sizes: S ≤ 1 day, M ≤ 3 days, L ≤ 1 week, XL > 1 week.

## Mission mode — the road to Beta 1

`MISSION_STATE.md` holds the live phase and next action; `ROADMAP.md` holds the
milestone order. These are the workstream items behind that order. Sizes use the
same scale as the table above: S ≤ 1 day, M ≤ 3 days, L ≤ 1 week.

| ID | Item | Milestone | Size | Done when |
|---|---|---|---|---|
| W-01 | **Done in 10.9.** Lesson-verb inventory: classify the 29 station lessons and 18 staged puzzles by the action each asks for | 10.9 | S | `docs/education-inventory.md` names every answer-row station, its proposed physical replacement and its existing reward, and marks the staged puzzles that are already physical |
| W-02 | **Done in 10.9.** Convert Meadow and Grove lessons to physical verbs (carry, sort, tune, build) | 10.9 | M | No answer row on the opening path; solved saves stay solved; campaign QA walks the new actions |
| W-03 | **Done in 10.9.** Lesson-verb budget check in the suite | 10.9 | S | The suite counts the 29 station lessons (19 `pick`) and fails if quiz-shaped lessons rise above the agreed budget; the count only falls |
| W-04 | **Falls slice done in 11.15; Peaks remains.** Convert the Falls and Peaks lessons that already own a prop | 10.9/11.0 | M | Falls converted all five station rows to four carries and one ordered step circuit; Cove converted five of six (the demonstrated memory row stays); the shared bodies keep ids, prompts, rewards and saves. **Remaining:** Peaks song-stones and the staged puzzle rows |
| W-05 | **Done and released in 11.0.** The first fifteen minutes: cold open, Honey's scheme, one discovery before the gate | 11.0 | L | Cold open with two voiced lines, snore and leaf; First Spark and three discoveries; 19-check/33 s **scripted** native route; 25/0 full opening capture; `opening_smoke` 50/0; suite 31/0; release campaign 103/0; Windows export 192,614,568 bytes and packaged smoke 116.4 FPS report `godot-alpha.11.0`. Tag `godot-alpha.11.0` at `c4a263e`. Human/child listening, pacing, controller and touch unproven |
| W-06 | **Done and released in 11.1.** Per-island hour: ambient palette, fog cards, emissive accents, street-lamp logic | 11.1 | L | Released as annotated tag `godot-alpha.11.1` at `f7dbaf1`: seven authored hours, a saved per-island hourglass choice, seven captured moods, release gate **32/0 suite + 103/0 campaign in 382 s**, forced-unfocused **103/0 in 374 s with 504/49 injected look steps**, `island_hours` **80/80**, tagged package **192,954,392 bytes**, smoke **116.4/116.7 FPS, 634 mean draw calls, 129.7 MB**. The target is a standard layer-2 `ZapTarget`; the player body masks only layer 1, so it is walk-through and still ray-zappable. Human/child/controller/touch evidence remains open |
| W-07 | **Done and released in 11.2.** Second-layer secrets and collection ledger | 11.2 | M | Released as annotated tag `godot-alpha.11.2` at `fea35f6`: Moon Kettle, Sun Teacup and Between Bell with shared hour windows and the corrected Codex ledger; release gate **32/0 suite + 103/0 campaign in 449 s**, native three-find capture **34/0 in 46 s** (all three walked into, captioned, removed and reloaded), `island_hours` **110/110**, 165 clips. Human listening, child pacing, controller, touch and human visual review remain open |
| W-08 | Postgame return reasons for every island | 11.2 | M | Three reasons to revisit; none repeat the ending ceremony |
| W-09 | Placeholder replacement pass: ten most visible props and landmarks in Blender | 11.3/11.15 (6/10 shipped) | L | Sources, hashes, licences and credits recorded; captures show the replacements. Grove Storybook tagged in `godot-alpha.11.3`; Falls mill wheel at `fcecd25`; Peaks pattern tower at `df37f31`; Cove lighthouse and low-tide Tide Mail at `22cb51e`; Words puppet stage and dusk/night Curtain Call at `a5c9320` (11 meshes, 14,804 triangles, 701,284 bytes, SHA-256 `93158af…a0eaeb5`), with required-pennant loud failure, named collision, typed wind/target, Codex 23 and a front-held mask. Measured 11.0-call delta, 5.89 / 7.31 ms, 373.0-call Words scene; gate 32/0 + 108/0 in 614 s; capture 32/0 in 58 s. **11.15 adds the repeated island portal arch** (3,040 triangles, 224,768 bytes), a material-joined Blender set piece, and moves W-09 to **6/10**. The Lantern Hollow moon observatory (3,932 triangles, 281,920 bytes) is also authored, but it is a sixth landmark kind outside the recorded ten and is a bonus, not a counted replacement. Four recorded targets remain, but they are not enumerated in one place: the notes list only what was replaced. Enumerate the four by name and file before the next Part B pass, then author one. |
| W-10 | Character relationships and visual comedy | 11.16 (7/7 shipped) | L | **Three character slices:** Honey's Nest at `ed5695d` (hidden Star Tree prop, baked line, Codex Story page, persistent warm page/light, 212/0 focused, 29/0 capture, 108/0 campaign), Wick's Almost-Works Bench at `447a330` (feature `ac4898a`) (crank bench beside the Falls mill, ALMOST → WORKS* sign, baked `story-wick-bench` line, persistent gear/bird/lamp, one Codex Story page, 250/0 focused, 53/0 native capture in 85 s with a real arrival walk, rebuild and fresh boot, suite 32/0, campaign 108/0 in 366 s, green export/smoke) and Page Puff's Choose the Next Page at `fe43a46` (feature `d66a331`; two-card sleepy/daring choice in Letterleaf Grove, two baked `af_sky` lines, one allow-listed Story page, front-facing framed page/tableau/lamp, inert unchosen card, hostile two-ending repair, named Codex ending, stand outside the nearby lesson prompt, rebuild/reload/fresh-boot persistence, 287/0 focused, 45/0 native capture in 94 s plus a separate process 9/0, suite 32/0, measured 40.0-call stand delta). **11.15 adds two return beats:** Wick's test flight in the Falls and Admiral Pinch's review stand in the Cove, each gated on a saved star, each one Story page with no second payout. **11.16 adds the final two:** Bramble Puff's Quiet Dell in Letterleaf Grove and Snow Puff's Warm Spot on Pattern Peaks, both ordinary-ray, baked-voice, one-page resident beats with real props and prewarm. Shipped inventory is **7/7**. Remaining: deeper arcs and running schemes, two supernatural encounters and postgame relationships |
| W-11 | Loudness and ambience pass | 11.5 (slice) | M | **Slice shipped at `ca33d8a`:** generated jump/land/tool/zap-hit and five surface step clips, speed-aware cadence, alternate pitch, bird/cave-drip/deeper water ambience, landing puff and a solve bell. Remaining: measured per-clip loudness map, human listening, and a capture audit that no two lines overlap |
| W-12 | Input, camera, UI and accessibility pass | 11.6 | L | Four inputs on every core action; remap; caption scale; camera collision; one-switch feasibility |
| W-13 | Draw-call and memory reduction on the packaged EXE | 11.7 | L | **First Cove slice at `d8cfd7e` + `f8b13a1` + `73aee29` + `f87b0a1`:** exact-material static batching for stage groups, lesson bases, friends, Admiral Pinch and curios; same native world at 1920×1010 VSync off measures **690.0 → 408.0** calls (**282.0 saved, 40.9%**; historical **688.0 → 408.0**, **280.0 saved**), clearing 450 by **42 calls** for that hidden-HUD sample. Opened stills preserve lighthouse, stalls/signs 4/5/6, foliage, shore/water and colours; 318/1,939,200 pixels differ >12/765, all bottom grass/shore. Native capture 36/0 in 62 s, suite 32/0, campaign 207/0, `island_hours` 232/0. **Packaged/persistent-HUD-visible:** 212,008,448-byte EXE runs at 1920×1010; same Cove camera measures **620 → 350** calls (**270 saved, 43.5%**), **728.5 MiB** peak process working set, 161.5 MiB video memory; 390/1,939,200 pixels differ >12/765 in the bottom grass/shore band. Export race fixed. **Remaining:** an agreed memory ceiling, next-busiest scenes (Lantern Hollow/Falls), human/controller/touch review |
| W-18 | **AAA presentation pass: models, environments, sound, physics, performance** | 11.5–11.9 | L | **First slice at `ca33d8a`:** visible Starbolt with teal muzzle emitter, sway/recoil/FOV, practice ring, landing dust, surface footsteps and solve bell. Remaining: the ten most visible props (W-09), per-island ambience loudness, controller/touch/camera-collision review, and a measured draw-call pass on Falls/Hollow. Human visual, listening and child review are required before calling the result AAA. **Packaged first-five `e010c53`:** the stamped EXE (`builds/2026-12-06_2025_e010c53/`) drives the real route **46/0/0** with **140.1 fps mean / 7.14 ms mean / 10.61 ms p95 / 11.23 ms p99 / 14.15 ms worst (70.7 fps)**, 195 mean / 1,044 max draws and **0 input fallbacks**; the 130–150 ms success-frame stalls are fixed (persistent celebration emitter, cached solve chime, append-only narration log), and a covered product first-view warmup runs after the cold open. Broad-hardware/human review and the Falls/Hollow draw-call pass remain. **Playtest pass:** the Starbolt was measurably too small against the Leafwhisk (≈18% vs ≈35% of screen height by camera projection); it is now 0.64 scale at 0.84 m (≈26%), stills in the playtest stamp. Three packaged route runs are 46/0/0 with 139.3–139.5 fps mean, p95 10.88–10.96 ms and worst 13.33–15.34 ms; **7–44 frames of ~5,500 (0.1–0.8%) cross 12 ms, at most one crosses 15 ms, and none crosses the 22.2 ms budget**. The slowest frames repeat in the first-sunbeam window (12.8–15.5 s) but stay 7–9 ms under budget, so no spike ships. The route gate fails above three over-budget frames. A later loaded-host run of the same EXE hit one 141.78 ms frame at `golden_bud`, and editor runs show 32–55 ms frames at three fixed beats, so those first-use stalls are the next profiling item. **Closed at `godot-alpha.11.7`:** persistent emitters, cached tones, boot voice decode, warmup one-shots hidden before the veil, a HUD-owned glyph warm at 16/17/19/20/26 px that now draws **above** the `explorer.active` guard, `☀◎Ⅱ` added to the sample, a full 8-yaw × 3-pitch approach turn, and a **seven-stage beat gate**. Five packaged runs (first cold run included) are 46/0/0 with mean 128.9–131.6 fps, p95 11.67–12.12 ms and 0 frames over 22.2 ms; **worst beat-stage: second-pass ring 13.99, golden bud 13.24, arch 10.61, lesson arrival 12.09, lesson solve 9.76, practice carry 12.45 ms**. Audit 3's 133.79 ms repro is what exposed the dead warm. The gate rejected a host-starved 30-check run and an earlier loaded-host 79.66 ms run, neither stored. **Cold-route result at 11.14 (`fe9687d`):** a genuine cold run needs the AMD OpenGL driver cache cleared as well as Godot's `shader_cache`; with both cleared, 11.14 still compiled the opening marker at 128.96 ms and (by isolation timing) the Grove trail at 150.00 ms. The covered warmup now frames the marker, Honey's nest, the shape signpost and every Grove trail piece. Three stored true-cold runs are **46/0/0, 0 frames over 22.2 ms, max 15.14 / 14.37 / 13.12 ms**, with the 17 s beat at **13.12 ms**; full suite 34/0. The exact historical 17.0 s frame did not reproduce on the 11.7 control either (max 14.51 ms), so the reproduced class is fixed while the original signature remains unreproduced. Broad-hardware review and the first-control/reload process-monitor samples remain. |
| W-14 | Campaign, finale and postgame refinement | 12.0 | L | Three fresh packaged saves, including both endings and an unusual order; pacing reviewed |
| W-15 | Save matrix and accessibility validation | 12.1 | M | Every published save shape, hostile saves, both endings and unusual orders load; settings verified |
| W-16 | Release candidate validation | 12.2 | M | Offline, controller, touch, installer and hardware matrix checked on the packaged build |
| W-17 | Beta 1 RC checklist | RC | M | No P0/P1; hardware matrix; offline verification; accessibility; release checklist |

**Every milestone also runs:** the full suite, a native capture of the changed
area, a Windows export, and one independent audit before publication.

---

## Archived web track

The tables below describe the finished 0.1.5-beta.48 web/Electron build. They are
history for that product, not the active roadmap.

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
