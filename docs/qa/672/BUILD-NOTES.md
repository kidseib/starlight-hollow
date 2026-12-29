# Starlight Hollow godot-alpha.11.119 - build notes (piece 672)

Build folder: `StarlightHollow-11.119-2026-12-29` (stamp `build/StarlightHollow-11.119-2026-12-29`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.119-2026-12-29`, ally zip
`C:\Users\error\Desktop\StarlightHollow-ally-11.119.zip`).

## Source

- Commit `e9ffd203262988c3e02048d3b51c70b86cc883cd` on `godot-development`, tree clean, pushed.
- That commit is the 11.119 tree with the piece 672 scripts/credits docs on top; the gate ran on
  this exact commit in the clean build clone `build/starlight-build-11.119` (`core.autocrlf=false`):
  2026-12-29 15:52:27 - 16:44:07 UTC (`gate-clone.txt`: reset from `d8745b0` to the gate head).
- Version string: `godot-alpha.11.119` (`godot/VERSION`, `godot/project.godot`, `d8745b0`).

## What changed since 11.118

| Piece | Commit | Change |
|---|---|---|
| 668 | `8c49bf0`, `7b58a18` | Docs only: shipped 11.118 notes and record corrected, flicker logs renamed, reseal |
| 669 | `e1bb12e`, `be53b67` | Measurement only: lit payoff frame broken down; probe switches `QA669_*` added to `docs/qa/665/scripts/qa_665_payoff.gd`; no game code changed; decision recorded (`docs/qa/669-payoff-frame.md`) |
| 670 | `419b694` | Plan only: `docs/qa/670-663-plan.md` |
| 671 | `637285e` | Ending ownership gate: the ending alone owns voice, caption, queue and cut slot. `godot/world/meadow.gd` (+411/-36): one gate (`_ending_take`) and one queue rule (`_ending_queue_line`) for the Star Tree beat, the finale and the seven-lantern story ending; doors gated while an ending owns the channel; `ending_line_finished` advances the three story shots; `_ending_mirror_next()` keeps the shared `queued_recording` slot pointing at the next owned line for existing probes. `godot/world/adventure/star_finale.gd` (+8/-4): the key is locked while the ending owns the channel and live again after the title. No probe, threshold, budget or timeout changed |
| 671 | `56fe522`, `468c879` | Smoke-test harness timing fixes only, in `godot/tests/adventure_smoke.gd` and `godot/tests/quest_campaign_smoke.gd` (not packed): `_cross_arch` waits in real time for the arch travel after the ending releases; `_use_ending` retries the ending-choice press up to 3 times while nothing is selected. No check text or count changed |
| 671 | `103006b`, `d8752b1`, `9e1a29c`, `e9ffd20` | Ending-gate probe, logs, records and the 672 build scripts |
| - | `d8745b0` | Version bump to `godot-alpha.11.119` |

Nothing else in the game changed: 11.119 = 11.118 (`1157c34`) + the rows above. In the packed game
only `godot/world/meadow.gd` and `godot/world/adventure/star_finale.gd` changed. No shipped asset
(`godot/assets`, `godot/audio`, `godot/fonts`, `godot/licenses`), threshold, budget or timeout was
changed; no gate probe (`godot/tools/qa/`) changed. Two existing smoke tests got timing-only
harness fixes (not packed). The full ending-gate evidence (659/661/663/663b, the new 53-check
ending probe, headless and windowed real `WASAPI`) is in `docs/qa/671-ending-gate.md`.

## Gate

`docs/qa/672/scripts/gate-672.sh`, clean clone `build/starlight-build-11.119` at `e9ffd203262988c3e02048d3b51c70b86cc883cd`, 2026-12-29 15:52:27 - 16:44:07 UTC.

```
suite run 2026-12-29 16:44:07 UTC
commit=e9ffd203262988c3e02048d3b51c70b86cc883cd
tree=clean
entries=125
pass-lines=5158
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Logs: `docs/qa/672/logs/gate-console.log`, `gate-summary.txt`, `gate-runner.log`, `gate-head.txt`,
`gate-clone.txt`, `gate-start-utc.txt`, `gate-end-utc.txt`, `gate-exit.txt`; per-entry logs in the
clone `build/qa/672-gate/`; the summary is `logs/suite-summary.txt`. This is the same 125-entry
count and 5158 pass lines as the 11.118 gate.

## Export and pack

`bash docs/qa/672/scripts/export-672.sh`, 2026-12-29 16:44:47 - 16:45:30 UTC (`export.log` holds
`head`, `GATE OK` and `Built`; the `PACK OK` line is in `export-console.log`):

```
GATE OK gate=e9ffd203262988c3e02048d3b51c70b86cc883cd stamp=e9ffd203262988c3e02048d3b51c70b86cc883cd entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2256 allowlisted=2256 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.119-final\StarlightHollow.exe (208,644,352 bytes) godot-alpha.11.119
```

`StarlightHollow.exe`: 208,644,352 bytes, SHA-256
`19b9d7cedb47ec2371182683698702a48894c0aa6c59f6f0e9e5f4fa40ee3d68` (same hash in every packed run
below: `pack_sha256=`). Same folder layout as 11.118: `StarlightHollow.exe`, `BUILD.txt`,
`SHA256SUMS`, `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `licenses/`, `START-HERE.txt`,
`DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`, `BUILD-NOTES.md`, `CREDITS.md`, `stills/`, `logs/`.

## Packed proof (exported EXE, `--main-pack`, `docs/qa/672/scripts/packed-672.sh`)

All runs: 1200x690 windowed unless noted, pack SHA-256 `19b9d7ce...3d68`.

| Step | Run | Exit | Result |
|---|---|---|---|
| boots | headless (`--headless`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 26 s, stderr 0 B, version `godot-alpha.11.119` |
| boots | window | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 46 s, stderr 0 B, 9 stills written, version `godot-alpha.11.119`, D3D12 on AMD Radeon Graphics |
| boots | gl-fallback (`--rendering-driver opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=59768 enter_ms=60320 control_ms=67461 veil_ms=3355 frames=588`, 74 s, stderr 0 B |
| words | qa_opening_loop 1200x690 run 1 (`STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1`) | 1 | `QA qa_opening_loop: 37 check(s), 1 failure(s), 130 s`. The one failure: `FAIL: The lit payoff has no frame over budget (max 26.6 ms)`. Words arrival: `PASS: No worksheet instruction is visible at Words arrival` |
| words | qa_opening_loop 1200x690 run 2 (same env) | 1 | `QA qa_opening_loop: 37 check(s), 1 failure(s), 136 s`. The one failure: the lit payoff frame budget (`max 33.91 ms`, 18 frames over). Words arrival PASS |
| arrival | qa_665_words_arrival (stills from the stalled arrival) | 0 | `QA qa_665_words_arrival: 13 check(s), 0 failure(s), 42 s`. Hint held on the card (`hold=true`, `ct=5.67`, `queue=1`, `voice_playing=false`), guide waited and then played once (`t=4.82`, `queue=0 hold=false`), hint did not return; stills `words-hint-held.png` (792,837 B), `words-guide.png` (791,726 B) |
| hold659 | probe_hold_659 headless | 0 | `HOLD659 done fails=0`, 24 `HOLD659 CHECK PASS` lines, 0 FAIL, 2 s; stderr 399 B = engine exit leak lines only (`6 ObjectDB instances were leaked`, `2 resources still in use`), same as 11.118 |
| jetty | qa_652_jetty_walk | 0 | `QA qa_652_jetty_walk: 18 check(s), 0 failure(s), 40 s`; `COVE_JETTY_652 deck_top=-0.140 ... bodies=1` |
| plinth | qa_665_plinth_pair (dusk, Words) | 0 | `QA qa_665_plinth_pair: 6 check(s), 0 failure(s), 37 s`; `RING665 hour=dusk fog=0.000524 ambient=0.883 ending=true zone=words lit=true`; PASS plinth visible, gold ring visible lit, ring hidden unlit, hoops shrunk unlit; 4 stills |
| ending | qa_643_ending windowed | 0 | `QA qa_643_ending: 69 check(s), 0 failure(s), 71 s`, exit 0, stderr 0 B |

Words trace (run 1, packed EXE, forced 4 s stall): at arrival `WORDS_ARRIVAL t=0.000 ...
caption_time=5.67 voice_playing=false voice_clip=opening-lantern-words queue=1 hold=true
owed=false`; the guide line appears at `t=5.371 ... voice_playing=true
voice_clip=chapter93-story-guide queue=0 hold=false` (run 2 `t=5.855`).

Ending (run on this build, 11.119 code with the 671 ownership gate): marks start 0.01, card 17.40
(`star=true hum_stopped=true`), title 23.40 (all `plays=1`; reload does not replay, `plays=0`).

## Stills (`stills/`, also copied to `docs/qa/672/stills/`)

All six are 1200x690 PNG: the two Words stills from the packed arrival probe and the four plinth
stills from the packed plinth pair. I viewed all six (the two Words stills at 900x518 downscale
copies in the temp folder, because the 1200x690 files are over the 768 KB attach limit; the four
plinth stills at full size).

| File | Bytes | What the eye should notice |
|---|---|---|
| `words-hint-held.png` | 792,837 | Words glade on arrival: HUD says `STORY` / `SONG GLADE / Find 3 story pages / Pages 0/3`; the caption card holds the arrival hint `The Words glade is full of songs. The dark lantern is waiting past the animals.` No guide line is showing |
| `words-guide.png` | 791,726 | Same view after the hold releases: the caption card shows the guide line `Find the three missing pages. Put the sun first, then the dog, then the hat.` and the arrival hint is gone |
| `plinth-lit-near.png` | 618,374 | Dusk, 4.5 m from the Words plinth: a bright gold ground ring around the white glowing socket, the crossed gold hoops arching over it, the caged pylon lamp and its glow above, Honeybee at right |
| `plinth-lit-far.png` | 683,036 | From 21 m north (behind the market table): the same plinth reads as a small bright gold circle with a white centre at the foot of the pylon, left of centre |
| `plinth-unlit-near.png` | 608,102 | Same near pose, plinth unlit: no gold ring, no hoop, no white socket; only the flat dark stone plinth disc on the sand (the pylon lamp above still glows) |
| `plinth-unlit-far.png` | 684,028 | Same far pose, unlit: the gold circle at the pylon base is gone; the pylon, stalls and table are unchanged |

Downscaled viewing copies of the two Words stills: `docs/qa/672/stills-view/words-*-960.png`
(960 wide; 960x552 for a 1200x690 source, 0.75 scale gives 900x518). These are viewing copies
only, not shipped in the build folder.

## Performance (packed EXE, 1200x690 window, 60 Hz cap, payoff budget 22.2 ms, not changed)

The lit payoff frame check is not a gate entry (`qa_opening_loop.gd` is not in
`godot/tools/qa/run_suite.sh`, 125 entries) and no gate log contains it. Packed Words runs on this
build: run 1 `PAYOFF_FRAME max=26.57 over_budget=2 over=[23.8, 26.6] samples=629`
(`PAYOFF_COST write=0.00 lit=0.04 audio=0.40 line=4.56 guide=0.01 ms`), run 2 `max=33.91
over_budget=18 samples=475`. Host load varied between the two runs (run 2 was slow across the
window). Its record across builds is unchanged: on a quiet host the lit frame reaches about 23.9 -
24.6 ms with the ring and 23.5 - 23.9 ms hidden (1 - 2 lit frames over 22.2 ms); the 669 record
(`docs/qa/669-payoff-frame.md`) attributes the overshoot to the playing voice clip at the pay-off
mark. No code, budget or threshold for it was changed in 11.119.

## Credits

Same game content as 11.118: no new model, texture, sound, voice clip, font or library.
The itemised tables are in `CREDITS.md` (models, textures, sounds, voices, fonts, skills:
source, author, licence, changes), with `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md` and the
seven licence texts in `licenses/`. In short: Quaternius nature pack (CC0), project-authored
models and textures (MIT), synthesised SFX (project MIT), voice clips baked with Kokoro-82M
v1.0 (Apache-2.0, resampled 24 -> 48 kHz, Ogg Vorbis), Fredoka / Nunito (OFL 1.1), DejaVu
(fallback), Godot 4.7.2 (MIT), vendored dev skills as listed in `ASSET_CREDITS.md`.

## Seal

- `seal-672.sh`: `SHA256SUMS` over every file except itself, `sha256sum -c` exit 0 in the stamp,
  `seal_check.ps1` exit 0, Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.119-2026-12-29`
  with `sha256sum -c` exit 0, `diff -rq` stamp vs Desktop = 0 lines.
- Desktop housekeeping: `Desktop\StarlightHollow-11.118-2026-12-28` moved to
  `build/old-builds/StarlightHollow-11.118-2026-12-28`, and the build stamp
  `build/StarlightHollow-11.118-2026-12-28` moved to `...-11.118-2026-12-28-build-stamp`.
  Desktop now holds `StarlightHollow-11.119-2026-12-29` as the only playable build folder.
- Ally zip `C:\Users\error\Desktop\StarlightHollow-ally-11.119.zip` built from the Desktop folder
  with 7-Zip (`-tzip -mx=9`); entry count and SHA-256 are recorded in
  `docs/qa/672/logs/zip-console.txt` and `zip-sha.txt` (and in the 672 record
  `logs/build-11.119-record.md` inside the folder after the reseal).
- `reseal-672.sh`: after this record was written, copies `BUILD-NOTES.md`, `CREDITS.md` and
  `logs/build-11.119-record.md` into the stamp and Desktop folders, remakes `SHA256SUMS` in both
  from the files actually there, verifies both, runs `diff -rq` and `seal_check.ps1`, then
  rebuilds the ally zip from the Desktop folder. Final file counts and hashes are in
  `docs/qa/672/logs/seal-console.log`, `reseal-sha-stamp.log`, `reseal-sha-desktop.log`,
  `reseal-diff.txt`, `reseal-seal-check.log`, `zip-console.txt`, `zip-sha.txt`.

## Proven / not proven

Proven on this tree (`e9ffd20`), on this machine:
- Gate 125 entries, 5158 pass lines, 0 fail, exit 0, SUITE PASSED, tree clean.
- Export from that gate result: GATE OK, PACK OK 2256/2256, EXE 208,644,352 bytes, SHA-256
  `19b9d7ce...3d68`.
- Packed EXE: boots headless 37/0, windowed 38/0, OpenGL fallback exit 0; Words forced-stall runs
  37/1 each (the only failure is the non-gate lit payoff frame check; Words arrival PASS in both);
  arrival probe 13/0 and 2 stills; 659 hold 24 PASS `fails=0`; ending 69/0 (card, title, no
  replay); jetty 18/0; plinth lit/unlit 6/0 and 4 stills; six 1200x690 stills in `stills/` seen.
- Seal: stamp and Desktop `SHA256SUMS` verified, `diff -rq` 0 lines, `seal_check.ps1` exit 0;
  ally zip hash and entry count from the reseal.

Not proven / open:
- **Real pad, finger and touchscreen host:** no gamepad, touch or phone/tablet run; the 671
  ending gate and the probe flows were driven by scripts and key actions, not a human's hands.
- **ROG Ally / handheld / low-end hardware:** no run on the Ally or any handheld; frame numbers
  come from this desktop (AMD Radeon Graphics, D3D12, 1200x690).
- **Real audio devices:** the packed runs used the Dummy audio driver. One windowed dev-tree run
  in 671 used this machine's default `WASAPI` device (`docs/qa/671-ending-gate.md`); other
  devices, Bluetooth latency and a stalled audio server are untested.
- **Real focus loss:** no probe takes focus away, opens a modal over a story shot or alt-tabs in a
  real window; pause/resume was called inside the process.
- **Real play of the ending:** the ending (69/0) and the 671 ending-gate probe were scripted; no
  human has played the ending with the new ownership gate and listened to the line order.
- **The lit payoff frame budget (22.2 ms):** a probe-only check (not a gate entry), still missed
  in both packed Words runs here (26.57 ms / 2 over; 33.91 ms / 18 over); the 669 record's
  attribution and decision stand.
- **663 / 663b probes** stay as 671 re-proof evidence (`docs/qa/671-ending-gate.md`); they were
  not re-run on this exported EXE.
