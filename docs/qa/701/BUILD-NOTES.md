# Starlight Hollow godot-alpha.11.123 - build notes (piece 701)

Build folder: `StarlightHollow-11.123-2026-12-30` (stamp `build/StarlightHollow-11.123-2026-12-30`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.123-2026-12-30`, ally zip
`C:\Users\error\Desktop\StarlightHollow-ally-11.123.zip`).

## Source

- Start HEAD `901a3bf` (piece 700) = `origin/godot-development`, tracked tree clean.
- Version bump commit `501d263e73fa5abfccf29190960418776add04c7` (`godot/VERSION` and
  `godot/project.godot` only: `godot-alpha.11.122` -> `godot-alpha.11.123`), pushed.
- Gate head / build commit `501d263e73fa5abfccf29190960418776add04c7` itself: no commit
  between the bump and the gate or the export. Game code is `901a3bf`.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.123` (`core.autocrlf=false`): 2026-12-30 18:55:50 - 19:48:57 UTC.
- Version string: `godot-alpha.11.123` (`godot/VERSION`, `godot/project.godot`), read back
  from the EXE in the headless and windowed packed boots and from inside the pack.
- `godot/tools/qa/windows/pack_allowlist.txt` unchanged at 2262 entries (no new script file
  was added; sort-checked).

## What changed since 11.122

| Piece | Commit | Change |
|---|---|---|
| 693 | `11a5e72` | Save on close: `godot/world/meadow.gd` `_flush_pending_save()` called first in `_notification(NOTIFICATION_WM_CLOSE_REQUEST)` and at the top of `_close_game_after_audio()`; `godot/ui/developer_console.gd::_quit_after_audio()` flushes the same way. A pending delayed save (the 1.5 s write after the stone seat) is written before the game exits on every graceful close path. `qa_roll_stand.gd` gains 5 close-path checks (child processes: early, late, idle, devquit). |
| 695 | `9496e05` | Grove stand ring polish: wider, thicker raised hoop and a short pale glow at the stand (intermediate; superseded by 695b and 698). |
| 695b | `dcfa0bd` | Hold ring 1.00 -> 1.20 m (`HOLD_EXTRA` 0.28); ring `RING_R` 0.68, `RING_TUBE` 0.18, `RING_Y` 0.27; clears the child capsule and rail tops; probe anchors moved with the hold ring, bars unchanged. |
| 698 | `aeef726` | Hoop raised above the child and wide again: `RING_R` 0.92, `RING_TUBE` 0.28, `RING_Y` 1.74; clears the lit capsule at rest (+0.143..+0.211 m) and with W held (+0.112..+0.175 m), clears the rails and the far end stop. Gap checks added to `qa_roll_stand.gd`. |
| 699 | `e8165dd` | Independent read-only audit of 698: GO for 693 + 698 into 11.123, with two docs corrections in the 698 record. No game code change. |
| 700 | `901a3bf` | One Grove frame tree and its trunk collider moved +2.0 m laterally: `StorybookScenery` Grove frame tree instance 7 (`ScatterTrees_CommonTree_1`) from `(8.80, 26.00)` to `(10.355, 27.257)`; the stand ring is visible at the default arrival facing (0 -> 325 px unlit, 0 -> 433 px lit at the fresh arrival camera); 698 record wording corrected. `godot/world/roll_stand.gd` not changed. |
| - | `501d263` | Version bump to `godot-alpha.11.123`. |

Game-file diff 11.122 (`aba62dd`) -> `901a3bf`: 5 files under `godot/`
(`tools/qa/qa_roll_stand.gd`, `ui/developer_console.gd`, `world/meadow.gd`,
`world/roll_stand.gd`, `world/storybook_scenery.gd`), 244 insertions / 38 deletions. No
shipped asset (`godot/assets`, `godot/audio`, `godot/fonts`, `godot/licenses`), gate bar,
tolerance, budget or timeout changed. No build binaries in git.

Open items carried from the audits and accepted:
- LOW jump-through: the hoop has no collider and `roll_stand.gd::tick` `on_level` 1.6 m
  releases the hold clamp at the top of a jump, so a jump at the hold ring passes the head
  through the hoop (699: -0.3299 m clearance, 109/150 frames; running jump -0.3268 m,
  32 frames). Accepted by the owner (700); nothing is lost, no state breaks.
- LOW art/human: the lit hoop at night is near-white clipped (core 249.6/255 at 21.8 m,
  above the 190 bar, already so in 11.122) and from the side it is a pale hoop floating
  above the stone with nothing holding it. Not changed; needs a human look.

## Gate

`docs/qa/701/scripts/gate-701.sh`: fresh clone `build/starlight-build-11.123` from the pushed
branch, no `-Fast`, gate folder `build/qa/701-gate`, `core.autocrlf=false`. Ran 2026-12-30
18:55:50 - 19:48:57 UTC (53 min 7 s). Tree clean before and after
(`gate-status-before.txt` / `gate-status-after.txt` 0 bytes). First attempt green; no repeat.

```
suite run 2026-12-30 19:48:57 UTC
commit=501d263e73fa5abfccf29190960418776add04c7
tree=clean
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**127 / 5346 / 0 / exit 0 / SUITE PASSED.** `roll_stand` in the gate
(`docs/qa/701/logs/roll_stand-gate.log`): `QA qa_roll_stand: 116 check(s), 0 failure(s),
162 s`; close-path lines `early`/`devquit` disk_rev=3 disk_flag=true, `late` rev 3 flag=true,
`idle` rev 3 flag=false (all four PASS). COST lines:

```
COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.54 lit_frame_ms=16.67 after_mean_ms=16.68 p95_ms=16.99 max_ms=17.26 over_22_2=0
COST688 view pairs=12 add_draws=7.92 add_prims=1371.0 (stand on minus off, same camera)
COST688 tick outside_batches=[0.75,0.63,0.55] outside_mean_us=0.55 outside_worst_us=6.00 inside_batches=[1.02,1.06,1.10] inside_mean_us=1.02 inside_worst_us=11.00
```

Bar unchanged: p95 <= 22.2 ms and 0 frames over 22.2 ms; pair inside +<= 10.5 draws /
+<= 2000 prims. Logs: `docs/qa/701/logs/gate-summary.txt`, `gate-console.log`,
`gate-head.txt`, `gate-clone.txt`, `gate-start-utc.txt`, `gate-end-utc.txt`, `gate-exit.txt`,
`gate-status-before.txt`, `gate-status-after.txt`, `roll_stand-gate.log`; per-entry logs in
the clone `build/qa/701-gate/`.

## Export and pack

`bash docs/qa/701/scripts/export-701.sh`, exit 0; out `build/windows-11.123-stand` in the
clone, moved to `build/StarlightHollow-11.123-2026-12-30`. Export ran 19:49:08 - 19:49:56 UTC.

```
GATE OK gate=501d263e73fa5abfccf29190960418776add04c7 stamp=501d263e73fa5abfccf29190960418776add04c7 entries=127 pass-lines=5346 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.123-stand\StarlightHollow.exe (208,694,720 bytes) godot-alpha.11.123
```

- Export folder layout: 5 flat files (`StarlightHollow.exe`, `BUILD.txt`,
  `RUNTIME_CREDITS.md`, `ASSET_CREDITS.md`, `SHA256SUMS`) plus `licenses/` (7 font and
  licence texts) = 12 files. It is not 8 flat files; the current `build.ps1` puts the seven
  licence texts in `licenses/` (the same layout as 11.122/11.121).
- **EXE:** 208,694,720 bytes, SHA-256
  `deafc6260c175bc156318f840727044106be62ad274d58c1b423020fe0299af6`.
- Pack check on the exported EXE: `PACK OK  entries=2262 allowlisted=2262 unexpected=0
  missing=0 forbidden=0`, exit 0. Allowlist 2262 lines, `sort -c` clean.

## Proof from inside the exported pack

`bash docs/qa/701/scripts/run-701-pack.sh`: engine `.toolchain/Godot_v4.7.2-stable_win64_console.exe`
with `--main-pack StarlightHollow.exe` (pack SHA-256 `deafc626...9af6` on every line), probe
`docs/qa/701/scripts/probe_701_pack.gd` copied beside `qa_base.gd`.

- Headless: exit 0, **9 checks, 0 failures** (22 s). Windowed 1280x720 D3D12: exit 0,
  **20 checks, 0 failures** (32 s).
- Pack: `project.binary` present, `project.godot` absent, `application/config/version` =
  `godot-alpha.11.123`.
- Stand ring geometry in the pack: `ring_at=(34.000,0.3679,-5.000)`, constants `RING_R 0.92`,
  `RING_TUBE 0.28`, `RING_Y 1.74`, `HOLD_EXTRA 0.28`; torus inner 0.640 / outer 0.920,
  rings 24, segments 8, mesh position (0, 1.74, 0), 384 faces; lit scale 1.220, emission on,
  energy 1.38.
- Moved Grove tree in the pack: `ScatterTrees_CommonTree_1` idx 7, 16 instances, world
  origin `(10.355, -0.0592, 27.257)`, world instance scale 155.0 (node scale 1.000); one
  trunk collider at the new origin, none at the old `(8.80, 26.00)`. (Headless runs do not
  fill the MultiMesh instance buffer, so the render origin is checked in the windowed run
  on the same pack; the collider check passes in both.)
- Real W push from 2.5 m behind the ball in the pack seats the stone and lights the ring
  (3602 ms headless, 3620 ms windowed), `s=9.000 homed=true lit=true`.
- Logs: `docs/qa/701/logs/pack-probe-headless.log`, `pack-probe-windowed.log`,
  `pack-probe-summary.txt`.

## Packed boots (`docs/qa/701/scripts/boots-701.sh`, fresh copy and data root, Dummy audio)

| Boot | Exit | Result |
|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 27 s, stderr 0 B, `version=godot-alpha.11.123` |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 47 s, stderr 0 B, 9 boot stills written, `version=godot-alpha.11.123` |
| GL fallback (`opengl3`, `--qa-start294 --qa-tag=gl`) | 0 | `START294 summary tag=gl first_frame_ms=39882 enter_ms=40333 control_ms=46520 veil_ms=2383 frames=764 mean_dt_ms=58.46 worst_dt_ms=32617.15`, 55 s, stderr 0 B (no version line, as in 11.122) |

Logs: `docs/qa/701/logs/headless.log`, `window.log`, `gl-fallback.log`, `boot-console.txt`.

## Stills from the exported build

`docs/qa/701-build/` (10 PNG, 1280x720, windowed pack probe above, HUD hidden, real GPU):

- `701-build-hold-chase-lit-{noon,night}.png`: child at the lit hold ring (placed at 1.20 m
  on the back hold point after the real W seat), chase camera aimed at the ring.
- `701-build-arrival-{unlit,lit}-{noon,night}.png`: Grove default arrival facing; the noon
  unlit still is the fresh arrival camera itself (cam y 3.170), the others the same pose
  re-placed (yaw 0, pitch 0, cam y 3.170).
- `701-build-path21_8-{unlit,lit}-{noon,night}.png`: first-person eye view from the path at
  21.8 m to the ring centre, aimed at the ring.

Viewed: both hold-chase stills (child under the lit hoop beside the stone; no HUD), arrival
unlit noon and lit night (ring visible small at the right of the arrival view), path 21.8 m
unlit noon and lit night (stand and small ring bar under the Honeybee).

## Credits

Same third-party content as 11.122; no new model, texture, sound, voice clip, font or
library. The 693, 695, 695b, 698 and 700 changes are GDScript code and original procedural
meshes in GDScript (`CREDITS.md`, `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `licenses/` are
in the folder).

## Seal, Desktop, zip

- First seal (`seal-701.sh`): stamp and Desktop **23 files** each, 22 lines in `SHA256SUMS`,
  `sha256sum -c` exit 0 with **22 OK** in both; `diff -rq` 0 lines; `seal_check.ps1` exit 0
  `SEAL LOGS OK` (headless `ERROR=0 SCRIPT ERROR=0`, build.log `GATE OK=1 Built=1`); stamp
  and Desktop 208,935,355 bytes. `BUILD-NOTES.md` was not in that seal (the file was written
  after the seal ran); `reseal-701.sh` adds it and the record.
- Desktop housekeeping: `Desktop\StarlightHollow-11.122-2026-12-30` moved to
  `build/old-builds/StarlightHollow-11.122-2026-12-30`; `Desktop\StarlightHollow-ally-11.122.zip`
  moved to `build/old-builds/StarlightHollow-ally-11.122.zip`; build stamp
  `build/StarlightHollow-11.122-2026-12-30` moved to
  `build/old-builds/StarlightHollow-11.122-2026-12-30-build-stamp`. Nothing in `old-builds`
  deleted. The only Starlight Hollow build folder on the Desktop is
  `StarlightHollow-11.123-2026-12-30`; older ally `.zip` files (11.94-11.120) stay.
- First-seal ally zip: `C:\Users\error\Desktop\StarlightHollow-ally-11.123.zip`, **25 entries**,
  **130,786,698 bytes**, SHA-256
  `019a75cc2f821240ed644f027d2d2d62f5494493f0e4131d81d085a77fc3c2b1`; `unzip -t` no errors.
- `reseal-701.sh` (after the record): copies `BUILD-NOTES.md`, `CREDITS.md` and the record
  into the stamp and Desktop folders, remakes and verifies `SHA256SUMS` in both, `diff -rq`,
  `seal_check.ps1`, rebuilds the ally zip. Final numbers in `docs/qa/701/logs/reseal-*.log`,
  `zip-console.txt`, `zip-sha.txt`, `unzip-test.txt`.

## Proven / not proven

Proven on this tree (`501d263`, game code `901a3bf`), on this machine:
- Gate 127 entries, 5346 pass lines, 0 fail, exit 0, SUITE PASSED, tree clean, fresh clone.
- Export from that gate result: GATE OK, PACK OK 2262/2262, EXE 208,694,720 bytes, SHA-256
  `deafc626...9af6`.
- Three packed boots: 37/0, 38/0, GL fallback exit 0; version `godot-alpha.11.123`.
- Pack proof from inside the pack: version, ring geometry, moved tree and collider.

Not proven / open:
- **No human walk to the stand**: no child or adult has walked to the Grove stand and pushed
  it without a prompt; the son's walk is the noticing check. The 325/433 px arrival ring and
  the 21.8 m ring are numbers and stills only.
- **No physical gamepad, no touch hardware, no phone/tablet**: pad and touch input are
  injected events only.
- **No ROG Ally or low-end run**: every number comes from this desktop (AMD Radeon Graphics,
  D3D12 or the GL fallback), one screen.
- **No human play at all**: all runs are scripted, Dummy audio; nobody heard any sound.
- **Jump-through** of the raised hoop and the **near-white lit night core / floating hoop
  look** are open (low, accepted or art/human); not fixed here.
- **A hard kill or crash inside the 1.5 s save delay** still loses the seat flag; only
  graceful close paths flush (693).
