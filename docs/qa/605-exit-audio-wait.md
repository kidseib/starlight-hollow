# Piece 605 — stop the audio beds and wait one mix step before quitting (exit leak warning)

26 December 2026. Branch `godot-development`, start HEAD `5403878` (603 record,
tree clean and level with origin; `git status` empty, `HEAD` = `origin`).
Code and guard commit **`fdbc2e8`** ("605: stop the audio beds and wait one
audio mix step before quitting; add exit leak guard"); this record is the next
commit. No build, no stamp (`godot/VERSION` stays `godot-alpha.11.75`), no
export, nothing on the Desktop changed. No threshold, bar or existing probe
check moved.

**Result:** the guard caught the exit leak on the old code (**7 of 12**
headless boots), the fix removed it (**0 of 12**), and the three boot paths
of 11.103's method print 0 B stderr.

## 1. Before: the guard on the old code (`5403878`)

`godot/tools/qa/qa_605_exit_audio_leak.gd` (new in 605, alias `exit_audio`)
boots the real Meadow headless in a separate process per run. The child closes
the way a window close does (`NOTIFICATION_WM_CLOSE_REQUEST` to the game, then a
2.5 s fallback quit). The parent captures the child's stderr through
`OS.execute(..., read_stderr=true)` and counts runs whose output contains
`ObjectDB instances were leaked at exit`.

First run at `5403878` (`docs/qa/605/guard/guard-old.log`, 12 runs, 115 s of
guard time):

- **7 of 12 runs leaked** (runs 1, 2, 3, 4, 5, 9, 12); 5 runs had 0 B.
- Each leaking run printed the two-line block:
  `WARNING: 6 ObjectDB instances were leaked at exit (run with `--verbose` for details).`
  and `   at: cleanup (core/object/object.cpp:2536)` — **133 bytes**
  (85 + 44 + 4, counted here; 604 measured the same 133 B). The old log prints
  `bytes=130` because that first guard version trimmed the 3-space indent of
  the `at:` line before counting; the text and the 7/12 count are unchanged.
- All 12 runs: exit 0, all three beds playing (`Q605_CHILD booted
  beds_playing=3`), 9,134–10,266 ms per run (2.0 s boot wait + the 2.5 s
  fallback wait + engine start).
- Guard verdict on the old code: `3 check(s), 1 failure(s)`, exit 1.

This matches 604: intermittent, about half of headless boots, six audio
objects, exit code and checks unaffected.

## 2. Fix

The mechanism is 604's: `stop()` only marks a playback for deletion; the
playback is removed on the next audio mix step, and the driver stops first at
shutdown. The fix stops the beds, lets about 0.25 s pass (one mix step), then
quits.

| File | Change |
|---|---|
| `godot/world/adventure/adventure_sound.gd` | New `closing` flag set by `stop()`. `tick()` returns at once when `closing`, and `set_eater()` does not play when `closing`. Needed because `tick()` re-plays `music`, `eater` and `ambient` whenever they are not playing, so a stop followed by a wait used to restart the beds (604's scratch probe saw this). |
| `godot/world/meadow.gd` | `_ready()` sets `get_tree().auto_accept_quit = false`. `NOTIFICATION_WM_CLOSE_REQUEST` still drops the island cache, then calls `_close_game_after_audio()`: stops `sound` and `voice`, waits 0.25 s (`create_timer(0.25, true, false, true)`, process-always so a paused game still closes), then `get_tree().quit()`. A `closing` guard makes a second close request a no-op. |
| `godot/ui/developer_console.gd` | The `quit` verb calls `_quit_after_audio()`: stops `game.voice` and `game.sound`, waits 0.25 s, then quits. |
| `godot/tools/qa/qa_base.gd` | `_shutdown()` wait raised from `OS.delay_msec(60)` to `OS.delay_msec(250)` between the two `process_frame` awaits after `sound.stop()`. |
| `godot/world/qa_170_build.gd` | New `_quit_after_audio(code)`: stops `game.voice` and `game.sound`, waits 0.25 s, then quits with `code`. All five `get_tree().quit(...)` calls in `_run()` go through it. |

**Wait choice:** a fixed 0.25 s wait, only on the way out (window close,
developer console `quit`, the 170 build proof, and the probe harness shutdown).
It is short enough that no player sees it: on a window close or the console
`quit` verb the process ends anyway, so the only effect is that the window
closes 0.25 s later. Probes pay 0.19 s more at exit (60 → 250 ms). The wait is
not gated on "a bed is playing" because `tick()` can start a bed on any frame,
and one plain timer costs less than a second check.

## 3. After: the guard on the fixed tree

Same guard, same 12 runs, fixed tree at `fdbc2e8`
(`docs/qa/605/guard/guard-new.log`, 93 s):

- **0 of 12 runs leaked**; 0 B on every run.
- All 12 runs: exit 0, `beds_playing=3`, 7,002–7,949 ms per run (median 7,859
  ms: the 2.0 s boot wait + the 0.25 s close wait; the old 2.5 s fallback is
  gone because the close handler now quits).
- Guard verdict: `3 check(s), 0 failure(s)`, exit 0.

## 4. Boots and probes on the fixed tree

Boots of 11.103's method, run on the working tree with the toolchain 4.7.2
console binary (`docs/qa/605/boots/`):

| boot | args | exit | checks / failures | stderr | ERROR lines | wall |
|---|---|---|---|---|---|---|
| headless | `--headless --audio-driver Dummy --qa-no-focus-pause --qa-build-170` | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0` | **0 B** | 0 | 28 s |
| windowed D3D12 | `--windowed --rendering-driver d3d12 --resolution 1920x1050 --position 0,0 --audio-driver Dummy --qa-no-focus-pause --qa-build-170 --qa-out=…` | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 9 stills | **0 B** | 0 | 43 s |
| GL fallback | `--windowed --rendering-driver opengl3 --audio-driver Dummy --qa-no-focus-pause --qa-start294 --qa-tag=gl` | 0 | `START294 … frames=603 first_frame_ms=30700 enter_ms=30792 control_ms=36188 veil_ms=1580` | **0 B** | 0 | 43 s |

The GL fallback completed on its **first** attempt this time (604's 249-byte
`4 ObjectDB instances` / `2 resources` retry warning did not appear); it is
still not in scope.

Probes run alone on the fixed tree (`docs/qa/605/probes/`):

| probe | checks / failures | exit | stderr / warnings | time |
|---|---|---|---|---|
| `qa_234_close_clean` (suite `close_clean`), 3 runs | 15 / 0 each | 0 | stderr **0 B** each | 13 s probe each |
| `qa_571_l1_words_pills` (windowed, `qa.ps1 -Scenario`) | 15 / 0 | 0 | 0 WARNING/ERROR lines | 24 s probe |
| `qa_316_reach` (headless, not a suite entry) | 42 PASS, 0 failure(s) | 0 | stderr **0 B** | 1 s |

`close_clean` was 15 / 0, 13 s in the 11.103 gate (`docs/qa/601/gate/
close_clean.log`) and is 15 / 0, 13 s now. `qa_571_l1_words_pills` was 15 / 0 in
603 and is 15 / 0 now. `qa_169_pad_bed` (6 / 0) and `qa_495_first_guide`
(89 / 0) are suite entries; their counts are in section 5.

## 5. Suite, clean tree

`qa.ps1 -Out build/qa/605-suite` (summary 2026-12-26 01:59:56 UTC, kept at
`docs/qa/605/suite/suite-summary.txt`):

```
suite run 2026-12-26 01:59:56 UTC
commit=fdbc2e80132bdc214dda62b645b28bcf8d65d313
tree=clean
entries=122
pass-lines=5025
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**122 entries (121 + the new `exit_audio` guard) / 5,025 pass lines / 0 fail
lines / exit 0 — SUITE PASSED.** Recounted from the 122 per-test logs kept in
`docs/qa/605/suite/` (plus `console.log`): 122 `*.log` files, **5,025 `^PASS`
lines**, **0 `^FAIL` lines**, 122 `ok` console lines, 0 `FAIL` console lines.
5,025 = 603's 5,022 + 3 (the new guard's 3 PASS lines).

Named entries from the same run's logs:
`exit_audio` (`qa_605_exit_audio_leak`) 3 / 0, 12 runs, 0 leaks, 95 s;
`close_clean` 15 / 0 (13 s); `pad_bed` 6 / 0 (24 s); `first_guide` 89 / 0
(31 s).

## 6. Exit time cost

- Game quit paths (window close, developer console `quit`, 170 build proof):
  **+0.25 s** at exit. The player never sees it because the game ends there;
  the window just closes 0.25 s later.
- Probe harness (`qa_base.gd`): **+0.19 s** at exit (60 ms → 250 ms). Measured
  rounded probe time for `close_clean` is 13 s before (601 gate) and 13 s after
  (3 runs here). No path is slower than about 0.3 s at exit.
- The guard's child runs faster in total (median 7,859 ms vs 9,605 ms) only
  because the old-code child waited out its 2.5 s fallback quit; that is not a
  gain from the wait.

## 7. Not proven / debt

- **No build, no stamp, no sealed EXE.** The boot and probe numbers are on the
  working tree at `fdbc2e8`, not on a new stamped EXE. 11.103's sealed EXE
  still leaks.
- **No real window close by a person.** The new close path was exercised by
  sending `NOTIFICATION_WM_CLOSE_REQUEST` to the game headless (the guard
  child). A real click on the window's close button, with a real audio device,
  was not tested; a save read-back after a real close was not repeated. The
  save write path is unchanged (progress writes during play; 604 proved leaking
  and non-leaking runs wrote identical saves).
- **Dummy audio driver only.** No sound was heard; all runs use
  `--audio-driver Dummy`. Whether a real device changes the mix-step timing
  was not measured.
- **The GL fallback 249-byte warning** (`4 ObjectDB instances` + `2 resources`)
  seen in earlier builds was not in scope and did not appear in this run's GL
  fallback boot.
- **Other processes' quits.** Only the four named places were changed
  (`qa_base.gd`, `qa_170_build.gd`, the meadow close path, the developer
  console `quit` verb). Other standalone probes and tests that quit the tree
  directly (e.g. `qa_294_start.gd`, `qa_first_five.gd`, the smoke tests) were
  not changed; several already stop the sound or do not play beds. A leak from
  one of those paths would still print the warning; the full suite does not
  fail on WARNING lines (only `close_clean` checks `ERROR` lines).
- **Windowed leak rate.** 604 saw 0 of 12 windowed leaks on 11.103 and 11.102;
  the guard is headless only. No windowed repeat of the 133 B check was made
  here beyond the one windowed boot, which printed 0 B.

## 8. State

- Code, guard, guard `.uid` and suite entry: commit `fdbc2e8`. This record is
  the next commit. Both pushed.
- Evidence kept: `docs/qa/605/guard/`, `docs/qa/605/boots/`,
  `docs/qa/605/probes/`, `docs/qa/605/suite/`.
- Scratch under `godot/build/qa/605-*` is ignored build output; removed after
  the run (the kept copies are in `docs/qa/605/`).
- `godot/VERSION` stays `godot-alpha.11.75`. No Desktop file touched.
