# 500 — full clean-tree suite

**Result: the suite is GREEN on a clean tree at commit `9a493ad`.** Final run
(run 2, `build/qa/500-full-2`): **98 entries, 4,623 PASS lines, 0 FAIL lines,
exit 0, `SUITE PASSED`**, tree clean, `guard_fixture` failing loud as required.
Run 1 on clean `4c6dbd6` failed 2 scripts (`third_person`, `island_hours`) on
stale expectations left by piece 498. Both were test pins, not game bugs; both
were re-pinned without loosening a check in `9a493ad`, and focused reruns plus
run 2 are green. No script was flaky across the two runs.

Branch `godot-development`. Start HEAD = origin `8ff7c31` (498), `git pull
--rebase` reported `Already up to date`. The first `git status` showed two
untracked `.uid` files left by 493 (`godot/tools/qa/qa_493_flow_probe.gd.uid`,
`godot/tools/qa/qa_493_zone_flow.gd.uid`; 335 other `.uid` files are tracked).
They were committed in `4c6dbd6` so both suite runs started on a clean tree.
Commits this piece: `4c6dbd6` (two `.uid` files) and `9a493ad` (the two test
re-pins), both pushed. Logs are in gitignored `godot/build/qa/500-full/` (run 1),
`godot/build/qa/500-full-2/` (run 2), `godot/build/qa/500-work/` (probes) and
`godot/build/qa/500-run1-console.log`, `500-run2-console.log`,
`500-run1-stats.txt`, `500-run2-stats.txt`.

## 1. Command, cache state, host load

Exact command for both runs, from the repository root:

```bash
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/500-full    # run 1
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/500-full-2  # run 2 (fresh dir)
```

- Engine: `.toolchain/Godot_v4.7.2-stable_win64_console.exe`,
  `4.7.2.stable.official.ed1daf0bf`. GPU: AMD Radeon Graphics. Windows host.
  The six `window` entries (`pad_bed`, `finds`, `aim_491`, `first_guide`,
  `look_flicker`, `loading_splash`) ran windowed at 1280x720 with
  `--audio-driver Dummy --qa-no-focus-pause`; the other 92 ran `--headless
  --audio-driver Dummy --qa-no-focus-pause` (the three slow entries add
  `--fixed-fps 60`).
- Cache state: **warm** at both starts. `qa.ps1` runs `--headless --import`
  before the list; `godot/.godot/imported` held 25,671 files before run 2 (and
  before run 1), no new models or audio were added this piece, so no re-import
  rebuild happened. All 98 entries in both runs loaded the existing imported
  cache.
- Host load (no other chat or job running; the suite is the only load):
  - Run 1 start: 2026-12-21 00:21:29 UTC, CPU 48%, 4,137 MB free / 11,986 MB.
    Suite list started 00:22:01 UTC (`slice.log`), summary 00:53:55 UTC
    (about 31 min 54 s of list time).
  - Run 2 start: 2026-12-21 01:20:09 UTC, CPU 73%, 3,380 MB free / 11,986 MB.
    Samples during the run: CPU 41% (about 01:27 UTC), 21% (about 01:47 UTC).
    Suite list started 01:20:38 UTC (`slice.log`), summary 01:51:08 UTC
    (about 30 min 30 s of list time).

## 2. Run 1 on clean `4c6dbd6` (before the fixes)

Summary file, word for word (`godot/build/qa/500-full/suite-summary.txt`):

```
suite run 2026-12-21 00:53:55 UTC
commit=4c6dbd60e5cafd7b9937cbae00cfb13713f3c681
tree=clean
entries=98
pass-lines=4613
fail-lines=1
exit=1
verdict=SUITE FAILED: 2 script(s)
```

Console: 96 `ok` lines, 2 `FAIL` lines, `SUITE PASSED` not printed. The two
failing entries:

| Script | Exit | Checks / PASS | Failure |
|---|---|---|---|
| `third_person` | 1 | 46 checks, 44 PASS, 2 failures | `FAIL: the down-look is steep enough to need the raised limit (-0.760 rad)`; `FAIL: the ledge carries a zap target within reach` |
| `island_hours` | 1 | 290 PASS lines, 1 failure | `FAIL: All 459 authored stage meshes remain after batching (got 457)` |

`guard_fixture` was the expected loud crash (`exit=1 failures=2`, 2 PASS
lines). Everything else was `ok`: `collision` 0 failures (Grove 29, Falls 28,
Peaks 28, Words 27, Cove 28 solid bodies), `reachability` 128/0 with
`taken=126/126`, `close_clean` 15/0, `adventure` 140 PASS, `quest` 78 PASS,
`quest_campaign` 214 PASS, `flicker` 63/0, `look_flicker` 15/0, `zone_flow`
7/0, `hub_clarity` 33/0, `first_guide` 89/0, `aim_491` 41/0, `hit_miss` 31/0,
`loading_splash` 23/0.

## 3. Causes and fixes (commit `9a493ad`)

Both causes are piece-498 world changes that the two scripts pinned in old
numbers. No game code changed in this piece; no check was deleted, skipped,
weakened or given a wider tolerance.

### `island_hours` — Cove stage mesh pin (`godot/tests/island_hours_smoke.gd`)

- **Cause:** 498 made `StageDressing.dress()` apply the roundness rule too
  (`roundness < 0.65`), so long hidden Cove plates stay authored instead of
  becoming round slabs. 497-base log replaced plates `18/18/1/1` → this tree
  `17/17/1/1`. Cove stage measurements, 497-base → now: batch sources **419 →
  419** (unchanged), total stage `MeshInstance3D` nodes **502 → 502**
  (unchanged, 459+43 and 457+45), batch draws **43 → 45**, unbatched authored
  mesh nodes **459 → 457**. The other Cove checks still pass: at most 60 draws
  (got 45), exactly 419 sources, no authored prop freed.
- **Fix:** re-baselined the one exact-equality pin from 459 to the measured 457
  with the before/after numbers in a comment (the same way 462 re-baselined it
  from 573 to 459). The check is still an exact count, not a ceiling.
- **Focused after:** `island_hours` exit 0, `Island hours smoke: 0 failure(s)`,
  `PASS: All 457 authored stage meshes remain after batching (got 457)`.

### `third_person` — steep down look and ledge target (`godot/tools/qa/qa_third_person.gd`)

- **Cause:** 498 moved the Falls hourglass from (5.8, ·, 23.5) to (7.0, 0.39,
  27.0) to clear `pad-shelf-south`. The probe's down half looked at it from the
  Falls ledge lip at (5.0, 24.4): now −0.760 rad (below the 0.95 rad steepness
  threshold) and the hourglass target is 3.68 m from that stand (was about
  2.0 m, so it fails the 3.5 m "within reach" check as well). Measured on this
  tree: the ledge's nearest top corner (5.225, 24.925) gives −0.842 rad and
  3.0 m; no walkable stand within 8 m of the moved hourglass gives ≤ −0.95 rad
  (`godot/build/qa/500-work/probe_b.log`, `probe_d.log`). The only other steep
  Falls pair on a built surface is `CrossingDeck` → Falls curio (−1.16 rad) and
  the deck is behind the closed MillSluice gate. Falls lesson stones cannot
  carry a steep close stand either: `_tick_carry` picks a loose stone up within
  0.95 m flat, and a stone 0.62 m over the ground cannot be looked at at
  ≤ −0.95 rad from outside 0.95 m. A whole-world scan (`probe_c.log`,
  `probe_f.log`, `probe_h.log`, `probe_i.log`) found the authored targets with
  a genuine steep down look from real ground are the low ground props (puffs,
  pots, loose stones).
- **Fix:** re-pinned `_steep_down_look()` to the Grove's authored `SqueakPuff1`
  (a `FunPass` puff; its zap target sits 0.40 m over the ground and has no
  proximity pickup) and the real ground 0.5 m beside it, on the island's own
  `Walkable_col`. The scenario travels to the Grove after the Falls ledge
  checks and awaits the zone build. Same four checks and the same 0.95 rad
  threshold: target exists, look reached the angle, `look_pitch < -0.95`,
  `current_target == target`. Measured in the probe and in run 2:
  `STEEP down look=-1.1424 hit=@StaticBody3D@4547 target=@StaticBody3D@4547
  stand=(26.63506, 0.160046, 13.20668) at=(26.13506, 0.515295, 13.20668)`
  (the authored puff is the ray's first hit, 1.24 m from her feet). The Falls
  ledge section (shelf, walk, face lip, grab, pull, rumble, ends on top, camera
  clear) is unchanged. The check that supplies the target for the aim-assist,
  blocked-camera and `E` checks is renamed from "the ledge carries a zap target
  within reach" to "the steep-down stand carries a zap target within reach";
  with the target now found, the 7 checks inside `if stone != null` run again
  (46 checks in run 1 → 53, the historical count). The up half (golden bud,
  1.2489 rad) is unchanged.
- **Focused after:** `third_person` exit 0, `QA qa_third_person: 53 check(s),
  0 failure(s), 29 s`; `AIM283 gap=0.00000`, assist bands 0.92 / 0.96 m,
  `BLOCKED distance=0.02 blocked=true held=true`.

Not changed and not needed: `_steep_up_look`, `_assist_band`, the blocked-camera
checks, the aim-gap threshold (0.50 rad), and every other probe.

## 4. Run 2 on clean `9a493ad` (final)

Summary file, word for word (`godot/build/qa/500-full-2/suite-summary.txt`):

```
suite run 2026-12-21 01:51:08 UTC
commit=9a493ad9ac61d8954ab76bf60c9d19692ee730ab
tree=clean
entries=98
pass-lines=4623
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Console: 98 `ok` lines, 0 `FAIL` lines, `SUITE PASSED`, process exit code 0,
including `ok   guard_fixture (expected loud crash: exit=1 failures=2)`.
`tree=clean` was checked by the runner from `git status --porcelain` at the end
of the list; HEAD was still `9a493ad` and `git status --short` was empty after
the run. All 98 logs are present in `godot/build/qa/500-full-2/`.

Required scripts in run 2:

| Script | Run 2 result |
|---|---|
| `collision` | 0 failures, 103 PASS lines; solid bodies Grove 29, Falls 28, Peaks 28, Words 27, Cove 28 (`>= 24`) |
| `reachability` | 128 checks, 0 failures, 217 s; `REACH327_SUMMARY taken=126/126 failures=0` |
| `adventure` | 0 failures, 140 PASS lines |
| `quest` | 0 failures, 78 PASS lines |
| `quest_campaign` | 0 failures, 214 PASS lines |
| `close_clean` | 15 checks, 0 failures, 12 s; `meadow_same=true`, no engine `ERROR` line |
| `third_person` | 53 checks, 0 failures, 29 s; steep down look −1.1424 rad, first hit the authored puff |
| `island_hours` | 0 failures, 290 PASS lines; Cove stage 457 authored meshes, 419 sources, 45 draws |
| `flicker` | 63 checks, 0 failures, 46 s |
| `look_flicker` | 15 checks, 0 failures, 52 s |
| `zone_flow` | 7 checks, 0 failures |
| `hub_clarity` | 33 checks, 0 failures |
| `first_guide` | 89 checks, 0 failures, 29 s |
| `aim_491` | 41 checks, 0 failures, 11 s |
| `hit_miss` | 31 checks, 0 failures |
| `loading_splash` | 23 checks, 0 failures, 10 s |
| `guard_fixture` | expected loud crash: exit 1, 2 failures, `FAIL: the probe reached its own end` present (counts as `ok`) |

Per-script table for all 98 entries (run 2; PASS/FAIL line counts are `^PASS` /
`^FAIL` lines in each log; "—" means the script prints no `N failure(s)` line
and is judged by exit code and summary):

| # | Script | PASS lines | FAIL lines | Failures | Summary line |
|---|---|---|---|---|---|
| 1 | `slice` | 20 | 0 | 0 | Slice smoke: 0 failure(s) |
| 2 | `movement` | 17 | 0 | 0 | Movement smoke: 0 failure(s) |
| 3 | `movement_feel` | 16 | 0 | 0 | Movement feel smoke: 0 failure(s) |
| 4 | `game_feel` | 43 | 0 | 0 | Game feel smoke: 0 failure(s) |
| 5 | `first_sixty` | 23 | 0 | 0 | First sixty density smoke: 0 failure(s) |
| 6 | `collision` | 103 | 0 | 0 | Collision smoke: 0 failure(s) |
| 7 | `bridge_cross` | 8 | 0 | 0 | QA qa_bridge_cross: 8 check(s), 0 failure(s), 14 s |
| 8 | `lantern_travel` | 12 | 0 | 0 | QA qa_192_lantern: 12 check(s), 0 failure(s), 9 s |
| 9 | `path_lanterns` | 7 | 0 | 0 | QA qa_path_lanterns: 7 check(s), 0 failure(s), 13 s |
| 10 | `meadow_route` | 39 | 0 | 0 | QA qa_meadow_route: 39 check(s), 0 failure(s), 49 s |
| 11 | `ground_sites` | 50 | 0 | 0 | QA qa_ground_sites: 50 check(s), 0 failure(s), 10 s |
| 12 | `rim_wall` | 22 | 0 | 0 | QA qa_rim_wall: 22 check(s), 0 failure(s), 53 s |
| 13 | `crown_density` | 8 | 0 | 0 | QA qa_crown_density: 8 check(s), 0 failure(s), 5 s |
| 14 | `pad_arc` | 30 | 0 | 0 | QA qa_pad_arc: 30 check(s), 0 failure(s), 7 s |
| 15 | `touch_arc` | 16 | 0 | 0 | QA qa_touch_arc: 16 check(s), 0 failure(s), 4 s |
| 16 | `village_stalls` | 18 | 0 | 0 | QA qa_village_stalls: 18 check(s), 0 failure(s), 23 s |
| 17 | `ledge_grip` | 16 | 0 | 0 | QA qa_ledge_beat: 16 check(s), 0 failure(s), 16 s |
| 18 | `bounce_pad` | 46 | 0 | 0 | QA qa_bounce_pad: 46 check(s), 0 failure(s), 18 s |
| 19 | `pad_bed` | 6 | 0 | 0 | QA qa_169_pad_bed: 6 check(s), 0 failure(s), 23 s |
| 20 | `north_walk` | 16 | 0 | 0 | QA qa_north_walk: 16 check(s), 0 failure(s), 13 s |
| 21 | `wind_lift` | 25 | 0 | 0 | QA qa_wind_lift: 25 check(s), 0 failure(s), 14 s |
| 22 | `glide` | 53 | 0 | 0 | QA qa_237_glide: 53 check(s), 0 failure(s), 22 s |
| 23 | `wind_puff` | 24 | 0 | 0 |  |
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
| 42 | `audio_mix` | 12 | 0 | 0 |  |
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
| 77 | `hint_prompt` | 19 | 0 | 0 | QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 4 s |
| 78 | `speech_gaps` | 12 | 0 | 0 | QA qa_434_speech_gaps: 12 check(s), 0 failure(s), 19 s |
| 79 | `animations` | 41 | 0 | 0 | QA qa_435_animations: 41 check(s), 0 failure(s), 26 s |
| 80 | `look_cuts` | 37 | 0 | 0 | QA qa_441_look_cuts: 37 check(s), 0 failure(s), 12 s |
| 81 | `words_lines` | 49 | 0 | 0 | QA qa_443_words_landmarks: 49 check(s), 0 failure(s), 6 s |
| 82 | `look_cuts_2` | 24 | 0 | 0 | QA qa_444_look_cuts_2: 24 check(s), 0 failure(s), 14 s |
| 83 | `look_cuts_3` | 28 | 0 | 0 | QA qa_445_look_cuts_3: 28 check(s), 0 failure(s), 10 s |
| 84 | `child_model` | 33 | 0 | 0 | QA qa_448_child_model: 33 check(s), 0 failure(s), 3 s |
| 85 | `hero_tools` | 91 | 0 | 0 | QA qa_450_hero_tools: 91 check(s), 0 failure(s), 3 s |
| 86 | `mossy_puff` | 46 | 0 | 0 | QA qa_453_mossy_puff: 46 check(s), 0 failure(s), 3 s |
| 87 | `zone_puffs` | 487 | 0 | 0 | QA qa_454_zone_puffs: 487 check(s), 0 failure(s), 25 s |
| 88 | `aim_491` | 41 | 0 | 0 | QA qa_491_3p_aim: 41 check(s), 0 failure(s), 11 s |
| 89 | `hub_clarity` | 0 | 0 | 0 | Hub clarity guard: 33 check(s), 0 failure(s) |
| 90 | `first_guide` | 89 | 0 | 0 | QA qa_495_first_guide: 89 check(s), 0 failure(s), 29 s |
| 91 | `zone_flow` | 0 | 0 | 0 | Zone flow guard: 7 check(s), 0 failure(s) |
| 92 | `look_flicker` | 15 | 0 | 0 | QA qa_489_look_flicker: 15 check(s), 0 failure(s), 52 s |
| 93 | `loading_splash` | 23 | 0 | 0 | QA qa_494_loading_splash: 23 check(s), 0 failure(s), 10 s |
| 94 | `flicker` | 63 | 0 | 0 | QA qa_458_flicker: 63 check(s), 0 failure(s), 46 s |
| 95 | `guard_fixture` | 2 | 0 | 2 | QA qa_360_fixture_unguarded: 4 check(s), 2 failure(s), 3 s (expected loud crash) |
| 96 | `adventure` | 140 | 0 | 0 | Adventure smoke: 0 failure(s) |
| 97 | `quest` | 78 | 0 | 0 | Quest smoke: 0 failure(s) |
| 98 | `quest_campaign` | 214 | 0 | 0 | Quest campaign smoke: 0 failure(s) |

Entries with 0 PASS lines (`collision_audit`, `warmup_targets`, `zone_lift`,
`character_beats`, `w09_setpieces`, `hit_miss`, `honey_personality`,
`mystery_trail`, `finale`, `hub_clarity`, `zone_flow`) report through their own
summary lines and exit 0; their logs are in `godot/build/qa/500-full-2/`.

## 5. Flakiness

Run 1 vs run 2, every entry's PASS-line count, FAIL-line count and failure
count compared from the saved logs (`500-run1-stats.txt` vs
`500-run2-stats.txt`). The only differences are the two fixed scripts:

| Script | Run 1 | Run 2 |
|---|---|---|
| `third_person` | 44 PASS lines, 2 failures (46 checks) | 53 PASS lines, 0 failures (53 checks) |
| `island_hours` | 289 PASS lines, 1 FAIL line, 1 failure | 290 PASS lines, 0 failures |

All other 96 entries have identical PASS/FAIL/failure counts in both runs.
**No script was flaky** (passing one run and failing another). Both run 1
failures were deterministic stale pins: focused reruns reproduced each failure
before the fix and passed after it, and run 2 repeated them green.

Accepted pre-existing items that are **not** part of the gate: the older probes
`qa_find_line` (28/3), `qa_second_run` (25/1), `qa_175_story` (20/1) and the
wheel caption/voice failures are not entries in `godot/tools/qa/run_suite.sh`
(98 entries), so they did not run in either suite run and are not in the counts
above. They are unchanged and were not fixed or re-run this piece.

## 6. What is not proven

- No Windows export, pack, seal or installer build ran this piece; the suite is
  green on the source tree only. The next gate step is the Windows export
  (`godot/tools/qa/windows/build.ps1 -Gate build/qa/500-full-2` or a fresh
  suite run on the same commit), not run here.
- No human, child, controller, touch or audio playtest; no hardware FPS claim.
  The 6 windowed entries ran on the AMD Radeon host at 1280x720; the other 92
  were headless with the Dummy audio driver.
- The re-pinned `third_person` down half now tests the Grove `SqueakPuff1`
  (−1.1424 rad, real ground 0.5 m beside it), not the Falls ledge looking down
  at the hourglass. The old ledge-to-hourglass scenario no longer exists after
  498 moved the hourglass (best ledge angle −0.842 rad; no walkable stand
  within 8 m gives ≤ −0.95 rad). A future piece that wants a ledge-down check
  at the Falls needs a new authored stand and target. The up half still tests
  the golden bud at 1.2489 rad.
- The suite only proves what those 98 scripts check on this commit; the
  accepted old probes and any device-facing quality remain open evidence gaps.

## 7. Gate verdict

**Green enough to gate a build: yes.** The quiet clean-tree suite passes all
98 entries on `9a493ad` with 0 FAIL lines, exit 0, `verdict=SUITE PASSED`,
`tree=clean`, every named guard green with its expected count, `collision`
solid counts 29/28/28/27/28, `reachability` 126/126, and `guard_fixture` still
failing loud on purpose. No check was weakened to get there.
