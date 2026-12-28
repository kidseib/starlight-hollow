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

| run | started (UTC) | summary written (UTC) | summary `commit=` | summary `tree=` | entries | pass lines | fail lines | exit | verdict |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| A `build/qa/643/run-a` | 06:23 | 07:10:02 | `e7f5f71` | dirty | 125 | 5,158 | 0 | 0 | **SUITE PASSED** |
| B `build/qa/643/run-b` | 07:10 | 07:58:54 | `327713c` | dirty | 125 | 5,158 | 0 | 0 | **SUITE PASSED** |

- Both runs: 125 of 125 entries `ok` (`pass-lines=5158`, `fail-lines=0` in
  each `suite-summary.txt`); no entry failed and no entry was left unfinished.
  `ending643` read 69 checks, 0 failures, 73 s in both runs. Counted from the
  folders: 125 `*.log` each, 5,158 `^PASS` lines each, 0 `^FAIL` lines each.
- `commit=` in each summary: A `e7f5f71dea8537e0122a85279bb58f2a8d1d598b`; B
  `327713c26872e8ff93409b657e30fbc56d285ce1` (the docs commit that records run A,
  on top of the same code). The runner reads `commit=` and `tree=` at the end of
  the run, not at the start.
- `tree=dirty` in both summaries: the tracked tree was clean at the start of
  each run. At the end of run A, `git status` listed the pre-existing untracked
  `godot/tools/qa/qa_*.gd.uid` files and six tracked
  `godot/assets/models/*.import` files that qa.ps1's own `--import` step
  rewrites (empty content diff; restored with `git checkout --`). Run B started
  on a clean tree at 07:10 UTC; while it ran, two tracked files were edited for
  this closeout (`docs/qa/build-11.112.md` and
  `godot/tools/qa/windows/build.ps1`, whose Assert-Gate the suite never runs).
  No game code, probe or suite entry changed during either run.
- Declared reds named and untouched: `qa_356_cove_check` 90/1, `qa_331_stills`
  24/1 (sealed-EXE probes, not part of this suite).
- Logs: `docs/qa/643/logs/suite-a-summary.txt`, `suite-a.out`,
  `suite-a-ending643.log`, `suite-b-summary.txt`, `suite-b.out`,
  `suite-b-ending643.log`.

## 7. Handoff at the 100-minute cap (closed)

At the 100-minute cap (07:23 UTC) run A was green and run B had finished 24 of
125 entries, all `ok`, 0 `FAIL`. Run B was left running and ended at 07:58:54
UTC: SUITE PASSED, 125 entries, 5,158 pass lines, 0 fail lines, exit 0 (§6).
No entry was left unfinished and nothing is open for this piece.

## 8. Closeout: the six 11.112 corrections, Assert-Gate log names

Docs and the export gate only: no game code, no probe, `qa_643_ending.gd` not
touched, no export, no VERSION bump.

- `docs/qa/build-11.112.md`, the six corrections from the 642 audit (§6 of
  `docs/qa/642-audit-11.112.md`): §12.3 `lit_frame=70` -> `lit_frame=53`;
  §12.2 the arrival still cannot show pad2 in either version (screen point in
  the narration panel, y 451..549), pad2 measured at (-6.40, -1.03, 1.97), the
  east/west alternation is broken for pad2 only; §12.4 the refusal log
  (`docs/qa/642/logs/refusal-test-old-gate-641c.txt`) and the residual limit
  (file names only, not the content of `godot/project.godot`); §12.6 and §12.8
  the sealed windowed probes ran 1920x1044, not 1280x720 (cause:
  `--resolution 1280x720` equals the project start size, so `hud.gd:1364-1371`
  maximizes; all 19 windowed `probes-d` logs read `START_WINDOW ...
  got=1920x1044`); §12.8 the projection reds are not explained by the 637
  1200x690 window alone (both lines pass at 1200x690 on 11.112); §12.8 one
  failure, not a double red (37 checks, 36 PASS lines, 1 failure).
- `godot/tools/qa/windows/build.ps1` (`Assert-Gate`): the gate folder's `*.log`
  names must now be exactly the entries of `run_suite.sh` (125 names, read from
  the script): none missing, none extra. This runs after the count check and
  before the pass-lines check. The stamp-commit rule is unchanged (only
  `godot/VERSION` and `godot/project.godot` may differ).
- Proof (`docs/qa/643/logs/gate-proof.ps1`, `gate-proof.txt`): a throwaway git
  repo in `%TEMP%` built from the repo's own `build.ps1`, `run_suite.sh`,
  `VERSION` and a `project.godot`:
  - good stamp commit (gate commit `2f8b7ad`, stamp `edd5ae8`, diff =
    `godot/VERSION` + `godot/project.godot` only), gate folder with 125 logs
    named after `run_suite.sh`, 250 pass lines, clean `version_stamp.log`:
    `GATE OK gate=2f8b7ad426e016a39a51f678faef8660228eea43 stamp=edd5ae82d7374f5d1696e55096b916fb620acf7d entries=125 pass-lines=250 fail-lines=0 exit=0 tree=clean`.
    The script then stopped at `Godot editor binary not found` (no Godot in the
    throwaway repo): exit code 1, no `REFUSED` line.
  - same folder with `ending643.log` renamed to `ending643_renamed.log` (same
    count 125, same pass lines 250): `REFUSED: the gate folder's logs are not
    the suite's entries: 1 of 125 entries of run_suite.sh have no log (missing:
    ending643); 1 log(s) name no suite entry (not in run_suite.sh:
    ending643_renamed). A gate folder is the runner's own full -Out folder.`,
    exit code 2.
  - Consequence: a `-Fast` gate run (3 slow logs absent) now refuses too; a
    build gate must be the full suite.
- Not proven: no real export ran with the new Assert-Gate (the proof covers the
  gate function only, in a throwaway repo); no human play.
