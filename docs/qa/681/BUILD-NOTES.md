# Starlight Hollow godot-alpha.11.121 - build notes (piece 681)

Build folder: `StarlightHollow-11.121-2026-12-29` (stamp `build/StarlightHollow-11.121-2026-12-29`,
Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.121-2026-12-29`, ally zip
`C:\Users\error\Desktop\StarlightHollow-ally-11.121.zip`).

## Source

- Version bump commit `3c1b6e3` (`godot/VERSION` and `godot/project.godot` only:
  `godot-alpha.11.120` -> `godot-alpha.11.121`), pushed.
- Gate head / source commit `0b42c8bdb26dd6493e900d30530bfd221399646d`, pushed: the bump commit
  plus the piece 681 build scripts and the pack allowlist rows for the 680 script. No other game
  file. The gate ran on this exact commit in the clean fresh clone `build/starlight-build-11.121`
  (`core.autocrlf=false`): 2026-12-29 22:54:47 - 23:53:44 UTC.
- Version string: `godot-alpha.11.121` (`godot/VERSION`, `godot/project.godot`).

## What changed since 11.120

| Piece | Commit | Change |
|---|---|---|
| 677 | `75bdbe6` | Hollow -> Meadow arch plate shifted 4.6 m clear of the foreground crown (`sign_shift` in `godot/world/adventure/content.json`, Hollow portal 0); the plate reads "Sunbeam / Meadow" in full at arrival and on the walk at all seven hours |
| 678 | `d4583c3` | Grove, Peaks and Words read differently at all seven hours: `ZONE_LIGHT by_hour` rows in `godot/world/adventure/island_runtime.gd` |
| 680 | `8adfbca` | Ambient life for Grove and Falls: `godot/world/ambient_life.gd` (new) and its hook in `island_runtime.gd`; 6 hares and 4 paper birds per zone, two MultiMesh nodes, reaction inside 3.2 m / 4.2 m, no body, no collider, no audio |
| - | `3c1b6e3` | Version bump to `godot-alpha.11.121` |
| - | `0b42c8b` | Piece 681 build scripts; `godot/tools/qa/windows/pack_allowlist.txt` gains `world/ambient_life.gd.remap` and `world/ambient_life.gdc` (2256 -> 2258 entries) because 680 added the script |

No shipped asset (`godot/assets`, `godot/audio`, `godot/fonts`, `godot/licenses`), gate probe
(`godot/tools/qa/` run suite), check text, count, threshold, budget or timeout changed. No build
binaries in git.

## Gate

`docs/qa/681/scripts/gate-681.sh`, fresh clone `build/starlight-build-11.121`, no `-Fast`, gate
folder `build/qa/681-gate`, 2026-12-29 22:54:47 - 23:53:44 UTC. First attempt was green; no repeat.

```
suite run 2026-12-29 23:53:43 UTC
commit=0b42c8bdb26dd6493e900d30530bfd221399646d
tree=clean
entries=125
pass-lines=5158
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Requested values met: 125 / 5158 / 0 / exit 0 / `SUITE PASSED`. Logs:
`docs/qa/681/logs/gate-summary.txt`, `gate-console.log`, `gate-runner.log`, `gate-head.txt`,
`gate-clone.txt`, `gate-start-utc.txt`, `gate-end-utc.txt`, `gate-exit.txt`,
`gate-status-before.txt`, `gate-status-after.txt`; per-entry logs in the clone
`build/qa/681-gate/`.

## qa_first_five repeats (not a gate entry)

`docs/qa/681/scripts/first-five-681.sh`, same flags as the 680 runner (`--windowed --rendering-driver
d3d12 --resolution 1200x690 --position 0,0 --audio-driver Dummy --qa-no-focus-pause -- --qa-first-five
--qa-out=... --qa-first-five-budget=240`), fresh data root per run, on the clean gate clone
`build/starlight-build-11.121`.

| Commit | Runs | Route (lesson checks) | Exit | Beat gate |
|---|---|---|---|---|
| build commit `0b42c8b` | 3 | **3/3 pass** (0 FAIL lines, lesson solved, reached the lesson) | 1 each | `beat_gate_pass=false` each |
| `b8a5ca3` (checked out in the same clone) | 3 | **2/3 pass, 1/3 fails the same 6 Meadow lesson checks** (run 2) | 1 each | `beat_gate_pass=false` each |

So the "physical lesson is solved on foot" + 5 dependents red seen in 680 is flaky on `b8a5ca3`
too (1/3 here; 1/2 in 680), and did not occur on the build commit in 3 runs. `qa_first_five` is not
one of the 125 gate entries; its beat gate (`beat_max_ms`) fails on both commits, as in 675/677/680.
Logs `docs/qa/681/logs/first-five-681.txt`, `ff-build-run{1,2,3}.log`, `ff-base-run{1,2,3}.log`.

## Export and pack

`bash docs/qa/681/scripts/export-681.sh`, exit 0 (`export.log`, `export-console.log`):

```
GATE OK gate=0b42c8bdb26dd6493e900d30530bfd221399646d stamp=0b42c8bdb26dd6493e900d30530bfd221399646d entries=125 pass-lines=5158 fail-lines=0 exit=0 tree=clean
PACK OK  entries=2258 allowlisted=2258 unexpected=0 missing=0 forbidden=0
Built ...\windows-11.121-final\StarlightHollow.exe (208,664,392 bytes) godot-alpha.11.121
```

- `StarlightHollow.exe`: **208,664,392 bytes**, SHA-256
  `88a4a493c5601f937c7ed96f8d72711fe70db1c899cea2f2821981395f8d9ebf` (same hash in every packed run
  below: `pack_sha256=`).

## Packed proof (`--main-pack` on the sealed EXE, `docs/qa/681/scripts/packed-681.sh`)

Dummy audio, 1200x690 D3D12 unless noted, fresh data root per run, pack SHA-256 `88a4a493...9ebf`.

| Step | Run | Exit | Result |
|---|---|---|---|
| boots | headless | 0 | `BUILD170_EXPORT ok=true checks=37 failures=0`, 27 s, stderr 0 B, `version=godot-alpha.11.121` |
| boots | window | 0 | `BUILD170_EXPORT ok=true checks=38 failures=0`, 46 s, stderr 0 B, stills written, `version=godot-alpha.11.121` |
| boots | GL fallback (`opengl3`) | 0 | `START294 summary tag=gl first_frame_ms=58191 enter_ms=58720 control_ms=65737 veil_ms=3227 frames=698`, 72 s, stderr 0 B |
| hours | island_hours_smoke headless on the pack | 0 | **290 PASS / 0 FAIL**, 29 s, `Island hours smoke: 0 failure(s)`, stderr 1622 B (engine exit lines) |
| words | qa_opening_loop forced 4 s stall run 1 | 1 | 37 checks / 1 failure, only the non-gate lit payoff frame check (`max=24.84`, over 2 of 630); Words arrival PASS; hint held `ct=5.67 queue=1 hold=true`; guide once at `ct=5.69` |
| words | qa_opening_loop forced 4 s stall run 2 | 1 | 37 checks / 1 failure, only the lit payoff frame check (`max=33.81`, over 19); Words arrival PASS; hint `ct=5.69`; guide once |
| arrival | qa_665_words_arrival (stills) | 0 | 13 checks / 0 failures, 45 s; 2 stills `words-hint-held.png`, `words-guide.png` |
| jetty (walking) | qa_652_jetty_walk | 0 | 18 checks / 0 failures, 44 s |
| ending | qa_643_ending | 0 | 69 checks / 0 failures, 74 s |
| life680 (680 reaction probe on the pack) | qa_680_ambient_life windowed 1200x690 | 0 | `QA qa_680_ambient_life: 60 check(s), 0 failure(s)`, 158 s, stderr 0 B; grove and falls `hares=6 birds=4 draw_nodes=2`; hares and flock both reacted at the near stand (`near_hare=2.81`, `near_flock=2.10-2.23`, `bird_lift=1.86-1.94`), settled (hares 1.25 m, birds back 0.000), reduced motion held; tick 8.1-9.6 µs mean; 8 stills written |

The lit payoff frame check is not a gate entry (`qa_opening_loop.gd` is not in `run_suite.sh`);
its budget 22.2 ms is unchanged and its record stands (`docs/qa/669-payoff-frame.md`).

## Stills (`stills/`, also copied to `docs/qa/681/stills/`)

Ten 1200x690 PNGs in `stills/` (copies in `docs/qa/681/stills/`): the two Words stills from the
packed arrival probe (`words-hint-held.png`, `words-guide.png`) and the eight 680 ambient-life
stills written by the probe running on the packed EXE (`grove|falls` × `far-arrival`, `far-walk`,
`near-arrival`, `near-walk`). The same eight composition stands were viewed in piece 680
(`docs/qa/680/stills-after/`, one line per still in `docs/qa/680-ambient-life.md`, including the
defect that the lifted flock is hidden behind the lamp orb in both Grove near stills).

## Credits

Same third-party content as 11.120; no new model, texture, sound, voice clip, font or library.
The 680 hares and paper birds are original procedural meshes in GDScript. `CREDITS.md`,
`ASSET_CREDITS.md`, `RUNTIME_CREDITS.md` and `licenses/` are in the folder.

## Seal, Desktop, zip

- `seal-681.sh`: `SHA256SUMS` over every file except itself, `sha256sum -c` exit 0 in the stamp,
  `seal_check.ps1` exit 0; Desktop copy `C:\Users\error\Desktop\StarlightHollow-11.121-2026-12-29`
  with `sha256sum -c` exit 0; `diff -rq` stamp vs Desktop = 0 lines; Desktop
  `StarlightHollow-11.120-2026-12-29` moved to `build/old-builds/`; ally zip
  `C:\Users\error\Desktop\StarlightHollow-ally-11.121.zip`.
- `reseal-681.sh` (after the record): copies `BUILD-NOTES.md`, `CREDITS.md` and the record into
  the stamp and Desktop folders, remakes and verifies `SHA256SUMS` in both, `diff -rq`,
  `seal_check.ps1`, and rebuilds the ally zip. Numbers in `docs/qa/681/logs/seal-console.log`,
  `reseal-*.log`, `zip-console.txt`, `zip-sha.txt`.

## Proven / not proven

Proven on this tree (`0b42c8b`), on this machine:
- Gate 125 entries, 5158 pass lines, 0 fail, exit 0, SUITE PASSED, tree clean, fresh clone.
- `qa_first_five` 3/3 route pass on the build commit; 2/3 on `b8a5ca3` (same flake, not from 680).
- Export from that gate result: GATE OK, PACK OK 2258/2258, EXE 208,664,392 bytes, SHA-256
  `88a4a493...9ebf`.
- Packed EXE counts in the table above; seal numbers below.

Not proven / open:
- **No human play**: no child or adult played 11.121; all runs are scripted, Dummy audio.
- **No handheld**: no ROG Ally or low-end hardware run; numbers from this desktop (AMD Radeon
  Graphics, D3D12, 1200x690).
- **No real pad, touch or phone/tablet** run.
- **No real audio device** in any packed run; nobody listened to a line of this build.
- **One screen** (1200x690 D3D12 windowed).
- **Ambient motion (680)** was judged from single stills and numbers only; the hop, wing beat,
  lift and settle were never watched in motion, and the Grove near stills hide the lifted flock
  behind the lamp orb from that camera.
- **The lit payoff frame budget (22.2 ms)** is probe-only and still missed in both packed Words
  runs (24.84 ms / 2 over; 33.81 ms / 19 over); unchanged.
- **The `qa_first_five` Meadow lesson flake** is open on `b8a5ca3` (1/3) and was not reproduced on
  the build commit (3/3 pass); its cause is not established.
