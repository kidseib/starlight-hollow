# 429 — hint and prompt fixes from the 387 audit

Date: 19 December 2026. Branch `godot-development`. Start HEAD = origin `cc76a07`, tree clean. Version `godot-alpha.11.74` (not bumped). Code commit `827dd10c68832c4df61c18ecf797dc85eab6c51c` (pushed); this record and the HANDOFF/MISSION_STATE update are a docs-only commit after it.

## 1. Sources and scope

Audit sources read before editing: `HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/387-audit.md`, `docs/qa/393-audit.md`, `docs/qa/380-first-five-flow.md`.

- All three notes are in `docs/qa/387-audit.md` §5 lines 307–314:

  > - `hud.clear_hint()` in `authored_moved` is unconditional and fires for every wind prop (loose leaf/pennant included); it can clear a different hint (the glide hint shares the slot). Hints are also not cleared on zone travel, so a wind hint could survive a portal for up to 12 s. None of these appeared in the runs.
  > - `_update_prompt()` asks `nearest_crouch_prompt` before the travel-veil gate (the crouch prompt has no `entry_beat`/active test); under a full-screen veil it would be hidden anyway. Not observed.

  The summary table repeats them at line 26: `clear_hint()` runs on any wind prop's move (loose props too) and can clear another hint; hints are not cleared on zone travel; the crouch prompt is asked before the travel-veil gate.
- `docs/qa/393-audit.md` has no matching note. A search for `clear_hint`, wind hint, `nearest_crouch_prompt`, crouch prompt and travel veil in that file returns 0 matches; its hint mentions are about opening-spark-hint speech only. The three notes are in 387 only.
- `docs/qa/380-first-five-flow.md` was read for the expected hint/prompt/travel behaviour; it has no separate audit note for these items.
- Runtime changed: `godot/world/meadow.gd` only (+11/−2). Added probe: `godot/tools/qa/qa_429_hint_prompt.gd` (+161) and generated `.gd.uid` (`uid://dkdl3hi74u5to`). `godot/tools/qa/run_suite.sh` adds one entry (`hint_prompt`), now 80 entries.
- Not changed: workflow, guard scripts, `check_pack`, allowlist, presets, build files, `VERSION`, `project.godot`, other cues, voice lines, speech rules/story guards, thresholds, ceilings, art pins, assets, seals, zips, desktop 11.74 copy. No export, workflow dispatch or `[release]` push.

Unchanged hashes after the code commit: `.github/workflows/godot-playtest.yml` `21799015cf982abf6112f33335a598600a05cdb14aeffc547956894350d242d4`; `godot/VERSION` `b9ff73b91244c85e4ca4e2c497de6ad9aed77d2dafc9c59156db6f2ea8063a9d`; `godot/project.godot` `ce9baa9a0cec7facfc2c6231cb2aa631c84ccd48199beef354734f08183844ab`; `check_pack.ps1` `b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`; allowlist `7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`; `build.ps1` `29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`; `export_presets.cfg` `b2e67ac3591ff02d0a6e7b7feb54974cdb14d0bb037be83f2b8ae57a53eda63c`. `git diff --name-status cc76a07 827dd10` has only `meadow.gd`, `qa_429_hint_prompt.gd`, `.gd.uid`, `run_suite.sh`.

## 2. Confirmation at HEAD (`cc76a07`)

### Item 1 — wind prop move clears an unrelated hint (real, reachable)

- `godot/world/meadow.gd:2371–2377` connects `wind_uses.authored_moved`; the handler called `hud.clear_hint()` unconditionally on line 2377.
- `godot/world/wind_uses.gd:41–47` connects every prop's `moved` signal to `_on_prop_moved`, which emits `authored_moved`. `godot/world/wind_prop.gd:84–95` emits `moved` from `puff_hit`, including loose props such as the Grove loose pinwheel.
- `godot/ui/hud.gd:56, 816–824` has one `hint_text` string and one `show_hint`/`clear_hint` slot. The only other `show_hint` caller is the sail/glide hint at `meadow.gd:252` (`explorer.glide_hint.connect(... hud.show_hint("↑  Hold to float down on your sail"))`). Station prompts use the separate `set_prompt`/`prompt_text` slot at `hud.gd:810`, so `clear_hint()` did not clear those.
- Reachable in normal play: after a fall opens the sail hint (6 s default), a puff of any wind prop in that window emits `authored_moved` and wipes the sail hint. The probe seeds the sail hint with `explorer.glide_hint.emit()` rather than walking a fall, then puffs a real loose Grove pinwheel; that seeding is stated in §3.

### Item 2 — hints carry across zone travel (real, reachable)

- `godot/world/meadow.gd:2176` `_load_island` had no hint clear before building/entering the new island. The only pre-change `hud.clear_hint()` calls were line 246 (glide start) and line 2377 (wind move); `_travel` never cleared the slot.
- Reachable in normal play: any hint still inside its timer when a portal is crossed (for example the Meadow wind hint, shown for 12 s, at `meadow.gd:2393`) stayed in the shared slot in the new zone until its timer ran out. The probe calls `game._request_travel("grove")` directly rather than walking the portal; the 380 flow probe separately proves the normal portal route into Grove works.

### Item 3 — crouch prompt behind the travel veil (real code path; not reached by current stock arrivals)

- Pre-change `godot/world/meadow.gd:3249` `_update_prompt` asked `island.fun_pass.nearest_crouch_prompt(explorer.position)` at line 3267 with no veil check; `_find_hands_owned()` (line 3191, returns `is_instance_valid(entry_beat)`) was not in that condition. `nearest_crouch_prompt` uses `CROUCH_PROMPT_RADIUS = 3.2` (`godot/world/fun_pass.gd:26–27, 600–607`).
- **Reachability limit:** current stock arrivals do not place the child within 3.2 m of an untaken crouch pickup. Measured nearest pickup gap at arrival (scratch headless probe, deleted after use; log `godot/build/qa/429/arrival-check.log`): Meadow entry 64.65 m, Grove 58.99 m, Words 52.45 m, Falls/Peaks/Cove/Hollow no crouch pickup found (`crouch=false`). Return-to-Meadow arrivals (`godot/build/qa/429/return-check.log`): from Grove 48.11 m, from Words 47.30 m. `docs/qa/387-audit.md:314` also says the prompt "would be hidden anyway" under a full-screen veil and was "Not observed."
- So this is a real missing gate in the code, but **not reachable by normal travel on today's arrival points**; the probe seeds the veil while the explorer stands at the Meadow crouch pickup. The one-line gate was still applied because task 2 names it explicitly, the gate matches the find prompts, and it protects any future arrival/pickup layout. If an audit prefers to leave a latent note alone under the "not reachable" rule, the change is one condition in `meadow.gd:3275` plus its two probe checks.

## 3. What changed and probe proof

Changes in `godot/world/meadow.gd` (code commit `827dd10`):

1. `_load_island` (new lines 2178–2182): if `previous` is not empty, `previous != id`, and `hud` is valid, call `hud.clear_hint()` before the new zone is built and entered. A same-zone call does not clear. A hint raised by the new zone's own arrival runs after this point and is kept.
2. `authored_moved` handler (new lines 2381–2384): clear the hint only when `is_instance_valid(hud) and hud.hint_text.ends_with("Puff the wind here")`. The wind hint is `hud.show_hint("✧  Puff the wind here", 12.0)`; pad-glyph conversion only changes the prefix, so the suffix survives devices. An unrelated sail/glide hint stays; the station prompt slot is separate and untouched.
3. `_update_prompt` (new lines 3273–3276): the crouch branch now requires `not _find_hands_owned()` in addition to the existing validity checks, the same travel-veil check the find prompts use.

Probe `godot/tools/qa/qa_429_hint_prompt.gd`:

- Extends `qa_base`, boots with `_skip_cinematic()` / `_wait_control()`, calls `_complete()` at the true end, and is registered in `run_suite.sh` as `hint_prompt` just before `guard_fixture`. Standalone command: `GODOT=.toolchain/Godot_v4.7.2-stable_win64_console.exe; "$GODOT" --headless --path godot --audio-driver Dummy --qa-no-focus-pause --script res://tools/qa/qa_429_hint_prompt.gd -- "<out>"`.
- 19 checks:
  - Boot/control (2): Play leaves the title screen; the child is in control after the opening.
  - Crouch (4): the Meadow has an untaken crouch pickup; the prompt shows beside the pickup with no veil; the travel veil hides it; it returns after the veil lowers.
  - Travel (7): the Meadow wind use is built; standing near the wind anchor shows the wind hint through `use_in_sight`; a wind hint is up before zone travel; the real travel path changes the zone to `grove`; the old hint clears; the Grove wind use is built after arrival; the new zone's wind hint still shows after arrival.
  - Wind prop (6): the Grove pinwheel puff emits `authored_moved`; the wind hint clears when the Grove prop moves; the sail/glide hint is in the shared slot; the Grove has an unsolved loose pinwheel to move; the loose pinwheel moves and emits `authored_moved`; moving a wind prop keeps the unrelated sail/glide hint.
- Seeded state (disclosed): explorer is placed at the crouch pickup and at the wind anchors instead of walking there; `_request_travel("grove")` is called directly (portal gate not walked); the sail hint is raised with `explorer.glide_hint.emit()` instead of a real fall; because `_raise_travel_veil()` returns early in headless mode, the probe constructs a `ColorRect` + `EntryBeat` pair to make `_find_hands_owned()` true for the veil checks. The wind prop puffs and loose pinwheel move use real game code. There is no visual render check.

Standalone probe results (`--headless --audio-driver Dummy --qa-no-focus-pause`):

| Runtime | Exit | Checks / failures | Wall | Summary line | Log |
|---|---:|---|---:|---|---|
| Pre-change (`cc76a07` code + probe) | 1 | 19 / 3 (16 PASS lines) | 6 s | `QA qa_429_hint_prompt: 19 check(s), 3 failure(s), 4 s` | `godot/build/qa/429/pre/probe.log`, `probe.err.log` |
| Post-change (`827dd10`) | 0 | 19 / 0 (19 PASS lines) | 7 s | `QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 4 s` | `godot/build/qa/429/post/probe.log`, `probe.err.log` |

Pre-change failures (`pre/probe.err.log` lines 1, 7, 13):

```
ERROR: FAIL: The travel veil hides the crouch prompt
ERROR: FAIL: Zone travel clears the hint from the old zone (before=[✧  Puff the wind here] after=[✧  Puff the wind here])
ERROR: FAIL: Moving a wind prop keeps the unrelated sail/glide hint
```

Post-change key passes: `PASS: The travel veil hides the crouch prompt`; `PASS: The crouch prompt returns after the veil lowers`; `PASS: Zone travel clears the hint from the old zone (before=[✧  Puff the wind here] after=[])`; `PASS: The new zone's wind hint still shows after arrival`; `PASS: The wind hint clears when the Grove prop moves`; `PASS: Moving a wind prop keeps the unrelated sail/glide hint`. Both runs print `WARNING: 6 ObjectDB instances were leaked at exit` on stderr; no other stderr failures post-change.

## 4. Regression results

Focused regressions all ran headless at code commit `827dd10` except `qa_380_window` (real window):

| Run | Exit | PASS lines | FAIL lines | Wall | Internal | Summary line |
|---|---:|---:|---:|---:|---:|---|
| `slice_smoke` | 0 | 20 | 0 | 18 s | — | `Slice smoke: 0 failure(s)` |
| `opening_smoke` | 0 | 48 | 0 | 5 s | — | `Opening smoke: 0 failure(s)` |
| `narration_lifecycle_smoke` | 0 | 15 | 0 | 14 s | — | `Narration lifecycle smoke: 0 failure(s)` |
| `honey_personality_smoke` | 0 | 0 | 0 | 5 s | — | `QA honey_personality: PASS` (prints no `PASS:` lines) |
| `island_hours_smoke` | 0 | 288 | 0 | 24 s | — | `Island hours smoke: 0 failure(s)` |
| `adventure_smoke` | 0 | 140 | 0 | 56 s | — | `Adventure smoke: 0 failure(s)` |
| `narration_smoke` | 0 | 6 | 0 | 21 s | — | `Narration smoke: 0 failure(s)` |
| `opening_quiet_smoke` | 0 | 6 | 0 | 7 s | — | `Opening quiet smoke: 0 failure(s)` |
| `qa_380_flow` (headless attempt) | 124 | 0 | 0 | 300 s timeout | — | no summary; hung at first `_shot()` awaiting `RenderingServer.frame_post_draw` (headless never emits it) |
| `qa_380_flow` (windowed) | 0 | 12 | 0 | 56 s | 52 s | `QA qa_380_flow: 12 check(s), 0 failure(s), 52 s` |
| `qa_402_story_outside_arc` | 0 | 21 | 0 | 44 s | — | `QA qa_402: 21 check(s), 0 failure(s)` |
| `qa_404_story_protection` | 0 | 19 | 0 | 36 s | 34 s | `QA qa_404_story_protection: 19 check(s), 0 failure(s), 34 s` |
| `qa_406_story_gaps` | 0 | 16 | 0 | 28 s | 25 s | `QA qa_406_story_gaps: 16 check(s), 0 failure(s), 25 s` |
| `qa_408_parked_clip_guard` | 0 | 27 | 0 | 48 s | 45 s | `QA qa_408_parked_clip_guard: 27 check(s), 0 failure(s), 45 s` |
| `qa_429_hint_prompt` (focused rerun) | 0 | 19 | 0 | 7 s | 4 s | `QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 4 s` |

- `qa_380_flow` was run windowed with `STARLIGHT_QA_GRABBER=0 --path godot --audio-driver Dummy --resolution 1920x1050 --qa-no-focus-pause`; it took 14 shots at 1920x1050 with `err=0`, `QA_TURN_INJECTIONS=21 PITCH_INJECTIONS=6 LOOK_FALLBACKS=0 MOVE_FALLBACKS=0 TURN_CLOSURES=0`, `beat=title`, `play`, `control` at 4.69 s, `opening_ready` at 28.16 s, `first_new_zone` at 45.30 s. The headless timeout was a display/capture limitation of that probe, not a failed assertion or a passing-test flake; the windowed rerun succeeded on the first attempt. Logs: `godot/build/qa/429/regress/qa_380_flow/run.log`, `godot/build/qa/429/regress/qa_380_window/run.log`.
- Other logs: `godot/build/qa/429/regress/<name>/run.log`, summary copy `godot/build/qa/429/regress/summary.tsv`. `qa_402` printed `WARNING: 6 ObjectDB instances`, `qa_404` `WARNING: 8 ObjectDB instances` (same kind of exit warning as earlier pieces); qa_402 also has no internal seconds line. Focused script ended `ALL_DONE`, overall rc 0.
- No failing check or flake appeared in any passing run.

### Clean-tree full suite

Command: `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/429`, run once on clean code commit `827dd10`; fresh `-Out` folder (evidence moved aside before the run). Summary (`godot/build/qa/429/suite-summary.txt`):

```
suite run 2026-12-19 01:01:55 UTC
commit=827dd10c68832c4df61c18ecf797dc85eab6c51c
tree=clean
entries=80
pass-lines=3542
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Console: `SUITE PASSED`, `ok hint_prompt (0 failures)`, `ok guard_fixture (expected loud crash: exit=1 failures=2)`, plus the other entries all `ok`. `hint_prompt.log` in the suite: 19 PASS / 0 FAIL, `QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 5 s`.
- 80 log files; summed lines: 3,542 `PASS`, 0 `FAIL`, 2 `ERROR: FAIL` and both are in `guard_fixture.log` (expected fixture crash); all other 79 logs have 0 `ERROR: FAIL`. Wall from first log (`slice.log` mtime 00:37:55 UTC) to summary mtime (01:01:55 UTC): 1,440 s (24 min 00 s). Console log saved at `godot/build/qa/429/suite-console.log`.
- Per-suite hint probe: `PASS: Zone travel clears the hint from the old zone (before=[✧  Puff the wind here] after=[])`, `PASS: The travel veil hides the crouch prompt`, `PASS: Moving a wind prop keeps the unrelated sail/glide hint`, and 16 more.
- Harness note: `qa_380_flow` is not part of the 80-entry `run_suite.sh`; it was run separately as above. `guard_fixture` is the existing intentional loud-crash fixture, unchanged.

## 5. What is not proven / limits

- No real playtest or human visual check: no one watched the sail hint, portal crossing, or travel veil on screen. Headless mode cannot raise the real travel veil (`_raise_travel_veil` returns early), so the veil tests use the probe's ColorRect + EntryBeat stand-in and `hint_text`/`prompt_text` state, not rendered pixels.
- Audio was Dummy/headless for all probes and smokes listed above (slice was headless as before); no audio output was heard.
- Item 3 is not reachable from stock arrival points today (measured gaps 47–65 m vs 3.2 m prompt radius); it is proven only with the seeded veil + explorer position. Items 1 and 2 are proven with seeded hint/signal and direct travel, not with a full walked playthrough.
- The 380 headless attempt timed out before any check ran; the windowed rerun passed. No other flake was seen.
- No build, export, seal, zip, version bump, workflow dispatch or `[release]` push was done; the desktop 11.74 copy and workflow are untouched. A normal code push was made; its automatic CI run is outside the checks recorded here.
- ObjectDB leak warnings at exit remain in several probes/smokes (existing, not introduced here; the 429 probe shows 6).

## 6. Next step

Cut build 11.75 after this piece is audited.

## 7. 430 audit note (19 December 2026)

Independent audit `docs/qa/430-audit.md` re-read the diff, the probe, the retained logs, the 387/393 notes, and reran the probe before and after the change, the three speech-guard probes, a fresh arrival-gap probe and a clean-tree 80-entry suite; the verdict is PASS WITH CORRECTIONS (docs-only wording, no code, probe or suite change). Two wording items are corrected here:

1. **§2 item 2, wind hint line:** at pre-change `cc76a07` the 12 s Meadow wind hint is `meadow.gd:2386` (`hud.show_hint("✧  Puff the wind here", 12.0)`); `2393` is the post-change line, after the +7 lines of fixes 1 and 2. The behaviour statement (any live hint carried through a portal) is unchanged.
2. **§3, "19 checks":** 18 checks are `_check` calls in `qa_429_hint_prompt.gd`; the 19th, "Play button leaves the title screen", comes from `qa_base._press_play()` during `_boot`. Both runs and the suite log 19 checks either way.

Status note (not a correction): the push run `50422885429` on `827dd10`, in progress at handoff (§5), completed `success`: `windows-preview` 01:06:45–01:14:54Z; `Speech-guard probes` 01:13:00–01:14:46Z with 404 19/0 wall 34 s, 406 16/0 wall 26 s, 408 27/0 wall 46 s, 62 PASS / 0 FAIL / 0 ERROR, ObjectDB warnings 8/6/6; Import `qa_complete_campaign` 110/0 32 s; guard `PACK OK` 2200; artifact 136,687,426 B digest `sha256:70899d01…`, created 01:14:52Z; `android-preview` and `adventure-alpha-release` skipped. Own audit suite on `be4c5dd`: 80 entries / 3,542 PASS / 0 FAIL / exit 0 / tree clean, 24m05s.
