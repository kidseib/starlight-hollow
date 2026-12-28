# Piece 643 — the story's ending

28 December 2026, branch `godot-development`, started at HEAD `a3c16b9` (the
642 audit, docs only; tree clean). Record of the ending that fires when the
last zone lantern is lit. No export, no VERSION bump, no new zone, no new
progress system; the 11.112 Desktop folder was not touched.

**Spine note.** `plans/starlight-story.md` is not in the repository (piece 175
read it as an attachment and its record quotes it: `docs/qa/175-story.md` §1).
This piece follows the brief and the spine lines that are in the code
(`IslandRuntime.ZONE_LANTERNS`, `story-open-one`="You came. Good. We did not
think anyone would come.", the four voices Moss / Tally / Paper Boat / Eater,
and the lantern-count night and hum in `IslandHour` and `AdventureSound`).

## 1. What changed

| file | change |
| --- | --- |
| `godot/world/adventure/adventure_save.gd` | story whitelist gains `story-ending`; new `story_ending_done()` reads `story["story-ending"]`. No save-shape change: an older save loads with the key absent (= not finished) and a fresh save starts without it. |
| `godot/world/meadow.gd` | the ending: trigger in `_on_relit_beat` when `story_lantern_count() >= 7` (the existing `lantern-<zone>` flags, all seven `ZONE_LANTERNS`) and not finished; the same check on a meadow frame before the star finale (so an old save with all seven lit still gets it, and the ending owns the tree while it runs: an armed five-Starberry key scene stays at stage 1 at the tree and is free to start again after Play); `_begin_story_ending` writes `story-ending` before the first shot and defers `_run_story_ending`; `_place_at_story_tree` puts the child at `STAR_TREE_STAND` (-8, 0, 2.0 = 7.0 m south of the tree axis at (-8, -5)), facing it; `_light_story_tree` lights `tree_top_star` and `tree_light` (5.2), re-applies the hour with the ending pull-back, calls `sound.stop_eater()` and plays the existing `restore` effect; `_update_tree` keeps the star lit for a finished save; `_travel(id, no_leave)` lets the ending skip the leaving line; `_return_to_title_from_ending` puts the real title card back (heading "Starlight Hollow", button "Play", `entered = false`, child inactive). |
| `godot/world/island_hour.gd` | `apply_hour` adds the ending pull-back only when `checkpoint.story_ending_done()`: `fog_far = max(0.42, fog_far - 0.12)` and `ambient_lift += 0.10`. With seven lanterns lit that is 0.46 vs 0.58 fog and 1.38 vs 1.28 ambient (fog -20.7%, ambient +7.8% over the relight arithmetic). `STORY_NIGHT` prints the same line as before, with ` ending=1` appended only when the boost applies. |
| `godot/world/adventure/adventure_sound.gd` | `stop_eater()`: stops the Eater player at -80 dB (`EATER_LIT_DB`) and sets `eater_stopped`; `set_eater` and `tick` do not restart or ramp it while stopped. A finished save calls it at boot, so the hum never starts on a reload either. |
| `godot/ui/hud.gd` | `show_ending_card(seconds)` / `close_ending_card()` / `ending_card_open()` and signal `ending_card_closed`: the closing card ("Starlight Hollow", "Every lantern is lit. The night is soft now.", "You brought the light home. Come back any time.", button "Back to the title"). It closes on the button, cancel/pause/accept, or by itself after 6 s. It is in `modal_open()`, `hide_menu()`, `_dismiss_panel`, `_unhandled_input` and `_pause`. |
| `godot/tools/voice/extra_lines.json`, `godot/assets/adventure_voice/{moss-ending,boat-ending-one,boat-ending-two}.ogg` (+ `.ogg.import`, `.godot/imported` rows), `godot/assets/adventure_voice/preload.txt`, `godot/tools/qa/windows/pack_allowlist.txt`, `docs/VOICE.md` | three new lines, baked and measured (§4); six allowlist rows so the next export is not refused. |
| `godot/tools/qa/qa_643_ending.gd`, `godot/tools/qa/run_suite.sh` | new windowed proof probe; suite list gains `ending643|window|tools/qa/qa_643_ending.gd` (124 -> 125 entries). |

No existing probe, check, assertion or threshold was changed. No movement,
jump, glide, camera or lesson number changed.

## 2. The ending, beat by beat

Trigger: the last zone lantern's `relit_beat` (its `lantern-<zone>` flag makes
`story_lantern_count()` 7). The hollow's own line (`moss-light-hollow`, "The
Hollow is lit. Listen. The wind has a hum in it.") plays first and finishes.

| shot | what happens | measured (probe3, windowed) |
| --- | --- | --- |
| home | travel veil up, `_travel("meadow", true)`, child placed on the Star Tree lawn, veil down | start -> at tree **6.18 s** (game marks; probe 4.49 s from start to meadow arrival) |
| star | star lights (`tree_top_star.visible` true, `tree_light` 5.20), `apply_hour` with the ending boost, `sound.stop_eater()`, `restore` effect | tree -> star **1.70 s** (probe) |
| Moss | `moss-ending`: "I came. You kept a light on for me." through `_record` -> `_speak` -> `hud.say` | star -> line **0.82 s**; clip 2.545 s |
| Paper Boat 1 | `boat-ending-one`: "I am free! The dark has let me go." | line -> line **2.98 s**; clip 3.452 s |
| Paper Boat 2 | `boat-ending-two`: "I will sail home across the stars. Thank you!" | line -> line **3.90 s**; clip 3.612 s |
| closing card | `hud.show_ending_card(6.0)` | line -> card **3.60 s**; card up 6.01 s (auto-close) |
| title | `hud.show_menu(false)`, `explorer.set_active(false)`, `entered = false` | card -> title **6.01 s** |

Measured probe3 run: **total 23.52 s** from the lantern payment to the title
(under 60 s), every shot under 8 s (largest game-mark shot: start -> tree
6.18 s; largest probe shot: card -> title 6.01 s). `END643` marks in
`docs/qa/643/logs/qa_643_ending.log`:

```
END643 start plays=1 source=relit lit=7 zone=hollow
END643 mark=start at=0.01 ... zone=hollow ... active=true
END643 mark=tree at=6.18 shot=6.18 ... zone=meadow ... active=true
END643 star fog=0.000306 ambient=0.759 tree_light=5.20 star_visible=true hum_playing=false hum_db=-80.0 ending=true
END643 mark=star at=6.19 shot=0.01 ... star=true hum_stopped=true card=false active=true
END643 mark=moss_line at=7.01 shot=0.82 ... active=true
END643 mark=boat_one at=9.99 shot=2.98 ... active=true
END643 mark=boat_two at=13.89 shot=3.90 ... active=true
END643 mark=card at=17.50 shot=3.61 ... card=true active=false
END643 card text=✦   Starlight Hollow   ✦ | Every lantern is lit. The night is soft now. | You brought the light home. Come back any time. | Back to the title
END643 title_restored title=true play=Play active=false ended=true
END643 mark=title at=23.51 shot=6.01 ... card=false active=false
END643 times total=23.52 s shots={ "last_line_to_start": 0.014, "start_to_tree": 4.489, "tree_to_star": 1.702, "star_to_moss": 0.822, "moss_to_boat1": 2.983, "boat1_to_boat2": 3.903, "boat2_to_card": 3.603, "card_to_title": 6.008 }
```

No line opens a box: the child stays active (`explorer.active` true) and
`hud.modal_open()` is false through all three lines; the probe holds forward
for 0.45 s while a line is on the caption and measures **2.95 m** walked
(probe1; probe2 run measured the same check passing). The only modal is the
closing card, after the last line. All captions go through `hud.say` (which
calls `_device_words`); the three lines and the card contain no "Press E" or
"Press Q" in keyboard, pad or touch wording.

## 3. What was measured (new probe `qa_643_ending`, windowed 1280x720, 69 checks, 0 failures)

Command: `qa.ps1 -Scenario tools/qa/qa_643_ending.gd -Out build/qa/643/probe3`
(project mode, D3D12, `forward_plus`, 72 s). Log:
`docs/qa/643/logs/qa_643_ending.log`. Run history: `probe1` 64/2 (two probe
checks were wrong: the start is synchronous to `_pay()` by design and the
travel is deferred; the probe read the closing card's own modal as a modal
during the lines), `probe2` 66/0, then the armed key-scene guard was added to
`meadow.gd` and three checks were added, `probe3` 69/0. No game assertion was
weakened; the declared reds were not touched.

- **Old save loads:** a literal old-shape save (version 1, no `story-ending`
  key, one `lantern-meadow`, `lantern_ways: ["grove"]`) loads through
  `AdventureSave`: `story_lantern_count()` **1**, `island_unlocked("grove")`
  true, `story_ending_done()` false (the ending is still owed to it).
- **Trigger from existing flags:** real Meadow lantern `_pay()` -> count
  **1**, no ending; five middle flags -> count **6**; real Hollow lantern dark
  with the Eater hum at **-26.0 dB**; Hollow lantern `_pay()` -> count **7**,
  `story_ending_plays` **1** on the same call, zone still `hollow` (travel is
  deferred out of the lantern's tick).
- **Save records it:** live `story_ending_done()` true; the newest save file
  on disk (revision **8**) lists `story-ending` in `story`.
- **Back at the real Star Tree:** zone `meadow`, child **7.00 m** from the
  tree axis (-8, -5), on the real ground (0 airborne frames after landing).
- **Star lights:** `tree_top_star.visible` false -> true, `tree_light`
  **5.20** (normal restoration is 4.2; the meadow before the ending reads 0.0
  while the child is off-island).
- **Night pulls back further than a relight:** meadow hour `dawn`; seven
  lanterns without the ending would read fog **0.000386**, ambient **0.704**;
  the ending reads fog **0.000306** (-20.7% vs normal 7), ambient **0.759**
  (+7.8% vs normal 7).
- **The hum stops:** `sound.eater.playing` false and `volume_db` **-80.0** at
  the star (was **-26.0 dB** over the dark Hollow lantern). A reloaded save
  boots with the player not playing.
- **Lines:** captions in order: "The Hollow is lit. Listen. The wind has a hum
  in it." -> "I came. You kept a light on for me." -> "I am free! The dark has
  let me go." -> "I will sail home across the stars. Thank you!" Each of the
  three clips loads from the pack (`catalog.clip`), is 9 words, and reads the
  same under pad and touch `_device_words`.
- **Closing card:** shows with "Starlight Hollow", "Every lantern is lit. The
  night is soft now.", "You brought the light home. Come back any time.",
  "Back to the title"; closes itself after 6 s; the title comes back
  (`start_card.visible` true, heading "Starlight Hollow", button "Play",
  `explorer.active` false, `entered` false, `story_ending_active` false).
- **Armed key scene stays quiet:** the probe sets the five Starberries on the
  save (`ended` false), so `FinaleRules.armed` is true when the Meadow is
  rebuilt for the ending; at the star the key scene is at stage **1** (armed,
  not talking); after the ending and Play it is at stage **2** (free to
  start).
- **Exactly once:** `story_ending_plays` **1** at the title; Play on the same
  save returns to play and after 3.5 s the ending did not restart; an extra
  `_on_relit_beat("hollow", ...)` call does not start it again; she walks
  **2.66 m** in 0.4 s.
- **Reload does not replay it:** the game node is freed and a fresh `meadow`
  is instantiated on the same save base: the title shows first, the save loads
  finished with **7** lanterns, the star is still lit (5.20), the hum stays
  stopped, the meadow keeps the ending night (fog 0.000306, ambient 0.759);
  Play returns control and after 3.5 s `story_ending_plays` **0**, no card,
  not active; the save file on disk still records the ending.

## 4. The new lines (voice bake)

Baked with `scripts/bake-godot-voice.mjs --only=ending` (Kokoro-82M q8, CPU,
Vorbis 48 kHz mono), raw -23.49 / -22.85 / -19.10 LUFS. Levelled with
`godot/tools/audio/normalise_voice.mjs` at a -2.6 dBFS ceiling in two passes
(pass 1: +7.49 / +6.85 / +3.10 dB -> -17.50 / -17.93 / -17.13 LUFS; pass 2:
+1.50 / +1.93 / +1.13 dB) and measured with `measure_voice.mjs` (856 files,
0 errors). Final:

| id | voice | words | bytes | duration | LUFS | true peak | text |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `moss-ending` | am_fenrir (Moss) | 9 | 26,239 | 2.545 s | **-16.41** | **-2.44 dBTP** | I came. You kept a light on for me. |
| `boat-ending-one` | bm_lewis (Paper Boat) | 9 | 31,497 | 3.452 s | **-16.84** | **-2.24 dBTP** | I am free! The dark has let me go. |
| `boat-ending-two` | bm_lewis (Paper Boat) | 9 | 32,282 | 3.612 s | **-17.03** | **-2.26 dBTP** | I will sail home across the stars. Thank you! |

3 of 3 in band -17..-15 LUFS; highest true peak -2.24 dBTP (under -2.0).
Raw, pass 1 and final rows and gain logs are in `docs/qa/643/logs/`. The Eater
gets no line: the brief allows none, and a voice for it does not exist in the
cast; its part of the ending is the hum stopping. Added to `docs/VOICE.md`
("Lines added by the story's ending (piece 643)").

## 5. Not proven

- No person or child has played the ending; the words being understood by a
  7-year-old is not measured.
- The new clips were measured as files; nobody has listened to them.
- The probe pays the lantern with `_pay()` (the same way piece 175 does); a
  real aim-and-hold on the Hollow lantern was not performed in this piece.
- The ending was probed by lighting the Meadow lantern for real and setting
  five middle flags from the same keys; the other six zone lanterns were not
  walked.
- The travel home is behind the existing dark veil (its timing was measured
  only as part of the 4.54 s to arrival; no frames of the veil were
  photographed).
- No stills of the lit star, the card or the title were taken; this is a
  numeric and log proof only.
- The frame cost of the star lighting (new first draw of `tree_top_star` on a
  save that never had a sunbeam) was not measured on this probe.
- A quick-press dismissal of the closing card was not exercised; the probe
  lets the 6 s timer close it. Cancel/pause/accept routes are wired like the
  celebration book but not pressed here.
- The armed key scene was proved with stars set on the save; a natural route
  where Honey's confession starts right after the ending's Play was not walked.
- The `ending643` suite entry is windowed at 1280x720; it was not run sealed
  in the 11.112 EXE (that build does not contain this piece).

## 6. Suites

The 124-entry full suite is `godot/tools/qa/run_suite.sh`, read by
`godot/tools/qa/windows/qa.ps1`; with the new `ending643` entry it has **125
entries**. (`scripts/probes.sh` is the sealed-EXE probe list and needs an
exported EXE; there is no export this turn, so it was not run. The declared
sealed-EXE reds `qa_356_cove_check` 90/1 and `qa_331_stills` 24/1 are not suite
entries here; they were neither run nor touched.) Both runs are on the fix
commit `e7f5f71dea8537e0122a85279bb58f2a8d1d598b`:

| run | started (UTC) | entries | pass lines | fail lines | exit | verdict |
| --- | --- | --- | --- | --- | --- | --- |
| A `build/qa/643/run-a` | 06:23 | 125 | 5,158 | 0 | 0 | **SUITE PASSED** (07:10 UTC) |
| B `build/qa/643/run-b` | 07:10 | 24 at the 100-minute cap (all `ok`, 0 `FAIL`; still running) | | | | not finished at the cap |

- Run A: 125/125 entries `ok`, 0 `FAIL`; `ending643` 69 checks, 0 failures
  (73 s). Logs: `docs/qa/643/logs/suite-a-summary.txt`, `suite-a.out`,
  `suite-a-ending643.log`.
- `suite-summary.txt` records `commit=e7f5f71dea8537e0122a85279bb58f2a8d1d598b`
  and `tree=dirty`. The tracked tree was clean at e7f5f71; `git status` lists
  only the pre-existing untracked `godot/tools/qa/qa_*.gd.uid` files and six
  tracked `godot/assets/models/*.import` files that qa.ps1's own `--import`
  step rewrites (empty content diff; restored with `git checkout --`).
- Declared reds named and untouched: `qa_356_cove_check` 90/1, `qa_331_stills`
  24/1.

## 7. Handoff at the 100-minute cap

- Finished, committed and pushed on `godot-development`: the ending, the
  guard for an armed key scene, the three baked lines, the probe, the docs.
- Suite run A (125 entries) is complete and green at `e7f5f71`.
- Suite run B was started at 07:10 UTC on the same clean commit and was left
  running: at the cap (07:23 UTC) it had finished 24 of 125 entries, all `ok`,
  0 `FAIL`. Its output is `godot/build/qa/643/run-b/` (per-entry logs,
  `suite-summary.txt` when it ends) and `godot/build/qa/643/suite-b.out`.
  Next turn: read `godot/build/qa/643/run-b/suite-summary.txt` when the run has
  ended and record its entries / pass-lines / fail-lines / verdict here; if the
  process was stopped with the Desktop, rerun
  `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/643/run-b`.
- Nothing else is open for this piece.
