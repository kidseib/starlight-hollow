# Piece 637 — the `finds` hold: cause and probe fix (gate red in 636)

Start HEAD `710ecff` (= origin, `godot-development`; tracked tree clean, the
four old untracked `.uid` probe files left alone). No game code changed, no
export, no seal, no Desktop change, `godot/VERSION` stays `godot-alpha.11.75`
in the main repo (the gate ran in a local stamp clone at `b17c561`, §5).
Record: this file. Evidence: `docs/qa/637/`.

## 1. What failed in the 636 gate

`docs/qa/636/gate/finds.log`: `qa_238_secrets.gd` (`finds`), 83 checks / 5
failures on `find-words-shade`. The tap check passed, then the 120-frame hold
loop ended with `node.taken == false` and
`S238_CHIME flag=find-words-shade playing=false length=0.00`. The log shows a
desktop focus-out inside the hold: `QA focus-out ignored
(--qa-no-focus-pause)`, printed by `meadow.gd` `_notification` and followed
by the return that keeps the game running.

## 2. The cause, to a line

**Which of the three was true: the press is released on the focus event,
before the hold threshold is crossed.**

- **Engine line.** Godot 4.7.2-stable, `scene/main/scene_tree.cpp`,
  `SceneTree::_notification`: on `NOTIFICATION_APPLICATION_FOCUS_OUT` (and
  `_IN`) it sets `Input::get_singleton()->application_focused` and calls
  `Input::get_singleton()->release_pressed_events()` — "keyboard state still
  needs to be released after focus loss" (the joypad state is kept only when
  the unfocused-joypad setting is off). `release_pressed_events()` drops every
  pressed key, mouse button and action. `meadow.gd`'s
  `--qa-no-focus-pause` early return only stops the **pause**; it does not
  and cannot stop the engine's release.
- **Game line.** `found_secret.gd::_process` reads `pressing := holding()`;
  `holding()` calls `explorer.zap_held()`; `explorer.gd:1650` `zap_held()` is
  `active and (zap_finger >= 0 or (not touch_mode and
  Input.is_action_pressed("zap")))`. When the action is released, `pressing`
  is false, so `hold = maxf(0.0, hold - delta * 1.9)` and the lift condition
  `hold >= 1.0` is never reached.
- **Measured on the real game** (`docs/qa/637/diag_focus.gd`, windowed D3D12
  1280x720 on the main tree, real desktop focus-out made with a helper
  WinForms window, fresh data root; `docs/qa/637/diag_focus.log`):

  | frame | focus | `Input.is_action_pressed("zap")` | `zap_held()` / `holding()` | `node.hold` | `taken` |
  |---|---|---|---|---|---|
  | 12 | true | true | true | 0.270 | false |
  | 13 (steal starts) | true | true | true | 0.288 | false |
  | focus-out line printed | true→false | — | — | — | — |
  | 14 | false | **false** | **false** | 0.306 | false |
  | 15 | false | false | false | 0.272 | false |
  | 20 | false | false | false | 0.111 | false |
  | 30 | false | false | false | 0.000 | false |
  | 145..299 | true again | **false** | **false** | 0.000 | false |

  `D637_END taken=false max_hold=0.306 pressed_frames=14 first_drop_frame=14`.
  The window kept running for all 300 frames (5 s) and `node.hold` went on
  decaying while unfocused, so:
  - *not* "a focus-out stalls the frame loop past the threshold": the probe's
    physics frames and `_process` kept running;
  - *not* "`_process` really does bail while unfocused despite the flag":
    `hold` decayed from 0.306 to 0.000 across frames 14–30, so `_process` ran;
  - **yes** to "the press is released on the focus event before the hold
    threshold is crossed": at frame 14, one frame after the focus-out,
    `pressed`, `zap_held()` and `holding()` are all false and `hold` never
    reaches 1.0. When focus came back at ~frame 145 the press stayed released
    (no new key-down), so the hold never resumed. In the gate, the loop was
    120 frames, shorter than the gap, so the find never lifted.
- **Not a game defect — no game change.** The release on focus loss is the
  engine's stuck-key safeguard: an unfocused window must not keep an action
  pressed (a find that lifts by itself while the window is unfocused would be
  a real bug). A child cannot keep pressing into an unfocused window; the
  game's own hold is meant to decay when the hand is not held
  (`found_secret.gd`). `found_secret.gd` and `explorer.gd` were **not**
  changed.

## 3. The probe fix (`godot/tools/qa/qa_238_secrets.gd`, `_visit_and_take`)

The hold loop no longer sleeps a fixed 120 frames. It now:

- holds `E` down (`_key(KEY_E, true)`);
- each physics frame reads the game's own hold state: `node.hold` (the
  game's 0.0–1.0 hold accumulator) and `node.holding()` (whether the game
  reads the hand as held, through `explorer.zap_held()`);
- if `node.taken` becomes true, reads the chime on that frame exactly as
  before (`game.sound.effects.playing`, stream length);
- if the game no longer reads the hand as held while the probe still means to
  hold `E`, sends the same key down again (`_key(KEY_E, true)`) and counts it;
- waits up to 600 physics frames (10 s) for the lift. This is a wait cap, not
  a tolerance: the lift still requires the game's own `hold` to reach 1.0
  (0.8 s of pressed time), and a miss still fails `_check(bool(node.taken),
  "A held hand takes the %s find")` with exit 1;
- prints one diagnostic line
  `S238_HOLD flag=… held_frames=… max_hold=… represses=… taken=…`.

Unchanged: the tap check, the save flag check, the save-file-on-disk check,
the pop check (`visible == false` after 0.6 s), the chime check
(`chime_playing and absf(chime_length - 0.55) < 0.06`), the check count (83),
every other placeholder and every other gate entry. No game file changed.

**A second focus-out dependency in the same probe, found and fixed the same
way.** The first five-run attempt (hold loop fixed, `_flight` not yet) failed
run 1 with 83 checks / 1 failure, and the stderr held one line:
`ERROR: FAIL: Let go above the ledge, the sail lands on it (y=6.64, top=5.37)`.
The log showed a focus-out inside the third glide flight:
`S238_FLIGHT hold=true pressed=false glided=false cross=-1.00 land_y=6.64`
right after `QA focus-out ignored (--qa-no-focus-pause)`: the released SPACE
dropped the held jump mid-air, the sail never opened and the landing missed.
The probe's `_flight` holds `W` and jump through the run-up and the flight,
so it now puts `W` (`forward`) and `SPACE` (`jump`) back down in the same way
when the engine drops them while the flight still means them held; it prints
`rekeys=N` in `S238_FLIGHT`. (That failed log was not kept when the runs were
restarted after this second fix.) No bar or check changed: “A plain jump
never opens the sail”, the two crossing checks and “Let go above the ledge,
the sail lands on it” are the same lines as before.

**Proof of the re-press path** (`docs/qa/637/diag_focus_fix-excerpt.log` — the
lines kept from the run; the full log file was deleted by a shell slip; run
exit 0, stderr 0 B; same focused-out test with the fix's re-press rule in the
loop):

```
D637_STEAL frame=12 fired=true
D637_F frame=14 pressed=true  zap_held=true  holding=true  hold=0.313 taken=false focus=true
QA focus-out ignored (--qa-no-focus-pause)
D637_F frame=15 pressed=false zap_held=false holding=false hold=0.342 taken=false focus=false
D637_F frame=16 pressed=true  zap_held=true  holding=true  hold=0.358 taken=false focus=false
...
D637_END taken=true max_hold=1.000 pressed_frames=47 first_drop_frame=15 represses=1 focus=false
```

One frame after the focus-out the press is gone, the probe sends `E` down
again (`represses=1`), the game sees the held hand again the next frame even
while the window is still unfocused, `hold` climbs to 1.000 and the find
lifts. The same focus-out without the re-press gave `taken=false` (§2).

## 4. Five runs in a row of `finds` (windowed D3D12 1280x720)

`docs/qa/637/scripts/finds5.sh`: the `finds` entry run five times in a row on
the fixed tree, same engine arguments as the gate for a `window` entry
(`--audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause --path godot
--script res://tools/qa/qa_238_secrets.gd`), fresh data root per run, one at
a time. Logs `docs/qa/637/finds5/finds-{1..5}.log`, summary
`docs/qa/637/finds5/runs.txt`:

| run | exit | secs | stderr | focus-out notices in log | result |
|---|---|---|---|---|---|
| 1 | 0 | 150 | 0 B | 2 | `QA qa_238_secrets: 83 check(s), 0 failure(s), 144 s` |
| 2 | 0 | 179 | 0 B | 1 | `QA qa_238_secrets: 83 check(s), 0 failure(s), 174 s` |
| 3 | 0 | 164 | 0 B | 1 | `QA qa_238_secrets: 83 check(s), 0 failure(s), 159 s` |
| 4 | 0 | 149 | 0 B | 0 | `QA qa_238_secrets: 83 check(s), 0 failure(s), 145 s` |
| 5 | 0 | 132 | 0 B | 0 | `QA qa_238_secrets: 83 check(s), 0 failure(s), 127 s` |

**5 of 5 runs green: 83 checks / 0 failures each, exit 0, stderr 0 B.** Four
desktop focus-out notices landed in those five runs (2, 1, 1, 0, 0), none of
them inside a hold or a flight: every `S238_HOLD` line reads
`held_frames=47..48 max_hold=1.00 represses=0 taken=true`, and every
`S238_FLIGHT` line has the same numbers as 11.110 (`cross=6.28 land_y=0.37` /
`cross=21.54 land_y=4.55` / `land_y=5.39 on_ledge=true`) with `rekeys=0`.
The re-press and re-key paths themselves are proven by the two diagnostics
above (`represses=1` → `taken=true`; the glide flight without re-keys failed
on a focus-out).

## 5. Full 124-entry gate

**GREEN: 124 entries, 5,075 pass lines, 0 fail lines, exit 0, `SUITE PASSED`,
tree clean — at clone stamp `b17c561` (`554504d` + the version stamp).**

- **Clone and stamp.** Fresh local clone
  `C:\Users\error\freebuff\build\starlight-build-11.111`
  (`git -c core.autocrlf=false -c core.eol=lf clone --shared -b
  godot-development`, `core.autocrlf=false`, `core.eol=lf` set in the clone),
  HEAD **`554504d2c0dea95b2af5b88260e99f440b24adbc`**, status empty
  (`docs/qa/637/logs/clone.log`, `clone-head.txt`, `clone-state-before.txt`).
  Local stamp commit (not pushed): **`b17c561821f5d958ed08f89cac2e98cae6f74a21`**
  = `554504d` + `godot/VERSION` = `godot-alpha.11.111` and
  `godot/project.godot` `config/version="godot-alpha.11.111"` — two files, two
  lines (`logs/stamp-sha.txt`, `logs/stamp.diff`, `logs/stamp-stat.txt`).
  Pre-import `--headless --path godot --import` exit 0 (`logs/preimport.log`);
  six untracked import `.uid` files removed and added to the clone's
  `.git/info/exclude`; `git status --porcelain` in the clone empty before and
  after the gate (`logs/gate-status-before.txt`, `gate-status-after.txt`, 0 B).
- **One accepted run.** `qa.ps1 -Godot <main toolchain 4.7.2 console> -Out
  build/qa/637b-gate` in the clone, 19:29:46–20:12:24 UTC (42 min 38 s;
  `logs/gate-start-utc.txt`, `gate-end-utc.txt`, `gate-console.log`). A first
  attempt started 19:25:02 UTC was cut off by a computer disconnect after
  7 logs (`logs/gate-console-killed.txt`); that partial folder was deleted and
  the accepted run above is the only one kept. All 124 per-test logs + summary
  in `docs/qa/637/gate/` (125 files).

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

| run | commit | entries | pass lines | fail lines | exit | verdict |
|---|---|---|---|---|---|---|
| Gate in clone | `b17c5618` | 124 | 5,075 | 0 | **0** | **SUITE PASSED** |
| 11.110 gate for comparison | `c59f39d3` | 124 | 5,074 | 0 | 0 | SUITE PASSED |
| 636 red gate for comparison | `2a173a7a` | 124 | 5,070 | 0 | 1 | SUITE FAILED: 1 script(s) |

Console: **124 entries `ok`, 0 `FAIL` entries, `gate-exit=0`**. Per-log PASS
counts against the 636 gate: every log is identical except `finds.log`
(636: 78 PASS → 637: 83 PASS — the five checks that failed in 636 now pass),
5,070 + 5 = 5,075. Against 11.110 (5,074): +1, the `third_person` check added
by 631 (53 → 54 checks). No check was removed or added in 637.

ERROR lines: 18 logs with `^ERROR` lines (636: 14 / 11.110: 19), 14 of them
exit-time `resources still in use at exit` (13 × "2 resources" + 1 × "4
resources"); 18 logs with the `ObjectDB instances were leaked at exit`
WARNING (636: 15 / 11.110: 23). The rest are deliberate guard lines
(`guard_fixture` two `ERROR: FAIL`, `storage_paths` readonly-install,
`LandmarkArt` ×3, one `Condition "p.d == 0"`); `SCRIPT ERROR` only in
`guard_fixture` (deliberate). **0 failures outside the deliberate guard
fixtures.**

Key entries that passed:

- **`finds` (`qa_238_secrets.gd`): 83 checks / 0 failures, 100 s, exit 0**
  (`docs/qa/637/gate/finds.log`). No desktop focus-out notice in this log at
  all (0 occurrences of `QA focus-out ignored`); all six `S238_HOLD` lines
  read `held_frames=47 max_hold=1.00 represses=0 taken=true`; the three
  `S238_FLIGHT` lines are the same numbers as 11.110 (`cross=6.28 land_y=0.37`
  / `cross=21.54 land_y=4.55` / `land_y=5.39 on_ledge=true`) with `rekeys=0`.
- `version_stamp`: **9 PASS / 0 failures** (`godot/VERSION` reads
  `godot-alpha.11.111`; VERSION, project.godot and the running engine agree).
- `bridge_cross`: **8 checks / 0 failures**, `CROSS along_start=7.0
  along_end=-6.1 frames_on=76 y_min=-1.62 y_max=-1.26 lateral=0.02 step=0.10
  cam_jump=0.04 fell=false` (same as 11.110 and 636).
- `third_person`: **54 checks / 0 failures**, `TAP631 dip=0.0253
  tick_drop=0.0903 settled_step=0.00000 settled_y=2.3796 apex=0.985 ticks=58`.
- `first_sixty`: 23 PASS / 0 failures; `FIRST_SIXTY: seconds=59.85 frames=3591
  reached=40/40 interactions=33 per_minute=33.1 max_gap=4.3`.
- `quest_campaign`: 0 failures. `exit_audio`: 3 checks / 0 failures (83 s).

**The five declared known reds are not gate entries and were not run:**
they are sealed-EXE probes, and no 11.111 EXE exists yet. Not run:
`scripts/probes.sh` and every sealed probe (`qa_first_fifteen` 21/7,
`qa_opening_loop` 7/2, `qa_331_perf` 7/1, `qa_331_stills` 24/1,
`qa_356_cove_check` 90/1). No export, PACK check, boots, stills, seal, ally
zip or Desktop change in this turn. The stamped clone (with its gate folder
`godot/build/qa/637b-gate`) is kept for the export next turn.

**What the gate does and does not prove about the fix.** `finds` passed in the
full suite here with no focus-out landing inside a hold or a flight; the
re-press path itself is proven by the two diagnostics in §2/§3 (`represses=1`
→ `taken=true`; the flight without re-keys failed on a focus-out), not by
these runs. The 124-entry gate was run once, not repeated.
