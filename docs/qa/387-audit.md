# 387 — independent audit of piece 386 (minutes 1–10 flow pass and its two Meadow fixes)

Date: 17 December 2026
Branch: `godot-development`
Start HEAD = origin: `3e9720bc8ae15a177a3107597ba93575f2beced0` (tree clean),
version `godot-alpha.11.69`.
Audited: `docs/qa/386-ten-minute-flow.md` (record), commits `1998f32..3e9720b`
(`d1b2d7a` code + probe, `3e9720b` record), the probe
`godot/tools/qa/qa_386_flow.gd`, the 386 logs/stills and the 386 entries in
`HANDOFF.md` and `MISSION_STATE.md`.

Own logs, tools and runs (gitignored): `godot/build/qa/387-audit/` — `suite/`
(`suite-summary.txt`, 76 logs), `suite-console.log`, `flow-old/`, `flow-new/`,
`probe380/`, `probe382/`, `probe383/`, `check-*.log`, `preview-before/`,
`logs/` (`386-flow-events.txt`, `old-import.log`), `tools/` (`run_flow387.ps1`,
`run_probes387.ps1`, `preview387.ps1`), `flow-old` worktree in the system temp
folder (`.../Temp/387/old`, removed after the runs). No runtime, probe,
version, art, story, caption, voice, export or seal file was changed by this
audit; the only repository changes are docs.

## Verdicts

| Area | Verdict | Summary |
| --- | --- | --- |
| 1. Scope | **PASS** | `1998f32..3e9720b` is 6 files, 1,185+/10−. `d1b2d7a` touches only `godot/world/meadow.gd` (24+/9−, 33 changed lines, six hunks), the new probe `qa_386_flow.gd` (864 lines) and its 1-line `.uid`; `3e9720b` is docs only (`HANDOFF.md`, `MISSION_STATE.md`, the 386 record). The probe is not in `run_suite.sh`; version stays `godot-alpha.11.69`; no art, ceiling, style pin, story text, caption or voice change. |
| 2. Diff safety | **PASS WITH NOTE** | `_find_hands_owned()` is true only while the travel veil's `entry_beat` exists; finds give no prompt and take no hold under the veil; `_opening_arc()` still blanks the rest of the prompt layer, and the bundle prompt is still quiet in the arc. Crouch-only rule and the 382 protections/380 timings hold. The wind hint now lasts 12 s and clears on `authored_moved`; it was not drawn in the opening (card held the band 4.45–65.46 s), cleared before the Market find prompt, and left no stale badge. Notes (not defects): `clear_hint()` runs on any wind prop's move (loose props too) and can clear another hint; hints are not cleared on zone travel; the crouch prompt has no veil gate; one code comment says 646 ms where the old log reads 672 ms. |
| 3. Own checks | **PASS** | Flow probe: old `1998f32` worktree **25 checks / 5 failures / exit 1 / 109 s**; HEAD **25 / 0 / exit 0 / 107 s**. `qa_380_flow.gd` 12/0 (52 s), `qa_382_speech_order.gd` 20/0 (58 s), 383 speech probe 23/0 (82 s), all exit 0. Headless `opening_smoke` 48/0, `narration_lifecycle_smoke` 15/0, `honey_personality` PASS. Own clean-tree suite on `3e9720b`: 17:10:44–17:31:29 UTC, commit `3e9720b`, **tree=clean, 76 entries, 3,461 PASS, 0 FAIL, exit 0, SUITE PASSED**; per-log counts identical to 386's suite; `version_stamp` 9/0, `game_feel` 43/0, `reachability` 128/0 (214 s). |
| 4. Record and checkpoints | **PASS WITH CORRECTIONS** | All main numbers, the five old failures, the beat table, the two fixes, the measured-not-fixed items and the suite summary match the files and own re-runs. Corrections (docs only, §4): still provenance (view-before is from an earlier before-run) and the before-still descriptions; title/first-line timing; old Play→control beat 4.57 s; First Spark 5.8–5.9 s; Meadow lantern lit 33.48/33.46 s; dead stretch vs `dead_max_s`; 0.87 → 1.47 s before `pinwheel_ready`; opening wind-hint wording; six hunks; flow runs were made before the commit; §8 script has no tree switch. HANDOFF/MISSION 386 entries aligned. |

**386 is sound: the two fixes do what the record says, no code defect was
found, and no game code was changed by this audit.**

## 1. Scope (commands and findings)

- Start: `git status --porcelain` empty; `HEAD` = `origin/godot-development` =
  `3e9720bc8ae15a177a3107597ba93575f2beced0`; `git log --oneline -3`:
  `3e9720b 386: record the ten-minute flow pass, its two fixes and the
  clean-tree checks`, `d1b2d7a 386: let Meadow finds and pickup prompts answer
  in minutes 1-10`, `1998f32 385: add the independent audit of the 11.69 cut
  and correct the 384 record notes`.
- `git diff --stat 1998f32..HEAD`: 6 files, 1,185+/10− (`HANDOFF.md` 2+,
  `MISSION_STATE.md` 4+1−, `docs/qa/386-ten-minute-flow.md` 291+,
  `godot/tools/qa/qa_386_flow.gd` 864+, `qa_386_flow.gd.uid` 1+,
  `godot/world/meadow.gd` 24+/9−).
- `git show --numstat d1b2d7a`: `864 0 godot/tools/qa/qa_386_flow.gd`,
  `1 0 godot/tools/qa/qa_386_flow.gd.uid`, `24 9 godot/world/meadow.gd`.
  Six `@@` hunks in `meadow.gd` (`_add_wind_uses` x2 lines of change;
  `_find_hands_owned`; `stone.bind`; `drop.bind`; `_update_prompt` remove of the
  early `_opening_arc` return; `_update_prompt` re-add after the prop prompts).
- `git show --stat 3e9720b`: `HANDOFF.md` 2+, `MISSION_STATE.md` 4+1−,
  `docs/qa/386-ten-minute-flow.md` 291+ — docs only.
  `git diff --stat d1b2d7a..3e9720b` is the same three docs files, so the
  `godot/` tree of `3e9720b` equals `d1b2d7a`.
- `godot/VERSION` = `godot-alpha.11.69`; `godot/project.godot` line 6 =
  `config/version="godot-alpha.11.69"`; neither file is in the diff.
- Probe: `qa_386_flow.gd` 864 lines, `.uid` one line (`uid://cffrpbgu1gdiq`);
  `grep -n '38[0-9]|386' godot/tools/qa/run_suite.sh` has 0 matches.
- No other file changed: no `tools/blender`, `assets/`, `data/`, credits,
  licences, ceilings, style pins, story/caption/voice/catalog, export preset,
  suite list or CI file is in the diff.
- Commit times (UTC): `d1b2d7a` 16:40:20 (`08:40:20 -0800`), `3e9720b` 17:07:53.
  386's flow runs were launched 16:33:50 (`flow-before`) and 16:37:02
  (`flow-after`, log closed 16:38:52) — before the commit; its 380 probe,
  headless smokes, 382/383 probes and suite ran 16:40:27–17:06:40 UTC, after
  the commit.

## 2. Diff safety (code read)

### 2.1 Finds (`_find_hands_owned`, `stone.bind`, `drop.bind`)

- `_find_hands_owned() -> bool: return is_instance_valid(entry_beat)`.
  `entry_beat` is created in `_raise_travel_veil()` and set to null in
  `_lower_travel_veil()` (`meadow.gd` 2636–2656); it exists only while the
  full-screen travel veil is up. So `found_secret.holding()` and
  `prompt_text()` (both gate on that callable) are blocked only during travel;
  the opening arc no longer blocks them. `_glide_blocked()` is unchanged
  (carried wick or travel veil).
- `found_secret.gd` also refuses the hand while the gather whisk is out
  (`using_whisk`), unchanged.
- No new save key, no change to `HOLD_TIME` (0.8 s), `REACH` (2.2 m), `TOUCH`
  (2.6 m), the prompt text or the take rule.

### 2.2 Prompts (`_update_prompt`)

- Order now: bundle -> find stone -> market find -> zone find
  (`island.nearest_find_prompt`, which asks each zone find's `prompt_text`) ->
  crouch (`island.fun_pass.nearest_crouch_prompt`); if one is non-empty it is
  set and the function returns. Then `if _opening_arc(): set_prompt("")` and
  return. The rest of the layer (star reward, opening cues, wishing lights,
  sluice, star finale, regional ending, quest, station, lessons) is unchanged
  and still suppressed in the arc.
- During the opening arc the bundle prompt is still empty (`meadow_bundle.gd`
  returns `""` while `_opening_arc()`), so only the physical find and crouch
  prompts can appear in the arc — the intended fix. The 386 flow logs show no
  `ev=prompt` before 84.10 s (after) / none before the market in the before
  run.
- During the travel veil: `found_secret` prompts are empty, the bundle is
  empty; `nearest_crouch_prompt` has no `explorer.active`/veil test (pre-existing
  outside the arc), so a crouch prompt could be set behind the full-screen veil
  if the child's arrival point were within 3.2 m of a crouch pickup. Not seen in
  the runs (`grove_ready` prompt=[], `meadow_back`/arrival no prompt until the
  market). Note only, not a defect.

### 2.3 Wind hint (`_add_wind_uses`)

- `hud.show_hint("✧  Puff the wind here", 12.0)` (was the default 6 s) and
  `hud.clear_hint()` in the `wind_uses.authored_moved` handler.
  `WindUses._ready()` connects `moved` of every prop (authored prop, gate,
  six loose props) to `_on_prop_moved`, which emits `authored_moved`, so any
  wind prop that moves clears the single hint slot. `hud.clear_hint()` clears
  whatever hint text is up (there is one slot; the glide hint also uses it).
  `hint_time` runs down only while `explorer.active`; `hint_text` is drawn only
  while `caption_card` is hidden.
- Pinwheel (after run): hint at 72.17 s (71.68 s in 386's run), drawn 639 + 891
  = 1,530 ms around the 12-word+ Sun Teacup card (card 72.34–78.28 s in 386),
  on screen at `pinwheel_ready` (`hint=[✧  Puff the wind here]`,
  `hint_shown=true`), cleared at the puff (79.64 s in own run, `hint=[]` 1 ms
  before `wind_solved`), no hint at the Market (next badge `✦  Hold to look`).
  The 12 s life would end at 84.1–84.2 s if the child never puffed; the stale
  badge seen in an earlier 386 run at the honey drop is gone in the retained
  `flow-after` log and in own run.
- Opening wind use: the same Meadow hint fires at 6.75 s (after) / 6.82 s
  (before) near the first sunbeam anchor, lives 12 s (to 18.75 s) and is never
  drawn because the caption card holds the band from 4.45 s to 65.46 s (after)
  / 4.52 s to 66.23 s (before). `puff_hint_drawn_ms` counts only the pinwheel
  draws (1,530 ms own / 1,510 ms 386). So the opening is visually unchanged.
- Residual notes (not defects): a puff at a loose leaf/pennant also clears the
  hint; if the glide hint were up at that moment it would be cleared too; a
  hint is not cleared on zone travel, so a wind hint triggered just before a
  portal could show for the remaining seconds in the next zone (≤12 s).
  Neither appeared in the runs.
- Comment mismatch: the new comment in `meadow.gd` says the old badge was
  "drawn 646 ms"; the old log reads `held_ms=672`. Code comment only; not
  changed by this audit (docs-only mandate).

### 2.4 380/382 opening and crouch rule

- 386 flow logs (before and after) show the 382 order: First Spark line full
  (5.87→11.16 s before; 5.79→11.07 s after), Mossy rescue line full
  (5,289 / 5,288 ms), Leafwhisk hint after it (15.78 / 15.66 s), `opening-three`
  full (4,760 / 4,787 ms) then the Grove Arch guide (26.60 / 26.55 s), lantern
  owner line full (~5.2 s), no Honey quip caption in the arc (0 `honey-`
  lines in both logs). The 386 before/after caption times differ by 0.05–0.13 s
  (host pace), matching the record's "within run noise".
- Crouch rule: `_take_pickup` refuses a standing take; measured both trees:
  standing walk-in (24 frames) takes nothing, Shift (`crouching` in 1 frame) +
  walk-in takes `FunPickup39` in 11 frames.
- Glide rule: sail works after the opening before the wick (own run 24.92 s,
  32 frames, `tries=1`, `starts=1`); while the wick is carried: `gliding=false`,
  70 frames, `starts_delta=0`, `blocked=true`, `carrying=true` (unchanged).

## 3. Own runs

All runs on this machine, editor project, Dummy audio; flow probe 1920×1050,
`STARLIGHT_QA_GRABBER=0`, real title card/Play click, injected keyboard/mouse
only.

### 3.1 Flow probe before/after

- Old: detached worktree at `1998f32`
  (`.../Temp/387/old`), final probe copied in unchanged, imported headless
  (`old-import.log`, exit 0), run through `tools/run_flow387.ps1 -Tag old`.
  Result **25 checks, 5 failures, exit 1, 109 s**; `dead_max_s=11.47`,
  `puff_hint_drawn_ms=659`; the five `ERROR: FAIL` lines in `flow.err.log`
  (1,764 B) are the same five checks (pinwheel badge, market prompt, market
  find, crouch prompt, hint drawn length); 20 PASS lines; 16 stills.
- New: HEAD `3e9720b`, clean tree, `tools/run_flow387.ps1 -Tag new`.
  Result **25 checks, 0 failures, exit 0, 107 s**; `dead_max_s=6.21`,
  `puff_hint_drawn_ms=1,530` (639 + 891); stderr 0 B; 16 stills.
- Own new-run beats (seconds from Play click): control 4.59
  (`time_to_control_ms` 4,529), opening_ready 22.15, glide 24.92 (32 frames),
  Grove arrival 40.03, wick carried 47.44, Grove lantern lit 57.31 (68 frames,
  `ways=["grove","falls"]`), back in Meadow 62.64, pinwheel hint 72.16,
  `pinwheel_ready` 79.63 (`hint_shown=true`), puff 79.75 (hits 4, misses 0),
  market path 82.51, `find_ready` 85.79 (`prompt=[✦  Hold to look]`), find
  taken 86.69 (49 frames, `found=true`), crouch ready 96.74
  (`prompt=[Shift  Duck under]`), crouch taken 98.57 (11 frames), miss puff
  hits 4→4 misses 0→1 `last=0`, carrying-wick glide blocked, dead stretches
  logged 6.23 s and 4.95 s.
- 386's numbers reproduced within host pace (its after run was ~0.5 s earlier
  at the same beats: pinwheel 79.12 vs 79.63, find 86.19 vs 86.69, etc.).

### 3.2 Regression checks (HEAD `3e9720b`)

| check | result | time | exit | notes |
| --- | --- | ---: | ---: | --- |
| `qa_380_flow.gd` (1920×1050) | 12 checks, 0 failures | 52 s | 0 | no Play fallback, stderr 0 B |
| `qa_382_speech_order.gd` (qa.ps1) | 20 checks, 0 failures | 58 s | 0 | runner `ok` |
| 383 audit speech probe (`build/qa/383-audit/tools/qa_383_speech_order.gd`) | 23 checks, 0 failures | 82 s | 0 | runner `ok` |
| headless `opening_smoke.gd` | 48 PASS, 0 FAIL | — | 0 | |
| headless `narration_lifecycle_smoke.gd` | 15 PASS, 0 FAIL | — | 0 | |
| headless `honey_personality_smoke.gd` | `QA honey_personality: PASS` | — | 0 | |

### 3.3 Own clean-tree full suite

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/387-audit/suite`, started 17:10:44
UTC, summary 17:31:29 UTC, no tracked edit made until the summary was written
(my audit draft stayed outside the tracked tree):

```
suite run 2026-12-17 17:31:29 UTC
commit=3e9720bc8ae15a177a3107597ba93575f2beced0
tree=clean
entries=76
pass-lines=3461
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Runner exit 0; own recount 76 logs, 3,461 `^PASS`, 0 `^FAIL`; console 76 `ok`
lines, 0 runner failures. Per-log PASS/FAIL counts are **identical to every log
in 386's `suite/`** (0 diffs; also identical to 385's suite). Key logs:
`version_stamp.log` 9 PASS / 0 FAIL at `godot-alpha.11.69`; `game_feel.log`
43 PASS / 0 FAIL; `reachability.log` `REACH327_SUMMARY taken=126/126
failures=0`, `QA qa_327_reach: 128 check(s), 0 failure(s), 214 s`.

## 4. Record verification and corrections

Measured and matching (not repeated in full): scope, probe lines, `.uid`, not
in suite, version, six files, 24+/9−; probe old/new totals, the five old
failures, the 20 old passes, the 25 new passes; the beat table
(Play→control excepted, below), opening_ready 22.14/22.06, glide 24.93/24.86
(32 frames), Grove arrival 40.29/39.91, Grove ready 42.06/41.62, wick
47.84/47.32, Grove lantern 57.60/56.97 (68 frames), Meadow back 62.93/62.21
(pos −25.76, −1.02, −13.74), pinwheel hint 72.43/71.68, pinwheel stand
79.91/79.12, puff 80.04/79.25 (`wind_solved` 79.93/79.13, hits 4 misses 0 puffs
1), market path 83.33/82.51, find stand 86.09/85.29 (1.95 m), hold 120 frames
found=false / 50 frames found=true, crouch stand 2.66/2.62 m at 98.23/96.22,
standing walk-in 0.52/0.31 m takes nothing, crouch 1 frame, crouch walk-in 11
frames taken at 100.04/97.98, miss puff, carrying-wick glide blocked, sortie
104.3/102.3 s, 10 lines over 12 words in both logs with the listed word counts,
fix-2 hint draws 657 + 853 ms (1,510) and clears at solve, 382 pile-up numbers
(`story-grove-arrive` 571/563 ms, `hour-hint` 493 ms, wick-near 3.4 s late,
wick-take 8.5/8.6 s after pickup, `opening-lantern-grove` 0 captions, glide
hint 0 ms both, no Honey quip), §5 probe results, §6 suite summary and key log
numbers, HANDOFF/MISSION totals. Stills: `view-after` matches the final
`flow-after` stills; the after `386-06` shows the badge, after `386-08` shows
`✦  Hold to look`, after `386-08b` has no badge, after `386-09` shows
`Shift  Duck under`, after `386-09c` has the sleep caption; the final
`flow-before` PNGs (`386-06`, `386-08`, `386-09`, read as reduced previews)
show no caption and no badge.

Corrections made in this audit (docs only; no code, probe or artefact touched):

1. **Still provenance and the "before" still descriptions** (§ intro, §3 fixed
   stale "0.87" paragraph, §3 Stills). `view-before/*.jpg` were written at
   08:21:30 local from an **earlier before-run**: 15 of the final
   `flow-before` stills (no `386-01b-glide.jpg`) plus an old
   `386-10-glide.jpg`. The final `flow-before` PNGs were written
   08:34:22–08:35:38; `view-after` (08:39:08) matches the final `flow-after`
   run. In the final `flow-before` run the caption card is hidden from 79.04 s
   to 90.46 s, so `386-06`, `386-08` and `386-09` show no Sun Teacup card; the
   record's "before = Sun Teacup caption" described the earlier JPG set. The
   Stills sentence now describes the final PNGs and names the earlier JPG.
2. **Title/launch timing** (§1): title card ready 3.26–3.36 s -> **3.25–3.36 s**
   (3,252 / 3,357 ms); "first story line 0.01 s" -> **0.01–0.03 s** after the
   Play tick (0.013 after, 0.025 before, computed from the logged play tick and
   caption timestamps).
3. **Play→control** (§2 table): old column "4.50 s (`4512`)" -> **4.57 s beat
   (`4512` ms)**, new "4.50 s (`4443`)" -> **4.50 s beat (`4443` ms)** (the
   `beat=control` stamp was 4.57 s before; `time_to_control_ms` was 4,512).
4. **First Spark and Meadow lantern times** (§2): First Spark 5.6–5.8 s ->
   **5.8–5.9 s** (5.79 / 5.87 s); Meadow zone lantern lit 33.44 / 33.4 s ->
   **33.48 / 33.46 s** (`ev=zone_lantern_lit`); intro 30.1–30.2 -> **30.2 s**;
   Leafwhisk hint 15.7 -> **15.7–15.8 s**; One sunbeam 19.9 -> **19.9–20.0 s**.
5. **Dead moments** (§2, §4 item 6, HANDOFF/MISSION 386 text): the probe's
   `MEASURE386 dead_max_s` line reads **11.38 old / 6.20 new** (what §4 item 6
   quoted), while the longest logged `ev=dead` stretch is **11.41 / 6.22 s**
   (what §2 and HANDOFF quoted). Both are now stated with their source.
6. **"0.87 s before the child stood at the pinwheel"** (§3 Fix 2, HANDOFF): the
   logged expiry 78.44 s is **0.60 s before the card cleared (79.04 s) and
   1.47 s before `pinwheel_ready` (79.91 s)**; 0.87 matches no logged time.
7. **Opening wind hint wording** (§3 Fix 2): "the same hint in the opening leaf
   drift is unchanged in words and no longer expires under a card either" was
   wrong in name and effect. There is no "leaf drift" here and in the opening
   the hint still expires under the caption card (12 s life 6.75–18.75 s
   after / 6.82–12.82 s before; card up 4.45–65.46 s after); it is drawn
   0 ms in the opening in both runs. Sentence now says this.
8. **Hunk count** (§7): `meadow.gd` diff has **six** hunks, not three.
9. **When the flow runs were made** (§1, §5 heading text, §8, HANDOFF/MISSION):
   the two `qa_386_flow.gd` runs were on the editing tree **before** commit
   `d1b2d7a` (launched 16:33:50 and 16:37:02 UTC; commit 16:40:20 UTC); the
   380/382/383 probes, headless smokes and suite ran on committed `d1b2d7a`
   (16:40:27–17:06:40 UTC). §8's `run_flow386.ps1` always runs the main
   `godot` project and does not switch trees; the note now says to copy the
   probe into a `1998f32` worktree for the `before` run.
10. **Cross-reference** (§2): the glide note "see §5" -> **§4 item 3**.

Unverifiable from the retained files (recorded as limits, not errors):
386's earlier probe version(s) and earlier before-run log (only the 08:21:30
`view-before` JPGs remain; the claim that the only probe change was the check-5
threshold 2,000 -> 1,500 ms cannot be checked; the old 672 ms fails either
threshold); the internal cause stated for `opening-lantern-grove` ("spoken
during `_load_island` and cut by `moss-leave-meadow`" — the logs show 0
captions for it, not the mechanism); "No tracked file was edited while the
suite ran" (supported by `tree=clean` in the summary and the 17:07:53 commit
after the 17:06:40 summary, not directly watched).

## 5. Residual risks and notes (not fixed)

- `meadow.gd`'s new comment says the old hint badge was drawn 646 ms; the old
  log says 672 ms. Comment only.
- `found_secret.gd`'s `bind()` comment still says "The meadow passes its own
  opening test"; it now passes `_find_hands_owned`. Comment only.
- `hud.clear_hint()` in `authored_moved` is unconditional and fires for every
  wind prop (loose leaf/pennant included); it can clear a different hint
  (the glide hint shares the slot). Hints are also not cleared on zone travel,
  so a wind hint could survive a portal for up to 12 s. None of these appeared
  in the runs.
- `_update_prompt()` asks `nearest_crouch_prompt` before the travel-veil gate
  (the crouch prompt has no `entry_beat`/active test); under a full-screen veil
  it would be hidden anyway. Not observed.
- Probe check 5 uses a 1,500 ms threshold against measured 1,510 ms (386) /
  1,530 ms (own run); a 10–30 ms margin. Probe-only robustness risk.
- Host pace varies by a few tenths of a second between runs (own vs 386:
  pinwheel stand 79.63 vs 79.12 s); only within-pair comparisons are sound.
- The two 386 fixes are scoped to the opening arc's find/crouch prompts and one
  hint life; the measured Grove speech pile-up (386 §4 item 1), the undrawn
  glide hint (item 2), the carried-wick sail rule (item 3) and the 10
  over-12-word lines (item 4) remain open by design.

## 6. Proven and not proven

**Proven from git, files and own runs:**

- Scope: `1998f32..3e9720b` = 6 files, 1,185+/10−; runtime change is
  `godot/world/meadow.gd` only through `d1b2d7a` (24+/9−, six hunks); the probe
  and `.uid` are new and not in the suite; version untouched; docs only
  otherwise.
- The two fixes: on a `1998f32` worktree the final probe fails the same 5 of 25
  checks (exit 1, 109 s); on HEAD it passes 25/25 (exit 0, 107 s); the pinwheel
  hint is drawn 1,530 ms and is on screen at the pinwheel; the market find
  prompt appears and the hold finds it in 49–50 frames; crouch prompt appears
  and the crouch-only rule holds; no stale hint at the Market; opening hint not
  drawn.
- Safety: `_find_hands_owned()` only under the travel veil; the arc's teacher
  prompt layer still quiet; bundle still quiet in the arc; 382 speech order and
  380 timing pattern hold; glide/sail rules unchanged.
- Checks: 380 probe 12/0, 382 probe 20/0, 383 probe 23/0, headless opening
  48/0, narration 15/0, honey PASS, own clean suite on `3e9720b` 76 entries /
  3,461 PASS / 0 FAIL / exit 0 / tree=clean, per-log counts identical to 386's.
- Event-line consistency of the 386 logs, the final after stills, and the five
  failing before-run checks.

**Not proven:**

- No child or human playtest; no controller, touch or ROG Ally hardware run.
- Audio not heard (Dummy audio in every run).
- Input was injected keyboard/mouse on the editor project, not a child's hand
  and not inside a packed EXE (386 made no export or seal; none was made here).
- The probe plays a ~107 s direct route, not ten minutes of wandering.
- 386's earlier probe versions, earlier before-run log and its 5/25 old result
  on the final before stills; the internal mechanism claimed for
  `opening-lantern-grove`; the "no edit during suite" claim.
- No new performance numbers or export; no CI.

**Fit:** 386's two fixes are correct, small and safe to keep. The corrections
are documentation only and do not change any game code or artefact.

## 7. Commits

- Start HEAD = origin: `3e9720bc8ae15a177a3107597ba93575f2beced0`
- audit commit (docs only: this file, `docs/qa/386-ten-minute-flow.md`,
  `HANDOFF.md`, `MISSION_STATE.md`) on top of `3e9720b`, pushed to
  `origin godot-development`.

## 8. Files

- `docs/qa/387-audit.md` — this record.
- `docs/qa/386-ten-minute-flow.md` — corrections listed in §4.
- `HANDOFF.md`, `MISSION_STATE.md` — 387 checkpoint entries; 386 entries
  aligned with §4.
- `godot/build/qa/387-audit/` — own logs, tools, previews and helper scripts
  (ignored build output).
