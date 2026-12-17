# 382 — opening speech order fixes after audit 381

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `6ca7f83c754f06eaf248c0821c2d6e92fc651fae` (tree clean),
version `godot-alpha.11.68`. No version bump, export or seal touched.
Code commit: `dec760dd39c87e30662fa755a972a63a010154bb`
(`382: keep opening lines from cutting each other`).

Scope: `godot/world/meadow.gd` only in runtime code (92 insertions / 6
deletions = 98 changed lines) plus a new probe
`godot/tools/qa/qa_382_speech_order.gd` (305 lines) and its 1-line `.uid`, not
added to `run_suite.sh`. No story text, captions, baked voices, pickups, portals,
lantern placement, save keys, art, camera, version or seal changed. No
ceiling/pin change.

Logs (gitignored): `godot/build/qa/382/` — `speech-before/` and
`speech-after/` (`qa_382_speech_order.log`, `runner.out`), `flow-before/`
and `flow-after/` (`flow.log` plus stills), `speech381-after/`
(`qa_381_speech.log`), `checks/` (`opening_smoke.log`,
`narration_lifecycle_smoke.log`, `honey_personality.log`), `suite-clean/`
(`suite-summary.txt`, per-scenario logs), `suite-first-failed/` (the first
suite attempt that caught the Honey regression). The old-tree probe and flow
runs used a detached worktree at `6ca7f83`
(`C:/Users/error/AppData/Local/Temp/382/old`) with the final probes copied in
unchanged.

## 1. What changed (smallest safe change, all in `meadow.gd`)

The speech channel is still one voice plus `queued_recording` and
`line_queue`; no new system, no new save key, no story/caption/voice edit.
The 380 `SpeechPolicy.forced` reward path is unchanged for direct calls
(381 probe F still cuts a lantern line through a raw forced `_record`).

1. **Shared helpers** (`_voice_stream_id`, `_is_zone_lantern_clip`,
   `_is_opening_voice_clip`, `_is_protected_opening_clip`,
   `_defer_opening_line`). Protected clips are the zone lantern owner line
   (`moss-light-meadow` and the other zone `light` clips), the Leafwhisk hint
   (`catalog.lines.whisk[0]`, `call-site-648cb2db`) and
   `opening-three*`. `_defer_opening_line` uses the existing single
   `queued_recording` slot only; if the slot is occupied it returns false and
   the caller speaks now rather than dropping the line.

2. **(a) Lantern owner line vs a sunbeam reward.**
   `island.narrated` now connects to `_on_island_narrated` instead of
   `_record`: inside the opening arc a zone lantern line that arrives while
   the voice is playing is deferred into `queued_recording` instead of
   cutting the speaking line. `_opening_found` and `_on_rescue_cleared` defer
   their forced reward line when the current clip is protected (lantern,
   Leafwhisk hint or `opening-three`). In the (a) order the lantern line
   starts on the channel, the sunbeam zap 1.04 s later defers
   `opening-three` behind it, and the lantern line is heard in full before
   the reward line plays.

3. **(b) `opening-three` vs the Grove Arch guide line.**
   `_opening_complete` now, after `_drop_stale_opening_lines()`, defers
   `opening.guide_line()` when `opening-three` is playing (into
   `queued_recording`, or `line_queue.push_front` if the slot is occupied)
   instead of cutting it in the same frame. `opening-three` is heard in full,
   then the guide line starts.

4. **(c) First Spark line vs Leafwhisk hint.**
   `opening.rescue_hint` now connects to `_on_rescue_hint`: inside the
   opening arc, while an opening voice clip is playing, the hint is deferred
   into `queued_recording` instead of cutting the spark line; otherwise it
   records as before. `_finish_recording` also stops pulling a cold-open
   story line (`story-open-*`) from `line_queue` in the gap after an opening
   line finishes before `opening_ready()`, so those stale lines do not start
   and then get cut by the next reward. `_drop_stale_opening_lines` now also
   drops queued `story-open-*` lines at opening completion (it still keeps
   `story-first-wick`, `opening-spark-found` and non-opening lines such as a
   friend's quip).

5. **(d) Honey quip cut by a sunbeam reward.**
   `_on_island_narrated` drops Honey's quip lines (`honey-*` clip id, or an
   empty clip fallback) while `_opening_arc()` is true, so a quip cannot
   reach the speech channel and be cut by the next sunbeam reward. Honey's
   own `quip()` signal, face and cooldown still run; `quip_enabled` is left
   as before (the first attempt set `quip_enabled = false` in the opening
   arc, which broke `honey_personality_smoke`'s direct forced quip checks; the
   first clean-tree suite caught that and the fix was moved to the narration
   handler). Quips return when `star-lantern-lit` ends the opening arc.

The three protected clips were kept deliberately narrow: protecting every
opening clip caused `queued_recording` contention in `opening_smoke`'s
instant sequence (the opening smoke stayed at 1 failure until narrowed).

## 2. Probe: `qa_382_speech_order.gd` before and after

Probe extends `qa_base.gd`; base Play click, cinematic finished by the base
`_skip_cinematic()` helper (it calls `game.cinematic.finish()`, no input
skips it), isolated settings root under the run's save base, fresh save,
Dummy audio, 1280×720 window. Both probe logs print `QA: Play button signal
fallback` once, so one of the two Play presses fell back to
`button.pressed.emit()` (the log does not say which). Scenario 2 sets its
own save base `user://qa-382-lantern-first-<usec>`, which the base cleanup
does not remove (files remain in user data). Scenario 1 runs (c)
`opening.spark_target.zap()` (the target's `zap()` signal, no injected
key), `opening.rescue_hint.emit()` at +3.5 s and
`opening.rescue_cleared.emit()` at +7.59 s; (d) `honey.quip("meadow", true)`
then `opening.found.emit("meadow-sunbeam-trail", ...)` 0.39 s later (no
second-sunbeam zap); (b) `opening.collect("meadow-sunbeam-root")` as the
third sunbeam with the first two discoveries preset in the save. Scenario 2
runs a fresh game, waits for the cold queue to be quiet, walks with injected
input to the golden bud view, calls `lantern._pay()` directly (not a held
zap), then injects the bud zap; the measured time from `_pay()` to the
completed zap is 1.04 s. The watcher logs `SPEECH382 ev=start|end` and
`MEASURE382` lines.

| case | old tree `6ca7f83` (before) | new tree `dec760d` (after) |
| --- | --- | --- |
| (a) lantern line, zap 1.04 s later | lantern `moss-light-meadow` shown **721 ms** (64.879 → 65.600 s), cut by forced `opening-three` at 65.600 s; FAIL lantern starts, FAIL lantern survives | lantern shown **3,429 ms** (full clip), then forced `opening-three` starts after it; zap 1.04 s after lantern; PASS both |
| (c) First Spark line vs hint at +3.5 s | spark shown **3,519 ms** (8.564 → 12.083 s), hint cuts it; hint shown 4,073 ms; `hint_cuts_spark=true`; FAIL | spark shown **5,560 ms** (full clip), hint then starts and is shown 4,181 ms; `hint_cuts_spark=false`; PASS |
| (d) Honey quip vs second sunbeam at +0.39 s | `started=true`, shown **407 ms** ("The Star Tree is asleep. I checked twice. It snored."); cut by `opening-two`; FAIL | quip line dropped at the narration handler: `started=false`, shown **0 ms**, caption stays on the rescue line (`quip_enabled=true` untouched); `opening-two` starts at the beat; PASS |
| (b) third sunbeam vs Grove Arch line | `opening-three` shown **-1 ms** (never heard: `opening-grove` starts at 36.072 s in the same frame `opening-two` ends); FAIL both start and survives | `opening-three` shown **4,756 ms** (full clip), then `opening-grove` starts after it (the probe frees the game for scenario 2 about 0.4 s later; the log's `shown_ms=4834` is that teardown gap, and the clip is 3.532 s long); PASS both |
| probe totals | 20 checks, **5 failures**, 64 s, exit 1 | 20 checks, **0 failures**, 59 s, exit 0 |

On the old tree an earlier probe run also recorded a second Honey quip
variation (butterfly quip cut at 406 ms, no log of that earlier run kept);
the cause is the same.

## 3. Flow probe `qa_380_flow.gd` before and after

Same probe on old tree `6ca7f83` and new tree `dec760d`; windowed
1920×1050, Dummy audio, `STARLIGHT_QA_GRABBER=0`, fresh save, real Play
click, no teleport, injected input only. Both runs: **12 checks, 0
failures**, old 58 s / new 55 s, exit 0.

Times are seconds from the Play click. Host pace varied by a few tenths of a
second between runs; the pair below was run back to back on the same host
state. The 380 record numbers (43.76 s new zone) came from a faster host run.
An earlier same-pattern pair (old 51 s / new 52 s, logs not kept) showed the
same caption shifts (rescue 15.11→17.30, guide 27.52→32.59, intro
33.92→36.30, lantern 36.89→40.79, new zone 44.59→45.10).

| beat / caption | old `6ca7f83` | new `dec760d` | note |
| --- | ---: | ---: | --- |
| first control | 4.91 s (`time_to_control_ms=4831`) | 4.80 s (`4720`) | unchanged |
| First Spark caption | 8.12 s | **8.02 s** | held |
| Leafwhisk hint | 12.13 s | **13.58 s** | now starts after full spark line |
| rescue ready (`ev=rescue`) | 16.40 s | **16.25 s** | gameplay beat held |
| `story-open-four` | 16.26 s, cut after 0.14 s by rescue | absent | dropped as stale cold-open line at the gate |
| rescue line caption | 16.40 s | **17.78 s** | +1.38 s: waits behind full Leafwhisk hint |
| `story-open-five` | 21.01 s | absent | dropped as stale cold-open line at the gate |
| One sunbeam caption | 23.32 s | **23.20 s** | held |
| Honey quip | 26.01 s, cut at 26.70 s after **0.69 s** | absent | dropped at narration handler in opening arc |
| Two sunbeams caption | 26.70 s | **26.55 s** | held |
| Three sunbeams caption (`opening-three`) | never heard (cut same frame) | **28.96 s** | now full 4.75 s |
| `opening_ready` beat | 29.40 s | **29.26 s** | held |
| Grove Arch guide caption | 29.11 s | **33.80 s** | +4.69 s: waits behind full `opening-three` |
| first-lantern intro caption | 32.66 s | **37.71 s** | +5.05 s: still on the walk (lantern lit at 38.69 s) |
| Meadow lantern lit beat | 38.82 s | **38.69 s** | held |
| lantern owner caption ("One lantern back...") | 38.82 s | **42.29 s** | +3.47 s: waits behind intro; plays full 3.43 s |
| leaving caption ("Go on. The Grove is listening.") | 47.00 s | **46.80 s** | held |
| first portal / first new zone | 47.30 s | **47.12 s** | held (-0.18 s) |
| sortie / run time | 49.4 s / 58 s | **49.2 s / 55 s** | 12/0 checks both |

What 380 achieved that held: reward lines still take the channel at the
gameplay beat and all gameplay beats are within 0.20 s of the old tree on
this pair (control, First Spark, rescue ready, One sunbeam, Two sunbeams,
`opening_ready`, lantern lit, leaving, first new zone), and the first-lantern
intro still plays on the walk to the lantern (0.98 s before the lantern is
lit on the new run). What necessarily shifted: because every opening line is
now heard to its end on one channel, the rescue caption starts 1.38 s later,
the guide 4.69 s later, the first-lantern intro 5.05 s later and the lantern
owner line 3.47 s later than on the old tree; two cold-open story lines
(`story-open-four`, cut after 0.14 s by the rescue line, and `story-open-five`,
cut after 2.31 s by One sunbeam in this before run) are dropped at the gate
to make room. The opening still
reaches Letterleaf Grove at 47.12 s (old pair 47.30 s).

## 4. Regression and required checks

- `qa_381_speech.gd` (audit 381 probe, copied unchanged from
  `godot/build/qa/381-audit/tools/qa_381_speech.gd` to gitignored
  `build/qa/382/tools/`): **21 checks, 0 failures**, 14 s. Forced lines still
  take the channel at once, `line_queue`/`queued_recording` survive, guards
  stay quiet in the arc and speak after `star-lantern-lit`, `collect()`
  after discovery silent, raw forced risk case still cuts as recorded.
- `opening_smoke.gd` headless: **0 failures**, exit 0
  (`checks/opening_smoke.log`).
- `narration_lifecycle_smoke.gd` headless: **0 failures**, exit 0
  (`checks/narration_lifecycle_smoke.log`).
- `honey_personality_smoke.gd` headless: **PASS** (`checks/honey_personality.log`);
  failed 4 checks on the first suite attempt (`suite-first-failed/`) until
  the (d) fix was moved from `quip_enabled` to the narration handler.
- Clean-tree full suite on committed code `dec760d`:
  **`suite-summary.txt` on `dec760d`: run 2026-12-17 14:00:24 UTC, commit `dec760dd39c87e30662fa755a972a63a010154bb`, `tree=clean`, `entries=76`, `pass-lines=3461`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`; recount 76 scenario logs, 3,461 lines starting `PASS`, 0 real `FAIL` (the single `ERROR: FAIL` line is the expected loud-crash `guard_fixture`), console 76 `ok` entries. `game_feel` 43 PASS / 0 failures; `reachability` 128 checks / 0 failures (214 s).**.

## 5. Proven and not proven

Proven: on this machine the four collisions reproduce on the old tree
`6ca7f83` with the final probe (5 failures: (a), (b) twice, (c), (d)) and
are gone on `dec760d` (20/0); flow 12/0 both trees; 381 probe 21/0;
`opening_smoke` 0; `narration_lifecycle_smoke` 0; `honey_personality` PASS;
clean-tree suite result above; only `meadow.gd` runtime code and the new
probe changed.

Not proven: Dummy audio only (no listening, no loudness measurement); no
child or human playtest; injected keyboard/mouse/aim input, not a child's
hand; no packed EXE run; no version/seal/export re-run; the exact caption
start times vary with host speed (the 380 record's absolute numbers are
faster than this host pair), and the dropped `story-open-four`/`story-open-five`
lines are a deliberate trade-off to fit all full reward lines before the
first portal.

## 6. Reproduce

```
# old tree
git worktree add C:/Users/error/AppData/Local/Temp/382/old 6ca7f83
# import the old tree once before its first run:
.\toolchain\Godot_v4.7.2-stable_win64_console.exe --headless --path C:/Users/error/AppData/Local/Temp/382/old/godot --import
# copy godot/tools/qa/qa_382_speech_order.gd + .uid and the 381 probe into old tree
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 ^
  -Godot C:/.../.toolchain/Godot_v4.7.2-stable_win64_console.exe ^
  -Scenario tools/qa/qa_382_speech_order.gd -Out build/qa/382/speech-before
# new tree
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 ^
  -Scenario tools/qa/qa_382_speech_order.gd -Out build/qa/382/speech-after
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 ^
  -Scenario build/qa/382/tools/qa_381_speech.gd -Out build/qa/382/speech381-after
# flow probe (both trees): Godot --path <root> --audio-driver Dummy --resolution 1920x1050
#   --qa-no-focus-pause --script res://tools/qa/qa_380_flow.gd -- <out dir>
# full suite
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/382/suite-clean
```
