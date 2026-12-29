# Starlight Hollow godot-alpha.11.120 - build notes (piece 675)

Build folder: `StarlightHollow-11.120-2026-12-29` (stamp `build/StarlightHollow-11.120-2026-12-29`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.120-2026-12-29`, ally zip
`C:\Users\error\Desktop\StarlightHollow-ally-11.120.zip`).

## Source

- Version bump commit `792f0294f837f3546819a8a117c467491e35d377` (`godot/VERSION` and
  `godot/project.godot` only: `godot-alpha.11.119` -> `godot-alpha.11.120`), pushed.
- Gate head / source commit `581e05c3105375a6cc9b8f79dfd24237ac53f934`, pushed: the bump commit
  plus the piece 675 scripts only (`docs/qa/675/scripts/*.sh`; no game file, no gate probe, no
  asset). The gate ran on this exact commit in the clean build clone `build/starlight-build-11.120`
  (`core.autocrlf=false`): 2026-12-29 18:41:52 - 19:33:34 UTC.
- Version string: `godot-alpha.11.120` (`godot/VERSION`, `godot/project.godot`, `792f029`).

## What changed since 11.119

| Piece | Commit | Change |
|---|---|---|
| 673 | `2c3930d` | Audit record only (GO for 11.119); no game code |
| 674 | `5c4ebcb` | Ending-interrupt rule: the ending waits for a key turn already in flight (`star_finale.stage == 4` parks the story ending as `story_ending_pending`, `_begin_story_ending` in `godot/world/meadow.gd`), `_request_travel` refuses while `story_ending_active`, and the ending's own clocks only run while the child is in control (`_ending_paused()` freezes `_story_ending_wait`; `star_finale.tick` stage 4 does not count down or wake while the player is inactive, `godot/world/adventure/star_finale.gd`). The 674 probe `docs/qa/674/scripts/probe_ending_overlap.gd` (39 checks) went from 39/4 on `2c3930d` to 39/0 on `5c4ebcb` |
| 674 | `9adb38d` | 674 record, logs and checkpoint (`docs/qa/674-ending-interrupt.md`); no game code |
| - | `792f029` | Version bump to `godot-alpha.11.120` |
| - | `581e05c` | Piece 675 build, export, packed proof and seal scripts |

Nothing else in the game changed: 11.120 = 11.119 (`e9ffd20`) + the 674 ending rule + the version
bump. In the packed game only `godot/world/meadow.gd` and `godot/world/adventure/star_finale.gd`
changed. No shipped asset (`godot/assets`, `godot/audio`, `godot/fonts`, `godot/licenses`), gate
probe (`godot/tools/qa/`), check text, count, threshold, budget or timeout changed;
`godot/tools/qa/windows/pack_allowlist.txt` unchanged (2256 entries). No build binaries in git.

## Gate

`docs/qa/675/scripts/gate-675.sh`, clean clone `build/starlight-build-11.120` at
`581e05c3105375a6cc9b8f79dfd24237ac53f934`, 2026-12-29 18:41:52 - 19:33:34 UTC. First attempt
was green; no repeat was needed. Tree clean before and after (`gate-status-before.txt` and
`gate-status-after.txt` are 0 bytes).

```
suite run 2026-12-29 19:33:34 UTC
commit=581e05c3105375a6cc9b8f79dfd24237ac53f934
tree=clean
entries=125
pass-lines=5158
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Logs: `docs/qa/675/logs/gate-console.log`, `gate-summary.txt`, `gate-runner.log`, `gate-head.txt`,
`gate-clone.txt`, `gate-start-utc.txt`, `gate-end-utc.txt`, `gate-exit.txt`; per-entry logs in the
clone `build/qa/675-gate/`; the summary is `logs/suite-summary.txt`. Same 125-entry count and 5158
pass lines as the 11.119 gate.

## Export and pack

`bash docs/qa/675/scripts/export-675.sh`, 2026-12-29 19:34:44 - 19:35:27 UTC, exit 0 (`export.log`
holds `head`, `GATE OK` and `Built`; the `PACK OK` line is in `export-console.log`):

```
GATE OK gate=581e05c3105375a6cc9b8f79dfd24237ac53f934 stamp=581e05c3105375a6cc9b8f79dfd24237ac53f934 entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2256 allowlisted=2256 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.120-final\StarlightHollow.exe (208,644,720 bytes) godot-alpha.11.120
```

`StarlightHollow.exe`: 208,644,720 bytes, SHA-256
`f1335193fe4b6c989b63207444cae83e74a127703b146ad1a341b8ab2e583d53` (same hash in every packed run
below: `pack_sha256=`). Same folder layout as 11.119: `StarlightHollow.exe`, `BUILD.txt`,
`SHA256SUMS`, `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `licenses/`, `START-HERE.txt`,
`DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`, `BUILD-NOTES.md`, `CREDITS.md`, `stills/`, `logs/`.

## Packed proof (exported EXE, `--main-pack`, `docs/qa/675/scripts/packed-675.sh`)

All runs: 1200x690 windowed D3D12 unless noted, Dummy audio, pack SHA-256 `f1335193...3d53`.

| Step | Run | Exit | Result |
|---|---|---|---|
| boots | headless (`--headless`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 27 s, stderr 0 B, `version=godot-alpha.11.120` |
| boots | window | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 46 s, stderr 0 B, 9 stills written, `version=godot-alpha.11.120` |
| boots | gl-fallback (`--rendering-driver opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=58645 enter_ms=59198 control_ms=66419 veil_ms=3425 frames=588` (AMD Radeon Graphics), 73 s, stderr 0 B |
| words | qa_opening_loop 1200x690 run 1 (`STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1`) | 1 | `QA qa_opening_loop: 37 check(s), 1 failure(s), 130 s`. The one failure (stderr): `FAIL: The lit payoff has no frame over budget (max 24.1 ms)`. Words arrival PASS |
| words | qa_opening_loop 1200x690 run 2 (same env) | 1 | `QA qa_opening_loop: 37 check(s), 1 failure(s), 136 s`. The one failure: the lit payoff frame budget (`max 32.47 ms`, 18 frames over). Words arrival PASS |
| arrival | qa_665_words_arrival (stills from the stalled arrival) | 0 | `QA qa_665_words_arrival: 13 check(s), 0 failure(s), 42 s`; hint held (`hold=true`, `ct=5.67`, `queue=1`, `voice_playing=false`), guide played once (`starts=1`, `["0.00:opening-lantern-words", "4.84:chapter93-story-guide"]`), hint did not return; 2 stills |
| hold659 | probe_hold_659 headless | 0 | `HOLD659 done fails=0`, 24 `HOLD659 CHECK PASS`, 0 FAIL, 3 s, stderr 399 B (engine exit leak lines only) |
| jetty | qa_652_jetty_walk | 0 | `QA qa_652_jetty_walk: 18 check(s), 0 failure(s), 40 s`; `COVE_JETTY_652 deck_top=-0.140 ... bodies=1` |
| plinth | qa_665_plinth_pair (dusk, Words) | 0 | `QA qa_665_plinth_pair: 6 check(s), 0 failure(s), 37 s`; `RING665 hour=dusk fog=0.000524 ambient=0.883 ending=true zone=words lit=true`; 4 stills |
| ending | qa_643_ending windowed | 0 | `QA qa_643_ending: 69 check(s), 0 failure(s), 71 s`; marks start 0.01, star 6.10, card 17.38, title 23.38, `plays=1`; reload `plays=0` |
| probe671 | probe_ending_gate headless on the pack | 0 | `QA probe_ending_gate: 53 check(s), 0 failure(s), 306 s`; 53 PASS, 0 FAIL, stderr 0 B |
| probe674 | probe_ending_overlap headless on the pack | 0 | `QA probe_ending_overlap: 39 check(s), 0 failure(s), 354 s`; 39 PASS, 0 FAIL, stderr 0 B |

Words trace (forced 4 s stall): at arrival `ct=5.67 queue=1 hold=true voice_clip=opening-lantern-words`;
the guide line appears at `t=5.373 ... voice_clip=chapter93-story-guide queue=0 hold=false` in run 1
and `t=5.643` in run 2.

`qa_opening_loop` budget 22.2 ms unchanged; the lit payoff frame check is not a gate entry and its
record stands (`docs/qa/669-payoff-frame.md`). `docs/qa/665/scripts/qa_665_payoff.gd` was not re-run
separately on this EXE; the packed Words runs are the payoff numbers for 11.120.

## Stills (`stills/`, also copied to `docs/qa/675/stills/`)

All six are 1200x690 PNG: the two Words stills from the packed arrival probe and the four plinth
stills from the packed plinth pair. I viewed all six (the two Words stills as 900x518 downscale
copies in the temp folder, because the 1200x690 files are over the 768 KB attach limit; the four
plinth stills at full size).

| File | Bytes | What the eye sees |
|---|---|---|
| `words-hint-held.png` | 792,550 | Words glade on arrival: HUD `STORYSONG GLADE / Find 3 story pages / Pages 0/3`; caption card holds `The Words glade is full of songs. The dark lantern is waiting past the animals.`; no guide line |
| `words-guide.png` | 791,728 | Same view after the hold releases: card shows `Find the three missing pages. Put the sun first, then the dog, then the hat.`; the hint is gone |
| `plinth-lit-near.png` | 618,530 | Dusk near the Words plinth: bright gold ground ring, crossed gold hoops, white glowing socket, caged pylon lamp; Honeybee at right |
| `plinth-lit-far.png` | 683,891 | From 21 m north: a small bright gold circle with a white centre at the pylon base, left of centre |
| `plinth-unlit-near.png` | 608,471 | Same near pose, unlit: no gold ring, no hoop, no white socket; only the flat dark stone disc (pylon lamp still glows) |
| `plinth-unlit-far.png` | 683,522 | Same far pose, unlit: the gold circle at the pylon base is gone; pylon, stalls and table unchanged |

960-wide viewing copies of the two Words stills: `docs/qa/675/stills-view/words-*-960.png` (960x552,
0.75 scale gives 900x518). Not shipped in the build folder.

## Performance (packed EXE, 1200x690 window, 60 Hz cap, payoff budget 22.2 ms, not changed)

The lit payoff frame check is not a gate entry (`qa_opening_loop.gd` is not in
`godot/tools/qa/run_suite.sh`, 125 entries) and no gate log contains it. Packed Words runs on this
build: run 1 `PAYOFF_FRAME max=24.08 over_budget=3 over=[24.1, 22.3, 22.8] samples=630`; run 2
`max=32.47 over_budget=18 samples=475` (host slow across the window). Its record is unchanged
(`docs/qa/669-payoff-frame.md`); no code, budget or threshold for it was changed in 11.120.

## Credits

Same game content as 11.119: no new model, texture, sound, voice clip, font or library. The
itemised tables are in `CREDITS.md` (models, textures, sounds, voices, fonts, skills: source,
author, licence, changes), with `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md` and the seven licence
texts in `licenses/`.

## Seal

- `seal-675.sh`: `SHA256SUMS` over every file except itself, `sha256sum -c` exit 0 in the stamp,
  `seal_check.ps1` exit 0, Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.120-2026-12-29`
  with `sha256sum -c` exit 0, `diff -rq` stamp vs Desktop = 0 lines.
- Desktop housekeeping: `Desktop\StarlightHollow-11.119-2026-12-29` and the build stamp
  `build/StarlightHollow-11.119-2026-12-29` moved to `build/old-builds/` (the stamp as
  `...-11.119-2026-12-29-build-stamp`). Desktop now holds `StarlightHollow-11.120-2026-12-29` as
  the only playable build folder. Nothing in `build/old-builds` was deleted.
- Ally zip `C:\Users\error\Desktop\StarlightHollow-ally-11.120.zip` built from the Desktop folder
  with 7-Zip (`-tzip -mx=9`). Final file counts, zip bytes, entry count and SHA-256 are written by
  `reseal-675.sh` to `docs/qa/675/logs/zip-console.txt`, `zip-sha.txt`, `reseal-sha-stamp.log`,
  `reseal-sha-desktop.log`, `reseal-diff.txt`, `reseal-seal-check.log` (the folder does not carry
  its own zip hash: it changes when the folder changes).
- `reseal-675.sh`: after the record is written, copies `BUILD-NOTES.md`, `CREDITS.md` and
  `logs/build-11.120-record.md` into the stamp and Desktop folders, remakes `SHA256SUMS` in both,
  verifies both, runs `diff -rq` and `seal_check.ps1`, then rebuilds the ally zip.

## Proven / not proven

Proven on this tree (`581e05c`), on this machine:
- Gate 125 entries, 5158 pass lines, 0 fail, exit 0, SUITE PASSED, tree clean.
- Export from that gate result: GATE OK, PACK OK 2256/2256, EXE 208,644,720 bytes, SHA-256
  `f1335193...3d53`.
- Packed EXE: boots headless 37/0, windowed 38/0, OpenGL fallback exit 0; Words forced-stall runs
  37/1 each (only failure the non-gate lit payoff frame check; Words arrival PASS in both);
  arrival probe 13/0 and 2 stills; 659 hold 24 PASS `fails=0`; ending 69/0; jetty 18/0; plinth
  6/0 and 4 stills; 671 ending-gate probe 53/0; 674 ending-overlap probe 39/0; six 1200x690 stills
  in `stills/` seen.
- Seal: stamp and Desktop `SHA256SUMS` verified, `diff -rq` 0 lines, `seal_check.ps1` exit 0;
  ally zip hash and entry count from the reseal (see `docs/qa/675/logs/`).

Not proven / open:
- **No human or child listened** to any line of this build, including the 674 ending order
  (key turn line, ending, invite, after, Moss, boat one, boat two). The packed runs used Dummy
  audio; no windowed real-audio run of 11.120 was made (674's windowed WASAPI run was on the dev
  tree at `5c4ebcb`).
- **Real pad, finger and touchscreen host:** no gamepad, touch or phone/tablet run.
- **ROG Ally / handheld / low-end hardware:** no Ally or handheld run; frame numbers come from
  this desktop (AMD Radeon Graphics, D3D12, 1200x690).
- **Real audio devices:** only Dummy audio in the packed runs; other devices, Bluetooth latency
  and a stalled audio server are untested.
- **Real focus loss:** no probe alt-tabs, opens a modal over a story shot or takes focus in a real
  window; pause/resume was called in-process.
- **Real play of the ending:** the ending (69/0) and both probes were scripted; no human played
  it end to end or heard the line order.
- **674 open gaps stay open:** O4b/O4c drive `sf.turn()` / `_begin_story_ending` directly (not a
  walked relight inside the 3.7 s turn window); Codex or a settings modal during an ending line
  and a pause during a story shot line were not separate cases.
- **The lit payoff frame budget (22.2 ms):** probe-only check, still missed in both packed Words
  runs here (24.08 ms / 3 over; 32.47 ms / 18 over); the 669 decision stands.
- **663 / 663b probes** were not re-run on this EXE (the 671 probe and the 674 probe cover the
  ending rules on the pack).
