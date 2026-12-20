# Piece 480 — independent audit of build godot-alpha.11.78

Date: 20 December 2026. Branch `godot-development`, start HEAD = origin =
`78c6093` ("479: record the godot-alpha.11.78 Windows build"), tree clean.
Read-only audit: no game code, asset, probe, test or build was changed. This
record is the only file added to the main repo. The build was not rebuilt,
re-exported, replaced or removed; nothing on the Desktop was written, moved or
deleted.

Build under audit: the fresh clone
`C:\Users\error\freebuff\projects\starlight-build-11.78` at stamp commit
`534fdad30ffa7932cea97c7e4aa24ab465298786` (parent `c5b8868`, diff of the stamp
commit is `godot/VERSION` and `godot/project.godot` only), and its Desktop copy
`C:\Users\error\Desktop\StarlightHollow-11.78\` and
`StarlightHollow-ally-11.78.zip`.

## Verdicts

1. **PASS** — the sealed EXE, versions, seal and zip match the 479 record.
2. **PASS** — the Desktop holds exactly one Starlight build (11.78 folder and
   its zip); 11.76 and 11.77 are gone; nothing else on the Desktop changed today.
3. **PASS** — own suite on the clean clone tree: `commit=534fdad…`, `tree=clean`,
   91 / 4,455 / 0, exit 0, `SUITE PASSED`, baseline matched.
4. **PASS** — 2,250 allowlist rows; the six Paper Boat rows and four Moss Keeper
   rows are in the committed main file at `78c6093`; own pack guard on the
   sealed EXE: `PACK OK entries=2250 allowlisted=2250 unexpected=0 missing=0
   forbidden=0`.
5. **PASS WITH CORRECTION** — the 6-instance warning is true in 11.78 and absent
   in 11.77, but it is not new to the project: it is the known intermittent
   audio exit-teardown warning, documented since at least build 11.53. Own
   `--verbose` run shows 3 `AudioStreamWAV` + 3 `AudioStreamPlaybackWAV`
   (reference count 1 each). A second run of the same sealed EXE was clean.
6. **PASS WITH NOTE** — all 29 stills read: the wheel, both boats and Moss in
   Meadow, Grove and Hollow; she is on the ground, off the trail, faces the
   arriving child, and nothing is half behind a prop or lost in shadow. The
   close-ups are stamped-tree probes, not views from inside the exported EXE.

## 1. Build claim (item 1)

Own commands on the Desktop copy and the clone seal:

| Check | Record claim | Own result |
|---|---|---|
| `StarlightHollow.exe` size | 211,202,864 B | 211,202,864 B |
| `StarlightHollow.exe` SHA-256 | `3703c5297d2e3854f68d77475cbace8cb109ad98a1537b995b2c381d2300e647` | same (`sha256sum` of the Desktop EXE) |
| Version | `godot-alpha.11.78` | `BUILD.txt` line 1; sealed headless boot prints `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.78 renderer=forward_plus`; own clone `version_stamp` log prints `PASS: VERSION and the running engine agree (godot-alpha.11.78 vs godot-alpha.11.78)` |
| `sha256sum -c SHA256SUMS` | 19/19 OK | 19/19 `OK`, exit 0 |
| Folder | 20 files, 211,381,322 B | 20 files, 211,381,322 B |
| Ally zip size | 135,103,780 B | 135,103,780 B |
| Ally zip SHA-256 | `795c7becd8cdb060e6e856f6b15577f5cf6c20120eab2777008e206894b898c2` | same |
| Zip contents | 20 entries, sizes match stamp | 20 entries, forward slashes, listed sizes match the folder; sum 211,381,322 B |

`BUILD.txt`: `godot-alpha.11.78` / `StarlightHollow.exe` / `211202864 bytes` /
`2026-12-20 12:45 UTC`. The shipped `logs/` hold the stdout logs
(`headless.log`, `window.log`, `gl-fallback.log`, `build.log`, `suite-summary.txt`);
the stderr files are in the clone boot folder, not on the Desktop.

## 2. Desktop (item 2)

- Desktop entries (excluding `.` and `..`): **25**, the same count as the 479
  record. Only two Starlight entries exist: `StarlightHollow-11.78\` and
  `StarlightHollow-ally-11.78.zip`.
- `ls /c/Users/error/Desktop/*11.7[67]*` → no such file: the 11.76 and 11.77
  folder and zips are gone.
- Entries with a modification time on 20 December 2026: only the Desktop folder
  itself (04:54, from removing the old build), `StarlightHollow-11.78` (04:54)
  and `StarlightHollow-ally-11.78.zip` (04:54). Every other entry keeps its older
  date. Own `sha256sum -c` and reads do not change timestamps.

## 3. Gate (item 3)

Own full suite in the clean clone tree at `534fdad` (no file in the clone is
tracked-changed; the stamp commit is the one the build was cut from; the main
tree at `78c6093` differs from `c5b8868` by `docs/qa/479-build-11.78.md` only):

`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Godot <main toolchain Godot 4.7.2 console EXE> -Out build/qa/480-audit`
(log `godot/build/qa/480-suite-console.log`, summary
`godot/build/qa/480-audit/suite-summary.txt`):

- suite run **2026-12-20 13:27:39 UTC**
- `commit=534fdad30ffa7932cea97c7e4aa24ab465298786`
- `tree=clean`
- `entries=91`
- `pass-lines=4455` (baseline 4,455)
- `fail-lines=0`
- `exit=0`
- `verdict=SUITE PASSED`

Own recount of the 91 logs: 91 `*.log` files, 4,455 `^PASS` lines, 0 `^FAIL`
lines; console `ok` lines 91, `FAIL` lines 0; process exit 0. `version_stamp`
9 PASS / 0 FAIL at `godot-alpha.11.78`; only expected crash:
`guard_fixture (expected loud crash: exit=1 failures=2)`. No check or limit was
changed by this audit. Clone `git status --short` is empty after the suite, HEAD
`534fdad…`.

## 4. Allowlist and pack guard (item 4)

- Main repo `godot/tools/qa/windows/pack_allowlist.txt` at `78c6093`: **2,250
  rows**. SHA-256
  `098fef52b5860b99557b3d654e653c967b180e5e25ea8bcad91f8533c89d8ebf` — byte-identical
  to the clone file at `534fdad`.
- In the committed main file (not only the clone):
  - Paper Boat rows (6): `.godot/imported/paper-boat.glb-9142120a8b1672ff371350ffb6ec9db2.scn`,
    `.godot/imported/paper-boat_MoonPaperBoat.png-1221ab93334019ec1222b8ad17e4bf3d.ctex`,
    `.godot/imported/paper-boat_PaperBoat.png-0ec1467a4dacf70a8845db8c9325bfde.ctex`,
    `assets/models/paper-boat.glb.import`,
    `assets/models/paper-boat_MoonPaperBoat.png.import`,
    `assets/models/paper-boat_PaperBoat.png.import` (lines 597–599, 1976–1978).
  - Moss Keeper rows (4): `.godot/imported/moss-keeper.glb-2c186562540df93bb59683296b5e11c0.scn`,
    `.godot/imported/moss-keeper_MossKeeper.png-b01a95c4be074f9c7e55d1b237d00d4c.ctex`,
    `assets/models/moss-keeper.glb.import`,
    `assets/models/moss-keeper_MossKeeper.png.import` (lines 538–539, 1970–1971).
  - (Two further rows contain `paper-boat` in a voice clip name and are not
    among the six: lines 879 and 1752.)
- Own run of `check_pack.ps1` on the sealed clone EXE:

```
pack  ...\windows-11.78-final\StarlightHollow.exe
      entries=2250 allowlist=2250 unexpected=0 missing=0 forbidden=0
PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0
exit=0
```

## 5. The 6-instance ObjectDB warning (item 5)

**It is true in the 11.78 seal and absent in 11.77.** The clone boot logs for
11.78 (`build/qa/479/boot/h/stderr.log`, `w/stderr.log`) hold one line each:
`WARNING: 6 ObjectDB instances were leaked at exit (run with `--verbose` for
details).`; the 11.78 GL fallback stderr is empty. The 11.77 clone boot stderr
files (`starlight-build-11.77/godot/build/qa/472/boot/{h,w,gl}/stderr.log`) are
all 0 bytes. The Desktop shipped logs are stdout only and carry no warning line.

**It is not new to the project — it started long before 11.78 and is
intermittent.** It is already recorded as "the familiar `WARNING: 6 ObjectDB
instances were leaked at exit`" in `docs/qa/249-build-11.56.md:99` and appears
in `docs/qa/235-build-11-53.md:66`; later records show the same teardown
warning with 4, 6 or 10 instances in 11.61, 11.67, 11.68, 11.73 and 11.74.
Archived boot stderr files in `godot/build/qa/` show it in the 11.68 headless
boot (`379-audit/boot/h`, 6), 11.73 headless (`411-audit/boot/h`, 6), 11.74
window (`414/boot/w`, 6), and 11.74 audit headless (`415-audit/boot/h`, 6);
the 11.73/11.68 records also show boots with clean stderr and GL runs with 4
or 10 plus `ERROR: 2 resources still in use at exit`. The 11.76 and 11.77 seals
were clean (0 B stderr).

**Own tracing of the 6 objects.** I ran the sealed clone 11.78 EXE headless with
`--verbose` and the boot flags (`--qa-build-170 --qa-no-focus-pause
--audio-driver Dummy`, throwaway `--qa-out` and `--data-root` under the clone's
git-ignored `build/qa/480-work/`). Exit 0; stderr: the same one WARNING line;
stdout lines 1481–1486:

```
Leaked instance: AudioStreamWAV:9223372297203618961 - Reference count: 1
Leaked instance: AudioStreamWAV:9223372298663236797 - Reference count: 1
Leaked instance: AudioStreamWAV:9223372298713568448 - Reference count: 1
Leaked instance: AudioStreamPlaybackWAV:9223372298747122881 - Reference count: 1
Leaked instance: AudioStreamPlaybackWAV:9223373639263475350 - Reference count: 1
Leaked instance: AudioStreamPlaybackWAV:9223373639280252567 - Reference count: 1
```

So the 6 are **3 generated audio streams and their 3 active playbacks**, not
world nodes, meshes, materials, scripts or resources.

**Most likely what they are.** The game's audio node
`godot/world/adventure/adventure_sound.gd` owns three looped `AudioStreamPlayer`s
that are playing whenever the game sits in a zone: `music` (zone theme loop),
`ambient` (zone ambience loop) and `eater` (the low hum loop). All three are
procedural `AudioStreamWAV` loops built in that file. They are started and
restarted at:

- `adventure_sound.gd:52–56` — players created and added (`music`, `ambient`,
  `eater`; `eater.stream = _eater_stream()` at line 53);
- `adventure_sound.gd:127` — `eater.play()` in `_ready`;
- `adventure_sound.gd:300–309` — `_set_theme()` sets `music.stream` /
  `ambient.stream` and calls `music.play()` and `ambient.play()`;
- `adventure_sound.gd:344–349` — `tick()` calls `eater.play()` / `ambient.play()`
  again if either is not playing.

The 11.78 headless boot ends in the Meadow (after Falls → Words → Meadow), so
music, ambient and eater are all playing at `get_tree().quit(0)`. That gives
three looping streams held by the players and three playbacks held by the audio
server — the exact 3 + 3 = 6 seen. No game change between 11.77 and 11.78
touches audio (the diff is the Moss keeper model/placement, the PaperBoat
`owner = null` line, the storage test, a comment and docs).

**Harmless at exit, not a leak that grows during play (as far as measured).**
The same sealed 11.78 EXE run a second time with identical flags exited 0 with an
**empty stderr** and no leaked-instance lines — so the warning is a shutdown
race between freeing the players and the audio server releasing the DSP
playbacks, not a deterministic object leak. Every boot in this audit exited 0
with 0 `ERROR` and 0 `SCRIPT ERROR` and all 37 / 38 checks passing. The count is
fixed at 3 loops (the only looping players in the Meadow); it is not per-frame
and not per-zone. The unit is left open: no game code was changed. There is no
new defect line in 11.78; the relevant locations are the three looping players
above. No `HANDOFF.md` note was added because this is the already-recorded
intermittent exit-teardown warning, not a new growing leak.

## 6. Stills (item 6)

Viewed all 29 11.78 previews (`starlight-build-11.78/godot/build/qa/479/preview/`,
downscaled JPEG copies of the 29 PNGs in `479/{boot,boot/w,wheel,boat,keeper}`):

- **Wheel (10 stills)** — reads. Third person and child's eye both show the
  three blue plates numbered 1 / 2 / 3 with 1, 2 and 3 dots, the wheel rings and
  brass hub, the bee at the right. `fit1`: plate 1 turns green with a tick and a
  gold diamond stands over it (diamond over plate 1 in first person too).
  `refused`: plate 1 green, plate 2 orange with a cross, plate 3 blue; the
  diamond sits over plate 2 in first person. `fit2`: plates 1 and 2 green with
  ticks, plate 3 blue. `complete`: all three plates green, the blue channel
  water runs on the stand, rings close in first person. `mill-tp` shows the
  repaired mill stand and its water behind. In third person the plates are small
  but their colours and shapes still read; the first-person views are clear.
- **Both boats (4 stills)** — read. Words: the warm folded paper boat sits in
  its stone hollow at the stand (third person) and fills the child's-eye view
  with its warm lantern and fold; green ground, no prop covering it. Hollow: the
  cooler blue moonlit folded boat sits in the rock hollow at dusk (third person,
  small but clearly a boat) and close up in first person with its pale lantern;
  reads clearly, not shadowed out.
- **Moss in all three zones (6 stills)** — reads in every zone. She is a small
  green child figure with a moss cap and a glowing warm lantern.
  - Meadow: on the grass just beside the trail and the lantern post, clear
    silhouette in third person and close in first person, facing the arriving
    child. Not on the trail.
  - Grove: on the grass beside the Grove lantern post, trail to the left, bench
    and grove behind; faces the child in both views; clear of the path.
  - Hollow at dusk: on the dark grass between the bell platform rim and the
    lantern post; her green body, face and glowing lantern still read against
    the dusk ground in third person and close in first person; the post stands
    beside her but does not cover her; nothing is half behind the platform, the
    post or the bell; she is dimmer than in Meadow/Grove but not lost in shadow.
  - All three: feet on the ground, facing the child, no prop in front.
- **EXE stills (9 × 1920×1050)** — `170-01` Meadow pads/sign, `170-02` child in
  air over the sun-wheel plinth, `170-03` Falls wide with berry sign, splash
  puffs and the counting wheel at the right edge, `170-04` Words dusk arch with
  bunting and word sprite, `170-05` Words night (dark blue sky, lit lanterns,
  arch and word sprite readable), `170-06` Meadow arrival dawn trail, tree,
  village, `170-07` market path, `170-08` market close between stalls,
  `170-09` bridge with lit lanterns and child on the planks over water and
  paper boats. All read.

Note: the close wheel, boat and keeper stills come from probes on the stamped
clone tree, not from inside the exported EXE; the 9 EXE stills show the wheel
only at the frame edge of `170-03` and no keeper or boat close-up.

## 7. What this audit could not prove

- No human, child, controller, gamepad or touch playtest; nothing was played by
  hand; no frame time, FPS or loudness was measured.
- Desktop history before today is known only from the current listing,
  modification times and the 479 record; I cannot prove no earlier tool touched
  an old file, only that no other entry has a date of 20 December 2026 and that
  11.76/11.77 are gone.
- The ObjectDB explanation names the three looping players by source and matches
  the 3 stream + 3 playback classes, but the engine's release build does not
  print resource paths, so the exact stream identities are inferred, not read.
- Object growth during a long play session was not measured; only the fixed 3 + 3
  at exit, and the clean second boot, were observed.
- The build was not run windowed by me; the windowed boot evidence is the 479
  record's logs/stills (read and viewed), not a new run.

## 8. Evidence (git-ignored, in the clone)

- Clone `godot/build/qa/480-audit/` — own full suite (91 logs, `suite-summary.txt`),
  `godot/build/qa/480-suite-console.log` (console output, `SUITE_EXIT=0`).
- Clone `godot/build/qa/480-work/boot/h.{out,err}` — own `--verbose` headless boot
  of the sealed EXE (exit 0, 6 leaked instances listed, 37/0 checks).
- Clone `godot/build/qa/480-work/boot2/h.{out,err}` — second identical headless
  boot (exit 0, empty stderr, 37/0 checks).
- Existing 11.78 evidence read: `godot/build/qa/479/` (boot, wheel, boat, keeper,
  previews, logs), `godot/build/qa/479-gate/`, `godot/build/windows-11.78-final/`;
  11.77 boot stderr in `starlight-build-11.77/godot/build/qa/472/boot/`.
