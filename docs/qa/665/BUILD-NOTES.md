# Starlight Hollow godot-alpha.11.118 - build notes (piece 666)

Build folder: `StarlightHollow-11.118-2026-12-28` (stamp `build/StarlightHollow-11.118-2026-12-28`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.118-2026-12-28`, ally zip
`C:\Users\error\Desktop\StarlightHollow-ally-11.118.zip`).

## Source

- Commit `1157c34cb1b9ce6d1fe79a93c619c84f33a9b79f` on `godot-development`, tree clean, pushed.
- That commit is the 11.118 tree with the piece 666 fix on top (`1157c34`); the gate ran on
  this exact commit in a fresh clone (`build/starlight-build-11.118`, `core.autocrlf=false`).
- Version string: `godot-alpha.11.118` (`godot/VERSION`, `godot/project.godot`, `e9a5f10`).

## What changed since 11.117

| Piece | Commit | Change |
|---|---|---|
| 657 | `996599b` | Words arrival caption is held until it has been drawn |
| 659 | `dc0f83b` | The caption hold keeps a caption for its full display time (rework of 657; audit 659a GO) |
| 660 | `944a183` | Words plinth: gold goal ring, ground glow and gold halo read at distance; crossed gold hoops on the plinth |
| 661 | `aff1bea` | An ending line is never held behind the caption (audit 662a GO) |
| 662 | `7731dcd` | The story intro waits for the arrival caption when its voice clip ended early |
| 663, 663b | reverted `c1651d7`, `40953c1` | The Star Tree ending-beat chain change is dropped from 11.118 (deferred, `docs/qa/663/663-deferred.md`) |
| 664 | `2aa6e2f`, `753b4c3` | Deferred record and verification logs on the 662 tree |
| 666 | `1157c34` | The second plinth hoop gets its own radius (0.90 -> 0.905) so it no longer shares one cached TorusMesh with the first hoop. Same crossed-hoop look; the unlit shrink (scale 0.001) now moves it in the `qa_458_flicker` same-place check (basis diff 0.02 bar) |
| - | `e9a5f10` | Version bump to `godot-alpha.11.118` |

Nothing else in the game changed: 11.118 = 11.117 + the rows above. No existing asset, probe,
threshold, budget or timeout was changed. 652 (Cove jetty) was already in 11.117.

Why the hoop fix: in 11.118's first full gate (at `e9a5f10`, recorded in
`docs/qa/665-build-11.118.md`) `flicker` was 63 checks / 2 failures. `qa_458_flicker.gd`
flags a pair of same-place renderables whose global basis differs by less than 0.02. In the
unlit state both hoops used the same cached `TorusMesh` at the same origin and were scaled to
0.001, so their bases matched to 0.0014. With 0.905 the two hoops use different cached
meshes (`ring:0.905:0.090` and `ring:0.90:0.090`) and the mesh-array hash differs; the lit
state still differs by 1.414. Measured: `qa_458_flicker` 63 checks / 0 failures (49 s).

## Gate

`docs/qa/665/scripts/gate-665.sh`, fresh clone at `1157c34`, 2026-12-29 09:03:56 - 09:53:18 UTC.

```
commit=1157c34cb1b9ce6d1fe79a93c619c84f33a9b79f
tree=clean
entries=125
pass-lines=5158
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`flicker.log`: `QA qa_458_flicker: 63 check(s), 0 failure(s), 49 s`.
The entry list is the same `run_suite.sh` list as 11.117 (125 entries; 5158 pass lines,
the same count as the 11.117 gate). Logs: `docs/qa/665/logs/gate-console.log`,
`gate-summary.txt`, `gate-runner.log`, `gate-head.txt`, `gate-clone.txt`; per-entry logs in
the clone `build/qa/665-gate/` (copied to `logs/suite-summary.txt` as `suite-summary.txt`).

## Export and pack

`bash docs/qa/665/scripts/export-665.sh` at 09:54:33 - 09:54:55 UTC (`export.log`):

```
head=1157c34cb1b9ce6d1fe79a93c619c84f33a9b79f
GATE OK gate=1157c34cb1b9ce6d1fe79a93c619c84f33a9b79f stamp=1157c34cb1b9ce6d1fe79a93c619c84f33a9b79f entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2256 allowlisted=2256 unexpected=0 missing=0 forbidden=0
Built ...\StarlightHollow.exe (208,638,144 bytes) godot-alpha.11.118
```

`StarlightHollow.exe`: 208,638,144 bytes, SHA-256
`54f06eb618a957cd4755c2c44b9f049848386a6c29bae550d7b1ac10926fc827` (same hash in every
packed run below: `pack_sha256=`). (The export was run a second time after its first attempt
in the build clone was cut off mid-pack by a runner restart; the partial output folder was
deleted and the export rewritten from the same commit, same gate stamps.)

## Packed proof (exported EXE, `--main-pack`, `docs/qa/665/scripts/packed-665.sh`)

All runs: 1200x690 windowed unless noted, pack SHA-256 `54f06eb6...fc827`.

| Step | Run | Exit | Result |
|---|---|---|---|
| boots | headless (`--headless`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 27 s, stderr 0 B, version `godot-alpha.11.118` |
| boots | window | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 47 s, stderr 0 B, 3 stills written |
| boots | gl-fallback (`--rendering-driver opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=58926 enter_ms=59481 control_ms=66758 veil_ms=3483 frames=559`, 73 s, stderr 0 B |
| words | qa_opening_loop 1200x690 run 1 (`STARLIGHT_QA_ARRIVAL_STALL_MS=4000 STARLIGHT_QA_STORY_TRACE=1`) | 1 | `QA qa_opening_loop: 37 check(s), 1 failure(s), 130 s`. The one failure: `FAIL: The lit payoff has no frame over budget (max 38.4 ms)`. Words arrival: `PASS: No worksheet instruction is visible at Words arrival` |
| words | qa_opening_loop 1200x690 run 2 (same env) | 1 | `QA qa_opening_loop: 37 check(s), 1 failure(s), 136 s`. The one failure: the lit payoff frame budget (`max 38.5 ms`, 19 frames over). Words arrival PASS |
| arrival | qa_665_words_arrival (stills from the stalled arrival of run 1) | 0 | `QA qa_665_words_arrival: 13 check(s), 0 failure(s), 41 s`. Hint held on the card (`hold=true`, `ct=5.67`, `queue=1`), guide waited and then played once (`t=4.81`, `queue=0 hold=false`), hint did not return; stills `words-hint-held.png` (792,700 B), `words-guide.png` (791,742 B) |
| hold659 | probe_hold_659 headless | 0 | `HOLD659 done fails=0`, 24 CHECK PASS lines, 0 FAIL, 2 s; stderr 399 B = engine exit leak lines only (`6 ObjectDB instances were leaked`, `2 resources still in use`), same as 11.117 |
| jetty | qa_652_jetty_walk | 0 | `QA qa_652_jetty_walk: 18 check(s), 0 failure(s), 40 s`; `COVE_JETTY_652 deck_top=-0.140 ... bodies=1` |
| plinth | qa_665_plinth_pair (dusk, Words) | 0 | `QA qa_665_plinth_pair: 6 check(s), 0 failure(s), 37 s`; `RING665 hour=dusk ... lit=true`; PASS plinth visible, gold ring visible lit, ring hidden unlit, hoops shrunk unlit; 4 stills |
| payoff | qa_665_payoff ring shown run 1 | 1 | `37 check(s), 1 failure(s)`: the lit payoff frame budget only |
| payoff | qa_665_payoff `QA665_HIDE_RING=1` run 1 | 1 | `37 check(s), 1 failure(s)`: the lit payoff frame budget only |
| payoff | qa_665_payoff ring shown run 2 | 1 | `37 check(s), 1 failure(s)`: the lit payoff frame budget only |
| payoff | qa_665_payoff `QA665_HIDE_RING=1` run 2 | 1 | `37 check(s), 1 failure(s)`: the lit payoff frame budget only |

Words trace (run 1, packed EXE, forced 4 s stall): at arrival `WORDS_ARRIVAL t=0.000 ...
caption_time=5.67 voice_playing=false voice_clip=opening-lantern-words queue=1 hold=true
owed=false`; the guide line appears at `t=5.370 ... voice_playing=true
voice_clip=chapter93-story-guide queue=0 hold=false owed=false` (run 2: `t=5.654`).

Ending (`qa_643_ending`, windowed, 75 s): `QA qa_643_ending: 69 check(s), 0 failure(s), 72 s`.
Marks: start 0.01, tree 4.64, star 6.14 (`star_state light=5.20 ... star_visible=true
hum_playing=false`), moss_line 6.95, boat_one 9.94, boat_two 13.83, card 17.44, title 23.44
(all `plays=1`).

## Performance (packed EXE, 1200x690 window, 60 Hz cap, payoff budget 22.2 ms, not changed)

`PAYOFF_FRAME` is the payoff window check in `qa_opening_loop` / `qa_665_payoff`; `over` counts
frames above 22.2 ms inside the window. `PAYOFF_FRAME_EXTRA` is the added counter in
`qa_665_payoff`: average, p95 and worst frame over all frames in the window, frames over
budget, and the frames sampled while the payoff is lit.

| Run | Ring | Avg ms (all) | p95 ms | Worst ms | Over 22.2 ms (lit frames) | Lit samples | All samples |
|---|---|---|---|---|---|---|---|
| words run 1 (`qa_opening_loop`) | shown | - | - | 38.36 | 2 | - | 629 |
| words run 2 (`qa_opening_loop`) | shown | - | - | 38.53 | 19 | - | 472 |
| payoff on 1 | shown | 16.76 | 17.66 | 24.79 | 2 (of 53) | 53 | 630 |
| payoff no-ring 1 | hidden | 22.21 | 32.73 | 34.63 | 17 (of 41) | 41 | 477 |
| payoff on 2 | shown | 23.00 | 33.67 | 33.75 | 18 (of 39) | 39 | 472 |
| payoff no-ring 2 | hidden | 28.61 | 34.67 | 257.90 | 16 (of 37) | 37 | 470 |

`PAYOFF_COST` (CPU cost of the payoff step, from words run 1): write 0.00, lit 0.05, audio
0.39, line 19.24, guide 0.02 ms.

Is the ~2.5 ms ring cost real? **Not proven.** Only one of the six runs was on a quiet host:
payoff on 1, average 16.76 ms (at the 60 Hz cap across the window), p95 17.66, worst 24.79,
with 2 of 53 lit frames over 22.2 ms. The three ring-off / repeat runs were slow across the
whole window, not only at the payoff or only with the ring hidden: averages 22.21 - 28.61 ms
over all samples, p95 32.73 - 34.67, 16 - 18 lit frames over, one 257.9 ms hitch. There is
no clean ring-hidden run on this host to compare with the clean ring-shown run, so the pair
does not isolate the ring. The clean ring-shown run's two over-budget frames (24.8, 22.9 ms)
are consistent with a small added cost, but under the same host load the ring-off runs do not
do better. The 660 observation (24.36 / 24.06 ms with ring vs 21.50 ms baseline) was not
attributed either. Next step: run the `QA665_HIDE_RING=1` pair on an idle host. The lit
payoff frame check fails in 6 of 6 packed runs here (it passed in the 11.117 gate, 5158
pass lines, when the host was quiet).

Truth for the ally: on a loaded host this build can miss 22.2 ms on a few payoff frames.
The frame budget was not moved.

## Stills (`stills/`, also copied to `docs/qa/665/stills/`)

| File | What the eye should notice |
|---|---|
| `plinth-lit-near.png` | Dusk, 4.5 m from the Words plinth: a bright gold ellipse on the ground around the white glowing socket, a gold hoop arching over it, the caged pylon lamp and its halo above, Honeybee at right |
| `plinth-lit-far.png` | From 21 m north (behind the market table): the same plinth reads as a small bright gold circle with a white centre at the foot of the pylon, left of centre |
| `plinth-unlit-near.png` | Same near pose, plinth unlit: no gold ring, no hoop, no white socket; only the flat stone plinth disc on the sand (the pylon lamp above still glows) |
| `plinth-unlit-far.png` | Same far pose, unlit: the gold circle at the pylon base is gone; the pylon, stall and table are unchanged |
| `words-hint-held.png` | Words glade on arrival: the HUD says "STORYSong GLADE / Find 3 story pages / Pages 0/3" (the zone goal, not the instruction); the caption card holds the arrival hint "The Words glade is full of songs. The dark lantern is waiting past the animals." No guide line is showing |
| `words-guide.png` | Same view after the hold releases: the caption card shows the guide line "Find the three missing pages. Put the sun first, then the dog, then the hat." and the guide clip is playing |

I viewed all six stills (the two words stills at 900x518 downscale).

## Credits

Same game content as 11.117: no new model, texture, sound, voice clip, font or library.
The itemised tables are in `CREDITS.md` (models, textures, sounds, voices, fonts, skills:
source, author, licence, changes), with `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md` and the
seven licence texts in `licenses/`. In short: Quaternius nature pack (CC0), project-authored
models and textures (MIT), synthesised SFX (project MIT), voice clips baked with Kokoro-82M
v1.0 (Apache-2.0, resampled 24 -> 48 kHz, Ogg Vorbis), Fredoka / Nunito (OFL 1.1), DejaVu
(fallback), Godot 4.7.2 (MIT), vendored dev skills as listed in `ASSET_CREDITS.md`.

## Seal

- `seal-665.sh` (10:19 UTC): stamp `build/StarlightHollow-11.118-2026-12-28`, first SHA256SUMS
  `sha256sum -c` exit 0 with 39 OK (39 files hashed, 40 files incl. SHA256SUMS, 214,235,326 bytes);
  `seal_check.ps1` exit 0 (`SEAL LOGS OK: headless, windowed, fallback, build console and the
  gate summary are all present`); Desktop copy verified 39 OK, `diff -rq` stamp vs Desktop = 0 lines.
- Desktop housekeeping: `Desktop\StarlightHollow-11.117-2026-12-28` moved to
  `build/old-builds/StarlightHollow-11.117-2026-12-28`, build stamp
  `build/StarlightHollow-11.117-2026-12-28` moved to `...\StarlightHollow-11.117-2026-12-28-build-stamp`.
  Desktop now holds `StarlightHollow-11.118-2026-12-28` as the only playable build folder.
- `reseal-665.sh`: copies the final `BUILD-NOTES.md` and the record (`logs/build-11.118-record.md`)
  into the stamp and Desktop folders, remakes SHA256SUMS in both from the files actually there,
  verifies both, runs `diff -rq` and `seal_check.ps1`, then rebuilds
  `C:\Users\error\Desktop\StarlightHollow-ally-11.118.zip` from the Desktop folder.
- The zip is rebuilt after the notes and record are inside the folder, so the final zip size and
  SHA-256 are recorded where the script writes them: `logs/zip-console.txt`, `logs/zip-sha.txt`
  (in the stamp and on Desktop), `logs/reseal-sha-stamp.log`, `logs/reseal-sha-desktop.log`,
  `logs/reseal-diff.txt`, `logs/reseal-seal-check.log` under `docs/qa/665/logs/`.

## Proven / not proven

Proven on this tree (`1157c34`), on this machine:
- Gate 125 entries, 5158 pass lines, 0 fail, exit 0, SUITE PASSED, tree clean.
- Export from that gate result: GATE OK, PACK OK 2256/2256, EXE 208,638,144 bytes, SHA-256 `54f06eb6...fc827`.
- Packed EXE: boots headless 37/0, windowed 38/0, OpenGL fallback exit 0; 659 hold 24/0; 652 jetty 18/0;
  ending 69/0 to card and title; plinth lit/unlit 6/0; Words stall trace and hold 13/0.

Not proven / open:
- The lit payoff frame budget (22.2 ms) failed in all 6 packed runs today (host load; worst clean run 24.79 ms).
- Ring cost (~2.5 ms): not isolated; no clean ring-hidden run.
- No human play session, no handheld or low-end machine, no real audio device (Dummy driver), no controller.
- 663 / 663b are not in this build.
