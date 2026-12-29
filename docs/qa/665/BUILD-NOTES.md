# Starlight Hollow godot-alpha.11.118 - build notes (piece 666)

Build folder: `StarlightHollow-11.118-2026-12-28` (stamp `build/StarlightHollow-11.118-2026-12-28`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.118-2026-12-28`, ally zip
`C:\Users\error\Desktop\StarlightHollow-ally-11.118.zip`).

## Source

- Commit `1157c34cb1b9ce6d1fe79a93c619c84f33a9b79f` on `godot-development`, tree clean, pushed.
- That commit is the 11.118 tree with the piece 666 fix on top (`1157c34`); the gate ran on
  this exact commit in the clean build clone `build/starlight-build-11.118` (`core.autocrlf=false`),
  reset from `e9a5f10` to `1157c34` before the run (`gate-clone.txt`).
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

Nothing else in the game changed: 11.118 = 11.117 + the rows above. No shipped asset,
threshold, budget or timeout was changed. One probe changed: `godot/tools/qa/qa_opening_loop.gd`
(57 changed lines: the 657/659 `WORDS_ARRIVAL` print trace, the caption-state watcher and one
reworded check message). Logging only: no check added or removed, and the 22.2 ms payoff
budget is the same. The 666 commit changed no probe. 652 (Cove jetty) was already in 11.117.

Why the hoop fix: in 11.118's first full gate (at `e9a5f10`, recorded in
`docs/qa/665-build-11.118.md`) `flicker` was 63 checks / 2 failures. `qa_458_flicker.gd`
flags a pair of same-place renderables whose global basis differs by less than 0.02. In the
unlit state both hoops used the same cached `TorusMesh` at the same origin and were scaled to
0.001, so their bases matched to 0.0014. With 0.905 the two hoops use different cached
meshes (`ring:0.905:0.090` and `ring:0.90:0.090`) and the mesh-array hash differs; the lit
state still differs by 1.414. Measured: `qa_458_flicker` 63 checks / 0 failures (49 s).

## Gate

`docs/qa/665/scripts/gate-665.sh`, clean clone `build/starlight-build-11.118` reset to `1157c34`, 2026-12-29 09:03:56 - 09:53:18 UTC.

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
the clone `build/qa/665-gate/`; the summary is `logs/suite-summary.txt`. The 665 red-run flicker
log is kept as `docs/qa/665/logs/gate-flicker-665-red.log`; the green `1157c34` log is
`docs/qa/665/logs/gate-flicker.log`.

## Export and pack

`bash docs/qa/665/scripts/export-665.sh` at 09:54:33 - 09:54:55 UTC (`export.log` holds `head`,
`GATE OK` and `Built`; the `PACK OK` line is at `export-console.log:2284`, the full console
transcript):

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

All runs: 1200x690 windowed unless noted, pack SHA-256 `54f06eb6...fc827`. The logs of
these 666 packed runs are kept in `docs/qa/665/logs/666-run/`; the top-level
`words-*.log` and `payoff-*.log` hold the 668 quiet-host repeats.

| Step | Run | Exit | Result |
|---|---|---|---|
| boots | headless (`--headless`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 27 s, stderr 0 B, version `godot-alpha.11.118` |
| boots | window | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 47 s, stderr 0 B, 9 stills written |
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
| words run 2 (`qa_opening_loop`) | shown | - | - | 38.53 | 19 | - | 477 |
| payoff on 1 | shown | 16.76 | 17.66 | 24.79 | 2 (of 53) | 53 | 630 |
| payoff no-ring 1 | hidden | 22.21 | 32.73 | 34.63 | 17 (of 41) | 41 | 477 |
| payoff on 2 | shown | 23.00 | 33.67 | 33.75 | 18 (of 39) | 39 | 472 |
| payoff no-ring 2 | hidden | 28.61 | 34.67 | 257.90 | 16 (of 37) | 37 | 470 |

`PAYOFF_COST` (CPU cost of the payoff step, from words run 1): write 0.00, lit 0.05, audio
0.39, line 19.24, guide 0.02 ms.

666 runs on 29 December: only payoff on 1 was on a quiet host (average 16.76 ms = the cap,
p95 17.66, worst 24.79, 2 of 53 lit frames over). The three ring-off / repeat runs were slow
across the whole window (averages 22.21 - 28.61 ms, p95 32.73 - 34.67, 16 - 18 lit frames
over, one 257.9 ms hitch), so that day the pair did not isolate the ring.

**668 quiet-host result** (same EXE and pack hash, 10:38 - 11:15 UTC on 29 December). A run
counts as quiet when the whole-window average and p95 are in line with the 666 quiet run
(avg 16.76, p95 17.66); runs slow across the whole window were repeated.

| Run (668) | Ring | Avg ms (all) | p95 ms | Worst ms | Over 22.2 ms (lit) | Lit samples | All samples |
|---|---|---|---|---|---|---|---|
| payoff on 1, try 1 | shown | 16.87 | 21.08 | 24.45 | 1 (24.4) | 53 | 630 |
| payoff on 1, try 2 | shown | 16.88 | 19.18 | 24.03 | 2 (24.0, 23.6) | 53 | 629 |
| payoff on, solo 1 | shown | 16.79 | 18.22 | 23.93 | 2 (23.9, 22.6) | 54 | 630 |
| payoff on, solo 2 | shown | 16.94 | 20.81 | 24.62 | 2 (24.6, 23.6) | 53 | 629 |
| payoff no-ring, solo 1 | hidden | 16.79 | 18.73 | 23.47 | 1 (23.5) | 54 | 630 |
| payoff no-ring, solo 2 | hidden | 16.82 | 18.23 | 23.91 | 2 (23.9, 22.6) | 53 | 629 |
| words run 1, try 1 | shown | - | - | 24.19 | 2 (24.0, 24.2) | - | 623 |
| words run 1, try 2 | shown | - | - | 23.99 | 1 (24.0) | - | 630 |

Repeated because they were slow across the whole window (not used for the answer): noring 1
try 1 avg 22.92, noring 1 try 2 avg 23.24, on 2 try 1 avg 22.41, on 2 try 2 avg 22.72,
noring 2 try 1 avg 22.90, noring 2 try 2 avg 22.17, words run 2 try 1 max 40.00 (20 over),
words run 2 try 2 max 34.12 (17 over); all p95 31 - 35 ms. Quiet runs are logged in
`docs/qa/665/logs/` (`payoff-on-solo.log` = solo 2, the solo logs of runs 1 and 2 of the
other ring state, `payoff-on1.log`, the words logs) and in `668-try1/`, `668-try2/`,
`668-solo/`; solo no-ring 1 is recorded in `packed-console.txt` (`worst=23.47 over=1
lit_samples=54`).

**Answer: 660's ring does not push the lit payoff frame over 22.2 ms by itself.** With the
ring hidden the worst lit frame is 23.47 ms (1 of 54 over by 1.27 ms) and 23.91 ms (2 over);
with the ring shown the quiet runs read 24.45 (1 over), 24.03 (2 over), 23.93 (2 over), 24.62
(2 over) and 23.99 / 24.19 in the words probe (1 / 2 over). In the paired solo runs the ring
costs 0.02 ms on the worst frame (23.93 shown vs 23.91 hidden); across all quiet runs it adds
about 0 to 1.0 ms. The miss of 22.2 ms (by 1.3 - 2.4 ms) is there with the ring hidden too,
so cutting the ring would not clear the check. No code was changed; the budget was not moved.
Caveat: `QA665_HIDE_RING=1` hides every new 660 mesh (ground ring and both halo hoops) but
keeps 660's brighter shared gold material on the socket, so the hidden run is not an exact
pre-660 frame. 660's own before/after pair (21.50 ms baseline vs 24.36 / 24.06) suggested
about 2.5 ms; the clean pair here does not repeat that size.

The lit payoff frame check is not a gate entry: `qa_opening_loop.gd` is not in
`godot/tools/qa/run_suite.sh` (125 entries) and no gate log contains it. Its record across
builds (budget 22.2 ms, never moved): 11.115 packed 1200x690 21.35 ms / 0 over; 11.115 packed
1280x720 24.17 ms / 1 over (red); 11.117 packed run 1 22.68 ms / 1 over (red), run 2 36.44 ms /
19 over (red, host-slow across the window); 11.118 packed red in 6 of 6 runs, the quietest
run 2 lit frames over (24.8, 22.9 ms).

Truth for the ally: on a quiet host the lit payoff frame reaches about 23.9 - 24.6 ms (1 - 2
frames over 22.2 ms), and 23.5 - 23.9 ms with the ring hidden; on a loaded host it is worse.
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
  SHA-256 are written by the script to `docs/qa/665/logs/zip-console.txt` and `zip-sha.txt` (the
  folder does not carry them), with `reseal-sha-stamp.log`, `reseal-sha-desktop.log`,
  `reseal-diff.txt`, `reseal-seal-check.log` in the same place.
- 668 (after the 667 audit): notes, credits header, record and payoff result corrected; the
  reseal ran again and copied `BUILD-NOTES.md`, `CREDITS.md`, `logs/build-11.118-record.md` and
  `logs/668-notes-fix-record.md` into the stamp and Desktop folders, remade `SHA256SUMS` in
  both (40 OK in each, `diff -rq` 0 lines, `seal_check.ps1` exit 0), and rebuilt the zip from
  the corrected Desktop folder (44 entries). The EXE and every data file, licence and log are
  byte-identical to the 666 seal; only the documents listed in `docs/qa/668-build-11.118-notes-fix.md`
  changed. Final zip bytes and SHA-256: `docs/qa/665/logs/zip-console.txt`, `zip-sha.txt`.

## Proven / not proven

Proven on this tree (`1157c34`), on this machine:
- Gate 125 entries, 5158 pass lines, 0 fail, exit 0, SUITE PASSED, tree clean.
- Export from that gate result: GATE OK, PACK OK 2256/2256, EXE 208,638,144 bytes, SHA-256 `54f06eb6...fc827`.
- Packed EXE: boots headless 37/0, windowed 38/0, OpenGL fallback exit 0; 659 hold 24/0; 652 jetty 18/0;
  ending 69/0 to card and title; plinth lit/unlit 6/0; Words stall trace and hold 13/0.

Not proven / open:
- The lit payoff frame budget (22.2 ms), a probe-only check (not a gate entry), is still missed on
  a quiet host: 23.9 - 24.6 ms with the ring (1 - 2 lit frames over), 23.47 and 23.91 ms with
  the ring hidden (1 - 2 over). It fails in every packed run of 11.118, quiet or loaded.
- Exact ring cost: 0.02 ms in the paired solo runs (shown 23.93 vs hidden 23.91 ms), about 0 to
  1.0 ms across all quiet runs; the hidden run keeps 660's brighter socket material, so it is
  not an exact pre-660 frame.
- No human play session, no handheld or low-end machine, no real audio device (Dummy driver), no controller.
- 663 / 663b are not in this build.
