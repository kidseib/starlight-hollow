# 520 — D2 resume view jump fixed; real mouse-look driver for the Desktop build

21 December 2026. Branch `godot-development`, start HEAD = origin `3aa518e`, tree clean. No build, no export, no perf number or ceiling touched, no gate changed or relaxed, Desktop `C:\Users\error\Desktop\StarlightHollow-11.84-2026-12-21` not edited (scratch copy `%TEMP%\sh519-walk` only). Game code changed: `godot/player/explorer.gd` only. Probes/tools added: `godot/tools/qa/qa_520_resume_look.gd` (+ `.uid`), `godot/tools/qa/windows/mouselook.ps1`. Stills: `docs/qa/520/stills/`.

## 1. Part 1 — D2, the view jump on resume

### Cause
`Explorer.set_active(true)` grabs the pointer (`Input.mouse_mode = CAPTURED`). When the pointer is grabbed again from an off-centre spot (the pause card's `Keep exploring` button, the developer console, the title card's `Play`), the engine's first captured `InputEventMouseMotion` can carry the jump from the old pointer spot to the capture point. `Explorer._input()` applied `event.relative * LOOK_STEP` to every captured motion, so that first delta turned the view heading (519 saw about a quarter turn in first person).

### Fix (`godot/player/explorer.gd`)
- New flag `look_capture_grace` (next to `touch_mode`). In `set_active()`, whenever the wanted mode is `MOUSE_MODE_CAPTURED` and the pointer is not already captured, the flag is armed before `Input.mouse_mode = wanted_mode`. Every pointer grab goes through `set_active(true)`: pause card resume (`meadow._begin_play`), developer console close (`developer_console.close` → `set_active(true)`), first `Play` (`_begin_play`), any other menu that hands control back the same way. Touch mode (`set_active(true)` with `touch_mode`) asks for `VISIBLE`, so it is not affected. The intro cinematic hands over through `_begin_play` → `set_active(true)`, so it is covered.
- In `_input()`, the captured-motion branch (`Input.mouse_mode == MOUSE_MODE_CAPTURED or qa_look_input`): if `look_capture_grace` is set, a zero-length motion (the engine's own capture reset event) is ignored and does not spend the grace; the first real motion clears the flag and is dropped (no `_look`) on the real captured path. `qa_look_input` probes bypass the drop and keep their exact pixel-to-angle gain, so 517/489-style injected-look probes are unchanged.
- Third person and first person share the same `_look()` branch, so both are covered.

### Probe — `godot/tools/qa/qa_520_resume_look.gd`
What it does per land: boot the fixture save on the title card → press `Play` → wait for the world and control → (third person) record the shown camera forward yaw/pitch and the child's heading/`look_pitch` → `Esc` → check pause card open, child inactive, mouse mode `CAPTURED → VISIBLE` → park the pointer on `Keep exploring` → press it (Enter on the focused button, click fallback) → check card closed, child active, mouse mode `CAPTURED` → send the first post-resume motion event (360 px right, 40 px down: the re-capture jump) through the game's normal captured-mouse path (`qa_look_input` off) → wait 10 frames → measure the shown camera yaw and pitch again → check each delta `< 0.02 rad` → then send a −140 px move and check the view still turns (`> 0.05 rad`). Then repeat in first person (`explorer.toggle_view()`).

Fixture: the 514 Grove walk save with `zone` set to the land and three sunbeams lit (opening ready), same fixtures as 517 (`build/qa/517/fixtures/{grove,peaks}-0.json`, gitignored), copied to the scratch save base per run.

Command (from repo root, fresh save base per run, never the real user data):
```
P=C:/Users/error/freebuff/projects/StarlightHollow
STARLIGHT_QA_SAVE_BASE="$P/build/qa/520/run-after-grove/save" \
QA520_LAND=grove QA520_FIXTURE="$P/build/qa/517/fixtures/grove-0.json" \
powershell.exe -NoProfile -ExecutionPolicy Bypass \
  -File godot/tools/qa/windows/qa.ps1 -Out build/qa/520-after-grove \
  -Scenario tools/qa/qa_520_resume_look.gd
```

### Numbers (before and after the fix)

"Before" = rerun on the clean tree (`git checkout` of `explorer.gd`, tree at `3aa518e`) with the same probe; "after" = with the fix. All runs: 24 checks each, 11 s.

| Land | View | Run | cam yaw before → after (Δ rad) | cam pitch before → after (Δ rad) | child heading Δ / pitch Δ (rad) | Failures |
|---|---|---|---|---|---|---|
| Letterleaf Grove | third person | before | 0.0425 → −1.0074 (**1.0499**) | −0.0897 → 0.0266 (**0.1163**) | 1.0498 / 0.1166 | 6 of 24 |
| Letterleaf Grove | third person | after | 0.0425 → 0.0425 (**0.0000**) | −0.0897 → −0.0897 (**0.0000**) | 0.0000 / 0.0000 | 0 of 24 |
| Letterleaf Grove | first person | before | −0.6415 → −1.6913 (**1.0498**) | 0.1166 → 0.2333 (**0.1166**) | 1.0498 / 0.1166 | (same run) |
| Letterleaf Grove | first person | after | 0.4082 → 0.4082 (**0.0000**) | 0.0000 → 0.0000 (**0.0000**) | 0.0000 / 0.0000 | (same run) |
| Pattern Peaks | third person | before | 0.0425 → −1.0074 (**1.0499**) | −0.0897 → 0.0266 (**0.1163**) | 1.0498 / 0.1166 | 6 of 24 |
| Pattern Peaks | third person | after | 0.0425 → 0.0425 (**0.0000**) | −0.0897 → −0.0897 (**0.0000**) | 0.0000 / 0.0000 | 0 of 24 |
| Pattern Peaks | first person | before | −0.6415 → −1.6913 (**1.0498**) | 0.1166 → 0.2333 (**0.1166**) | 1.0498 / 0.1166 | (same run) |
| Pattern Peaks | first person | after | 0.4082 → 0.4082 (**0.0000**) | 0.0000 → 0.0000 (**0.0000**) | 0.0000 / 0.0000 | (same run) |

`LOOK_AFTER` (−140 px, normal captured path, after the resume): **0.4082 rad** in every leg, before and after, so look still turns the view and the drop does not leave look dead. Logs: `godot/build/qa/520-before-{grove,peaks}/qa_520_resume_look.log` and `godot/build/qa/520-after-{grove,peaks}/qa_520_resume_look.log` (gitignored); still `p520-<land>-after-resume.png` per run.

Also rerun focused after the fix: `qa_517_camera.gd` on the Grove fixture → 36 checks, 0 failures (12 s) (`build/qa/520-517/qa_517_camera.log`). It is not in `run_suite.sh`; the full suite below covers the entries that are.

Limits of the probe: the harness window is not driven by a human mouse, so the natural capture produces no non-zero motion event there; the probe sends the re-capture jump as the first real post-resume motion event on the real captured path. The fix drops the first real motion after any pointer grab; zero-length events do not spend it.

## 2. Part 2 — mouse-look driver for the packed Desktop build (11.84)

### Why the 519 tools produced no turn
- `build/qa/519/work/in519.ps1` splits steps on `:` and matches `$cmd = $p[0]`, but the 519 calls used spaces (`mouse 50 0`, `face 10:16:0`, `abs 300 500`, `key v:100`). Only `fg` ever matched; no motion was sent. The 519 claim "SendInput did nothing" was therefore not a test of SendInput.
- The 514 `input.ps1` had a wrong 40-byte `INPUT` struct.

### What works — `godot/tools/qa/windows/mouselook.ps1`
- 40-byte `INPUT` (explicit 32-byte union), real relative `MOUSEEVENTF_MOVE` (`0x0001`) with **no** `ABSOLUTE` flag, 16-px steps 16 ms apart over several frames.
- DPI-aware (`SetThreadDpiAwarenessContext(-4)`) so coordinates are physical pixels at 150 % display scale.
- `clickat` moves (absolute), waits 180 ms so the Godot button sees the hover, then presses and releases. A single move+press in one batch only hovered the button (Play became highlighted but was not pressed); with the wait it pressed on the first try for `Keep exploring`, and Play started after the hover click + `lmb`.
- `focus` brings the game window to the foreground with `AttachThreadInput` + `BringWindowToTop` + `SetForegroundWindow`.
- `key` sends real virtual-key down/up (V, Esc, W/A/S/D/E/Q/F/R/C/X work through the same path).

### Exact recipe (scratch copy only)
```
# 1. scratch copy (never the Desktop folder)
copy "C:\Users\error\Desktop\StarlightHollow-11.84-2026-12-21" "%TEMP%\sh520-walk"
copy a Grove save to "%TEMP%\sh520-walk\data\saves\normal\starlight-hollow-adventure-0.json"

# 2. launch (scratch exe, 11.84: EXE SHA-256 0bdab482...b959),
#    keep the pid
start "%TEMP%\sh520-walk\StarlightHollow.exe" --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0

# 3. from the repo root: focus, then click Play at (417,564)
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/mouselook.ps1 -Pid_ <pid> -Action focus
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/mouselook.ps1 -Pid_ <pid> -Action clickat -X 417 -Y 564
#   (if the title card is still up, run clickat again: the first press only hovers)

# 4. third person: turn 320 px right in 20 steps
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/mouselook.ps1 -Pid_ <pid> -Action move -DX 16 -DY 0 -Steps 20 -Gap 16

# 5. first person: V, then turn again
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/mouselook.ps1 -Pid_ <pid> -Action key -Key v
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/mouselook.ps1 -Pid_ <pid> -Action move -DX 16 -DY 0 -Steps 20 -Gap 16

# 6. pause / resume: Esc, then click Keep exploring at (420,562)
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/mouselook.ps1 -Pid_ <pid> -Action key -Key escape
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/mouselook.ps1 -Pid_ <pid> -Action clickat -X 420 -Y 562
```
After Play the window is 1800x1035 at (0,0); while captured, `GetCursorPos` stays at the window centre (900,534) and the view turns. Screen stills in this piece were taken with a crop of the 1800x1035 window at (0,0) (gitignored `build/qa/520/work/shot.ps1`).

Note for next walks on a build with the 520 fix: the first real motion after a resume or a pointer grab is dropped on purpose, so send one step and look from the next one on. On the 11.84 build (before the fix) the first motion after resume can be eaten by the jump.

### Proof on the packed Desktop build (11.84, scratch copy)
| Still | View | What it shows |
|---|---|---|
| `docs/qa/520/stills/01-grove-3p-before.png` | third person | Grove, child in chase camera, Sun Arch / gate near centre; pointer captured; after −20 steps (returned to the start heading) |
| `docs/qa/520/stills/02-grove-3p-after-turn.png` | third person | after `move 20×(16,0)`: Sun Arch and gate moved left, the Hollow gate and meadow opened on the right — **view turned** |
| `docs/qa/520/stills/03-grove-1p-before.png` | first person | after `V`: no child body, Leafwhisk in hand, same heading as 02 |
| `docs/qa/520/stills/04-grove-1p-after-turn.png` | first person | after another `move 20×(16,0)`: gate moved from left to centre-right, trees shifted left — **view turned** |
| `docs/qa/520/stills/05-grove-1p-pause-card.png` | first person, paused | pause card `Take a little break / Keep exploring` over the frozen view |
| `docs/qa/520/stills/06-grove-1p-after-keep-exploring.png` | first person, resumed | after `clickat` on `Keep exploring`: child camera back, heading same as 04 in this run (see note) |

Additional live checks in the same run: after resume a `move 20×(−16,0)` in first person returned the view to exactly the 03 heading (`p2.jpg`), so look works after resume too.

Honest note on the live resume: with the SendInput click on 11.84 this run, `Keep exploring` resumed with **no visible jump** (04 and 06 are the same heading) — the old build did not reproduce D2 through the synthetic click. The probe reproduces the jump deterministically (first captured motion event after resume: 1.05 rad yaw, 0.116 rad pitch before the fix; 0.0000 after) and the fix is tested there. The 519 by-hand D2 observation (real click through the chat tool: jump to about west in first person) is unchanged evidence that the jump happens with a real pointer.

### Not proven / not done
- No build or export in this piece: the 520 fix is **not** in the Desktop 11.84 build yet; a later build is needed for a live resume check of D2.
- Frame rate not measured; look sensitivity/gain on the Desktop build not measured as an angle (proof is the stills before/after; cursor stays centred).
- Probe fixture saves come from the 514 agent walk save (gitignored, not committed); recipe given above.
- Full clean-tree suite on the final commit `4875794` (after this record was committed; logs in gitignored `godot/build/qa/520-suite1` and `520-suite2`): **run 1 PASSED — 98 entries, 4,624 pass lines, 0 fail lines, exit 0, `tree=clean`, 22:16:52 UTC. Run 2 FAILED — 98 entries, 4,609 pass lines, 1 fail line, exit 1, `tree=clean`, 22:47:46 UTC; the only failure is `qa_494_loading_splash.gd` "splash present at launch: LoadingSplash on FirstViewWarmupVeil" (its `FirstViewWarmupVeil` was not found in the 300-frame launch loop).** That script does not touch the 520 code (the 520 diff is only Explorer's captured-mouse look branch). It is a timing flake: rerun alone on the same tree 3 times in a row → fail, pass, pass (`build/qa/520-splash-1..3`, each 8–10 s). Run 2 started with a cold shader/file cache; run 1 and the two passing reruns did not fail. A second full green run did not fit before the 520 time stop; the tree was not edited to chase it and no gate was changed. Next piece: rerun the full suite once more on `4875794` (or after the next commit) and decide whether to fix the launch-loop timing in `qa_494_loading_splash.gd`.
