# Audit of piece 643 — the story ending (and the 11.112 sealed window size)

28 December 2026 UTC. Branch `godot-development`, main tree, HEAD `9078622`
(the ending landed at `327713c`; the code diff audited is `a3c16b9..327713c`;
`9078622` changed docs and `build.ps1` only). No game code changed by this
audit. No export, no `godot/VERSION`, no `godot/project.godot` change, no perf
ceiling moved. Probe added: `godot/tools/qa/qa_643_audit.gd` (evidence only,
not a suite entry). Logs: `docs/qa/643/logs/qa_643_audit-run{1,2,3}.log`,
`docs/qa/643/logs/sealed-1200x690/`.

## 1. Commands

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 \
  -Out build/qa/643/auditN -Scenario tools/qa/qa_643_audit.gd      (N = 1, 2, 3)
bash docs/qa/643/scripts/probe-one-643.sh \
  C:/Users/error/freebuff/build/starlight-build-11.112/godot/build/windows-11.112-final/StarlightHollow.exe \
  .toolchain/Godot_v4.7.2-stable_win64_console.exe godot/tools/qa \
  godot/build/qa/643/sealed-probe docs/qa/643/logs/sealed-1200x690 qa_bridge_cross
```

Runs: audit1 **43 checks, 2 failures** (both were probe faults, fixed below),
audit2 **44 checks, 0 failures** (110 s), audit3 **44 checks, 0 failures**
(110 s). Window 1280x720 (qa.ps1 sets `STARLIGHT_QA_GRABBER=0`, log line
`START_WINDOW skipped=qa window=1280x720 vsync=1`), D3D12 forward_plus,
`host touchscreen=false`.

Probe faults fixed between audit1 and audit2 (not game defects): (a) the hum
check read `-72.5 dB` 0.5 s after arriving in the Hollow because the sound ramp
up from the lit floor takes about 3 s; the probe now waits up to 6 s for the
dark hum before reading it (`hum_before` then reads > -30 dB). (b) the pad
check failed at the title because a stray desktop mouse-motion event flipped
`hud.pad_active`; the pad scan now holds `hud.pad_active = true` at every scan
(the real injected joypad event is still checked once, and the count of pad
scans is recorded).

## 2. Exactly once on a quiet host (check 1)

- Same call stack, immediately after the real Hollow lantern `_pay()` with six
  lanterns already lit: `_on_relit_beat("hollow", ...)` twice more and a direct
  `_begin_story_ending("same_frame")` call. Result: `story_ending_plays == 1`,
  `story_ending_active == true`, `story_ending_done() == true` on the same
  call stack; one `END643 start` line in the log; still 1 at the title, after
  the ending's own meadow `_physics_process` frames ran with all 7 flags lit.
  Why: `_begin_story_ending` sets `story_ending_active = true` and
  `progress.story["story-ending"] = true` (and writes the save) before it
  returns, and the meadow frame trigger checks both (`meadow.gd:2270`); the
  whole sequence is synchronous, so same-frame calls hit the guard.
- After the title, Play: plays stays 1 after 4 frames and after the walk-back.
  She walks from the stand (7.00 m from the tree axis) to 8.87 m and back to
  7.21 m, then stands 3 s at the tree with 7 lanterns lit and two more
  `_on_relit_beat("hollow", ...)` calls: `plays=1`, `active=false`, no card
  (audit2/3 PASS; audit1 the same after the probe fix).
- Reload on the finished save (game freed, fresh `meadow` on the same save
  base): title first; Play; after 3.0 s `plays=0`, no card, not active; star
  lit 5.20, hum stopped.

## 3. Save migration and fixtures (check 2)

Fixtures written by the probe as literal JSON files (version 1, revision 7,
pre-643 shape, **no** `story-ending` key), loaded through
`AdventureSave.new(catalog, base)` from disk:

| fixture | content | loaded result |
| --- | --- | --- |
| `-old1` | 1 lit lantern (`lantern-meadow`), `lantern_ways: ["grove"]`, no 643 key | count **1**, `zone_lantern_lit("meadow")` true, `island_unlocked("grove")` true, `story_ending_done()` **false** |
| `-old6` | 6 real lantern flags (meadow..cove) + duplicate `lantern-meadow`, strays `lantern-mars`, `lantern-`, `lantern-hollow ` (trailing space), `lantern-HOLLOW`, `story-ending `; `lantern_ways` opens the Hollow | count **6**, `story_ending_done()` **false**; booted from disk and played: `plays=0` after 1.5 s at the play screen, count 6, unfinished; travelled to the Hollow and paid its real lantern -> ending started **once**, card, title; save file then lists `story-ending` |
| `-seven` | each of the 7 zone lanterns listed twice (14 entries), no 643 key | count **7**, not 14, `story_ending_done()` **false** |
| `-done` | the 14 entries + the real `story-ending` | `story_ending_done()` **true**, count 7 |
| `-fresh643` | no files | count **0**, `story_ending_done()` **false** |
| `-replay643` | fresh base created after the old save's ending; 7 distinct lantern flags, no 643 key | loads unfinished at the title (`done=false`, count 7, `plays=0`); on Play the meadow frame trigger starts the ending once (**source=meadow**), card, title; next Play `plays=1`, no replay |

The `-old6` boot is the pre-643 save reaching the ending: literal old shape ->
count 6 -> real 7th lantern -> ending once. The `-replay643` boot is a fresh
save replaying the ending after the ending flag exists on another save.

## 4. Live lantern count (check 4)

- Code path: `_story_lanterns_all_lit()` (`meadow.gd:5079-5080`) is
  `progress.story_lantern_count() >= IslandRuntime.ZONE_LANTERNS.size()`.
  `story_lantern_count()` (`adventure_save.gd:242-248`) loops
  `content.zones` — keys `meadow,grove,falls,peaks,words,cove,hollow` (7) —
  and tests `story.get("lantern-" + zone_id, false)`. `story` is built at load
  by `_known_ids(latest.get("story"), story_ids)`
  (`adventure_save.gd:151,403-409`), which keeps only strings in the
  whitelist: `lantern-<zone>` for `content.zones` (line 104) plus the fixed
  `story_ids` set. No scene node is read.
- Measured: a flag set on the live save with the scene lantern still dark
  counts 1 (`flag true, scene lit false`); clearing it returns 0 with the
  scene unchanged. Duplicate entries collapse (14 entries -> 7); strays
  (`lantern-mars`, `lantern-`, `lantern-hollow `, `lantern-HOLLOW`,
  `story-ending `) are dropped; the `-old6` save boots with 6 and does not
  fire early. Exactly-once firing with 7 real flags is §2.

## 5. Frame cost across the ending (check 3)

Sampler: a Node `_process` wall-clock meter (no print inside the measured
window), 2.0 s baseline before the last lantern, the whole ending, 2.5 s after
the title; 22.2 ms is the project's existing frame bar (`qa_opening_loop`).
Three runs, same commit, host otherwise idle:

| phase | run 1 max | run 2 max | run 3 max |
| --- | --- | --- | --- |
| before (2 s, Hollow before pay) | 171.27 ms (one frame, -1.6 s) | 17.29 | 17.38 |
| travel_home (pay -> star) | 856.79 | 905.39 | 883.23 |
| star_window (star -50..+1000 ms) | 24.70 | 23.60 | 25.59 |
| lines (star+1 s -> card) | 28.02 | 46.51 | 25.39 |
| card | 22.23 | 23.66 | 23.48 |
| title (first 250 ms) | 21.45 | 17.66 | 17.53 |
| after (2.5 s title/play) | 17.43 | 17.85 | 17.57 |

- **Worst frame in the ending: 856.79 / 905.39 / 883.23 ms**, at ending
  +4.4..4.5 s, 1.75 s before the star. That is the Meadow island rebuild
  inside `_travel("meadow", true)`: the log shows `CACHE221 stale zone=meadow`
  -> `CACHE221 free zone=hollow` -> `GROUP265 build=fun_pass zone=meadow
  ms=410` + `CACHE221 miss zone=meadow`. It is the existing zone-travel load
  cost (the save's `story` changed, so the cached Meadow is invalid) and it
  happens behind the dark travel veil; 7 frames over 22.2 ms in that travel
  each run (856.79, 213.42, 165.02, 161.83, 155.87, 148.97, 32.48 ms in run
  1). It is repeatable and it is not the star-light frame.
- **Star-light frame: 24.70 ms (run 1, dt_star -7 ms), 25.59 ms (run 3,
  dt_star -6 ms); run 2's star_window max 23.60 ms was the line-start frame at
  dt_star +813 ms** (`star_window_top` run 3: `dt_star=-6ms ms=25.59`,
  `dt_star=+812ms ms=23.49`, `+53ms 17.83`, `+505ms 17.61`). Against the
  baseline 17.29-17.38 ms that is **+7 to +8 ms, repeatable, 2.5-3.4 ms over
  the 22.2 ms bar**; the frame at star+0.81 s (Moss's line start) is 23.5-23.6
  ms, also 1.3-1.4 ms over. Not a stall; the bar is exceeded by 1-3 ms on a
  repeatable frame.
- The closing-card creation frame is 22.2-23.7 ms (1 over bar in each run);
  the title frame is 17.5-21.5 ms; after the ending is 17.4-17.9 ms.
- The trigger frame itself (the real Hollow lantern `_pay()` plus the probe's
  two extra relit beats, `t=+4..5 ms`): **32.48 / 33.53 / 32.95 ms** in runs
  1/2/3, i.e. 10-11 ms over the 22.2 ms bar, repeatable. It carries the
  existing relight effect, the lantern's own save write and the new
  `_begin_story_ending` save write, plus the probe's two extra `relight`
  effect calls; the 33 ms is not split further.
- One-off outlier run 1: 171.27 ms in the baseline before the last lantern;
  run 2: 46.51 ms in the lines phase (ending +14.59 s, 0.6 s after the
  `boat_two` mark); neither repeated in the other two runs.
- Probe scan cost: `scan_max_ms=0.70` (run 3); the scan runs every 200 ms.

## 6. No keyboard prompt in the ending on pad or touch (check 5)

- Live scan over the whole ending every 200 ms of `hud.prompt_text`,
  `hud.hint_text`, `hud.guide_prompt`, `hud.guide_objective`,
  `hud.guide_title`, `hud.guide_step`, `hud.caption.text` and every visible
  `Label`, `Button`, `RichTextLabel` under the HUD, regex
  `(?i)(press|hold)\s+(e|q)\b`.
- Pad: **111 / 112 scans** over the ending, bad texts **0**; touch:
  **122 scans**, bad **0**. `_device_words` measured in the same run:
  pad `Press Q -> Press B`, `hold E -> hold X`, `Click -> X`; touch
  `Press Q -> Press ↻`, `hold E -> hold ✦`, `Click -> ✦`.
- **Plain limit:** the host reports `DisplayServer.is_touchscreen_available()
  == false`. Pad mode was set once by a real injected `InputEventJoypadButton`
  (Y) and then held by writing `hud.pad_active = true` at each scan (a stray
  desktop mouse event otherwise flips the device). Touch mode was set by
  `explorer.touch_mode = true` (the same simulation as the earlier probes), not
  by a real touch screen. No real controller or touch hardware was used. The
  three ending lines and the closing card contain no key name (code read:
  `hud.say` line 647 calls `_device_words`; the card labels are plain text).

## 7. Owed from the 11.112 audit: sealed probes at 1200x690

- Cause (confirmed): `scripts/probes.sh` passed `--windowed --rendering-driver
  d3d12 --resolution 1280x720 --position 0,0` without the QA marker, and 1280x720
  equals the project start size, so `hud.gd` `_start_window()` maximized the
  window to 1920x1044. `_start_window` already skips when
  `STARLIGHT_QA_GRABBER` is non-empty (the marker `qa.ps1` sets).
- **Fix in `scripts/probes.sh`:** windowed probes pass `--resolution 1200x690`
  and run with `STARLIGHT_QA_GRABBER=0` in the probe's environment. No probe
  check changed. `docs/qa/641b/scripts/probes-641c.sh` is the kept 641
  evidence copy and was not edited.
- **Proof from a sealed run** (`docs/qa/643/logs/sealed-1200x690/`, one-probe
  wrapper `docs/qa/643/scripts/probe-one-643.sh` with the same windowed
  arguments, on the 11.112 EXE pack sha256
  `ed7ee48d619fc7f342f0efda6742e1213f3ba980368a33da006321d7b5000a1f`):
  `windowed qa_bridge_cross exit=0 sec=27 stderr=0 ... :: QA qa_bridge_cross:
  8 check(s), 0 failure(s), 23 s`; log lines
  `PROBE_BIN mode=main-pack ... version=godot-alpha.11.112` and
  **`START_WINDOW skipped=qa window=1200x690 vsync=1`**.
- Not run: the full sealed probe list was not repeated (it belongs to the next
  export), and the next export has not exercised the new 125-log-name rule of
  `Assert-Gate` yet.

## 8. Not proven / owed

- No human or child play; no real controller, real touch screen or handmade
  touch host; `touchscreen=false` on this machine.
- Frames were measured on this desktop host with the game at 1280x720
  (windowed, D3D12), not on a handheld; the 905 ms travel frame was not split
  further than the log lines above, and a control `_travel("meadow")` without
  the ending was not run this turn (the rebuild lines name the existing
  `fun_pass` build, not 643 code).
- Run 2's 46.51 ms lines-phase frame and run 1's 171.27 ms baseline frame were
  not explained; neither repeated.
- The old save fixtures are probe-written JSON, not saves produced by an older
  installed build.
- The full suite was run once at the end of this turn on the audit commit
  (`dc09a74`) — section 9.

## 9. Full suite on the audit commit

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1
-Out build/qa/643/audit-suite`, 09:08 UTC, started on the clean tree at
`dc09a749ddfb7ce7fb4b925d2bad14f03b29b3c1`: **SUITE PASSED**, entries 125,
pass-lines 5,158, fail-lines 0, exit 0 (`docs/qa/643/logs/suite-audit-summary.txt`,
`suite-audit-console.log`, `suite-audit-ending643.log`). `qa_643_ending` in the
suite: **69 checks, 0 failures, 73 s**; the new `qa_643_audit` is not a suite
entry. Summary `tree=dirty` is the runner's own `--import` step rewriting six
tracked `godot/assets/models/*.import` files (empty content diff, restored with
`git checkout --` after the run). The declared sealed-EXE reds are not suite
entries and were not run or touched. No perf ceiling or check was changed.
