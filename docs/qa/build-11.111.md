# Pieces 636–637 — `godot-alpha.11.111`: gate red in 636 (`finds`), GREEN in 637

27 December 2026 UTC. Branch `godot-development`. Start HEAD of 636
`2dea250d5bfdfcfb0e227bd207a07b1b4f5b7616`, start HEAD of 637
`710ecffd03f92d1e24253348f7072d522123d040` (= origin; tracked tree clean, the
four old untracked `.uid` probe files left alone). `godot/VERSION` in the main
repo stayed `godot-alpha.11.75` before and after (the stamp existed only in
the gate clones). Evidence: `docs/qa/636/`, `docs/qa/637/`; 637 record
`docs/qa/637-finds-hold.md`.

**STATUS after 637: GATE GREEN, NOT YET BUILT — the export is the next turn.**
The 124-entry gate on the stamped tree **`b17c561821f5d958ed08f89cac2e98cae6f74a21`**
(`554504d` + the `godot-alpha.11.111` stamp, local clone only) exited **0**,
`SUITE PASSED`: 124 entries / 5,075 pass lines / 0 fail lines / tree clean,
19:29:46–20:12:24 UTC (42 min 38 s). `finds` **83 checks / 0 failures**.
No export, no PACK check, no boots, no stills, no sealed probes
(`scripts/probes.sh` not run), no seal, no ally zip in this turn. The Desktop
is unchanged: `StarlightHollow-11.110-2026-12-27` and ally zips 11.94–11.110;
11.110 was **not** moved to `build/old-builds/`. The stamped clone
`C:\Users\error\freebuff\build\starlight-build-11.111` is kept for the export.

## 637 — `finds` hold: cause, probe fix, green gate

Start HEAD `710ecff` (= origin, tracked tree clean). One file changed,
`godot/tools/qa/qa_238_secrets.gd` (commit `554504d`, +40/−3, pushed, docs
only in this commit): the hold loop and the glide flight put a key down again
when the engine drops it on a desktop focus-out. No game file, bar, check or
gate expectation changed. Five of five windowed `finds` runs green (83/0
each). Full record: `docs/qa/637-finds-hold.md`.

| item | value |
|---|---|
| Cause (to a line) | Godot 4.7.2 `scene/main/scene_tree.cpp`, `SceneTree::_notification`: `NOTIFICATION_APPLICATION_FOCUS_OUT` → `Input::release_pressed_events()`; `found_secret._process` reads `explorer.zap_held()` (`explorer.gd:1650` → `Input.is_action_pressed("zap")`), so `hold` decays and `hold >= 1.0` never fires |
| Game change | none — engine stuck-key safeguard; a held find must decay while the window is unfocused |
| Probe fix | `554504d2c0dea95b2af5b88260e99f440b24adbc` (pushed): hold loop polls `node.holding()` / `node.hold`, re-presses `E`, waits up to 600 physics frames for the lift; `_flight` re-presses `W` / `SPACE`; prints `S238_HOLD … represses=N`, `S238_FLIGHT … rekeys=N` |
| 5 windowed runs | 83 checks / 0 failures ×5, exit 0, stderr 0 B; focus-out notices 2/1/1/0/0, none inside a hold or flight; re-press proven by diagnostics (`represses=1` → `taken=true`) |
| Clone / stamp (not pushed) | clone at `554504d` → stamp `b17c561821f5d958ed08f89cac2e98cae6f74a21` (`docs/qa/637/logs/`) |
| Gate | **124 entries / 5,075 pass lines / 0 fail lines / exit 0 / `SUITE PASSED` / tree=clean** (`docs/qa/637/gate/`, 125 files) |
| `finds` in the gate | 83 / 0, 100 s, no focus-out notice in the log |
| Other key entries | `third_person` 54/0, `bridge_cross` 8/0 `cam_jump=0.04`, `version_stamp` 9/0, `first_sixty` 23/0, `quest_campaign` 0 failures, `exit_audio` 3/0 |
| Known reds | five declared up front, sealed-EXE probes, not gate entries, not run |
| Export / seal / Desktop | not run / not done / unchanged |

One first gate attempt (started 19:25:02 UTC) was cut off by a computer
disconnect after 7 logs; that partial folder was deleted and not counted.

## Step 0 — piece 636: the gate was red (`finds`)

`godot/VERSION` in the main repo stayed `godot-alpha.11.75` before and after
(the stamp existed only in the export clone). No game file was changed in
this piece; this was a build turn only. Evidence: `docs/qa/636/`.

**STATUS after 636: NOT BUILT, NOT DELIVERED — the gate on the stamped tree is red.**
Rule of the routine: if the gate is not green, stop and record what failed
instead of shipping. The 124-entry gate exited **1**
(`SUITE FAILED: 1 script(s)`): **`finds` (`qa_238_secrets.gd`) fails, 83
checks / 5 failures** on the `find-words-shade` find: the held hand did not
take it. No export, no PACK check, no boots, no stills, no sealed probes
(`scripts/probes.sh` not run), no seal, no ally zip. The Desktop is
unchanged: `StarlightHollow-11.110-2026-12-27` and ally zips 11.94–11.110;
11.110 was **not** moved to `build/old-builds/`.

## 0. Step 1 — the two 634 record fixes (done first, committed and pushed)

Commit **`2dea250`** (`635g: apply 635 audit fixes — 634 record milestone level
and frame-cost numbers`), 4 files, 45 insertions / 17 deletions, pushed to
`origin/godot-development` before the build clone was made. No game code was
changed by this commit (`godot/tools/audio/render_634_clips.mjs` is a QA clip
renderer, not game code).

1. **Milestone level (`docs/qa/634-loop-juice.md` §2 and the master-level
   table).** The record now says a milestone plays **only** the `milestone`
   clip at **−27.00 dBFS** on the zone sound's effects player; the "low
   FunAudio chime at −3.0 dB" never plays (`_play_chime` never receives
   `MILESTONE_NOTES`; the pre-warm at `fun_pass.gd:229` and the `-3.0` branch
   at `fun_pass.gd:1086` never run). The owner's decision is recorded: the
   milestone stays one soft clip, no extra chime. **Re-rendered:**
   `docs/qa/634/audio/634-after-milestone.wav` is now rendered from the
   `j634-after-milestone.wav` buffer alone — peak **−27.00 dBFS**, RMS
   −37.49 dBFS, 0.520 s (renderer: `render_634_clips.mjs` milestone line
   changed to the clip only; the other 8 clips re-rendered byte-identical:
   `git status` showed only `634-after-milestone.wav` changed). The record
   notes the old file (−17.84 dBFS) mixed the unused `fun_chime_low` buffer
   at −3.0 dB and was 9.2 dB louder than the game. The synthetic all-at-once
   row (−15.81 dBFS) still uses the real `milestone` clip and is unchanged.
2. **Frame cost (`docs/qa/634-loop-juice.md` §4 and the 634 line in
   `MISSION_STATE.md`).** "delta ≤ 0.2 ms" and "no event frame more than about
   0.5 ms off idle" are deleted. The real numbers now written: event frames
   **15.86–18.55 ms**; the bridge take event frame (18.11 ms) is **+1.59 ms**
   over its own idle mean (16.52 ms); before/after idle means differ by
   **1.5–4.4 ms** (market 13.96→18.34, bridge 13.98→16.52, cove 16.65→15.20);
   **8 non-event frames of 871 over 22.2 ms, max 24.57 ms** (market idle 1,
   max 22.41; market hit 1, max 24.57; bridge take 6, max 24.49); no event
   frame over 22.2 ms. The framing is kept: nothing here shows a frame cost
   from the juice, the 45 fps floor still holds, and a sub-millisecond delta
   would need a before/after run at the same idle pacing.

The 635 audit line at the top of `MISSION_STATE.md` still says "both
must-fixes are pending" as of its own date; the 634 line below it now carries
the corrected numbers.

## 1. Clone, stamp and pre-import

- Fresh local clone `C:\Users\error\freebuff\build\starlight-build-11.111`,
  `git -c core.autocrlf=false -c core.eol=lf clone --shared -b
  godot-development`, `core.autocrlf=false` and `core.eol=lf` set in the
  clone's own config. HEAD **`2dea250d5bfdfcfb0e227bd207a07b1b4f5b7616`**,
  `godot/VERSION` = `godot-alpha.11.75`, status empty
  (`docs/qa/636/logs/clone.log`, `clone-head.txt`, `clone-state-before.txt`).
- Local stamp commit (not pushed): **`2a173a7ac791cbfb776119f2abfcb4bc623fa185`**
  (`logs/stamp-sha.txt`) = `2dea250` + `godot/VERSION` = `godot-alpha.11.111`
  and `godot/project.godot` `config/version="godot-alpha.11.111"`. Two files,
  two lines (`logs/stamp-stat.txt`, `logs/stamp.diff`).
- Pre-import `--headless --path godot --import` in the clone, 17:53:45–17:55:42
  UTC, exit 0 (`logs/preimport.log`, `preimport-start.txt`, `preimport-end.txt`);
  then `git reset --hard HEAD`.
- Six untracked import artifacts were generated, removed and added to the
  clone's `.git/info/exclude`: `qa_617_stills.gd.uid`, `qa_623_stills.gd.uid`,
  `qa_623d_pickups.gd.uid`, `qa_629_movement.gd.uid`, `qa_634_audio.gd.uid`,
  `qa_634_juice.gd.uid` (`logs/clone-untracked.txt`). `git status --porcelain`
  in the clone: empty before the gate (`logs/gate-status-before.txt`, 0 B)
  and empty after the gate (`logs/gate-status-after.txt`, 0 B).

## 2. Gate suite (stamped tree `2a173a7`) — RED

One run, `qa.ps1 -Godot <main toolchain 4.7.2 console> -Out
build/qa/636-gate` in the clone, 17:56:10–18:46:12 UTC (50 min 2 s;
`logs/gate-start-utc.txt`, `logs/gate-end-utc.txt`, `logs/gate-console.log`).
All 124 per-test logs + summary kept in `docs/qa/636/gate/` (125 files):

```
suite run 2026-12-27 18:46:11 UTC
commit=2a173a7ac791cbfb776119f2abfcb4bc623fa185
tree=clean
entries=124
pass-lines=5070
fail-lines=0
exit=1
verdict=SUITE FAILED: 1 script(s)
```

| run | commit | entries | pass lines | fail lines | exit | verdict |
|---|---|---|---|---|---|---|
| Gate in clone | `2a173a7a` | 124 | 5,070 | 0 (see note) | **1** | **SUITE FAILED: 1 script(s)** |
| `finds` rerun alone (windowed, same stamped clone tree, D3D12 1280x720) | `2a173a7a` | 83 checks | 83 PASS | 0 | **0** | `QA qa_238_secrets: 83 check(s), 0 failure(s), 140 s` |

Console summary: **123 entries `ok`, 1 entry `FAIL finds (exit=1 failures=5
error-lines=0)`**, `gate-exit=1`. Recounted from the 124 kept logs: 124
`*.log` files, **5,070 `^PASS` lines, 0 `^FAIL` lines** — the failing checks
are printed by `qa_base._check` as `ERROR: FAIL: …` (through `push_error`),
not as lines starting with `FAIL`, so `fail-lines=0`; the runner still failed
the entry on its exit code 1 and its `5 failure(s)` summary line.

ERROR lines: 14 logs with `^ERROR` lines, 9 exit-time `resources still in use
at exit` leak logs, 15 logs with the `ObjectDB instances were leaked at exit`
WARNING (11.110 gate: 19 / 15 / 23). `SCRIPT ERROR` only in `guard_fixture`
(deliberate). 0 failures outside `finds`.

Key entries that passed:

- `version_stamp`: **9 PASS / 0 failures** (`godot/VERSION` reads
  `godot-alpha.11.111`; VERSION / project.godot / running engine agree).
- `bridge_cross`: **8 checks / 0 failures**, `CROSS along_start=7.0
  along_end=-6.1 frames_on=76 y_min=-1.62 y_max=-1.26 lateral=0.02 step=0.10
  cam_jump=0.04 fell=false` (same as 11.110).
- `third_person`: **54 checks / 0 failures** (11.110: 53/0; 631 added the
  tap-landing camera check — 54 as expected).
- `first_sixty`: 23 PASS / 0 failures; `FIRST_SIXTY: seconds=59.85
  frames=3591 reached=40/40 interactions=33 per_minute=33.1 max_gap=4.3`.
- `quest_campaign`: 0 failures. `exit_audio`: 3 checks / 0 failures.

**The five declared known reds are not gate entries and were not run:** they
are sealed-EXE probes, and no 11.111 EXE was built. Not run: `scripts/probes.sh`
and every sealed probe (`qa_first_fifteen` 21/7, `qa_opening_loop` 7/2,
`qa_331_perf` 7/1, `qa_331_stills` 24/1, `qa_356_cove_check` 90/1,
`qa_372_market_check` windowed, `qa_bridge_cross`, `qa_541_cam_occluders`
windowed, the stills, `island_hours_smoke` from the sealed EXE). So the two
probe-trust checks requested for this build — the `PROBE_BIN_RUNNER` header
prints the pack hash, and the `--main-pack` branch reports `mode=main-pack` —
are **not proven end to end in this turn**; they wait on a build.

## 3. The failure: `finds` (`qa_238_secrets.gd`) — `find-words-shade`

Gate log: `docs/qa/636/gate/finds.log` (lines 324–337 and 470–505).

```
S238_PROMPT flag=find-words-shade gap=1.80 prompt='✦  Hold to look'
PASS: At 1.8 m the find-words-shade find asks for a hold ('✦  Hold to look')
PASS: The line stays short (4 words)
PASS: A tap does not take the find-words-shade find
QA focus-out ignored (--qa-no-focus-pause)
ROUTE_RUN reset
S238_CHIME flag=find-words-shade playing=false length=0.00
...
ERROR: FAIL: A held hand takes the find-words-shade find
ERROR: FAIL: The save holds find-words-shade
ERROR: FAIL: The save file on disk holds find-words-shade
ERROR: FAIL: The find-words-shade find leaves the ground
ERROR: FAIL: The find answers with the chime (0.00 s, playing=false)
QA qa_238_secrets: 83 check(s), 5 failure(s), 133 s
```

- **Check:** `qa_238_secrets.gd:139` — `_check(bool(node.taken), "A held hand
  takes the %s find")`. The probe holds `KEY_E` and steps up to 120 physics
  frames (2 s); the lift fires at 0.8 s of hold (`found_secret.gd`
  `HOLD_TIME = 0.8`), and the chime is read on the frame `taken` becomes true.
  The five failures are one event: the held press did not lift the find.
- **Only the words find failed.** The other five finds in the same run
  (meadow rock, market stall, falls wind, peaks cairn, cove pool) took with
  the same hold and chimed `playing=true length=0.55`; the cove find right
  after the words failure took normally.
- **A desktop focus-out arrived inside the hold.** The log prints `QA
  focus-out ignored (--qa-no-focus-pause)` between the tap check and the
  `S238_CHIME` line; the same notice appears twice in this log (line 106 in
  the market find, line 335 in the words hold) and in three other gate logs
  (`aim_491`, `audit581_captions`, `first_guide`, all green). 624f's
  `finds.log` has no focus-out line at all.
- **Nothing in this code path changed since 11.110.** `git diff --stat
  66783df..2dea250` for `godot/world/adventure/found_secret.gd`,
  `godot/player/explorer.gd` and `godot/tools/qa/qa_238_secrets.gd` is empty;
  the only path file changed is `godot/tools/qa/qa_base.gd` (+47 lines,
  `_report_bin()` only). 634 touched `hud.gd`, `fun_pass.gd`,
  `adventure_sound.gd`, `island_runtime.gd`, `meadow.gd` (milestone signal and
  sound) and `lesson_station.gd` (sound generators); none of them is in the
  find's hold/lift path (`found_secret._process` / `holding()` / `_lift()`).
- **Not reproduced: rerun on the same stamped clone tree passed.** Standalone
  windowed D3D12 1280x720 run of `qa_238_secrets.gd` on the clean stamped
  clone (`docs/qa/636/probes/finds-rerun.log`, `-stderr.log` 0 B): **exit 0,
  83 checks / 0 failures, 140 s, all six chimes `playing=true length=0.55`**.
  That rerun also logged two focus-out notices, but not during the words hold
  (line 328, before the still). 11.110's gate read `finds` 83 / 0.
- **Cause not proven to a line.** The failing run's only unusual event is the
  focus-out during the hold. The entry is windowed, ran 41st of 124 under the
  full suite, and passed alone. It looks like a timing/focus flake of this
  windowed probe, not a regression from 634 — but the gate was red, and the
  rule is stop on any red that is not a declared known red. No probe, bar or
  game file was changed.

## 4. What went in since 11.110 — NOT in any build

Range `0f4b0c9..2dea250` (from the 11.110 delivery docs commit to this
turn's start HEAD): 11 commits, `379 files changed, 84,972 insertions(+),
28 deletions(-)`; 21 non-docs files changed (code, probes, `scripts/probes.sh`,
`MISSION_STATE.md`). None of it is in a built EXE; the Desktop build stays
11.110.

Commits (newest first): `2dea250` 635g record fixes, `99b1253` 635 audit of
634, `2eb7c4b` 635 pack-aware `PROBE_BIN`, `20b510e` 634g audit of 632/633,
`4a8b82b` 634 loop juice, `0f27611` 632 perf measurement, `fc015a8` 633 probe
trust, `4a6463c` 632 look pass, `088468e` 631 tap-landing camera check,
`6d7cbd5` 624g audit of 11.110.

What a player would notice, all from the pieces' own records (not
re-measured in this turn):

- **634 loop juice (`4a8b82b`, `docs/qa/634-loop-juice.md`):** a pickup now
  plays a new soft low `pickup` clip (−26.60 dBFS, 0.34 s) with the FunAudio
  chime 3.5 dB quieter, and the HUD chip pre-bumps on the take frame; every
  fifth pickup of a visit plays the new soft `milestone` clip (**−27.00 dBFS,
  the only sound of the milestone — no chime**, per the corrected record) with
  a wide gold ring and a `✦ N!` badge; the FunPass hit answer is a soft
  220→165 Hz clip (−24.00 dBFS) and the lesson-station tones and solve chime
  are soft low tones (−25.00 / −27.00 dBFS); the 628 shot pair is unchanged
  (guard 36/0). Loudest real moment drops from −3.80 dBFS (hit) to −18.36 dBFS
  (hit moment); the synthetic all-at-once sum is −15.81 dBFS. Frame cost: no
  frame cost shown, event frames 15.86–18.55 ms, 8 non-event frames of 871
  over 22.2 ms (max 24.57 ms) — the corrected §4 numbers.
- **633 probe trust (`fc015a8`, `docs/qa/633-probe-trust.md`):** no player
  change. `qa_372` jar gap now a 3D swept measure (nearest 0.1765 m to
  `SpireFoot`), `qa_541` waits for the occluder refresh, probe logs carry
  `PROBE_BIN` with pack and engine hashes; `scripts/probes.sh` hashes the
  sealed EXE and engine.
- **632 look pass (`4a6463c`, `docs/qa/632-look-pass.md`):** the 170-09 boot
  still camera steps back 2.0 m (7.8 → 9.8 m, same fov 72 and aim) so the
  Cove plate is not cut by the frame top; the 625 items are re-checked
  unchanged (slim spire, beacon 11.0 m behind the gate, gate crest halos, beam
  centre ground+3.52, Cove close-up pine moved, crown filler clump). 632 perf
  (`0f27611`, `docs/qa/632-perf-11.110.md`): 11.110 does not measurably cost
  more frames than 11.109 at bridge, market or Cove on this machine; this is
  not an Ally number.
- **631 (`088468e`, `docs/qa/631-tap-landing-camera.md`):** one new check in
  `qa_third_person` for the tap-landing camera (53 → 54 checks) and
  `qa_feel` jump read; no game change.
- **Carried from 11.110's record, not re-measured:** the 625 look pass
  (`docs/qa/625-look-pass.md`) and the 629/630 feel numbers
  (`docs/qa/629-movement-feel.md`, `docs/qa/630-stop-feel.md`): start 90 % in
  83 ms over 0.325 m (was 117 ms / 0.451 m), stop 67 ms over 0.157 m (was
  117 ms / 0.318 m), tap jump 1.045 m / 683 ms to full hold 1.747 m /
  1,017 ms (was tap 2.980 m / 1,467 ms), glide-held 1.747 m / 1,917 ms,
  launch 7.40 m/s, top speed 6.80 m/s.

## 5. Files, hashes, delivery

| item | value |
|---|---|
| Clone stamp commit (not pushed) | `2a173a7ac791cbfb776119f2abfcb4bc623fa185` |
| Gate | 124 entries / 5,070 pass lines / 0 fail lines / exit 1 / SUITE FAILED: 1 script(s) (`finds`) / tree clean |
| PACK / EXE / zip / seal | not run (stopped at the red gate) |
| Desktop | unchanged: `StarlightHollow-11.110-2026-12-27` + ally zips 11.94–11.110; 11.110 not moved |
| Evidence | `docs/qa/636/` (`gate/` 124 logs + summary, `logs/`, `probes/` finds rerun, `scripts/`) |

Main repo `godot/VERSION` remains `godot-alpha.11.75`.

## 6. Known reds declared up front (sealed EXE probes — not run)

- `qa_first_fifteen` 21 checks / 7 failures
- `qa_opening_loop` 7 checks / 2 failures
- `qa_331_perf` 7 checks / 1 failure
- `qa_331_stills` 24 checks / 1 failure
- `qa_356_cove_check` 90 checks / 1 failure

None of these was the red. The red was the gate's own `finds` entry (83
checks / 5 failures, exit 1), which is not a declared red.

## 7. Not proven

- **No 11.111 build exists.** No export, PACK guard, EXE hash, zip hash,
  seal, Desktop folder, boots or stills for 11.111.
- **No sealed probe run.** `scripts/probes.sh` was not run against any
  sealed EXE; the `PROBE_BIN_RUNNER` pack-hash header and the `mode=main-pack`
  branch (fixed at `2eb7c4b`) remain unproven end to end.
- **The `finds` failure is not root-caused.** One gate failure with a
  desktop focus-out inside the words hold; one clean rerun of the same
  probe on the same stamped tree (83/0). Whether a focus-out can drop the
  held input or the lift in a windowed run is not proven.
- **No hand play, no ROG Ally, no real pad or touch, no sound checked by
  ear** (and the 634 sounds were never heard by a person).

## 8. State

- Main repo, `godot-development`: start `2dea250` (635g record fixes,
  pushed), then this record, `docs/qa/636/` and the `MISSION_STATE.md` /
  `HANDOFF.md` checkpoint lines, committed and pushed (docs only). HEAD =
  origin after the push; tracked tree clean.
- Clone `C:\Users\error\freebuff\build\starlight-build-11.111` deleted after
  this record; no StarlightHollow or Godot process left running.
- `godot/VERSION` in the main repo remains `godot-alpha.11.75`.
- Desktop unchanged: `StarlightHollow-11.110-2026-12-27` is still the only
  playable build; `StarlightHollow-11.110-2026-12-27` was not touched.

## 9. Next step

1. Decide on the `finds` red: either rerun the full 124-entry gate on the same
   stamped tree (the standalone rerun is 83/0, which points to a windowed
   focus/timing flake), or first make the find-hold probe (or the game's
   focus-out handling) robust against a focus-out during a hold, then gate
   again.
2. When the gate is green on a stamped `godot-alpha.11.111` tree, rebuild
   11.111: export, boots, `scripts/probes.sh` once against the sealed EXE
   (check `PROBE_BIN_RUNNER` pack hash and `mode=main-pack`), seal, zip,
   Desktop swap, move 11.110 to `build/old-builds/`.
