# 687 — fun plan: the second way to solve, and second-run secrets

Date 2026-12-30. Branch `godot-development`. Start HEAD `d5a97e6` (685 audit).
While this was read, the other chat committed 686 (`8be22d7`, Wind Glide + the
Grove gap) and left `godot/tools/qa/qa_glide.gd` modified; none of that was
touched here. Read-only design: no game code, no build, no `godot/VERSION`
change, **no game run**. Every number comes from code, content or a named
record.

**"Three good zones" reading.** No record uses that exact phrase. I read it as
**Grove, Peaks and Words**: the 677/678 look passes and the 11.121 build record
single out exactly those three (`docs/qa/678-hour-separation.md:1`,
`docs/qa/681-build-11.121.md:14`), and 686 put the glide in Grove. If you meant
the older "three strong zones (cove, grove, words)"
(`docs/qa/152-pond-rim-and-second-run.md:71-76`), swap the two Peaks rows for
Cove with the same templates; the other four rows and the verb stay. This is
the one open reading in this plan.

## 1. What the game has now

Verified from `godot/world/adventure/content.json` (7 zones), `quests.json`,
`godot/project.godot:36-49`, and the scripts named below.

### 1.1 Verbs

| Verb | Input | Where and how many | Source |
|---|---|---|---|
| Walk / run / jump | WASD / arrows / left stick; Space / pad A | Everywhere. Jump apex 2.88 m | `project.godot:36-40`; `godot/world/bounce_pad.gd:14-18` |
| Glide | Hold jump while falling; 2.4 s limit, 7.8 m/s, dropped if a carry stone is in hand | One Grove gap at `(-18, 0, -10)`: 4 m take-off tower, 10 m gap, 7 m landing terrace with a wind lantern. No puzzle uses it yet | 686 `8be22d7`; `godot/world/glide_gap.gd:19-33`; `godot/world/adventure/island_runtime.gd:4728-4737` |
| Step on pads (lesson) | Walk on | 13 rows: 7 stations (`meadow-shape`, `grove-sun`, `falls-order`, `words-cat`, `words-dog`, `hollow-lantern-pattern`, `hollow-moon-word`) + 6 puzzles (`grove-sounds`, `peaks-bridge`, `peaks-lift`, `words-cat`, `cove-tide`, `hollow-bell-sequence`) | `content.json`; `lesson_station.gd:327-329, 567-569` |
| Carry to a hollow (lesson) | Walk into stone, walk to hollow | 27 rows: 22 stations + 5 puzzles (`grove-bramble`, `words-path`, `cove-pebbles`, `hollow-moth-word`, `hollow-moon`) | `lesson_station.gd:1042`; `docs/education-inventory.md:12,59` |
| Echo (watch, then walk the same pads) | Walk | 2: `peaks-memory3`, `words-animals` | `content.json:3262,4052`; `lesson_station.gd:567` |
| Memory quiz (kept rows) | Aimed pick | 2: `peaks-memory4`, `cove-memory` | `content.json:3348`; `education-inventory.md:50` |
| Sequence / pick (Falls crossings) | Aimed pick | 5, all Falls: `falls-steps`, `falls-twenty`, `falls-spouts`, `falls-fives`, `falls-bridge` | `education-inventory.md:59-105` |
| Pages / rhythm | Aimed pick / beat | 3 pages (`falls-cairn`, `words-story`, `words-library`); 1 rhythm (`words-rhythm`) | `content.json:4261,4346,4833` |
| Zap ("Click") | E / left mouse / pad X | The default click: gates, lanterns, hourglass, bells, sun clock, sky writer, quest parts | `project.godot:41`; `godot/world/meadow.gd:3953` |
| Hold to look (finds) | Hold zap 0.8 s inside 2.2 m, or walk within 1.85 m of a secret | 6 zone finds (Meadow, market, Falls, Peaks, Words, Cove) | `godot/world/adventure/found_secret.gd:3-47`; `island_runtime.gd:5530-5560`; `docs/qa/238-secrets.md` |
| Leafwhisk / hold to lift | Q / pad RB + zap/click | Vines, bundles, grove letters | `project.godot:44`; `godot/world/adventure/meadow_bundle.gd`; `meadow.gd:3953`; `docs/qa/578-walk-11.97.md:13` |
| Wind puff | F / pad button 11 | Loose props everywhere; 3 authored uses: Meadow pinwheel gate, Falls hanging log, Words paper bird | `project.godot:42`; `godot/world/wind_uses.gd:1-14` |
| Crouch | Shift / pad 12 | Low covers; one crouch pickup in each opening zone | `project.godot:43`; `godot/world/fun_pass.gd:34-40` |
| Hourglass | Zap | One per island; cycles 7 hours | `island_runtime.gd:471,847`; `godot/world/island_hour.gd:1-6,206` |
| Bounce pads, wind column, ledge shelf | Land / glide / jump | 3 pads, 1 wind column, 1 wind perch + ledge shelf, all Falls | `island_runtime.gd:1897-1965`; `bounce_pad.gd:4-18`; `godot/world/wind_column.gd:1-8` |
| Zone quest (find 3, deliver/step) | Carry or walk | 5: Grove letters SUN, Falls wheel paddles, Peaks pattern pads, Words story pages, Cove shells | `quests.json`; `island_quest.gd:15-21` |

Secrets: **32** rows in `content.json`, of which **3** are `second_run`
(`grove-tin-kettle` line 1651, `words-paper-boat` line 6223,
`cove-brass-button`; `docs/qa/152-pond-rim-and-second-run.md:71-84`). A
`second_run` secret is not built until its zone's Starberry is saved
(`island_runtime.gd:495-502`) and is not counted in the Codex before then
(`adventure_save.gd:613-621`).

### 1.2 Learning-stop counts

33 stations + 20 puzzles = **53** stops; **42 physical** (27 carry, 13 step,
2 echo), 2 quiz stations, 5 kept Falls rows, 3 pages, 1 rhythm
(`docs/education-inventory.md:12,50,59,105`; recounted from `content.json`).
The project already prefers body verbs (`docs/BACKLOG.md:15`, W-02).

What is missing: **no verb moves a big object by body contact.** There is no
push or roll script in `godot/world/` (`ls godot/world/*.gd`). Aiming is the
weakest scored aspect (5/10; `docs/qa/578-walk-11.97.md:93`) and the first
January item is aim reliability (`578:105-109`), so the second new verb should
not need aiming.

## 2. The second new way to solve: PUSH-ROLL (the round stone)

**One idea.** A big round stone sits in a shallow trough that points at a
glowing ring the same size as the stone. The child walks into the stone and it
rolls ahead of her along the trough; when it drops into the ring, the ring
lights and a small stone gate beside it sinks, opening a nook.

* **What the child does.** Walks into the stone from the back (no button). The
  stone rolls along the trough at her push speed (max 2.6 m/s) and stops when
  she stops; she can walk round and push it back. At the ring (9 m away) it
  seats with a chime. **No new input action, no prompt, no HUD, no caption.**
* **What she sees that tells her.** It is the only round thing, in a 1.4 m
  trough of two low rails that runs straight to a ring of the same diameter,
  glowing in the zone accent. The first touch moves it and plays a soft creak,
  so cause and effect is immediate. A closed stone gate at the nook has a gold
  seam that opens when the stone seats. The nook is empty on a first run (a
  warm floor ring) and holds a second-run find after the star.
* **Under a minute, no text.** Walk-in gives motion and sound at once; 9 m at
  max speed is about 4 s of pushing (2–4 bumps); the ring is in sight from the
  start; there is no wrong answer, no reset, and pushing back undoes nothing.
* **Why different in kind.**

  | | Carry (27) | Step (13) | Push-roll (this idea) |
  |---|---|---|---|
  | What the child does | Picks the stone up; it leaves the world into her hand; drops it at a hollow | Chooses the right pad(s) in a shown order | Walks into a big object that stays in the world and moves by her force |
  | Task type | Find and deliver | Select / remember an order | Continuous push, steering by which side she pushes |
  | Failure | Wrong stone fizzles ("Almost!") | Wrong pad fizzles | None; it just rolls |
  | Body feel | Pick up, walk, drop | Walk on, step off | Lean, push, stop, push |

  All 42 physical rows today are "find and deliver or step"; push-roll is the
  first where the child's body moves the world object itself.
* **Fit.** No new zone, no downloaded asset; only `Scenery` primitives and 3
  shared materials. Movement only, so pad, touch and keyboard all work
  (`project.godot:36-40`; touch is the same movement stick). One screen: no
  new view or HUD. Reduced motion: no bob, shake or dust; the roll spin may be
  a slide, the stone's own travel (the gameplay) stays.

### 2.1 Where it goes and what it changes

One stand in each good zone: Grove, Peaks, Words.

| Node / file | Change |
|---|---|
| `godot/world/roll_stand.gd` (new, ~220 lines) | `RollStand`: `Ball` (mesh, **no collider**), `Trough` (static, merged), `Ring`, `NookGate` (`StaticBody3D`, layer 1, mask 0, freed or lowered when homed) + `Nook` |
| `godot/world/adventure/content.json` | Optional `rolls` array per zone (3 rows, ~12 lines each); stations and puzzles untouched |
| `godot/world/adventure/island_runtime.gd` | `_add_roll_stands()` called in `_ready()` after `_add_finds()` (line 582); `_tick_roll_stands(delta, explorer)` in `tick()` after `_tick_finds(explorer)` (line 1024); one member array. `_add_finds()` is the pattern (`5576, 5666`); the zone definition is read as a plain Dictionary (`349-352`) |
| `godot/world/adventure/adventure_save.gd:99` | Add `"roll-grove"`, `"roll-peaks"`, `"roll-words"` to `story_ids` (the 238 finds did the same) |

The ball's centre is clamped to the trough line in code, so it cannot leave
the trough, fall, or be lost; the child can walk through its spot if it cannot
move (it moves away).

Candidate rows (**candidates only — none is scanned**; 688/690/692 must run a
headless clearance scan like `docs/qa/686/scripts/site_scan.gd`, logs
`docs/qa/686/logs/site_scan.log` and `site_scan2.log`):

| Zone / id | Ball | `at` → `dir` @ 9 m (ring) | Nook (gate faces ring) | Nearest existing thing to clear |
|---|---|---|---|---|
| Grove `grove-roll` | mossy root-ball | `(34, 0, 4)` → `(0, -1)` → ring `(34, -5)` | `(36.6, ground, -5.0)` | `grove-bramble` 10.4 m; `grove-book` secret 16.5 m; friend 18 m |
| Peaks `peaks-roll` | snowball | `(-32, 0, -22)` → `(0, 1)` → ring `(-32, -13)` | `(-34.4, ground, -13.0)` | `peaks-memory4` 10 m; `peaks-chart` 9.2 m; `peaks-bridge` 23 m |
| Words `words-roll` | story-bale | `(36, 0, 2)` → `(0, -1)` → ring `(36, -7)` | `(38.2, ground, -7.0)` | `words-rhythm` 10.3 m; `words-drum` 10.8 m; `words-story` 23 m |

Clearance rules: flat along the trough; ≥ 8 m from any station or puzzle stand
(lesson prompts reach 10.5 m, `ROADMAP.md:166`); ≥ 6 m from portals/arches and
the 686 glide gap; ≥ 4 m from the hourglass bubble (4.2 m,
`island_runtime.gd::_scenery_exclusions`); ≥ 4 m from any existing secret
(pickup 1.85 m, `island_runtime.gd:1048`); ≥ 3 m off `trails` and the worn
paths. If a site fails, move it up to 5 m; the verb does not depend on a place.

## 3. Second-run secrets (6)

All six follow the existing rule: `second_run: true`, so the find is not in the
world and not in the Codex until the zone's Starberry is saved
(`island_runtime.gd:495-502`, `adventure_save.gd:613-621`). "Noticed but not
required on a first run" means the **place or cover** is visible on the first
run with no marker or quest, and the find appears there on the second run.
None gates a story beat, portal, star or ending. All use existing
`_add_discovery` trophy kinds (`island_runtime.gd:5132-5345`) and `gate: null`.
Reward 10 each, like the three existing second-run finds.

| # | Id / name | Trophy, colour | Concrete place (candidate; scan first) | How she reaches it | What is noticed on run 1 | Hour |
|---|---|---|---|---|---|---|
| 1 | `grove-moss-cup` **Moss Cup** | `cup`, moss green | Inside the Grove root-ball nook, `(36.6, ground, -5.0)`, 2.6 m behind the gate | Push the root-ball into the ring at `(34, -5)`; gate sinks; walk in | The closed stone nook with gold seam next to the ring; opened on run 1 it is empty with a warm floor ring | always |
| 2 | `grove-wind-chime` **Wind Chime** | `chime`, cream-gold | 686 glide-gap landing terrace, 1 m behind the wind lantern: `to_world(Vector3(1.1, 0, land_edge_z - LAMP_BACK - 1.0))` ≈ world `(-34.5, ground+4, -11.1)` (print `to_world()` in 692, do not trust this arithmetic) | Glide the 10 m gap (`glide_gap.gd:19-33, 82`) and walk | The terrace and wind lantern across the gap; glide there on run 1 as 686's toy, nothing there yet | always |
| 3 | `peaks-snow-bell` **Snow Bell** | `bell`, pale blue | Inside the Peaks snowball nook, `(-34.4, ground, -13.0)` | Push the snowball into the ring at `(-32, -13)`; walk in | Closed stone nook with gold seam; empty on run 1 | always |
| 4 | `peaks-dawn-chime` **Dawn Chime** | `chime`, peach | A bare stone bowl on the east lip, `(36, ground, -2)` | Walk there at `dawn` (`"hour": "dawn"`); Peaks starts at `golden` (`docs/qa/677-look-hours.md` §2), so zap the Peaks hourglass | The empty stone bowl is always visible on the lip | `dawn` |
| 5 | `words-ink-drop` **Ink Drop** | `droplet`, violet | Inside the Words story-bale nook, `(38.2, ground, -7.0)` | Push the story-bale into the ring at `(36, -7)`; walk in | Closed stone nook with gold seam; empty on run 1 | always |
| 6 | `words-night-lantern` **Night Lantern** | `lantern`, amber | A bare hook post on the east glade, `(24, ground, -6)` | Walk there at `night` (`"hour": "night"`); Words starts at `dusk` (`677` §2), so two hourglass zaps | The empty hook post is always visible | `night` |

Hour visibility is the existing rule (`godot/world/adventure/hour_rules.gd:33-49`;
runtime `1043-1045`). The three nook finds sit 2.6 m behind a solid gate (layer
1, mask 0); pickup is 1.85 m (`island_runtime.gd:1048`), so standing at the
closed gate cannot collect them. The 692 probe must prove that.

## 4. Cost and risk

Budgets are limits to measure against, not claimed numbers.

| | Push-roll (3 stands) | 6 second-run secrets |
|---|---|---|
| Files touched | New `roll_stand.gd`; `island_runtime.gd` (hook, tick, build); `content.json` (3 `rolls` rows); `adventure_save.gd:99` (3 keys); `run_suite.sh` (+1); `pack_allowlist.txt` (+2 at build). Not `explorer.gd`, `meadow.gd`, `lesson_station.gd`, `island_quest.gd`, `glide_gap.gd`, `star_finale.gd`, portals | `content.json` (6 `secrets` rows); `godot/tools/voice/extra_lines.json` (6 entries, same shape as lines 780-799); 6 new `godot/assets/adventure_voice/<id>.ogg` + `.import` (bake + `--headless --path godot --import`, `docs/VOICE.md:123-136`); `qa_second_run.gd` (+6 rows); `pack_allowlist.txt` (+12 at build: 2 rows per clip). Not stations, puzzles, portals, ending |
| New probe entries | 1 suite entry `roll_stand|window|tools/qa/qa_roll_stand.gd` (suite 126 → 127) | Extend `qa_second_run.gd` (today a hand-run probe, not in `run_suite.sh`) and add it as a suite entry (127 → 128) |
| New content rows | 3 `rolls` rows (~36 lines) | 6 secret rows (~114 lines, as `grove-tin-kettle` `content.json:1651-1668`) + 6 voice entries |
| Draw-call budget (must not exceed) | ≤ 10 draws and ≤ 1,600 tris per stand after `StaticBatch.merge_group` on fixed parts; ≤ 3 shared materials for all 3 stands; 0 textures, 0 lights. Same fixed view at the stand: draws +≤ 10, prims +≤ 2,000 vs stand hidden. Baselines: Grove arrival 535 draws / 637,348 prims, walk 509 (`docs/qa/680-ambient-life.md:63,70`); Words 373.0 calls in an older capture (`ROADMAP.md:43`); Peaks unrecorded — take before/after | ≤ +6 draws and ≤ +1,500 prims per secret over the same view with the secret hidden (existing find props are 1–5 meshes; the 470 boat change was −3 draws); 0 new trophy kinds, no light |
| Frame-cost budget (must not exceed) | Tick only within 25 m of the stand, 0 work outside; tick mean ≤ 50 µs (ambient life reference 8–10 µs, `680-ambient-life.md:74`); same-stand 1200×690 D3D12 p95 ≤ 22.2 ms, no new frame over 22.2 ms. Keep the Words stand ≥ 15 m from arrival: the Words forced-stall payoff already peaks 24.8–33.8 ms (`docs/qa/684-audit-11.121.md:104`) | 0 new per-frame work (existing secrets tick, `island_runtime.gd:1039-1057`); no new frame over 22.2 ms |
| Stories | No story, quest or dialogue change; wordless, no caption. Keep ≥ 8 m from stations so prompts and captions do not fight | 6 new `found` lines; each needs a baked clip or the `voice_library` gate fails (`godot/tests/voice_library_smoke.gd:39-50`; suite entry `run_suite.sh:78`). Caption and voice must match; no quest or story use |
| Travel | No portal/arch change; stand ≥ 6 m from arches and ≥ 4 m from the glide gap; campaign route does not need it | No portal. `qa_full_campaign._collect_zone_secrets` skips `second_run` rows before the star (`godot/world/qa_full_campaign.gd:703-712`), so the route never glides or pushes for them. The Grove terrace row follows 686's gap if it moves |
| Saves | New `story` keys must be in the allowlist (`adventure_save.gd:99`) or `_known_ids` drops them on reload (line 151). Old saves load as unhomed (ball at start) | `discoveries` store the ids; `treasure_totals` already skips `second_run` until the star (`adventure_save.gd:613-621`); ledger test agrees (`godot/tests/island_hours_smoke.gd:241-244`) |
| Ending | Unchanged: no stars, `star_order`, `finale` or `star_finale` change | Unchanged; discovery total grows by 6 only after the stars are owned, through the existing rule |
| Bad outcome | (1) A child walks past the stone and never pushes it: the verb is invisible. No probe can prove noticing; only a 2-minute human look can. If it fails, cut the verb before Peaks/Words. (2) Ball snags or moves unpushed: probe catches; the nook is optional, so the game still finishes. (3) Draws/frame over budget at a stand: measure in 694 and move the site | (1) Nook find picked through a closed gate if gate or slot is not fully solid: probe checks the stand-at-gate case. (2) Hour finds never found because the hour link is not obvious: acceptable, cut first. (3) `voice_library` red if clips are not baked and imported. (4) Arrival hitch worse if a secret sits near arrival |

## 5. Pieces (each ≤ 110 min; one editing chat, one auditing chat, never both editing)

| Piece | Who | What | Exit / decides |
|---|---|---|---|
| 687 | docs | This plan | — |
| **688** | edit | **Deciding piece.** Clearance scan of the three candidate sites (headless, 686 scan method); `roll_stand.gd`; Grove `grove-roll` + nook gate + `roll-grove` key; `qa_roll_stand.gd` (ball moves only on push, stays in trough, seats, chime, gate opens, flag on disk and after reload, closed gate blocks the nook, draws/prims/tris, reduced-motion slide, tick cost); record `docs/qa/688-roll-stand.md` | Probe green **and** one 2-minute human look at the Grove stand: does someone push it with no words? If no, stop here |
| 689 | audit | Read-only audit of 688: diff, log, numbers | Verdict + corrections |
| 690 | edit | Peaks `peaks-roll`, Words `words-roll`, probe rows, 689 fixes, record | All 3 stands pass |
| 691 | audit | Audit of 690 | Verdict |
| 692 | edit | 6 secret rows + 2 hour windows + 3 nooks + glide-terrace point via `GlideGap.to_world()` (committed 686) + 6 `extra_lines.json` entries + voice bake + import + `qa_second_run.gd` rows (absent before star, present after, blocked at closed gate, push reaches, hour switches, caption/voice, reload) + suite entry + record | Probe and `voice_library` green |
| 693 | audit | Audit of 692 + voice gate check | Verdict |
| 694 | edit | 689/691/693 fixes; fixed-view draws/prims before/after at the 3 stands; arrival/walk timing in Grove/Peaks/Words; full suite log (128 entries); record | Gate green, budgets inside limits |
| 695 + 696 | edit + audit | Next build (`VERSION` bump, allowlist +14 rows, packed probes) and its audit — separate, not scoped here | — |

Order reason: 688 decides the idea in one zone; 690 and 692 are repetition and
content rows. With 686 landed on 30 Dec, 688→693 fits before 2 Jan and 694 +
build before the 5 Jan freeze.

## 6. Must-do and cut-first

**Must-do (minimum acceptable):** push-roll in Grove (`grove-roll`) with nook
gate, saved flag, `qa_roll_stand.gd` green and audit GO (688, 689);
`grove-moss-cup` behind the nook with `qa_second_run.gd` proof (692, 693);
suite and `voice_library` green; story, travel and ending untouched; a record
per piece.

**Cut first, in this order:** (1) the two hour secrets `peaks-dawn-chime` and
`words-night-lantern`; (2) the Words stand and `words-ink-drop`; (3) the Peaks
stand and `peaks-snow-bell`; (4) the ball's roll-spin and dust polish (slide
only); (5) `grove-wind-chime` if 686's gap site or the glide limit changes.
Never cut: the Grove push-roll, its probe, its audit.

## 7. Not proven / unsure

* No game was run and no probe was run for this plan; all coordinates are
  candidates until the 688/690/692 clearance scan. The glide-terrace point is
  arithmetic from `glide_gap.gd` constants, not a `to_world()` print.
* "Three good zones" is a reading (see top).
* Noticing: no probe proves that a child pushes the stone without words. Only
  the 2-minute look in 688 can say; the son is the right judge.
* Draw and frame figures are budgets; the Peaks stand view has no baseline yet.
* 686 committed `8be22d7` while this was written; its record was not on disk
  yet, and `qa_glide.gd` was still modified. Nothing here depends on glide
  internals; the wind-chime row depends only on the landing terrace existing.
* Voice bake: `kokoro-js` and weights are present in `.toolchain/voice`
  (`docs/VOICE.md:122-136`); the bake and import time were not measured.
