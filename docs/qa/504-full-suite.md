# 504 — full clean-tree suite

**Result: the suite is GREEN on a clean tree at commit `a56ecda`.** Both clean-tree
runs passed every entry with the same counts: **98 entries, 4,623 PASS lines,
0 FAIL lines, exit 0, `SUITE PASSED`**, `tree=clean`, `guard_fixture` failing
loud as required. No script failed, so **nothing was re-pinned and no file
outside these docs changed** (no test edit, no game-code edit).

Branch `godot-development`. Start HEAD = origin `a56ecda`
(`a56ecda86d75a92bf6c419679d439ad72c662d45`, piece 503 record), `git pull
--rebase origin godot-development` reported `Already up to date`, `git status
--short` was empty before both runs. Context: pieces 501–503 rebuilt the
Storysong stage, Cove lighthouse, Peaks spire, Falls mill wheel (24 paddle
brackets removed, tris 31,568 → 27,056) and changed the Falls FindLedge,
LedgeShelf and WindColumn scene code after the 500 green run. None of those
changes made a suite expectation stale. Logs are in gitignored
`godot/build/qa/504-full/` (run 1), `godot/build/qa/504-full-2/` (run 2) and
`godot/build/qa/504-run1-console.log`, `godot/build/qa/504-run2-console.log`.

## 1. Command, cache state, host load

Exact commands, from the repository root:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/504-full    # run 1
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/504-full-2  # run 2 (fresh dir)
```

- Engine: `.toolchain/Godot_v4.7.2-stable_win64_console.exe`,
  `4.7.2.stable.official.ed1daf0bf`. GPU: AMD Radeon Graphics. Windows host.
  The six `window` entries (`pad_bed`, `finds`, `aim_491`, `first_guide`,
  `look_flicker`, `loading_splash`) ran windowed at 1280x720 with
  `--audio-driver Dummy --qa-no-focus-pause` (this is why `zone_flow` was not
  run headless: the runner reads the same `window` flag list as CI); the other
  92 ran `--headless --audio-driver Dummy --qa-no-focus-pause` (the three slow
  entries add `--fixed-fps 60`).
- Cache state: **warm** at both starts. `qa.ps1` runs `--headless --import`
  before the list; `godot/.godot/imported` held 25,671 files before each run
  (no new files from 501–503 assets beyond the existing cache count).
- Host load (no other chat or job running; the suite was the only load):
  - Run 1: 2026-12-21 03:25 UTC start, CPU 32%, 4,182 MB free / 11,986 MB.
    Suite list started 03:26:07 UTC (`slice.log`), summary 03:58:12 UTC
    (32 min 05 s of list time).
  - Run 2: 2026-12-21 03:59:01 UTC start, CPU 28%, 4,199 MB free / 11,986 MB.
    Suite list started 03:59:36 UTC (`slice.log`), summary 04:31:32 UTC
    (31 min 56 s of list time).

## 2. Summary blocks, word for word

Run 1 (`godot/build/qa/504-full/suite-summary.txt`):

```
suite run 2026-12-21 03:58:12 UTC
commit=a56ecda86d75a92bf6c419679d439ad72c662d45
tree=clean
entries=98
pass-lines=4623
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Run 2 (`godot/build/qa/504-full-2/suite-summary.txt`):

```
suite run 2026-12-21 04:31:32 UTC
commit=a56ecda86d75a92bf6c419679d439ad72c662d45
tree=clean
entries=98
pass-lines=4623
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console for both runs: 98 `ok` lines, 0 `FAIL` lines, `SUITE PASSED`, process
exit code 0, including `ok   guard_fixture (expected loud crash: exit=1
failures=2)`. `tree=clean` was checked by the runner from `git status
--porcelain` at the end of the list; `git status --short` was empty after each
run. All 98 logs are present in both output folders.

## 3. What was re-pinned and why

**Nothing.** Run 1 failed no script, so there was no stale pin to re-pin, no
threshold to move and no check to delete or loosen. No test file, model, scene
or runtime file was edited in this piece; the only files added are this record
and the `MISSION_STATE.md` / `HANDOFF.md` checkpoint lines.

Why the 501–503 art changes did not break a pin: the suite pins merged mesh
counts and behaviour, not raw triangle or vertex counts, and the rebuilds kept
those counts (for example the Falls wheel is still 14 merged meshes in
`island_hours_smoke.gd`, the Peaks spire 12, the Cove stage 457 authored Cove
meshes / 419 sources / 45 draws), and the FindLedge / LedgeShelf / WindColumn
edits kept their collision boxes, `top` metadata and landing faces. The
triangle/vertex/byte changes recorded by 501–503 (falls wheel tris 31,568 →
27,056, verts 50,933 → 41,717, bytes 1,819,196 → 1,497,204; Cove lighthouse tris
8,112 → 8,200, verts 14,365 → 14,465, bytes 516,320 → 520,048; Storysong stage
tris 12,112 / verts 19,255 unchanged, bytes 701,300 → 701,304; Peaks spire
rebuilt) are not pinned by any suite script.

Required checks by name (identical in both runs):

| Script | Result | Key measured values |
|---|---|---|
| `collision` | 0 failures, 103 PASS lines | solid bodies Grove 29, Falls 28, Peaks 28, Words 27, Cove 28 (`>= 24`), unchanged |
| `reachability` | 128 checks, 0 failures, 217 s | `REACH327_SUMMARY taken=126/126 failures=0` |
| `third_person` | 53 checks, 0 failures, 29-30 s | `STEEP down look=-1.1424`, `AIM283 gap=0.00000` |
| `island_hours` | 0 failures, 290 PASS lines | Cove stage 457 authored meshes, 419 sources, 45 draws; Falls wheel 14 meshes; Peaks spire 12 meshes |
| `close_clean` | 15 checks, 0 failures, 12 s | `CLOSE234 cached=2 meadow_same=true`, no engine `ERROR` line |
| `flicker` | 63 checks, 0 failures, 53-54 s | includes FindLedge, WindColumn, LedgeShelf, WindPerch clear-face checks |
| `look_flicker` | 15 checks, 0 failures, 55 s | |
| `zone_flow` | 7 checks, 0 failures | all zones blocked=0 |
| `hub_clarity` | 33 checks, 0 failures | |
| `first_guide` | 89 checks, 0 failures, 29 s | |
| `aim_491` | 41 checks, 0 failures, 11 s | |
| `hit_miss` | 31 checks, 0 failures | |
| `loading_splash` | 23 checks, 0 failures, 10 s | |
| `guard_fixture` | expected loud crash: exit 1, 2 failures, `FAIL: the probe reached its own end` present (counts as `ok`) | |
| `adventure` | 0 failures, 140 PASS lines | |
| `quest` | 0 failures, 78 PASS lines | |
| `quest_campaign` | 0 failures, 214 PASS lines | |

## 4. Per-script table for all 98 entries (run 2)

PASS/FAIL line counts are `^PASS` / `^FAIL` lines in each log; "—" means the
script prints no `N failure(s)` line and is judged by exit code and summary.
Run 1 had identical PASS/FAIL/failure counts for every entry.

| # | Script | PASS lines | FAIL lines | Failures | Summary line |
|---|---|---|---|---|---|
| 1 | `slice` | 20 | 0 | 0 | Slice smoke: 0 failure(s) |
| 2 | `movement` | 17 | 0 | 0 | Movement smoke: 0 failure(s) |
| 3 | `movement_feel` | 16 | 0 | 0 | Movement feel smoke: 0 failure(s) |
| 4 | `game_feel` | 43 | 0 | 0 | Game feel smoke: 0 failure(s) |
| 5 | `first_sixty` | 23 | 0 | 0 | First sixty density smoke: 0 failure(s) |
| 6 | `collision` | 103 | 0 | 0 | Collision smoke: 0 failure(s) |
| 7 | `bridge_cross` | 8 | 0 | 0 | QA qa_bridge_cross: 8 check(s), 0 failure(s), 14 s |
| 8 | `lantern_travel` | 12 | 0 | 0 | QA qa_192_lantern: 12 check(s), 0 failure(s), 10 s |
| 9 | `path_lanterns` | 7 | 0 | 0 | QA qa_path_lanterns: 7 check(s), 0 failure(s), 13 s |
| 10 | `meadow_route` | 39 | 0 | 0 | QA qa_meadow_route: 39 check(s), 0 failure(s), 49 s |
| 11 | `ground_sites` | 50 | 0 | 0 | QA qa_ground_sites: 50 check(s), 0 failure(s), 11 s |
| 12 | `rim_wall` | 22 | 0 | 0 | QA qa_rim_wall: 22 check(s), 0 failure(s), 53 s |
| 13 | `crown_density` | 8 | 0 | 0 | QA qa_crown_density: 8 check(s), 0 failure(s), 5 s |
| 14 | `pad_arc` | 30 | 0 | 0 | QA qa_pad_arc: 30 check(s), 0 failure(s), 7 s |
| 15 | `touch_arc` | 16 | 0 | 0 | QA qa_touch_arc: 16 check(s), 0 failure(s), 4 s |
| 16 | `village_stalls` | 18 | 0 | 0 | QA qa_village_stalls: 18 check(s), 0 failure(s), 23 s |
| 17 | `ledge_grip` | 16 | 0 | 0 | QA qa_ledge_beat: 16 check(s), 0 failure(s), 16 s |
| 18 | `bounce_pad` | 46 | 0 | 0 | QA qa_bounce_pad: 46 check(s), 0 failure(s), 18 s |
| 19 | `pad_bed` | 6 | 0 | 0 | QA qa_169_pad_bed: 6 check(s), 0 failure(s), 24 s |
| 20 | `north_walk` | 16 | 0 | 0 | QA qa_north_walk: 16 check(s), 0 failure(s), 13 s |
| 21 | `wind_lift` | 25 | 0 | 0 | QA qa_wind_lift: 25 check(s), 0 failure(s), 14 s |
| 22 | `glide` | 53 | 0 | 0 | QA qa_237_glide: 53 check(s), 0 failure(s), 22 s |
| 23 | `wind_puff` | 24 | 0 | 0 | — |
| 24 | `finds` | 83 | 0 | 0 | QA qa_238_secrets: 83 check(s), 0 failure(s), 102 s |
| 25 | `reachability` | 128 | 0 | 0 | QA qa_327_reach: 128 check(s), 0 failure(s), 217 s |
| 26 | `third_person` | 53 | 0 | 0 | QA qa_third_person: 53 check(s), 0 failure(s), 29 s |
| 27 | `collision_audit` | 0 | 0 | 0 | Collision audit: 0 failure(s) |
| 28 | `warmup_targets` | 0 | 0 | 0 | Warmup targets smoke: 0 failure(s) |
| 29 | `zone_lift` | 0 | 0 | 0 | Zone lift smoke: 0 failure(s) |
| 30 | `close_clean` | 15 | 0 | 0 | QA qa_234_close_clean: 15 check(s), 0 failure(s), 12 s |
| 31 | `character_beats` | 0 | 0 | 0 | Character beats smoke: 0 failure(s), mouse look moves=220 fallbacks=0 |
| 32 | `lesson_conversion` | 37 | 0 | 0 | Lesson conversion smoke: 0 failure(s) |
| 33 | `hollow_chapter` | 62 | 0 | 0 | Hollow chapter smoke: 0 failure(s) |
| 34 | `old_save` | 37 | 0 | 0 | Old save smoke: 0 failure(s) |
| 35 | `bridge_lantern` | 16 | 0 | 0 | Bridge lantern save smoke: 0 failure(s) |
| 36 | `w09_setpieces` | 0 | 0 | 0 | W-09 set pieces smoke: 0 failure(s) |
| 37 | `facing` | 58 | 0 | 0 | Facing smoke: 0 failure(s) |
| 38 | `art_style` | 44 | 0 | 0 | Art style smoke: 0 failure(s) |
| 39 | `island_hours` | 290 | 0 | 0 | Island hours smoke: 0 failure(s) |
| 40 | `arrival_view` | 18 | 0 | 0 | Arrival view smoke: 0 failure(s) |
| 41 | `music` | 11 | 0 | 0 | Music smoke: 0 failure(s) |
| 42 | `audio_mix` | 12 | 0 | 0 | — |
| 43 | `hit_miss` | 0 | 0 | 0 | Hit/miss sound guard: 31 check(s), 0 failure(s) |
| 44 | `voice_channel` | 8 | 0 | 0 | QA qa_voice_channel: 8 check(s), 0 failure(s), 17 s |
| 45 | `narration` | 6 | 0 | 0 | Narration smoke: 0 failure(s) |
| 46 | `narration_lifecycle` | 15 | 0 | 0 | Narration lifecycle smoke: 0 failure(s) |
| 47 | `opening` | 48 | 0 | 0 | Opening smoke: 0 failure(s) |
| 48 | `opening_quiet` | 6 | 0 | 0 | Opening quiet smoke: 0 failure(s) |
| 49 | `quest_pad_body` | 6 | 0 | 0 | QA quest_pad_body_smoke: 0 failure(s) |
| 50 | `progression` | 23 | 0 | 0 | Progression smoke: 0 failure(s) |
| 51 | `lesson_retry` | 18 | 0 | 0 | Lesson retry smoke: 0 failure(s) |
| 52 | `puzzle_variety` | 40 | 0 | 0 | Puzzle variety smoke: 0 failure(s) |
| 53 | `lesson_budget` | 184 | 0 | 0 | Lesson budget smoke: 0 failure(s) |
| 54 | `physical_lessons` | 24 | 0 | 0 | Physical lessons smoke: 0 failure(s) |
| 55 | `input_remap` | 14 | 0 | 0 | Input remap smoke: 0 failure(s) |
| 56 | `caption_layout` | 14 | 0 | 0 | Caption layout smoke: 0 failure(s) |
| 57 | `camera_collision` | 5 | 0 | 0 | Camera collision smoke: 0 failure(s) |
| 58 | `prompt_contrast` | 224 | 0 | 0 | Prompt contrast smoke: 0 failure(s) |
| 59 | `moving_targets` | 6 | 0 | 0 | Moving targets smoke: 0 failure(s) |
| 60 | `voice_library` | 5 | 0 | — | Voice library: 853 files, 609 referenced ids, shortest 1.17s |
| 61 | `voice_preload` | 696 | 0 | 0 | Voice preload smoke: 0 failure(s) |
| 62 | `hub_lifecycle` | 46 | 0 | 0 | Hub lifecycle smoke: 0 failure(s) |
| 63 | `developer_console` | 32 | 0 | 0 | Developer console smoke: 0 failure(s) |
| 64 | `storage_paths` | 34 | 0 | 0 | Storage paths smoke: 0 failure(s) |
| 65 | `storage_recovery` | 15 | 0 | 0 | Storage recovery smoke: 0 failure(s) |
| 66 | `parent_gate` | 19 | 0 | 0 | Parent gate smoke: 0 failure(s) |
| 67 | `settings_pad_touch` | 21 | 0 | 0 | QA qa_197_settings: 21 check(s), 0 failure(s), 9 s |
| 68 | `keys_pad_b_cancel_and_close` | 23 | 0 | 0 | QA qa_199_keys: 23 check(s), 0 failure(s), 5 s |
| 69 | `honey_personality` | 0 | 0 | — | QA honey_personality: PASS |
| 70 | `mystery_trail` | 0 | 0 | 0 | QA mystery_trail: 25 check(s), 0 failure(s) |
| 71 | `story_flags` | 6 | 0 | 0 | Story flags smoke: 0 failure(s) |
| 72 | `finale` | 0 | 0 | 0 | QA finale: 63 check(s), 0 failure(s) |
| 73 | `version_stamp` | 9 | 0 | 0 | Version stamp smoke: 0 failure(s) |
| 74 | `story_protection` | 19 | 0 | 0 | QA qa_404_story_protection: 19 check(s), 0 failure(s), 34 s |
| 75 | `story_gaps` | 16 | 0 | 0 | QA qa_406_story_gaps: 16 check(s), 0 failure(s), 25 s |
| 76 | `parked_clip_guard` | 27 | 0 | 0 | QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 45 s |
| 77 | `hint_prompt` | 19 | 0 | 0 | QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 5 s |
| 78 | `speech_gaps` | 12 | 0 | 0 | QA qa_434_speech_gaps: 12 check(s), 0 failure(s), 19 s |
| 79 | `animations` | 41 | 0 | 0 | QA qa_435_animations: 41 check(s), 0 failure(s), 27 s |
| 80 | `look_cuts` | 37 | 0 | 0 | QA qa_441_look_cuts: 37 check(s), 0 failure(s), 13 s |
| 81 | `words_lines` | 49 | 0 | 0 | QA qa_443_words_landmarks: 49 check(s), 0 failure(s), 7 s |
| 82 | `look_cuts_2` | 24 | 0 | 0 | QA qa_444_look_cuts_2: 24 check(s), 0 failure(s), 15 s |
| 83 | `look_cuts_3` | 28 | 0 | 0 | QA qa_445_look_cuts_3: 28 check(s), 0 failure(s), 10 s |
| 84 | `child_model` | 33 | 0 | 0 | QA qa_448_child_model: 33 check(s), 0 failure(s), 3 s |
| 85 | `hero_tools` | 91 | 0 | 0 | QA qa_450_hero_tools: 91 check(s), 0 failure(s), 4 s |
| 86 | `mossy_puff` | 46 | 0 | 0 | QA qa_453_mossy_puff: 46 check(s), 0 failure(s), 3 s |
| 87 | `zone_puffs` | 487 | 0 | 0 | QA qa_454_zone_puffs: 487 check(s), 0 failure(s), 26 s |
| 88 | `aim_491` | 41 | 0 | 0 | QA qa_491_3p_aim: 41 check(s), 0 failure(s), 11 s |
| 89 | `hub_clarity` | 0 | 0 | 0 | Hub clarity guard: 33 check(s), 0 failure(s) |
| 90 | `first_guide` | 89 | 0 | 0 | QA qa_495_first_guide: 89 check(s), 0 failure(s), 29 s |
| 91 | `zone_flow` | 0 | 0 | 0 | Zone flow guard: 7 check(s), 0 failure(s) |
| 92 | `look_flicker` | 15 | 0 | 0 | QA qa_489_look_flicker: 15 check(s), 0 failure(s), 55 s |
| 93 | `loading_splash` | 23 | 0 | 0 | QA qa_494_loading_splash: 23 check(s), 0 failure(s), 10 s |
| 94 | `flicker` | 63 | 0 | 0 | QA qa_458_flicker: 63 check(s), 0 failure(s), 53 s |
| 95 | `guard_fixture` | 2 | 0 | 2 | QA qa_360_fixture_unguarded: 4 check(s), 2 failure(s), 3 s (expected loud crash) |
| 96 | `adventure` | 140 | 0 | 0 | Adventure smoke: 0 failure(s) |
| 97 | `quest` | 78 | 0 | 0 | Quest smoke: 0 failure(s) |
| 98 | `quest_campaign` | 214 | 0 | 0 | Quest campaign smoke: 0 failure(s) |

Entries with 0 PASS lines (`collision_audit`, `warmup_targets`, `zone_lift`,
`character_beats`, `w09_setpieces`, `hit_miss`, `honey_personality`,
`mystery_trail`, `finale`, `hub_clarity`, `zone_flow`) report through their own
summary lines and exit 0; their logs are in `godot/build/qa/504-full-2/`.

## 5. Flakiness

Run 1 vs run 2: every one of the 98 entries had identical PASS-line, FAIL-line
and failure counts (compared from the saved logs). **No script was flaky.**
Both runs were green on the first clean-tree run; run 2 was made only to
confirm repeatability and provide the second summary block.

The older probes `qa_find_line` (28/3), `qa_175_story` (20/1) and
`qa_second_run` (25/1), and the wheel caption/voice failures, are not entries
in `godot/tools/qa/run_suite.sh`, so they did not run in either suite run and
are not in the counts above. They are unchanged and were not fixed or re-run
this piece.

## 6. What is not proven

- No Windows export, pack, seal or installer build ran this piece (`build.ps1`
  was not used). The suite is green on the source tree only; the export gate
  and the 11.80 build come after the independent audit.
- No FPS measurement or claim. The 6 windowed entries ran on the AMD Radeon
  host at 1280x720; the other 92 were headless with the Dummy audio driver.
- No human, child, controller, touch or audio playtest. No still or capture of
  the 501–503 rebuilt models (Storysong stage, Cove lighthouse, Peaks spire,
  Falls mill wheel) or the FindLedge / LedgeShelf / WindColumn edits was viewed
  by this piece; the suite only proves the numbers and rules its 98 scripts
  check on this commit.
- The suite does not pin the triangle, vertex or byte counts of the rebuilt
  models, so it cannot detect a future art regression in those counts.

## 7. Gate verdict

**Green enough for the independent audit and the 11.80 build: yes, on the
source-tree suite only.** Both clean-tree runs passed all 98 entries on
`a56ecda` with 0 FAIL lines, exit 0, `verdict=SUITE PASSED`, `tree=clean`, every
named guard green with its expected count, `collision` solid counts
29/28/28/27/28, `reachability` 126/126, `island_hours` 290/0, `third_person`
53/0, `close_clean` 15/0 with `meadow_same=true`, and `guard_fixture` still
failing loud on purpose. No check was weakened, moved or removed. The Windows
export gate on `a56ecda` was not run here.
