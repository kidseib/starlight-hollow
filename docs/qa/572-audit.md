# Piece 572 — independent pre-build audit of 571 (GO for `godot-alpha.11.96`)

24 December 2026. Branch `godot-development`, audit HEAD **`4611192`** ("571:
record, logs and stills; 568/570 guard modes corrected (L2)") on top of the code
commit **`1167cdd`**; base before 571 was **`691cd6b`** (the 11.95 build record).
Work was read-only: no game code, guard, scene or document other than this
record and its logs was changed. `godot/VERSION` stays `godot-alpha.11.75`; no
export, no build stamp, Desktop untouched.

**VERDICT: GO for building `godot-alpha.11.96`.** All six L1–L6 claims hold on
the code and on my own re-runs. No blocking or medium defect found. New low
observations A1–A6 below; one is a flaky green in the new `qa_571_l6_bell_field`
guard (not in the suite; the L6 behaviour itself is proven by a hard on-disk
check, §4).

## 1. What was run, and what it gave

| check | command / place | result |
|---|---|---|
| tree | `git rev-parse HEAD`, `git status --short` | HEAD `46111927b07a…`, origin same, tree clean before and after; `godot/VERSION` = `godot-alpha.11.75` |
| diff scope | `git diff --numstat 691cd6b..1167cdd` | game code: `explorer.gd 39/26`, `island_quest.gd 45/24`, `meadow.gd 112/34`, `wishing_lights.gd 10/1`; guards `qa_556_d32_back_turn.gd 5/2`, `qa_568_o3_berry_line.gd 33/6`, 8 new `qa_571_*` + `.uid`; nothing else. `4611192` is docs/qa/571 + `docs/qa/568-prompts.md` + `docs/qa/570-build-11.95.md` only |
| suite | `powershell.exe -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/572-suite` on `4611192`, quiet machine, 24 Dec 2026 11:58–12:31 UTC | **entries=98, pass-lines=4624, fail-lines=0, exit=0, verdict=SUITE PASSED, commit=4611192…, tree=clean** (`docs/qa/572/logs/suite-summary.txt`, `suite-run.log`): 98 `ok` lines, 0 `FAIL`; `finds` 83/0 101 s and `third_person` 53/0 28 s (no race, no re-run) |
| 8 new guards, green | direct `--path godot --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --script res://tools/qa/<g>.gd -- <out>` on `4611192` | 7 of 8 green; `qa_571_l6_bell_field` **flaky** (10/1, then 10/0, 10/0, 10/1 over 4 runs on green) — §4, A1 |
| 8 new guards, red | same guards copied into a temporary worktree at `691cd6b` (`.worktrees/572-red`, removed) | words 15/2, grove 11/1, cove 11/1, meadow 17/2, l3 15/5, l4 9/3, l5 10/2, l6 10/2 (all exit 1) — **every red count matches the 571 record exactly** |
| 18 other guards re-run | same windowed invocation on `4611192` | all 0 failures: o8 12, o9 9, o3 9, o4 9, o5 13, d32 41, d30 front 28, d30 falls berry 23, d31 17, d34 16, d35 20, d36 18, prompt_order 24, grove_clarity 67, d29 19, press_tolerance 32, clarity 81, voice_channel 8 |
| o3 headless | `--headless --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/qa_568_o3_berry_line.gd` | 9/0, exit 0 (windowed 9/0 too) |
| L6 hard check | own probe `godot/build/qa/572/hard_check.gd` (ignored), windowed D3D12 1280x720, 13 checks / 0 failures (`logs/hard-check-win.log`), kept saves then checked from the shell (`logs/disk-check.txt`) | PASS — §4 |

All logs are under `docs/qa/572/logs/`: `green/`, `red/`, `reg/`,
`hard-check-win.log`, `disk-check.txt`, `suite-run.log`.

## 2. Item 2 — no aim, reach or line-of-sight rule loosened

`git diff 691cd6b..1167cdd -- godot/player/explorer.gd` moves the body of
`_named_target_ok` unchanged into `named_click_block` (`explorer.gd:1638-1665`):
same order and same numbers — null/invalid/not-in-tree/layer 0, horizontal range
`>= range_m`, child-facing dot `< NAMED_CHILD_FACING_COS` (0.5), camera dot
`< NAMED_PROMPT_COS` (0.866), `_named_line_of_sight(target)`. `named_click_lands`
(`1628`) is `block.is_empty()`; `_named_target_ok` (`1705`) is the same call.
The constants, `_named_line_of_sight` and every reach (5.0 Stage/Arch/chest,
4.6 page/letter, 4.2 berry, 3.6 plant/seed) are unchanged; no perf number,
scene, content or test threshold moved. The two changed guards change no
threshold: `qa_556_d32_back_turn` only expects the turn wording for two
back-turned pills (press/named-target checks unchanged), `qa_568_o3_berry_line`
only replaces its wait loop with a `NarrationLog` read (same two assertions,
headless and windowed 9/0).

## 3. Item 1 + item 3 — L1 pills agree with the click test

- One test: `IslandQuest._click_pill` (`island_quest.gd:236-243`) calls
  `explorer.named_click_block`; on `""` it sets `prompt_target/anchor/range` and
  returns `Click  <action>`; otherwise it returns `turn_pill(block, what,
  action)` (`252-259`) and leaves `prompt_target` null. Used by Story Stage
  (`177`), Sun Arch (`195`), chest (`213`), story page (`274`), Leafwhisk letter
  free with the whisk out (`310`).
- Meadow `_update_prompt` does the same for plant (`3514-3523`), Starberry
  (`3530-3540`) and Grove seed (`3546-3562`). It sets `named` before the test,
  but `_name_prompt` hands it to `explorer.name_prompt_target`
  (`explorer.gd:1673-1680`), which runs the same `_named_target_ok` and clears
  `prompt_target` to null on any block; the guards print `pt=false` on all four
  back-turned pills, and the held presses do nothing.
- Whisk-out pills keep priority and their old wording `Q  Stow the Leafwhisk
  •  then Click: …` (`island_quest.gd:176,190,272,308`; `meadow.gd:3513,3531,3554`):
  the first step is stow, then the stowed test decides Click or turn.
- Wording: `Turn to` (back or camera away), `Move closer to` (far), `Find a
  clear view of` (blocked). The Sun Arch back-turned string is exactly
  `↻  Turn to the Sun Arch  •  then Click: place the letter S` — seen live in
  `logs/reg/qa_568_o8_arch_pill.log:114` and in the L4 table check
  `logs/green/qa_571_l4_block_wording.log:84`. `far` is not reachable as a live
  pill today (each pill shows only inside its own reach; L4 guard prints
  `L4 far pill=''` at 6.0 m); proven at the block and wording functions only.
- Red and green values match 571: `logs/green/` and `logs/red/` show the same
  pill strings, `named=false pt=false` on back-turned, and one press lands when
  facing (page taken, Stage placed, S freed, chest placed, seed planted, berry
  taken). The updated d32 guard passes 41/0.
- **Edge A2 (low):** `_click_pill` and the three meadow branches treat
  `block == "gone"` as Click (`island_quest.gd:240`; `meadow.gd:3520,3537,3559`):
  a missing/invalid/layer-0 target would show Click and a null target, so the
  click would fail. Not reachable in the states checked (complete quests return
  `""` before the branch; taken items are hidden and layer 0), and no guard
  covers it.

## 4. Item 4 — L6 never on disk, clearing does not change the hint

- Source: the field is a runtime var on `AdventureSave` (`adventure_save.gd:8`).
  `write()` (`216-239`) serialises a fixed key list that does not contain it.
  `wishing_lights.build` (`44-50`) clears an expired end before computing the
  remaining hold; `tick` (`380-383`) clears it once `Time.get_ticks_msec() >=
  end`. `hour_hint_hold()` (`363-370`) reads only `bell_hint_hold` and the bell
  count, never the field, so clearing cannot change the hint hold.
- Hard check, windowed (`logs/hard-check-win.log`, 13/0): boot fixture in
  Hollow, ring the three bells: field set 2161 ms ahead, `hold=2.183`,
  `hour_hint_hold=2.183`; ticks: field cleared 35 ms after its wall-clock end,
  `hour_hint_hold` never rose and never went negative (`jump=0.0000`), hold
  ended at 2198 ms; expired rebuild: field 0, hold 0; live rebuild (+2500 ms):
  field kept, hold restored 1.199; then with the field live on the save object
  three `progress.write()` calls wrote both slots (rev 966/967) and scanned
  2 files / 0 hits; after expiry more writes (rev 968/969) / 0 hits.
- On disk, checked from the shell after the process exited
  (`logs/disk-check.txt`): `qa-1798116674-9780-0.json` and `-1.json`, 2659
  bytes each, `bell_hint`/`until_msec` matches 0 in both, keys are the fixed
  `write()` list. No autosave or quit-save writer exists: every save goes
  through `AdventureSave.write()` (grep `\.write\(\)`: 115 sites, all that
  function; `NOTIFICATION_WM_CLOSE_REQUEST` only drops the zone cache,
  `meadow.gd:555`).
- **A1 (low):** the green run of `qa_571_l6_bell_field` is flaky. On `4611192`
  it gave 10/1 ("L6 expiry: the instance hold has run out too (0.00)"), then
  10/0, 10/0, 10/1 across 4 runs (`logs/green/` and
  `qa_571_l6_bell_field_retry_fail.log`). The guard breaks on the frame the
  wall-clock field is cleared, but `bell_hint_hold` decrements in game delta;
  the residual is under 0.005 s (prints 0.00) and the strict `<= 0.0` fails.
  Red 10/2 reproduces. The guard is standalone (not in `run_suite.sh`); the
  suite is not affected. Fix: wait one more frame or allow one frame's delta.
- **A6 (low):** the field uses wall clock while `bell_hint_hold` uses delta, so
  under lagging frames the field can clear a frame before `bell_hint_hold`
  reaches 0. Hint timing is unchanged (`hour_hint_hold` reads the hold; a
  rebuild after wall end restored 0 before 571 too). Recorded for the timebase
  split, not a 571 behaviour change.

## 5. Item 5 — L3 resume and captions

- `meadow.gd`: `_capture_cut` (`1483-1503`) keeps a playing clip, a paused clip
  (`voice.playing or voice.stream_paused`, with `get_playback_position`), or a
  Honey chirp caption whose hold is running; called before a chirp (`1374`) and
  before a clip (`1399`) takes the channel. `_finish_recording` (`1505-1537`)
  replays the kept line whole or resumes it at the saved position through
  `_resume_recording` (`1539-1555`, `voice.play(pos)`, caption and narration log
  source `resumed`) before parked/queued lines. `_cancel_narration` (`1467-1481`)
  drops the kept line and chirp hold.
- Reruns: green L3 15/0 (`logs/green/qa_571_l3_cut_speech.log`): paused at
  0.74 s, resumed `pos=0.75`, clip `story-peaks-arrive`, caption
  `Pattern Peaks remembers…`, event reason the caption; chirp replay
  `id='chirp' source='captioned'`. Red 15/5: no resume, caption wrong/position
  0.00, chirp lost. `qa_568_o3_berry_line` 9/0 windowed and headless;
  `qa_560_d36_berry_caption` 18/0; `qa_voice_channel` 8/0; the 98-entry suite
  passes.
- **A3 (low):** a non-forced chirp that replaces a chirp still on screen now
  replays the older chirp after the newer one: `hard-check-win.log` sequence
  `first → second → first` (direct `_speak(null, …)` calls, not a live Honey
  path). Consistent with "a cut caption is not lost" but not stated in 571 and
  not guarded.
- Not proven: real pause menu (guard sets `voice.stream_paused` and clears it),
  sound by ear.

## 6. Item 6 — suite and records

The suite claim is true on this tree: **98 entries / 4,624 pass lines / 0 fail
lines / exit 0, SUITE PASSED, tree clean**, commit `4611192` (identical game
code to `1167cdd`). No race this run (`finds` 83/0, `third_person` 53/0).

- **A4 (low, record text only):** `docs/qa/571-low-items.md` says the suite's
  own entries for `qa_529_prompts`, `qa_434_speech_gaps` and `qa_321_speech`
  were green (§4) and that `qa_556_d32_back_turn` and `qa_568_o3_berry_line`
  are in the suite (§5). `run_suite.sh` contains none of `qa_571_*`, `qa_568_*`,
  `qa_556_d32`, `qa_529`, `qa_321`; only `qa_434_speech_gaps` is a suite entry
  (`speech_gaps` 12/0 in my run). The suite totals are unchanged and true; the
  guards are standalone. Likewise `docs/qa/568-prompts.md` §4 still says the
  570 probes re-ran the same guards headless; 570's probe table shows
  `qa_540_prompt_order` windowed and omits `qa_523_grove_clarity`.

## 7. Item 6 / L2 — mode wording; L5; L4

- **L2:** 570's probe table marks the 568 o8/o9/o3/o4/o5 probes windowed, and
  571 corrected that; `qa_568_o3_berry_line` passes **9/0 windowed and 9/0
  headless** with the same assertions (diff of the guard: wait loop only). 568
  §4's remaining "headless" sentence is A4.
- **L5:** `meadow.gd:3549-3552` sets `named/anchor/range` before the whisk
  check; green 10/0 (`named_seed=true pt_seed=true` with the Leafwhisk out,
  pill still `Q  Stow the Leafwhisk  •  then Click: take the Star Seed`); red
  10/2. **A5 (low, theoretical):** with the whisk out the seed's named target
  now participates in explorer's aim redirect (`explorer.gd:1142-1150`); another
  target under the reticle within 3.6 m in front would be replaced by the seed,
  which has no `whisk` meta (no zap). No such target was found near the glade
  seed; not tested with one.
- **L4:** wording table green 15/0 (red 9/3 because the old code lacks
  `named_click_block`/`turn_pill`, so 6 checks were skipped — expected).
  Blocked via a real wall: pill `↻  Find a clear view of the Star Seed  •  then
  Click: plant the Star Seed`, press plants nothing; wall gone → Click pill;
  back turned → `↻  Turn to the Star Seed  •  then Click: plant the Star Seed`
  with the 568 Sun Arch text exact. Too-far pill not reachable live (as 571
  states).

## 8. New observations (lowest severity first)

1. **A4 (low, docs):** false suite-membership / probe-mode sentences in
   `docs/qa/571-low-items.md` §4 and §5 and `docs/qa/568-prompts.md` §4; suite
   totals unaffected.
2. **A1 (low, guard):** `qa_571_l6_bell_field` green is flaky (2 of 4 runs
   fail `bell_hint_hold <= 0.0` at the exact clear frame); standalone, not in
   the suite; game behaviour proven by the hard check. Fix the guard to allow
   one frame.
3. **A2 (low, edge):** `gone` target returns a Click pill with a null target in
   `_click_pill` and the meadow plant/berry/seed branches; not reachable today,
   no guard.
4. **A3 (low, behaviour):** a non-forced chirp replacing a chirp replays the
   older chirp afterwards; new under L3, not in the 571 record or a guard.
5. **A5 (low, theoretical):** with the Leafwhisk out, the seed named target
   takes part in aim redirect; no whisk target found in its reach.
6. **A6 (low, note):** wall-clock clear vs delta hold timebase split; hint
   timing unchanged.

No blocking or medium defect. The 571 fix set is coherent with the existing
rules and the suite is green on the current tree.

## 9. What could not be checked here

- No sealed build: none of this is in `godot-alpha.11.95`; this audits the main
  tree at `4611192` only. Build `godot-alpha.11.96` from a stamped clone as
  usual (stamp commit not pushed, gate suite in the clone, export, seal,
  delivery, record).
- No hand walk on screen, no sound by ear (Dummy audio driver; captions and
  narration-log events only), no gamepad, touch, second resolution or child.
- The real pause menu was not opened (L3 pauses the stream directly, as the
  guard does); the paused clip is resumed in the test after clearing
  `stream_paused`, which is what closing the pause menu does.
- `far` wording is a table entry only; `gone` target, chirp-over-chirp in live
  Honey play and the A5 redirect were not exercised in play.
- Windows hardware FPS was not measured; this audit ran guards windowed at
  1280x720 on the audit machine and reports no frame-rate claim.
