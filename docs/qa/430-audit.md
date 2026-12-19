# 430 — Full independent audit of piece 429 (hint and prompt fixes)

Date: 19 December 2026
Branch: `godot-development`
Start HEAD = origin: `be4c5ddc64c8eec0d568a9e922e1b0dbfd5fb1e7`, tree clean
Version: `godot-alpha.11.74`

Audit only. This piece changes docs only: this audit, a dated audit note in `docs/qa/429-hint-prompt-fixes.md`, `HANDOFF.md` and `MISSION_STATE.md`. No runtime, probe, suite, workflow, guard script, allowlist, preset, script, seal or zip changed. Own suite logs are in gitignored `godot/build/qa/430/`; own probe runs and scratch are in gitignored `godot/build/qa/430-work/`.

## 1. Verdict

**PASS WITH CORRECTIONS (docs-only wording).** All three fixes in `godot/world/meadow.gd` are the smallest safe changes, do what the brief asked, and are proven by the new `qa_429_hint_prompt` probe (exit 1 with 19 checks / 3 failures on pre-change code; exit 0 with 19 / 0 at HEAD). No code, probe or suite change is needed. Two small wording corrections go in a dated note appended to the 429 record (§7 there, also listed in §9 here): the pre-change line number cited for the Meadow wind hint, and the provenance of the 19th check. The push-triggered GitHub run `50422885429` on `827dd10` was in progress at handoff and is now complete `success` with all steps, including the three speech-guard probes.

**Recommendation on item 3 (crouch prompt veil gate): KEEP the one-line gate at `meadow.gd:3275`; do not revert it.** Reasons: it is the same travel-veil rule the find prompts use (`_find_hands_owned()`, `meadow.gd:3198–3199`); it closes a real missing gate listed by the 387 audit; my own measurement confirms no stock arrival reaches it today (gaps 47.30–64.65 m against the 3.2 m radius), so it changes nothing in today's play; it cannot hide a prompt when no veil is up, because `entry_beat` exists only while `_travel_behind_veil` holds the full-screen veil (`meadow.gd:2846` set, `2860` clear); and reverting would restore an inconsistency and leave the 387 note open.

## 2. History and hashes

Scope `cc76a07..be4c5dd` is 2 commits, 7 files:

| Commit | Piece | Files | Lines |
| --- | --- | --- | --- |
| `827dd10c68832c4df61c18ecf797dc85eab6c51c` | 429 code | `godot/world/meadow.gd` +11/−2; new `godot/tools/qa/qa_429_hint_prompt.gd` +161; new `qa_429_hint_prompt.gd.uid` +1 (`uid://dkdl3hi74u5to`); `godot/tools/qa/run_suite.sh` +1 | +174/−2 |
| `be4c5ddc64c8eec0d568a9e922e1b0dbfd5fb1e7` | 429 docs | `docs/qa/429-hint-prompt-fixes.md` (new, 134 lines), `HANDOFF.md` (+2), `MISSION_STATE.md` (+4/−1) | +139/−1 |

- `git diff --name-status cc76a07..HEAD` has only those 7 paths; the only runtime file is `godot/world/meadow.gd`; the diff is 3 hunks shown in §3. `git diff --check cc76a07..HEAD` exits 0; 0 tracked `.exe`/`.zip`/`.pck` files.
- Unchanged hashes at HEAD (own `sha256sum`; all match the 429 record): `.github/workflows/godot-playtest.yml` `21799015cf982abf6112f33335a598600a05cdb14aeffc547956894350d242d4`; `godot/VERSION` `b9ff73b91244c85e4ca4e2c497de6ad9aed77d2dafc9c59156db6f2ea8063a9d` (`godot-alpha.11.74`); `godot/project.godot` `ce9baa9a0cec7facfc2c6231cb2aa631c84ccd48199beef354734f08183844ab`; `check_pack.ps1` `b387b5eea4e7193db06e809d571ba3c7d27c9bcc0a67a072b422a70a96a76f2c`; allowlist `7595d5f0a6000f1e3daf929d25ca089ab0811707aba10567efe49902e01418cc`; `build.ps1` `29d4c0e7323e962b02c76412fff4c3e87d30e046ff9f01a1542ac4b0fd59b68f`; `export_presets.cfg` `b2e67ac3591ff02d0a6e7b7feb54974cdb14d0bb037be83f2b8ae57a53eda63c`; `qa_404_story_protection.gd` `a3e99985…`; `qa_406_story_gaps.gd` `348d17f9…`; `qa_408_parked_clip_guard.gd` `b6958481…`.
- `run_suite.sh` is now `2c567a48a80042cabe51c83286b0590f105d52852488ea770614c0c01524a747` (was `5543d18a…`). It lists 80 entries: 77 in `TESTS` plus 3 (`adventure`, `quest`, `quest_campaign`) in `TESTS+=` when not `--fast`; `hint_prompt||tools/qa/qa_429_hint_prompt.gd` is line 93, between `parked_clip_guard` (92) and `guard_fixture` (94). `qa_380_flow` is not in `run_suite.sh` (0 matches).
- No speech/story guard rule, cue, voice line, threshold, ceiling, pin, asset, guard script, workflow, allowlist, preset or `VERSION` changed. `godot/build/windows-11.74-final/StarlightHollow.exe` has mtime 2026-12-18 11:25:10 PST and the folder 11:27 PST, unchanged since the 414 cut; the desktop 11.74 copy lies outside this repo and was not inspected.

## 3. The three fixes, judged one by one

### Fix 1 — wind prop move clears only the wind hint

- Before: `_add_wind_uses` (`cc76a07` `meadow.gd:2371–2377`) connected `wind_uses.authored_moved` and called `hud.clear_hint()` on every move. `WindUses._ready` connects every prop's `moved` to `_on_prop_moved`, which emits `authored_moved` (`wind_uses.gd:41–47`); `WindProp.puff_hit` emits `moved` for PINWHEEL/GATE/LOG/BIRD (`wind_prop.gd:84–95`); loose props (weight 1.0, one loose PINWHEEL in `_build_loose`) go through the same path.
- After: `meadow.gd:2383–2384` clears only when `is_instance_valid(hud) and hud.hint_text.ends_with("Puff the wind here")`.
- Only two `show_hint` callers exist in `godot/`: the sail/glide hint at `meadow.gd:252` (default 6 s, `hud.gd:816`) and the wind hint `"✧  Puff the wind here"` for 12 s at `meadow.gd:2393`. `hud._device_words` (`hud.gd:826+`) rewrites only the leading glyph on a pad (`"✧  "` → `"D↑  "`), so the suffix survives; touch mode rewrites only `"Shift  "`. Station prompts use the separate `set_prompt`/`prompt_text` slot (`hud.gd:810–811`) and were never touched.
- Judgement: smallest safe change; does what the brief asked. It cannot clear the sail hint or a station prompt. It cannot keep the wind hint up wrongly while the text is unchanged; one maintenance caveat: a future wording or localisation change to the wind hint would break the suffix match and leave the wind hint up to its 12 s timer (not a defect today).

### Fix 2 — zone travel clears the old hint before the new zone is built

- After: `_load_island` (`meadow.gd:2178–2182`) clears when `not previous.is_empty() and previous != id and is_instance_valid(hud)`, at the top of the function, before `_record(leave)`, before the cache restore or `_build_island`, and before `_enter_island`.
- Callers: `meadow.gd:380` at boot (`_load_island(progress.zone)`, `previous` empty, so no clear) and `meadow.gd:2982` in `_travel` (`previous := island.id`). A same-zone call does not clear. No `show_hint` runs during build or entry; the wind hint is raised later by `WindUses._process` when the child is within 6 m of the anchor. So a new-zone hint is kept, and the probe checks it.
- Judgement: smallest safe change; clears only on a real zone change; cannot clear a hint raised after arrival; cannot leak an old-zone hint through travel.

### Fix 3 — crouch prompt gated by the travel veil

- After: the crouch branch (`meadow.gd:3275`) is `if message.is_empty() and is_instance_valid(island) and is_instance_valid(island.fun_pass) and not _find_hands_owned():`; `_find_hands_owned()` is `is_instance_valid(entry_beat)` (`meadow.gd:3198–3199`), the same check the finds bind (`meadow.gd:3218`, `3240`).
- `entry_beat` is set only in `_raise_travel_veil` (`meadow.gd:2846`) and cleared in `_lower_travel_veil` (`meadow.gd:2860`), which `_travel_behind_veil` always calls after the veil. In headless mode `_raise_travel_veil` returns early (`DisplayServer.get_name() == "headless"`), so the gate is inert there; under a real veil the prompt sits behind a full-screen `ColorRect` anyway.
- Judgement: one condition; matches the find-prompt rule; cannot hide the crouch prompt in normal play without a veil; closes the 387 gap. Keep it (see §1 and §5).

## 4. Probe review and own before/after runs

`godot/tools/qa/qa_429_hint_prompt.gd` (161 lines) extends `qa_base`, runs `_skip_cinematic()`, `_wait_control()`, and calls `_complete()` on its last line. It has 18 `_check` calls; the 19th logged check ("Play button leaves the title screen") comes from `qa_base._press_play()` during `_boot`. Both pre- and post-change logs report 19 checks.

Seeding, checked against the code and the probe's own header (all disclosed in the record):

| Seeded thing | What the probe does | Honest? |
| --- | --- | --- |
| Explorer position | Sets `explorer.global_position` at the Meadow crouch pickup and at the Meadow/Grove wind anchors | Stated; normal play walks there |
| Zone travel | Calls `game._request_travel("grove")` (the method the portal signal calls), does not walk the portal | Stated; the 380 window log separately shows `FLOW380 beat=first_new_zone since_play_s=45.30 zone=grove` (12/0, 52 s) |
| Sail hint | `explorer.glide_hint.emit()` (the signal a fall emits), not a walk off a ledge | Stated; the handler at `meadow.gd:252` is the real receiver |
| Travel veil | Headless `_raise_travel_veil` returns early, so the probe builds a `ColorRect` (color `#111321`, mouse ignore, full rect, z 1000) plus an `EntryBeat` child and sets `game.travel_veil` / `game.entry_beat`; the node name is `Qa429TravelVeil` vs the game's `TravelVeil` | Stated; matches `meadow.gd:2837–2852`, and the gate reads only `is_instance_valid(entry_beat)` |
| Wind puffs | Real `WindProp.puff_hit` on the Grove authored pinwheel and then on an unsolved loose pinwheel, through `moved` → `WindUses._on_prop_moved` → `authored_moved` | Real game code |
| Visuality | No render check; state only (`hint_text`, `prompt_text`) | Stated |

Own runs (Windows Godot 4.7.2 console, flags `--headless --audio-driver Dummy --qa-no-focus-pause`; pre-change = detached worktree at `cc76a07` with the HEAD probe and `.uid`, own copy of the import cache, removed after the run; logs `430-work/pre-probe.log`, `430-work/post429.log`):

| Runtime | Exit | Checks / failures | PASS lines | Wall | Internal summary |
| --- | ---: | --- | ---: | ---: | --- |
| Pre-change `cc76a07` code + HEAD probe | 1 | 19 / 3 | 16 | 14 s | `QA qa_429_hint_prompt: 19 check(s), 3 failure(s), 8 s` |
| HEAD `be4c5dd` | 0 | 19 / 0 | 19 | 8 s | `QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 4 s` |

The three pre-change failures are the same texts as the record: `ERROR: FAIL: The travel veil hides the crouch prompt`; `ERROR: FAIL: Zone travel clears the hint from the old zone (before=[✧  Puff the wind here] after=[✧  Puff the wind here])`; `ERROR: FAIL: Moving a wind prop keeps the unrelated sail/glide hint`. Pre-change stderr has exactly those 3 `ERROR: FAIL` lines; post-change stderr is empty (0 bytes; the 429 run had 6 ObjectDB warnings). The recorded pre-change wall/internal (6 s / 4 s) and post (7 s / 4 s) differ from my wall times by host load; counts and summaries match.

Speech-guard rules after the `meadow.gd` change (standalone, HEAD, exact flags, stderr empty):

| Probe | Exit | Checks / failures | Internal | Wall |
| --- | ---: | --- | ---: | ---: |
| `qa_404_story_protection.gd` | 0 | 19 / 0 | 34 s | 37 s |
| `qa_406_story_gaps.gd` | 0 | 16 / 0 | 25 s | 28 s |
| `qa_408_parked_clip_guard.gd` | 0 | 27 / 0 | 45 s | 48 s |

All three are also green inside the 80-entry suite (§8). `meadow.gd`'s diff touches no speech, story, queue or voice code.

## 5. Item 3 reachability — own measurement

A scratch probe (`430-work/arrival_check.gd`, not committed; boot, `game._travel` into each zone, horizontal distance from the arrival position to that zone's untaken `crouch_only` pickup; exit 0, 18 s; log `430-work/arrival.log`) found:

| Arrival | Explorer position (rounded) | Crouch pickup? | Horizontal gap |
| --- | --- | --- | ---: |
| Meadow entry | `(0, -1, 30)` | yes | 64.65 m |
| Grove entry | `(0, 0, 32)` | yes | 58.99 m |
| Words entry | `(0, 0, 32)` | yes | 52.45 m |
| Falls entry | `(0, 0, 32)` | no | — |
| Peaks entry | `(0, -1, 32)` | no | — |
| Cove entry | `(0, 1, 32)` | no | — |
| Hollow entry | `(0, -2, 31)` | no | — |
| Meadow from Grove | `(-26, -1, -14)` | yes | 48.11 m |
| Meadow from Words | `(35, 1, 12)` | yes | 47.30 m |

This matches the 429 record and its retained `godot/build/qa/429/arrival-check.log` / `return-check.log` (those print `9999.00` where there is no pickup). `CROUCH_PROMPT_RADIUS = 3.2` (`fun_pass.gd:26–27`; `nearest_crouch_prompt` at `600–607`). Arrival positions come from `_enter_island` (`meadow.gd:2299–2318`): zone spawn + 0.06 m up, and for a Meadow return the portal spot + 4.8 m toward the centre + 0.58 m up.

Conclusion: the missing gate was real in code, but no stock arrival today puts the child within 3.2 m of a crouch pickup. Keep the gate as recommended in §1.

## 6. Own clean-tree suite (`build/qa/430`)

Command: `powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/430`, run once on the clean tree at `be4c5dd` (`430-work/suite-console.log`). Summary (`godot/build/qa/430/suite-summary.txt`):

```
suite run 2026-12-19 01:38:44 UTC
commit=be4c5ddc64c8eec0d568a9e922e1b0dbfd5fb1e7
tree=clean
entries=80
pass-lines=3542
fail-lines=0
exit=0
verdict=SUITE PASSED
```

- Console: 80 `ok`, 0 `FAIL`, `ok hint_prompt (0 failures)`, `ok guard_fixture (expected loud crash: exit=1 failures=2)`, `SUITE PASSED`, `SUITE_EXIT=0`.
- 80 log files; 3,542 `^PASS` lines, 0 `^FAIL` lines; 2 `ERROR: FAIL` lines and both are in `guard_fixture.log` (the expected loud-crash fixture: the probe reached its own end and printed 1 script error); all other 79 logs have 0 `ERROR: FAIL`.
- `hint_prompt.log` in the suite: 19 `PASS`, 0 `FAIL`, `QA qa_429_hint_prompt: 19 check(s), 0 failure(s), 5 s`.
- Wall from the first log (`slice.log`, 01:14:39 UTC) to the summary (01:38:44 UTC): 1,445 s = 24 min 05 s.
- Totals are identical to the 429 suite (`827dd10`: 80 / 3,542 / 0 / exit 0).

## 7. GitHub run `50422885429` (push on `827dd10`)

Checked read-only with `gh` (run JSON, job steps, artifact API, full log `430-work/gh-50422885429.log`, 15,055 lines, sha256 `7a7593823f2da58ecf5a06a0106964404041a55e8f8055bf1ee8760fa7124820`).

- Event `push`, head `827dd10c68832c4df61c18ecf797dc85eab6c51c`, branch `godot-development`, attempt 1, created 2026-12-19T01:06:16Z, completed 01:14:55Z, conclusion `success`.
- Jobs: `Read Godot version` success 01:06:23–01:06:38Z; `windows-preview` success 01:06:45–01:14:54Z (8m 9s); `android-preview` skipped; `adventure-alpha-release` skipped.
- `windows-preview` steps: Import/smoke/export 01:07:15–01:12:19Z success; Guard 01:12:19–01:12:24Z success; Package 01:12:24–01:12:25Z success; Cinematic 01:12:25–01:13:00Z success; **Speech-guard probes 01:13:00–01:14:46Z success (106 s)**; upload-artifact 01:14:46–01:14:52Z success.
- Log: `QA qa_complete_campaign: 110 check(s), 0 failure(s), 32 s` (line 11266); `PACK OK  entries=2200 allowlisted=2200 unexpected=0 missing=0 forbidden=0` (line 14498); Speech-guard probes step lines 14660–14997 (338 lines): 404 exit 0, 19 PASS / 0 FAIL, internal 33 s, wall 34 s; 406 exit 0, 16 / 0, 24 s, wall 26 s; 408 exit 0, 27 / 0, 44 s, wall 46 s; 62 PASS lines in the step, 0 FAIL, 0 `ERROR:`, 0 `SCRIPT ERROR`; 3 `WARNING:` lines (ObjectDB leaks 8 / 6 / 6).
- Whole log: 0 `ERROR: FAIL`, 0 `SCRIPT ERROR`, 0 `##[error]`; 15 `ERROR:` lines, all in existing steps (11 `2 resources still in use`, 1 `4 resources still in use`, 1 `Condition "err != OK"`, 1 read-only storage-test directory, 1 Vulkan surface extension).
- Upload: 12 files; artifact `Starlight-Hollow-Godot-Windows-x64`, 136,687,426 B, digest `sha256:70899d013309ef65214958a3e596d2e2bb7d11b93f7537c9d6b6a17453ec6a8e`, created 01:14:52Z, not expired. Not downloaded or booted in this audit.
- The 429 record (§5) says only that the automatic CI run was outside its recorded checks; that is accurate and needs no correction. The run was in progress at handoff and is now green.

## 8. Record honesty (429 record, `docs/qa/429-hint-prompt-fixes.md`)

| 429 claim | Result |
| --- | --- |
| Scope: `meadow.gd` only (+11/−2), new probe +161 + `.uid`, `run_suite.sh` +1 (80 entries); unchanged workflow/guard/preset/`VERSION` hashes | Matches git and own `sha256sum` |
| 387 §5 lines 307–314 and summary line 26 hold all three notes; 393 has no matching note (only opening-spark-hint speech notes) | Matches |
| Before-code line numbers: wind handler 2371–2377 (clear 2377), `_load_island` 2176–2211, `_update_prompt` 3249, `nearest_crouch_prompt` 3267, `_find_hands_owned` 3191, old clear sites 246 and 2377; `wind_uses.gd:41–47`, `wind_prop.gd:84–95`, `hud.gd:56/810/816–824`, `meadow.gd:252`; only `show_hint` callers 252 and 2393 | Matches, **except**: §2 item 2 cites `meadow.gd:2393` for the 12 s wind hint in the before-code section; at `cc76a07` that line is **2386**; 2393 is the post-change line (after the +7 lines of fixes 1–2) |
| Item 3 gaps 64.65 / 58.99 / 52.45 / 48.11 / 47.30 m; no crouch pickup in Falls/Peaks/Cove/Hollow | Own arrival probe matches all numbers (§5) |
| Probe: 19 checks, boot/control 2 + crouch 4 + travel 7 + wind 6; `_complete()`; registered as `hint_prompt` before `guard_fixture` | Matches; **clarification**: 18 `_check` calls are in the probe file; the "Play button leaves the title screen" check comes from `qa_base._press_play()` during `_boot`; logged total is 19 |
| Pre-change run exit 1, 19 checks / 3 failures, 16 PASS lines; post-change exit 0, 19 / 0; the three failure texts; retained logs `429/pre` and `429/post` | Matches logs; own reruns give the same counts (wall/internal differ with host load) |
| Seeded state: explorer placed, direct `_request_travel("grove")`, `glide_hint.emit()`, headless veil stand-in, puffs use real game code, no visual check | Matches probe and code |
| Regression table rows (slice 20/0 18 s; opening 48/0 5 s; narration_lifecycle 15/0 14 s; honey PASS 5 s; island_hours 288/0 24 s; adventure 140/0 56 s; narration 6/0 21 s; opening_quiet 6/0 7 s; qa_380_flow headless exit 124 / 300 s / 0 checks; windowed 12/0 56 s / 52 s; qa_402 21/0 44 s; qa_404 19/0 36 s / 34 s; qa_406 16/0 28 s / 25 s; qa_408 27/0 48 s / 45 s; qa_429 19/0 7 s / 4 s) | Every row matches `429/regress/summary.tsv` and its `run.log`; window log has 14 shots at 1920x1050 `err=0`, `beat=control 4.69 s`, `opening_ready 28.16 s`, `first_new_zone 45.30 s`, no `ERROR` lines |
| 380 headless attempt hung at first `_shot()` awaiting `RenderingServer.frame_post_draw`; headless never emits it | Consistent with the log (no `shot=` line, ends at boot events, 0 checks) and the code: `_shot` starts with two `await RenderingServer.frame_post_draw`, first shot is `01-title` |
| Clean-tree suite: commit `827dd10`, tree clean, 80 entries, 3,542 PASS, 0 FAIL, exit 0, `SUITE PASSED`; 80 log files; 2 `ERROR: FAIL` only in guard fixture; wall 00:37:55–01:01:55 UTC = 24m00s; console `ok hint_prompt`, `ok guard_fixture`; suite `hint_prompt.log` 19/0 5 s; `qa_380_flow` not in `run_suite.sh` | Matches the retained `429/suite-summary.txt`, logs and mtimes |
| Limits §5: no playtest/visual check; headless veil limitation; item 3 not reached by stock arrivals; seeded items 1–2; Dummy audio; no build/export/seal/version bump/`[release]` push; ObjectDB intermittent | Accurate |

Nothing in the 429 record is false. The two wording items above are recorded as a dated §7 note appended to the 429 record and in §9 here.

## 9. Corrections and notes (dated note §7 appended to the 429 record)

1. **§2 item 2, wind hint line:** at pre-change `cc76a07` the 12 s Meadow wind hint is `meadow.gd:2386`; `2393` is the post-change line. Behaviour statement unchanged.
2. **§3, "19 checks":** 18 are `_check` calls in `qa_429_hint_prompt.gd`; the 19th ("Play button leaves the title screen") is the `qa_base._press_play()` check run during `_boot`. All logs show 19 either way.
3. **Status note (not a correction):** push run `50422885429` on `827dd10` completed `success` (§7).

## 10. Limits

- No playtest and no human visual check; all probes ran headless with Dummy audio. The veil is the probe's stand-in; positions, sail hint and travel are seeded, not walked.
- Items 1 and 2 are proven by the probe against real game code paths but were not observed in a walked playthrough or on screen. "Reachable in normal play" is a code-path judgement.
- Item 3 is not reachable from any stock arrival today; it is proven only with the seeded veil and position. The recommendation to keep the gate rests on the code rule, the 387 note, and the zero effect on today's arrivals.
- No Windows export, boot check, seal, zip, version bump, workflow dispatch or `[release]` push; artifact of run `50422885429` was not downloaded or booted; release path not run; desktop 11.74 copy (outside this repo) not inspected.
- ObjectDB leak warnings are intermittent (CI 8/6/6; 429 pre/post 6/6; this audit pre/post 0/0) and do not fail a step.
- Suite wall time is one clean-tree run (24m05s).
- `godot/releases/godot-alpha.11.74.md` is still missing (`godot/releases/` ends at `godot-alpha.11.3.md`); a release job's `Build release notes` step requires `godot/releases/<tag>.md`. Not part of 429.

## 11. Next step

Cut and seal build 11.75 through the guarded `build.ps1` path now that 429 passes audit: stamp `VERSION`/`project.godot` to `godot-alpha.11.75` (pushed alone), clean-tree suite gate, guarded export, seal and zip. Do not publish: release publish and store work wait for January. Before any release job, write the missing `godot/releases/godot-alpha.11.74.md`.
