# Piece 693 - close the 692 audit defect (F1) and correct the 691 record wording

Date: 2026-12-30. Branch `godot-development`. Start HEAD `843979f` (692 audit record).
Code commit `11a5e72` (pushed before the gate). No build, no export, no `VERSION`, no
Desktop, no reseal. Cap: 80 minutes (gate about 52).

## 1. What changed

### 1.1 F1 - write the pending save on close (game code, 3 files, small)

- `godot/world/meadow.gd`:
  - new `_flush_pending_save()`: `if progress != null and progress.write_pending(): progress.write()`.
    One write of the whole checkpoint; nothing pending means no write; no wait and no
    change to the 1.5 s delay.
  - `_notification(NOTIFICATION_WM_CLOSE_REQUEST)` calls `_flush_pending_save()` first, before
    `_drop_island_cache()` and `_close_game_after_audio()`.
  - `_close_game_after_audio()` calls `_flush_pending_save()` right after `closing = true`,
    before the audio stop and the 0.25 s wait (covers any other caller of the close path).
- `godot/ui/developer_console.gd::_quit_after_audio()`: same flush (`if game.progress != null
  and game.progress.write_pending(): game.progress.write()`) before stopping audio and quitting.
- No other game file changed. `godot/VERSION` and `godot/project.godot` untouched.

### 1.2 Close-path checks in `qa_roll_stand.gd` (probe only, additions only)

The diff of `godot/tools/qa/qa_roll_stand.gd` is **pure addition** (128 inserted lines, 0 removed):
no bar, no existing check text, no measurement window and no check count of the existing
checks changed.

- A child mode `--qa-roll-close-child=<mode>` (passed after `--`): boot, go to the Grove, then:
  - `early`: `stand._seat()`, wait 0.2 s (inside the 1.5 s delay), close with
    `game.notification(Node.NOTIFICATION_WM_CLOSE_REQUEST)`.
  - `late`: `stand._seat()`, wait 1.8 s (past the delay), then the same close.
  - `idle`: one plain `game.progress.write()`, wait 0.2 s, then the same close with nothing
    pending.
  - `devquit`: `stand._seat()`, wait 0.2 s, then `game.developer_console._quit_after_audio()`
    (the method the console `quit` verb runs; the child is started with `--dev`, and it
    records whether the developer console was present).
  The child writes a sidecar (`pending_before_close`, `flag_before_close`, `rev_before_close`,
  `checkpoint`, `dev_console_present`) with what it saw just before closing.
- The parent probe runs those four children as separate headless processes
  (`OS.create_process`, same engine, `--path` = the project, save base from
  `STARLIGHT_QA_SAVE_BASE`), waits for each to exit, and reads the save back from disk
  itself (a fresh process read). Five new checks at the end of `_scenario()`, after
  `_final_reload_and_stills()`:
  1. early: child exited 0, pending was true and the flag was not on disk at close time.
  2. early: the flag is on disk after the close, valid save, no `.tmp`.
  3. late: the timer had already written the flag, it is on disk.
  4. idle: no extra write (disk revision = child checkpoint, no flag).
  5. devquit: developer console present, pending true at quit, flag on disk after the quit.
- Check counts: headless **108** (was 103), windowed **116** (was 111), with stills **123** (was 118).
  Existing bars (p95 <= 22.2, 0 over 22.2, tick, mesh, etc.) and the seat measurement window
  are untouched.

### 1.3 Record wording (docs only, no reseal)

- `docs/qa/691-build-11.122.md`:
  - version line: the headless and windowed packed boots print `version=godot-alpha.11.122`;
    the GL fallback boot (`--qa-start294`) prints no version line: version 11.122 is proven by
    the two other boots, `BUILD.txt`, `godot/VERSION` / `godot/project.godot` and the single
    `godot-alpha.11.122` string in the EXE (692 audit C2).
  - reseal section: `reseal-691.sh` copied `BUILD-NOTES.md`, `CREDITS.md` and the draft of the
    record it found at that moment; **the record copy inside the Desktop folder and the ally
    zip is an earlier draft** (157 lines vs 178), ending `## Final reseal numbers` with the
    placeholder `(see section below after reseal-691.sh)`; the final numbers live only in the
    repo record and logs (692 audit C1).
- `MISSION_STATE.md`: the 691 checkpoint block carries the same two notes (earlier-draft record
  copy; GL fallback boot prints no version).
- The Desktop folder, the stamp and the ally zip were not touched; no reseal.

## 2. Proof before the gate

### 2.1 Before the fix (692 audit, same tree minus 11a5e72)

`docs/qa/692/logs/save-quit_early.log`: seat, `NOTIFICATION_WM_CLOSE_REQUEST` 0.2 s later,
process exits: disk stayed rev 2, **no `roll-grove`** (flag lost). `quit_late` (1.8 s) kept
the flag (rev 3).

### 2.2 After the fix, headless `qa_roll_stand` (`docs/qa/693/logs/roll_stand-headless.log`)

`QA qa_roll_stand: 108 check(s), 0 failure(s), 110 s`, exit 0. Close-path lines:

```
ROLL693 close_path mode=early child_exit=0 side={ "mode": "early", "pending_before_close": "true", "flag_before_close": "false", "rev_before_close": "2", "checkpoint": "2", "dev_console_present": "true" } disk_rev=3 disk_flag=true valid=2 tmp=0
ROLL693 close_path mode=late child_exit=0 side={ "mode": "late", "pending_before_close": "false", "flag_before_close": "true", "rev_before_close": "3", "checkpoint": "3", "dev_console_present": "true" } disk_rev=3 disk_flag=true valid=2 tmp=0
ROLL693 close_path mode=idle child_exit=0 side={ "mode": "idle", "pending_before_close": "false", "flag_before_close": "false", "rev_before_close": "3", "checkpoint": "3", "dev_console_present": "true" } disk_rev=3 disk_flag=false valid=2 tmp=0
ROLL693 close_path mode=devquit child_exit=0 side={ "mode": "devquit", "pending_before_close": "true", "flag_before_close": "false", "rev_before_close": "2", "checkpoint": "2", "dev_console_present": "true" } disk_rev=3 disk_flag=true valid=2 tmp=0
```

### 2.3 After the fix, separate child runs read back by the shell (`docs/qa/693/logs/close-path-summary.txt`)

Each mode runs `qa_roll_stand.gd -- --qa-roll-close-child=<mode>` in its own process with its
own save base, exits through the real close path, and the shell then reads the save files:

| Mode | Child exit | Sidecar before close | Disk after close (fresh read) |
|---|---|---|---|
| `early` | 0 | pending=true, flag_on_disk=false, rev 2 | flag **yes**, rev 3, valid 2, tmp 0 |
| `late` | 0 | pending=false, flag_on_disk=true, rev 3 | flag yes, rev 3 |
| `idle` | 0 | pending=false, flag_on_disk=false, checkpoint 3 | flag no, rev 3 (unchanged) |
| `devquit` | 0 | pending=true, flag_on_disk=false, rev 2, dev console present | flag **yes**, rev 3 |

## 3. Gate on `11a5e72`

Fresh clone `/c/Users/error/freebuff/build/starlight-build-693` of `origin godot-development` at
`11a5e72aca3bcfb73c241e84a9ea75309b9ebb44` (`docs/qa/693/logs/gate-clone.txt`), `qa.ps1 -Godot <4.7.2 console>
-Out build/qa/693-gate`, 127 entries, run 14:36:01 - 15:31:45 UTC (55 min 44 s including clone and import;
`gate-start-utc.txt`, `gate-end-utc.txt`).

`docs/qa/693/logs/gate-summary.txt` (`suite-summary.txt`):

```
suite run 2026-12-30 15:31:44 UTC
commit=11a5e72aca3bcfb73c241e84a9ea75309b9ebb44
tree=clean
entries=127
pass-lines=5346
fail-lines=0
exit=0
verdict=SUITE PASSED
```

`pass-lines` 5341 -> 5346 = the 5 new close-path checks. Gate exit 0 (`gate-exit.txt`).

`roll_stand` entry (windowed, `docs/qa/693/logs/roll_stand-gate.log`):

```
COST688 frames_seat frames=195 vsync_off=1 before_mean_ms=16.53 lit_frame_ms=17.11 after_mean_ms=16.69 p95_ms=17.11 max_ms=17.37 over_22_2=0
QA qa_roll_stand: 116 check(s), 0 failure(s), 181 s
```

All four `ROLL693 close_path` lines in the gate log match 2.2 (`early` and `devquit` disk_rev=3
flag=true; `late` rev 3 flag=true; `idle` rev 3 flag=false). Bars unchanged: p95 17.11 <= 22.2,
over_22_2=0, frames 195 (same as 688/691), tick and mesh checks unchanged.

## 4. What is proven and what is not

Proven:
- Window close inside the 1.5 s delay now writes the pending flag before the process exits
  (headless child processes, parent reads the save from disk; shell fresh read in 2.3).
- Window close after 1.5 s keeps the flag; a close with nothing pending writes nothing; the
  developer console quit verb inside the delay writes the pending flag.
- The 1.5 s delay, the close path's 0.25 s audio wait and the frame loop are unchanged.

Not proven / limits:
- The close-path checks run `stand._seat()` directly in the child (the same method `tick()`
  calls at the ring); the real walk-in seat is still covered by the existing probe checks.
- The audit and the close checks are headless for the child processes (a window close cannot
  be delivered to a hidden window in the gate); the windowed gate entry runs the same child
  processes from its probe.
- An OS kill (Task Manager, power loss, crash) inside the 1.5 s delay still loses the one
  flag: no code path runs on a hard kill. This is the remaining partial part of the save risk.
- No human play; the window-close check is scripted.

## 5. Files

- `godot/world/meadow.gd`, `godot/ui/developer_console.gd`, `godot/tools/qa/qa_roll_stand.gd`
  (code commit `11a5e72`), `docs/qa/691-build-11.122.md`, `MISSION_STATE.md`.
- `docs/qa/693/scripts/{gate-693.sh,run-693.sh}`, `docs/qa/693/logs/` (headless probe log,
  close-path summary and child logs, gate logs).
