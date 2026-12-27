# Piece 638 — `godot-alpha.11.111` built, sealed and delivered

27 December 2026 UTC. Branch `godot-development`. Start HEAD
`518f1ca1defd04d6bb705809d8c21999af5cd090` (= origin; tracked tree clean, the
four old untracked `.uid` probe files left alone). Build-only turn: no game
code, no probe and no check was changed; `godot/VERSION` in the main repo stays
`godot-alpha.11.75`; `godot/.godot` and branch `636-onboarding` were not
touched; the gate was not rerun. Evidence: `docs/qa/637/` (gate, logs, stills);
637's own record is `docs/qa/637-finds-hold.md`.

**STATUS: DELIVERED.** `godot-alpha.11.111` is on the Desktop as
`C:\Users\error\Desktop\StarlightHollow-11.111-2026-12-27` (32 files,
216,288,742 bytes, `SHA256SUMS` 31/31 OK, seal check exit 0) with
`C:\Users\error\Desktop\StarlightHollow-ally-11.111.zip` (139,970,278 bytes).
`StarlightHollow-11.110-2026-12-27` was moved to
`C:\Users\error\freebuff\build\old-builds\` (kept, not deleted). Ally zips
11.94–11.111 stay on the Desktop. The 124-entry gate that passed was run in
637 at the same stamp, `b17c561` (§2).

## 1. Build source: the stamped clone that passed the gate

- **Source commit:** `554504d2c0dea95b2af5b88260e99f440b24adbc` (637, `finds`
  probe fix; `godot/tools/qa/qa_238_secrets.gd` only).
- **Clone:** `C:\Users\error\freebuff\build\starlight-build-11.111`
  (`docs/qa/637/logs/clone.log`, `clone-head.txt`). Confirmed at the start of
  this turn: HEAD **`b17c561821f5d958ed08f89cac2e98cae6f74a21`**, `git status
  --porcelain` empty, gate folder `godot/build/qa/637b-gate` holds **125
  files** (124 per-test logs + `suite-summary.txt`).
- **Stamp commit (local only, not pushed):**
  **`b17c561821f5d958ed08f89cac2e98cae6f74a21`** = `554504d` +
  `godot/VERSION` = `godot-alpha.11.111` and `godot/project.godot`
  `config/version="godot-alpha.11.111"` (two files, two lines;
  `docs/qa/637/logs/stamp.diff`, `stamp-sha.txt`).
- **Version string exported:** **`godot-alpha.11.111`** (`godot/VERSION` in
  the clone; main repo stays `godot-alpha.11.75`).
- Clone `git status --porcelain` after the export, boots and seal: empty;
  HEAD still `b17c561`. The clone and its gate folder are left in place.

## 2. Gate result (run in 637 at stamp `b17c561`, verbatim)

```
suite run 2026-12-27 20:12:24 UTC
commit=b17c561821f5d958ed08f89cac2e98cae6f74a21
tree=clean
entries=124
pass-lines=5075
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`docs/qa/637/gate/suite-summary.txt`; 124 logs in `docs/qa/637/gate/`.
`finds` (`qa_238_secrets.gd`): `QA qa_238_secrets: 83 check(s), 0 failure(s),
100 s`. The gate was not rerun in this turn.

## 3. Export, PACK guard, EXE, BUILD.txt

`build.ps1 -Godot <main toolchain console> -Gate build/qa/637b-gate -Out
build/windows-11.111-final -Transcript docs/qa/637/logs/export.log` in the
clone, exit 0, 20:17:18–20:18:01 UTC (43 s; `logs/export-start.txt`,
`export-end.txt`, `export-console.log`, transcript `export.log` = seal
`logs/build.log`). Same preset ("Windows Desktop"), same flags as 11.110.

- `GATE OK  commit=b17c561821f5d958ed08f89cac2e98cae6f74a21 entries=124 pass-lines=5075 fail-lines=0 exit=0 tree=clean`
- `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0`
- `Built ...\StarlightHollow.exe (208,892,032 bytes) godot-alpha.11.111`
- **EXE:** **208,892,032 bytes**, SHA-256
  **`deddf70ff10bb1fe2802ce1f261b4400f1e824914ab5402737a3760c79a7c717`**
  (11.110: 208,882,224 bytes, `67399e1b…84e79a1`; +9,808 bytes, different
  hash).
- **`BUILD.txt`:** `godot-alpha.11.111` / `StarlightHollow.exe` /
  `208892032 bytes` / `2026-12-27 20:18 UTC`.
- `SHA256SUMS` written by the export over 11 files (first pass), then
  rewritten in §5 over the whole seal.

## 4. PACK, version and boot checks on the built EXE (`docs/qa/637/logs/`)

Fresh copy of the stamp folder and a fresh data root for **every** run; cache
state read from the run's own `data/data/cache` (`logs/boots-console.log`);
audio driver **Dummy** on all runs.

| check | exit | result | cache | stderr |
|---|---|---|---|---|
| **PACK guard** (inside `build.ps1`, `check_pack.ps1` on the staged EXE) | 0 | `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0` | — | — |
| **Version on the built EXE — embedded string**: `godot-alpha.11.111` found in `StarlightHollow.exe` | 0 | 1 match (the 11.110 EXE holds `godot-alpha.11.110` 1 time and `godot-alpha.11.111` 0 times) | — | — |
| **Version on the built EXE — running engine** (headless and windowed boot lines) | 0 | `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.111` in both boots | — | — |
| **Boot 1 — headless** `--headless --qa-build-170 --qa-no-focus-pause --audio-driver Dummy` | 0 (26 s) | `BUILD170_EXPORT ok=true checks=37 failures=0 stills=[]`, 0 ERROR, 0 SCRIPT ERROR | `absent` / `present` | 0 B |
| **Boot 2 — windowed land boot** D3D12 `--resolution 1200x690 --windowed --qa-build-170` | 0 (45 s) | `BUILD170_EXPORT ok=true checks=38 failures=0`, adapter `AMD Radeon Graphics`, window `(1200, 690)`, `version=godot-alpha.11.111`, 9 land stills at 1200x690, 0 ERROR, 0 SCRIPT ERROR | `absent` / `present` | 0 B |
| **Boot 3 — windowed title boot** GL fallback (`opengl3`, `gl_compatibility`, `--qa-start294 --qa-tag=gl`, 1200x690), try 1 | 0 (73 s) | `START294 summary tag=gl first_frame_ms=58408 enter_ms=58953 control_ms=66231 veil_ms=3483 frames=578 mean_dt_ms=103.36 worst_dt_ms=47665.50 lum_frames=0 near_black=0`, `START294 end`; 0 ERROR in log | `absent` / `present` | 354 B (see note) |
| **Boot 3 re-run fresh** with the `--qa-out` folder created first | 0 (49 s) | `START294 summary tag=gl first_frame_ms=35772 enter_ms=36168 control_ms=42313 veil_ms=2338 frames=795 mean_dt_ms=53.00 worst_dt_ms=30087.90 lum_frames=0 near_black=0 first_lum_ms=-1 first_lit_ms=-1 first_lit_mean=-1.00`, `START294 end`, 0 ERROR, 0 SCRIPT ERROR; `start-picture.png` and `control.png` saved at 1200x690 | `absent` / `present` | 0 B |

- Try 1 GL stderr 354 B: two `ERROR: Can't save PNG at path` lines
  (`start-picture.png`, `control.png`) because the scratch `--qa-out` folder
  did not exist — a harness slip, not a game error; kept as
  `logs/gl-fallback-attempt1.log`, `-attempt1-stderr.log`,
  `boots-console-attempt1.log`.
- **Stills saved into the build folder** (`stills/`, 11 PNGs at 1200x690):
  - `title-start-picture.png` — the first frame of the title boot: night sky
    with stars, dark hills, no text (the start picture).
  - `title-control.png` — the title boot's title card: "Starlight Hollow: A
    Learning Adventure", the subtitle "Light the lanterns, help the creatures,
    and find your way home-", the Sun Tree with the gold star and a ring of
    lanterns, "Gathering starlight - - -" and the tip line "Tip: a lit lantern
    opens the way to other lands." (GL fallback renderer, so no 3D land behind
    the title card).
  - `170-01…170-09` — the 9 windowed D3D12 land boot stills: `170-01-meadow-pads-sign.png`
    ("Sunbeam Meadow" sign, pads and stamp arch), `170-02-meadow-sun-wheel-air.png`,
    `170-03-falls-wide.png` (Falls: "ALMOST" board, pond, falls sign), `170-04-words-dusk.png`,
    `170-05-words-night.png`, `170-06-meadow-arrival.png` (arrival chase camera:
    child on the hub path, "Pebblecount / Cove" and "Letterleaf / Grove" plates
    both read whole, Sun Tree, market), `170-07-market-path.png`,
    `170-08-market-close.png`, `170-09-bridge-lantern-lit.png`.
  - Copied for the record to `docs/qa/637/stills/`: the two title PNGs and
    `170-06`, `170-01`, `170-03`. The agent opened the two title PNGs and
    downscaled 760 px previews of `170-06`, `170-01`, `170-03`; the other six
    boot stills were not opened. **No person has viewed any of these stills.**

## 5. Seal, SHA256SUMS, Desktop and ally zip

- **Stamp folder** `godot/build/windows-11.111-final` in the clone: **32
  files, 216,288,742 bytes**. Top level 9 (`StarlightHollow.exe`, `BUILD.txt`,
  `BUILD-NOTES.md`, `SHA256SUMS`, `ASSET_CREDITS.md`, `RUNTIME_CREDITS.md`,
  `START-HERE.txt`, `DEVELOPER-CONSOLE.md`, `PORTABLE-SAVES.md`; the last three
  copied unchanged from `godot/releases/`), `licenses/` 7, `logs/` 5
  (`build.log`, `headless.log`, `window.log`, `gl-fallback.log`,
  `suite-summary.txt`), `stills/` 11 (1200x690).
- **`SHA256SUMS`: 31 lines over the 31 files besides itself.** `sha256sum -c`
  exit 0, **31/31 OK** on the stamp (`logs/sha-check-stamp.log`), on the
  Desktop copy (`logs/sha-check-desktop.log`) and on the unzipped ally copy
  (`logs/sha-check-unzip.log`).
- **Seal check (`seal_check.ps1 -Seal`): exit 0** on the stamp and on the
  Desktop folder; `SEAL LOGS OK: headless, windowed, fallback, build console
  and the gate summary are all present`; headless.log `ERROR=0 SCRIPT
  ERROR=0`; build.log `GATE OK=1 Built=1` (`logs/seal-console.log`,
  `logs/verify-desktop.log`).
- **Desktop folder** `C:\Users\error\Desktop\StarlightHollow-11.111-2026-12-27`:
  32 files, 216,288,742 bytes (= stamp); EXE 208,892,032 bytes, SHA-256
  `deddf70f…7c717` equal to the stamp (`logs/exe-sha-desktop.txt`); seal
  check exit 0.
- **Ally zip** `C:\Users\error\Desktop\StarlightHollow-ally-11.111.zip` (whole
  Desktop folder, forward-slash entries only, no top-level folder entry):
  **139,970,278 bytes**, SHA-256
  **`ad77660cf7024ab1935694e15ab31c0cd4101501eafaa4d00073b1c467bcdb5b`**,
  **entries 32, backslashes 0, dir entries 0**, `unzip -t` exit 0 ("No errors
  detected"); unzipped to scratch: 32 files, `sha256sum -c` **31/31 OK**
  (`logs/zip-console.log`, `zip-hash.txt`, `zip-test.log`, `zip-entries.txt`,
  `sha-check-unzip.log`).
- **Old folder moved, not deleted:** `StarlightHollow-11.110-2026-12-27` is
  now at `C:\Users\error\freebuff\build\old-builds\StarlightHollow-11.110-2026-12-27`
  (beside the kept 11.103–11.109 folders). `StarlightHollow-ally-11.110.zip`
  stays on the Desktop. The Desktop holds one playable build (11.111) and ally
  zips 11.94–11.111.

## 6. What changed since 11.110, and what is in this build

**No game code changed since 11.110.** The only changed file in the range
`66783df..554504d` that is not docs is the `finds` probe
`godot/tools/qa/qa_238_secrets.gd` (637, +40/−3). The build is the same game as
11.110; the 11.110 change list (camera clear, movement feel, softer sounds,
bridge crossing camera) still applies.

The 637 change (not player-visible): the `finds` probe now re-presses `E` in
the find hold and `W`/`SPACE` in the glide flight when a desktop focus-out
makes Godot release pressed keys. Cause to a line: Godot 4.7.2
`scene/main/scene_tree.cpp`, `SceneTree::_notification` on
`NOTIFICATION_APPLICATION_FOCUS_OUT` calls `Input::release_pressed_events()`,
so `found_secret._process` reads `explorer.zap_held()` false and `hold`
decays. This is the engine's stuck-key safeguard, not a game defect; no game
file changed. Full record: `docs/qa/637-finds-hold.md`.

Branch `636-onboarding` (pieces 636 and 637, onboarding) is unmerged: **636 and
637 are not in this build.**

## 7. Known declared reds (sealed-EXE probes — not gate entries, not run)

- `qa_first_fifteen` 21 checks / 7 failures
- `qa_opening_loop` 7 checks / 2 failures
- `qa_331_perf` 7 checks / 1 failure
- `qa_331_stills` 24 checks / 1 failure
- `qa_356_cove_check` 90 checks / 1 failure

These are sealed-EXE probes, not part of the 124-entry gate. `scripts/probes.sh`
and the sealed probes were **not run** in this turn (not asked): the five reds
above were not reproduced against the 11.111 EXE, and the green sealed probes
(16 in 11.110) were not rerun either.

## 8. Not proven

- **No human play.** Nobody has played 11.111; the agent ran the boots and
  opened the stills listed in §4. No child, no ear listening, no hand play.
- **No gamepad and no touch run.** No real pad, no touch screen, no ROG Ally.
- **The `finds` re-press path is proven by diagnostics only.** The gate run at
  `b17c561` logged 0 `QA focus-out ignored` notices in `finds.log`, so no
  focus-out landed inside a hold or a flight in that run. The re-press path is
  proven by the two 637 diagnostics (`represses=1` → `taken=true`, and the
  glide flight failing without re-keys); the five windowed runs (83/0 each)
  had focus-out notices 2/1/1/0/0, none inside a hold or flight.
- **No sealed-EXE probe run** (§7): `PROBE_BIN_RUNNER` pack hash and the
  `mode=main-pack` branch were not exercised on the 11.111 EXE.
- **The 9 land stills are not all viewed**, and the 6 stills outside the seal
  were not retaken for 11.111.
- **GL fallback path** was booted only to the title card (§4), not played.
- 636 and 637 (onboarding, branch `636-onboarding`) are not in this build.

## 9. Files, bytes, hashes

| item | value |
|---|---|
| Source commit | `554504d2c0dea95b2af5b88260e99f440b24adbc` |
| Clone stamp commit (not pushed) | `b17c561821f5d958ed08f89cac2e98cae6f74a21` |
| Version string | `godot-alpha.11.111` (main repo `godot/VERSION` = `godot-alpha.11.75`) |
| Gate | 124 entries / 5,075 pass lines / 0 fail lines / exit 0 / SUITE PASSED / tree clean |
| PACK | `PACK OK  entries=2250 allowlisted=2250 unexpected=0 missing=0 forbidden=0` |
| EXE | 208,892,032 bytes, SHA-256 `deddf70ff10bb1fe2802ce1f261b4400f1e824914ab5402737a3760c79a7c717` |
| Seal / Desktop folder | 32 files, 216,288,742 bytes, `SHA256SUMS` 31/31 OK, seal check exit 0 |
| Ally zip | 139,970,278 bytes, SHA-256 `ad77660cf7024ab1935694e15ab31c0cd4101501eafaa4d00073b1c467bcdb5b`, 32 entries, `unzip -t` OK, 31/31 OK after unzip |
| Desktop | `StarlightHollow-11.111-2026-12-27` only playable build; ally zips 11.94–11.111; 11.110 in `build/old-builds/` |
| Evidence | `docs/qa/637/` (`gate/` 124 logs + summary, `logs/` export, boots, seal, zip; `stills/`; `scripts/`; also `docs/qa/637-finds-hold.md`) |

## 10. State and next step

- Main repo, `godot-development`: start `518f1ca` (637 record, pushed), then
  this record, the 638 evidence and the `MISSION_STATE.md` / `HANDOFF.md`
  checkpoint lines, committed and pushed (docs only). HEAD = origin; tracked
  tree clean.
- Clone `C:\Users\error\freebuff\build\starlight-build-11.111` kept at stamp
  `b17c561` with the gate folder and the seal.
- **Next step:** hand play of 11.111 (owner or child), a pad and touch check,
  and `scripts/probes.sh` against the sealed 11.111 EXE if wanted (the five
  known reds stay open; they were not rerun). The next game work is the next
  unblocked milestone item in `MISSION_STATE.md`; branch `636-onboarding` stays
  unmerged until merged on purpose.
