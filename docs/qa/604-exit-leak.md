# Piece 604 — the exit-time "6 ObjectDB instances were leaked" warning (11.103)

25 December 2026. Branch `godot-development`, start HEAD `2d9ff33` (602
record, tree clean and level with origin; another chat's uncommitted
`godot/tools/qa/qa_388_grove_speech.gd` edit was left alone). **Diagnosis
only:** no game code, scene, probe, bar, stamp or Desktop file changed. Scratch
builds, probes and logs lived in `C:/Users/error/freebuff/build/qa/604` and were
deleted after. Desktop was read only: the 11.103 folder was copied to scratch
and its EXE hash re-checked (`2a5d39eb…f2e35e`, equal to the record); 11.102
came from `StarlightHollow-ally-11.102.zip` on the Desktop (extracted cleanly,
EXE `3b675a09…da42fa91`).

## Summary

- **Real and intermittent.** The same 133-byte line fires on headless and
  windowed boots, on **both** 11.103 and 11.102. Nothing in the 11.102 → 11.103
  diff caused it.
- **The six objects are audio:** three `AudioStreamWAV` loops and their three
  `AudioStreamPlaybackWAV` playbacks — the three beds still playing when the
  game quits: `sound.eater`, `sound.music`, `sound.ambient`.
- **Nothing is lost at exit.** The warning prints after the main loop has ended;
  all saves and checks of the run are already written; leaking and non-leaking
  runs wrote byte-identical saves and exited 0.
- **Cause is in the engine (4.7.2 shutdown race), not the game code.** Same
  warning class has been in the records since at least 11.96.

## 1. Reproduction

Exact warning, 133 bytes (CRLF, 2 lines), on stderr:

```
WARNING: 6 ObjectDB instances were leaked at exit (run with `--verbose` for details).
   at: cleanup (core/object/object.cpp:2536)
```

Every leaking boot: **exit 0, 0 ERROR lines**, all boot checks PASS (`37/0`
headless, `38/0` windowed, nine stills on windowed).

Setup: scratch copy of the EXE, fresh `--data-root` per run, `--audio-driver
Dummy --qa-no-focus-pause --qa-build-170`. Windowed adds `--windowed
--rendering-driver d3d12 --resolution 1920x1050 --position 0,0 --qa-out=<fresh>`.
`--verbose` was added to name the objects.

| build | mode | runs | warning | stderr on leaking runs |
|---|---|---|---|---|
| 11.103 | headless, `--verbose` | 10 | **6** | 133 B |
| 11.102 | headless, `--verbose` | 10 | **2** | 133 B |
| 11.103 | windowed, `--verbose` | 6 | 0 | — (each run 354 B: two unrelated `WARNING: Image format RGB8 not supported by hardware` lines from still capture) |
| 11.102 | windowed, `--verbose` | 6 | 0 | — (same 354 B) |
| 11.103 | windowed, plain | 6 | 0 | — (0 B every run) |
| 11.102 | windowed, plain | 6 | 0 | — (0 B every run) |
| 11.103 sealed EXE + toolchain binary `--main-pack` + scratch probe (headless Dummy, `--verbose`) | probe | 4 | **2** | 133 B |

Headless results run by run (1 = warning, 0 = 0 B stderr):

- 11.103: `1 1 1 0 1 0 1 1 0 0` (6 of 10)
- 11.102: `0 1 0 0 0 0 0 1 0 0` (2 of 10)

So the leak is **not** a 11.103 regression: the 11.102 ally build leaks the
same six objects in the same way. 11.102's two recorded boots in 595 happened
to miss it; 11.103's two recorded boots in 601 happened to hit it. Windowed was rare in
this set (0 of 12 on 11.103, 0 of 12 on 11.102), but 601's one windowed boot
did print it, so it can fire there too. Probe runs hit it at about the same rate as headless
boots: 601 had 3 of 10 headless probes (133 B), 602's repeat had 1 of 3 on
`qa_556_d33_small_solid`.

## 2. Which six objects

`--verbose` on a leaking run lists:

```
Leaked instance: AudioStreamWAV:<id> - Reference count: 1          (x3)
Leaked instance: AudioStreamPlaybackWAV:<id> - Reference count: 1  (x3)
Orphan StringName: Master (static: 0, total: 6)
```

The scratch probe (`probe604.gd`, run under the toolchain 4.7.2 console binary
with `--main-pack <11.103 EXE>`) loaded the shipped main scene, waited 1.2 s,
and printed the stream instance id of every `AudioStreamPlayer` under
`AdventureSound`. In the verbose run that leaked, the three printed ids
(unsigned) equalled the three leaked `AudioStreamWAV` ids **exactly**:
`9223372319852860775`, `9223372321346033043`, `9223372321396364694`.

The three players are the three beds that are always playing:

| player | idx | volume at probe | stream length | what it is |
|---|---|---|---|---|
| `@AudioStreamPlayer@945` | 0 | -26.00 dB | 7.00 s | `sound.eater` — the dark-lantern hum (`EATER_DARK_DB`, 7 s loop) |
| `@AudioStreamPlayer@946` | 1 | -1.30 dB | 19.20 s | `sound.music` — the zone theme (`THEME_LENGTH` 19.2 s) |
| `@AudioStreamPlayer@947` | 2 | -6.41 dB | 7.00 s | `sound.ambient` — the 7 s zone ambience loop |

The other three (`effects`, `steps`, `trail_chimes`) were `playing=false` with
no stream. The three playbacks are one per playing voice; each holds its
stream, so 3 streams + 3 playbacks = 6. (`Orphan StringName: Master` confirms
the audio bus.)

In `godot/world/adventure/adventure_sound.gd`: `eater.play()` runs in `_ready()`,
`music.play()` and `ambient.play()` in `_set_theme()`, and `tick()` re-plays
any of them that is not playing. The boot script
`godot/world/qa_170_build.gd::_run()` ends with `get_tree().quit()` and never
stops or frees them. The game itself has no `sound.stop()` on its close path:
`meadow.gd::_exit_tree()` and `NOTIFICATION_WM_CLOSE_REQUEST` only drop the
island cache. The probes' `qa_base.gd::_shutdown()` does call `sound.stop()` and
`voice.stop()`, but waits only two process frames.

## 3. What changed between 11.102 and 11.103, and the real cause

The game-code diff `bb1fcda..1f1455a` is 4 files: `meadow.gd` (warmup label
guard), `explorer.gd` (`input_device` tracking), `hud.gd` (closing-card labels,
per-device Codex rows, "Camera:" row, "Guide" pill), `adventure_save.gd`
(`known_discovery_ids()`, `discovery_total()`, `lantern_total()`), plus
`qa_feel.gd` and two new probes. **None of them touches audio, players, or the
quit path.** And the 11.102 build leaks the same six objects (2 of 10
headless). **Candidate: none in the diff; 11.103 did not introduce it.**

The mechanism is engine shutdown:

- `AudioStreamPlayer.stop()` (and freeing a playing player) only sets the
  playback's state to `FADE_OUT_TO_DELETION` in `AudioServer::playback_list`;
  the playback is removed during a **mix step** and freed later on the main
  thread in `AudioServer::update()`.
- At shutdown the audio driver stops first, so no further mix step runs;
  whatever is still in the playback list keeps its `Ref<AudioStreamPlayback>`
  and the playback keeps its `Ref<AudioStream>`. `AudioServer::finish()` stops
  the drivers and deletes the buses but does not empty the playback list.
- With a real audio device one last mix often runs in time and hides it; timing
  decides whether the six objects are reported. That is why it is intermittent,
  and why `stop()` in the probes did not remove it.

This is tracked upstream: godotengine/godot issue #76745 ("instances leaked at
exit with AudioStreamPlayer"), PR #122742 "Audio: Fix stream playbacks leaking
at exit" (empties the playback list in `AudioServer::finish()`), and
Redot-Engine issue #1546 (same WAV playback pair, same "stop, wait about 0.25 s
before quitting" workaround). This build (`Godot Engine v4.7.2.stable`,
`ed1daf0bf`) still shows the leak.

## 4. Release impact: nothing is lost

- **Only audio noise on the console.** The verbose list is the 3 streams + 3
  playbacks; no save, stat or game node is in it.
- The line is printed by `ObjectDB::cleanup()` (`core/object/object.cpp:2536`)
  **after** the main loop has ended and the scene tree is freed. Saves are
  written during play by `progress.write()` on events
  (`meadow.gd` 407, 413, 1270, 1598, 1903, 2448, 2829, …); nothing is deferred
  to exit — `_exit_tree()` only drops the island cache.
- Measured: leaking run `103-hl-headless-1` and non-leaking run
  `103-hl-headless-4` both **exit 0**, both `37/0` checks, and their saves are
  byte-identical: slot 0 897 B
  `7488941ecbb94444f193ad297c92fe9c27654ac385cafed62df45d1737a48ffa`,
  slot 1 876 B
  `0a13af17c92691fe6d9053ee60ccf0d9b531b7bd9da261c0a6f95bc24834d9e7`.
  The same slot 0 hash was in the leaking 11.102 run, the non-leaking 11.102
  run and the windowed runs. All leaking runs read `exit=0`, `errors=0`.
- So it does not lose a save, a stat or progress, and it does not crash or
  hang. It only makes stderr non-zero (133 B), which any "stderr must be 0 B"
  check will report as a false alarm.

## 5. History in the records

The same 133-byte / 6-instance warning has come and gone across boots since at
least 11.96:

| build | record | where it appeared |
|---|---|---|
| 11.96 | `573-build-11.96.md` | headless boot 133 B; windowed 0 B; GL 0 B; `qa_556_d33_small_solid` 133 B |
| 11.97 | `577-build-11.97.md` | headless 133 B; windowed 0 B; GL retry 249 B (4 ObjectDB + 2 resources); `qa_555_d30_falls_berry` 133 B |
| 11.98 | `583-build-11.98.md` | headless 0 B; windowed 0 B; GL retry 249 B (4 + 2) |
| 11.99 | `586-build-11.99.md` | headless 0 B; windowed 133 B; 4 headless probes 133 B; GL retry 249 B |
| 11.100 | `590-build-11.100.md` | headless 133 B; windowed 133 B; `qa_556_d33_small_solid` 133 B |
| 11.101 | `592-build-11.101.md` | headless 133 B; windowed 0 B; two headless probes 133 B; GL retry 249 B |
| 11.102 | `595-build-11.102.md` | headless 0 B; windowed 0 B; GL retry 249 B; `qa_556_d33_small_solid` rerun 133 B |
| 11.103 | `601-build-11.103.md`, `602` | headless 133 B; windowed 133 B; 3 headless probes 133 B (601); `qa_556_d33_small_solid` run1 133 B (602) |

Earlier records already call it "known and undiagnosed". The 249-byte GL retry
stderr (`4 ObjectDB instances were leaked`, `2 resources still in use`) is a
related audio leak on the GL fallback path; it was not re-checked here.

## 6. Proposed small fix (described, not applied)

Let the audio thread finish one mix step after stopping the beds, before the
process exits. Upstream says `stop()` alone is not enough (removal happens on
the next mix step), so the wait is the part that matters; the upstream report
uses about 0.25 s.

1. `godot/tools/qa/qa_base.gd::_shutdown()`: it already stops `voice` and
   `sound`; change the two-frame wait after the stop to about 0.25 s
   (`OS.delay_msec(250)` plus a frame, or a 0.25 s timer) before
   `game.queue_free()` and quit. This covers the probes that printed 133 B.
2. `godot/world/qa_170_build.gd::_run()` (the boot proof): before
   `get_tree().quit()`, stop every player under `game.sound` (or call
   `game.sound.stop()` and `game.voice.stop()`), then wait about 0.25 s, then
   quit.
3. `godot/world/meadow.gd` close path: `_notification(NOTIFICATION_WM_CLOSE_REQUEST)`
   currently only calls `_drop_island_cache()`. To stop the warning on a normal
   window close, set `get_tree().auto_accept_quit = false` at ready, and on
   `NOTIFICATION_WM_CLOSE_REQUEST` call `sound.stop()`, `voice.stop()`, wait
   about 0.25 s, then `get_tree().quit()`. Do the same for the developer
   console `quit` verb (`godot/ui/developer_console.gd:217`) and any other
   `get_tree().quit()` reachable in play.
4. Do **not** hide the warning or filter stderr; keep the honest stderr check.

**What to re-run if this is applied:**

- The 121-entry gate suite in the build clone (it includes the sound tests
  `music_smoke`, `adventure_smoke`, `narration_smoke`, `island_hours_smoke` and
  the probes driven by `qa_base.gd`).
- The three boots of the new stamped EXE (headless, windowed D3D12, GL fallback)
  and check stderr is 0 B on each, repeat a few times.
- The 51 sealed-EXE probes, especially the four that showed 133 B:
  `qa_555_d30_named_front`, `qa_555_d31_named_clear`, `qa_556_d32_back_turn`,
  `qa_556_d33_small_solid`; plus the audio- and quit-heavy ones:
  `qa_571_l1_words_pills`, `qa_388_grove_speech`, `qa_feel`,
  `qa_599_closing_card`, `qa_599_desktop_menus`.
- A real window-close save check on the new close path: play, close the window,
  reopen and confirm the save reads back.

**Caveat, measured:** a scratch probe (`probe604_fix.gd`) tried three modes
6 runs each (headless, 1.2 s load): quit while playing (`none`), stop then one
frame (`stop_1frame`), stop then 0.3 s (`stop_wait`; the sound tick re-started
the beds during the wait, so it was not truly stopped). None of the 18 runs
leaked, including the `none` control, so this probe could not show the fix
working. The fix above rests on the mechanism and the upstream reports (#76745,
#122742, #1546), not on a measured before/after here.

## 7. Not proven / debt

- The fix is not measured on the real boot or EXE quit path; the control mode of
  the scratch probe did not reproduce the leak (it needs the longer boot state
  or the right timing).
- Windowed leak rate is uncertain: 0 of 12 windowed runs on each build here
  against 1 of 1 in 601's windowed boot; 602's 133 B was on a headless probe.
  The GL fallback boot was not rerun.
- Whether the 249-byte GL retry warning (4 ObjectDB + 2 resources) is the same
  audio leak was not checked.
- Logs of this piece: scratch only, deleted; the counts and ids are copied into
  this record.
