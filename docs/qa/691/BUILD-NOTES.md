# Starlight Hollow godot-alpha.11.122 - build notes (piece 691)

Build folder: `StarlightHollow-11.122-2026-12-30` (stamp `build/StarlightHollow-11.122-2026-12-30`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.122-2026-12-30`, ally zip
`C:\Users\error\Desktop\StarlightHollow-ally-11.122.zip`).

## Source

- Start HEAD `f0a0c84` (690d gate 5 record). Gate-tested game code commit `a64b594`.
- Version bump commit `c1be7e9` (`godot/VERSION` and `godot/project.godot` only:
  `godot-alpha.11.121` -> `godot-alpha.11.122`), pushed.
- Gate head / build commit `aba62ddd166ed5ac8d5dc684cf76ac828e715fff`, pushed: the bump commit
  plus the piece 691 build scripts and four pack allowlist rows. Game code under `godot/` is
  identical to `a64b594`; the only non-doc difference from `a64b594` is the version bump and
  `godot/tools/qa/windows/pack_allowlist.txt`.
- The full gate ran on this exact commit in the clean fresh clone
  `build/starlight-build-11.122` (`core.autocrlf=false`): 2026-12-30 12:58:01 - 13:52:28 UTC.
- Version string: `godot-alpha.11.122` (`godot/VERSION`, `godot/project.godot`), read back from
  the EXE in the three packed boots.

## What changed since 11.121

| Piece | Commit | Change |
|---|---|---|
| 683 | `ea3b7db` | Carry-lesson reach is the stand rim + child body + one child step: `DEPOSIT_REACH` 1.54 m (was 1.35), `PICKUP_REACH` 1.12 m (was 0.95) in `godot/world/adventure/lesson_station.gd`; `physical_lessons_smoke.gd` gap rule 2.66 m |
| 686 | `8be22d7` | Wind Glide: time limit 2.4 s, release ends the leaf, leaf and motes, reduced motion, block while carrying a stone, new hint words, the Grove glide gap (10.0 m) and wind-lantern reward in `godot/world/glide_gap.gd`, `godot/player/explorer.gd`, `godot/world/adventure/island_runtime.gd` |
| 689a | `f6cef80` | Rebuilt Grove climb (four 0.8 m treads, 7.0 m deep), lantern landing clear and post solid, leaf carried 0.62 m forward so it shows in the glide, "Hands full - put it down to glide" hint (`godot/world/meadow.gd`), old sail wording updated |
| 688 | `798d54e` | Push-roll stone table stand in the Grove (`godot/world/roll_stand.gd`, `content.json` `rolls` rows; `grove-roll` placed, `peaks-roll` and the Words row stay `placed: false`) |
| 690a-690d | `b209d4b`..`a64b594` | Stand fixes: nook walls with colliders turn with the nook, stone `BallBody` sphere r 0.55, hold ring 1.00 m, side and diagonal contact, soft `rustle`/`place` sounds, awning + slim lintel roof, door open, gold floor ring unlit pale champagne `#efdfb4` (readable at dusk, lit on seat), hard seat frame bar restored, seat window on top (gate 44 fps cause), save write moved 1.5 s later off the lit frame (`AdventureSave.write_delayed(1.5)`), lit gold pre-warm, tick bench 3 x 20000 |
| - | `c1be7e9` | Version bump to `godot-alpha.11.122` |
| - | `aba62dd` | Piece 691 build scripts; `pack_allowlist.txt` gains `world/glide_gap.gd.remap`, `world/glide_gap.gdc`, `world/roll_stand.gd.remap`, `world/roll_stand.gdc` (2258 -> 2262 entries, sort-checked) because 686/688 added two world scripts |

No shipped asset (`godot/assets`, `godot/audio`, `godot/fonts`, `godot/licenses`), gate probe check
text, count, threshold, budget or timeout changed. No build binaries in git.

## Gate

`docs/qa/691/scripts/gate-691.sh`, fresh clone `build/starlight-build-11.122`, no `-Fast`, gate
folder `build/qa/691-gate`, 2026-12-30 12:58:01 - 13:52:28 UTC. First attempt green; no repeat.

```
suite run 2026-12-30 13:52:28 UTC
commit=aba62ddd166ed5ac8d5dc684cf76ac828e715fff
tree=clean
entries=127
pass-lines=5341
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Requested values met: 127 / 5341 / 0 / exit 0 / `SUITE PASSED`, `tree=clean`.
`roll_stand` in the gate (`docs/qa/691/logs/roll_stand-gate.log`): `QA qa_roll_stand: 111 check(s),
0 failure(s), 97 s`; `COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.55
lit_frame_ms=16.74 after_mean_ms=16.69 p95_ms=17.16 max_ms=17.64 over_22_2=0`; tick
`outside_mean_us=1.00 inside_mean_us=1.75`.
Logs: `docs/qa/691/logs/gate-summary.txt`, `gate-console.log`, `gate-runner.log`, `gate-head.txt`,
`gate-clone.txt`, `gate-start-utc.txt`, `gate-end-utc.txt`, `gate-exit.txt`,
`gate-status-before.txt`, `gate-status-after.txt`, `roll_stand-gate.log`; per-entry logs in the
clone `build/qa/691-gate/`.

## Export and pack

`bash docs/qa/691/scripts/export-691.sh`, exit 0 (`export.log`, `export-console.log`,
`pack-check.log`):

```
GATE OK gate=aba62ddd166ed5ac8d5dc684cf76ac828e715fff stamp=aba62ddd166ed5ac8d5dc684cf76ac828e715fff entries=127 pass-lines=5341 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.122-final\StarlightHollow.exe (208,693,728 bytes) godot-alpha.11.122
```

- `StarlightHollow.exe`: **208,693,728 bytes**, SHA-256
  `55e6bc018ba369fdedfd4187f1aa350f4707c65fb4d2659739b304aa130849bb` (same hash in every packed
  boot below: `pack_sha256=`).
- Pack check on the exported EXE: `PACK OK  entries=2262 allowlisted=2262 unexpected=0 missing=0
  forbidden=0`, exit 0.

## Packed boots (`docs/qa/691/scripts/boots-691.sh`, `--main-pack`, fresh copy and data root)

| Boot | Exit | Result |
|---|---|---|
| headless (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 27 s, stderr 0 B, `version=godot-alpha.11.122` |
| windowed D3D12 1200x690 (`--qa-build-170`) | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 46 s, stderr 0 B, stills written, `version=godot-alpha.11.122` |
| GL fallback (`opengl3`, `--qa-start294 --qa-tag=gl`) | 0 | `START294 summary tag=gl first_frame_ms=59883 enter_ms=60453 control_ms=67601 veil_ms=3357 frames=590 mean_dt_ms=103.72 worst_dt_ms=49108.48`, 75 s, stderr 0 B |

Logs: `docs/qa/691/logs/headless.log`, `window.log`, `gl-fallback.log`, `boot-console.txt`.

## Credits

Same third-party content as 11.121; no new model, texture, sound, voice clip, font or library.
The 683, 686, 688 and 690 changes are GDScript code and original procedural meshes in GDScript
(`CREDITS.md`, `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`, `licenses/` are in the folder).

## Seal, Desktop, zip

- `seal-691.sh`: `SHA256SUMS` over every file except itself, `sha256sum -c` exit 0 in the stamp,
  `seal_check.ps1` exit 0; Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.122-2026-12-30`
  with `sha256sum -c` exit 0; `diff -rq` stamp vs Desktop = 0 lines; Desktop
  `StarlightHollow-11.121-2026-12-29` moved to `build/old-builds/`, Desktop
  `StarlightHollow-ally-11.121.zip` moved to `build/old-builds/`, and the 11.121 build stamp
  `build/StarlightHollow-11.121-2026-12-29` moved to
  `build/old-builds/StarlightHollow-11.121-2026-12-29-build-stamp`; ally zip
  `C:\Users\error\Desktop\StarlightHollow-ally-11.122.zip`.
- `reseal-691.sh` (after the record): copies `BUILD-NOTES.md`, `CREDITS.md` and the record into
  the stamp and Desktop folders, remakes and verifies `SHA256SUMS` in both, `diff -rq`,
  `seal_check.ps1`, and rebuilds the ally zip. Numbers in `docs/qa/691/logs/seal-console.log`,
  `reseal-*.log`, `zip-console.txt`, `zip-sha.txt`, `unzip-test.txt`.

## Proven / not proven

Proven on this tree (`aba62dd`, game code identical to `a64b594`), on this machine:
- Gate 127 entries, 5341 pass lines, 0 fail, exit 0, SUITE PASSED, tree clean, fresh clone.
- Export from that gate result: GATE OK, PACK OK 2262/2262, EXE 208,693,728 bytes, SHA-256
  `55e6bc01...49bb`.
- Three packed boots: 37/0, 38/0, GL fallback exit 0, `version=godot-alpha.11.122`, stderr 0 B.

Not proven / open:
- **No human walk to the stand**: no child or adult has walked to the Grove stone table stand and
  pushed it without a prompt; the son's walk is that check.
- **No physical gamepad on this machine**: pad input is injected events only in the probes; no
  controller was plugged in or used.
- **No ROG Ally run**: no Ally or other handheld / low-end hardware run; numbers come from this
  desktop (AMD Radeon Graphics, D3D12, 1200x690), one screen.
- **No human play at all**: no child or adult played 11.122; all runs scripted, Dummy audio.
- **No real audio device** in any run; nobody heard the new `rustle`/`place` sounds or any line.
- **No touch or phone/tablet** run on real hardware; touch input is injected events only.
- **The glide and push-roll feel** was judged from probe numbers and stills only, not watched in
  play by a human.
- **Peaks and Words stone rows stay `placed: false`** (the Grove stand is the only placed one).
