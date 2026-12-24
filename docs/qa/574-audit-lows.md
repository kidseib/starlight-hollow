# Piece 574 — the six low observations of the 572 audit (A1–A6) and the false record lines (A4)

24 December 2026. Branch `godot-development`, start HEAD `f200fd4` (the 11.96
build record, pushed, tree clean). Code + guards commit **`b970f5b`**,
suite-list commit **`f5f63d2`**; the corrected records and this file are the
follow-up commit. `godot/VERSION` stays
`godot-alpha.11.75`; no export, no build stamp, Desktop untouched.

**STATUS: all six items are real and all six are fixed (A1, A2, A3, A5, A6 in
code; A4 in documents).** No aim, reach or line-of-sight number changed: A5 adds
one condition to the aim redirect only while the Leafwhisk is out, and the
`named_click_block` / `_named_target_ok` rules and every range constant are the
same. No perf number and no test threshold moved.

## 1. A1 — the green of `qa_571_l6_bell_field` was flaky (FIXED; ordering in code)

- **Was:** `wishing_lights.tick` cleared the wall-clock field
  `bell_hint_hold_until_msec` on the first tick whose wall clock had passed the
  end, but `bell_hint_hold` decremented by frame delta. Under a slow or uneven
  frame the summed delta was a few milliseconds behind the wall clock, so the
  field read 0 while the hold still showed a small residual; the guard's strict
  `bell_hint_hold <= 0.0` on the clear frame then failed 2 runs in 4 (572 §4).
- **Fix (the ordering, not the check):** `wishing_lights.gd:381-390` — on the
  tick that clears the wall-clock field it also sets `bell_hint_hold = 0.0`.
  The guard is unchanged: the expired field must be 0 on the save object, the
  hold must be `<= 0.0` on the same frame, an expired rebuild clears it, and
  the written save file has no `bell_hint` / `until_msec`.
- **Stable now:** six consecutive windowed runs on `b970f5b`:
  `10 check(s), 0 failure(s)` every time (15 s each). Logs
  `docs/qa/574/logs/l6-run-1.log` … `l6-run-6.log`; each prints
  `L6 expiry field=0 hold=0.00 cleared_after_end_ms=17..30`.
- **Before the fix:** on `691cd6b` (no clear at all) the guard is red 10/2
  (571 record §3). On `f200fd4` (571's clear, no hold sync) 572 measured green
  flaky: 10/1, 10/0, 10/0, 10/1 over four runs (572 §4); a run on `f200fd4` in
  this piece happened to read 10/0, which is the flake itself. The deterministic
  red for the ordering is `qa_574_a6_hold_timebase` below (6/1).

## 2. A2 — a `gone` named target showed `Click` with a null target (FIXED)

- **Was:** `IslandQuest._click_pill` (`island_quest.gd`) and the three Meadow
  branches treated `block == "gone"` (target invalid, not in the tree, or on
  collision layer 0 so the aim ray cannot see it) the same as landing: the pill
  said `Click  …` with a null target, and the click would do nothing.
- **Fix:** `island_quest.gd:238-262` `_click_pill` now returns `Click  …` only
  for an empty block; for `"gone"` it clears `prompt_target` and returns no pill
  (`""`). `meadow.gd:3528` (plant), `3548` (Starberry) and `3573` (Grove seed)
  do the same: an empty block gives the Click pill, `"gone"` leaves the message
  empty and the named target null, the other causes use `IslandQuest.turn_pill`
  as before. With no explorer (a bare quest harness) the old Click pill stays.
- **Could it be reached?** Yes, in the probe: setting the Meadow Star Seed
  target's `collision_layer` to 0 while standing in its reach makes
  `named_click_block` say `"gone"`. Old: pill `Click  plant the Star Seed`,
  `prompt_target` set; new: pill `''`, `prompt_target` null, a press plants
  nothing, and setting the layer back to 2 brings the Click pill and the named
  target back. A direct `IslandQuest._click_pill` call on a layer-0 target
  behaves the same (old `Click  place the shell at the chest`, new `''`). No
  natural play state was found that leaves a visible prop with a layer-0
  target; the probe sets the layer itself.
- **Guard:** `qa_574_a2_gone_target`. Red on `f200fd4`: **11 / 3** (exit 1);
  green on `b970f5b`: **11 / 0** (exit 0).

## 3. A3 — a chirp replacing a chirp replayed the older chirp (FIXED; newest wins)

- **Was:** after 571 (L3), a non-forced Honey chirp that replaced another chirp
  still on the channel kept the older chirp as the cut line and replayed it
  when the newer chirp's hold ran out: `first → second → first` (572 §5).
- **Chosen rule: a chirp that replaces a chirp does not bring the older one
  back.** Reason: the two are the same kind of optional Honey commentary, and
  the newer one is the answer to where the child is now; replaying the older
  one after it would say a stale quip over the moment that just passed. A
  Honey chirp cut by a voice line still plays again after that line (571 L3,
  kept: the chirp is cut by the child's own action, not by another quip).
- **Fix:** `meadow.gd:1497-1505` `_capture_cut`: in the chirp-caption branch, if
  the line taking the channel is itself a chirp (`by == CUT_CHIRP`), nothing is
  kept. A clip taking the channel still keeps the chirp caption as before.
- **Guard:** `qa_574_a3_chirp_replaces_chirp`. Red on `f200fd4`: **11 / 3**
  (older chirp heard 2 times, replayed after the second, its caption back);
  green on `b970f5b`: **11 / 0** (second chirp heard once, older heard once
  only, no replay, and a chirp cut by a voice line still plays again).
  The guard drives `game._speak(null, …)` directly, as 572's hard check did;
  live Honey idle quips that replace each other were not walked.

## 4. A4 — false statements in our own records (FIXED, documents only)

Facts checked against `godot/tools/qa/run_suite.sh` and 570's probe table (§8 of
`docs/qa/570-build-11.95.md`):

- `docs/qa/568-prompts.md` §4 (heading): it said the 570 probes re-ran the same
  guards headless and got the same counts. Wrong: 570 ran `qa_540_prompt_order`
  windowed, ran `qa_523_grove_clarity` not at all, and ran the other seven
  guards in that table headless. The heading now states exactly that.
- `docs/qa/571-low-items.md` §4: it said the suite's own entries for
  `qa_529_prompts`, `qa_434_speech_gaps` and `qa_321_speech` were green. Only
  `qa_434_speech_gaps` is a suite entry (`speech_gaps`, 12/0). `qa_529_prompts`
  and `qa_321_speech` are standalone and not in `run_suite.sh`; their standalone
  failures on both trees are not explained by 571. Corrected.
- `docs/qa/571-low-items.md` §5: it said `qa_556_d32_back_turn` and
  `qa_568_o3_berry_line` are in the suite and passed. Neither is in
  `run_suite.sh`; both are standalone, and their green came from the standalone
  windowed runs. Corrected.

No other sentence was rewritten. No suite total changed (the totals were true).

## 5. A5 — the Grove Star Seed took part in aim redirect with the Leafwhisk out (FIXED)

- **Was:** 571 (L5) sets the glade seed as the named target with the Leafwhisk
  out too. The explorer's named-target aim redirect then pulled the aim from
  another clickable under the reticle (within the 3.6 m pill reach, in front) to
  the seed, although the pill says `Q  Stow the Leafwhisk  •  then Click: take
  the Star Seed` and the whisk cannot take the seed (it has no `whisk` meta, so
  a press only swings). A child with the whisk out aiming at a nearby clickable
  would see the reticle and the press pulled to a seed that does not answer.
- **Decision:** do not let a named target the whisk cannot act on take part in
  the redirect while the Leafwhisk is out. With the whisk stowed the redirect is
  exactly as before (the seed wins the aim, as 553/571 designed).
- **Fix:** `explorer.gd:1147-1155` — the redirect now runs only when
  `not using_whisk or named.has_meta("whisk")`. All named targets that accept
  the whisk (letters/story items with the whisk meta, lesson cards, sluice
  handle, garden marks, chest and Sun Arch targets — see the `set_meta("whisk")`
  sites in `island_quest.gd`, `falls_sluice.gd`, `lesson_station.gd`,
  `meadow_garden.gd`) keep the redirect when the whisk is out; the seed and
  other no-whisk targets do not. The seed is still the pill's named target
  (571 L5 unchanged: `prompt_target` and `_named_prompt_target()` still resolve
  to it with the whisk out).
- **What changed for the player:** with the Leafwhisk in hand near the glade
  seed, a clickable under the reticle stays the target; the press swings the
  whisk at it. Stow the whisk (Q) and the seed takes the aim again as before.
- **Guard:** `qa_574_a5_seed_aim_redirect` puts a dummy clickable on the camera
  ray before the seed. Red on `f200fd4`: **11 / 2** (whisk out: the seed won the
  aim over the dummy). Green on `b970f5b`: **11 / 0** (`current_target` is the
  dummy with the whisk out, the seed with the whisk stowed, before and after).
  The dummy is a test target, not a real prop near the glade seed; the real
  glade has no other clickable in the seed's reach today.

## 6. A6 — wall-clock clear vs delta hold (explained; made to agree at the clear)

- **The risk (before):** the save field `bell_hint_hold_until_msec` is set and
  compared in wall-clock milliseconds (`Time.get_ticks_msec()`), while
  `bell_hint_hold` counts down by frame delta. In play `Engine.time_scale` is
  left at 1.0 (the only use in the game is the developer tool
  `godot/world/qa_170_build.gd`), so delta and wall clock advance at the same
  rate on average, but the check happens once per frame: after several slow
  frames the summed delta can be short of the wall clock, so the field cleared
  while the hold still held a residual. The hourglass hint
  (`hour_hint_hold()` in `wishing_lights.gd:369`) reads only the hold, so the
  hint could start up to that residual after the wall end, while a rebuild
  (`build()` at `wishing_lights.gd:44-50`) reads the wall clock and would
  restore 0 at the same moment. So a rebuild and no rebuild could disagree by
  up to one lagging frame's residual (milliseconds in the 572 check).
- **Now:** they agree at the clear. On the tick when the wall clock has passed
  the end, `tick` (`wishing_lights.gd:381-390`) clears the field and sets
  `bell_hint_hold = 0.0` in the same tick, so the hint fires on that tick, the
  same moment a rebuild would give 0. On fast frames the hold can reach 0 a
  little before the wall end; it stays 0 and the field clears at the wall end,
  so the two are both 0 on the clear tick as well. The normal decrement
  (`maxf(0.0, bell_hint_hold - delta)`) is unchanged for a live hold.
- **Timing change guarded:** a hold that would have kept a sub-frame residual
  after the field cleared now ends with it, at most one frame's residual
  earlier. No other timing moved. `hour_hint_hold()` is untouched.
- **Guard:** `qa_574_a6_hold_timebase`. With an expired field and 0.40 s left
  on the delta hold, one `tick(0.016)` must leave both 0. Red on `f200fd4`:
  **6 / 1** (field 0, hold 0.384). Green on `b970f5b`: **6 / 0** (`hold=0.0000`);
  a live field keeps its field and loses only one delta (`hold=0.3840`).

## 7. Guards — red then green

Red: the game code stashed onto `f200fd4` (`git stash push -- godot/world
godot/player`), same guards, `qa.ps1 -Scenario` windowed. Green: `b970f5b`.

| guard | red `f200fd4` | green `b970f5b` | runtime (green) |
|---|---|---|---|
| `qa_574_a2_gone_target` | **11 / 3**, exit 1 | **11 / 0**, exit 0 | 10 s |
| `qa_574_a3_chirp_replaces_chirp` | **11 / 3**, exit 1 | **11 / 0**, exit 0 | 14 s |
| `qa_574_a5_seed_aim_redirect` | **11 / 2**, exit 1 | **11 / 0**, exit 0 | 14 s |
| `qa_574_a6_hold_timebase` | **6 / 1**, exit 1 | **6 / 0**, exit 0 | 15 s |
| `qa_571_l6_bell_field` (A1, guard unchanged; 6 green runs) | flaky 10/1 on `f200fd4` (572 §4); 10/2 on `691cd6b` | 10 / 0 six times | 15 s |

Logs: `docs/qa/574/logs/red-*`, `green-*`, `l6-run-1..6.log`.

The four new `qa_574_*` guards are added to `godot/tools/qa/run_suite.sh` with
the `window` flag (entries `audit574_a2`, `audit574_a3`, `audit574_a5`,
`audit574_a6`), so the suite now has 102 entries. The 571 guards stay standalone
as before. `qa_571_l6_bell_field` stays standalone too.

## 8. Other guards re-run on `b970f5b` (windowed, `qa.ps1 -Scenario`)

| guard | result on `b970f5b` |
|---|---|
| `qa_571_l1_words_pills` | 15 / 0 |
| `qa_571_l1_grove_pills` | 11 / 0 |
| `qa_571_l1_cove_chest` | 11 / 0 |
| `qa_571_l1_meadow_pills` | 17 / 0 |
| `qa_571_l4_block_wording` | 15 / 0 |
| `qa_571_l5_seed_whisk_target` | 10 / 0 |
| `qa_571_l3_cut_speech` | 15 / 0 |
| `qa_571_l6_bell_field` | 10 / 0 (six runs) |
| `qa_568_o5_bell_hold` | 13 / 0 |
| `qa_568_o8_arch_pill` | 12 / 0 |
| `qa_568_o9_seed_pill` | 9 / 0 |
| `qa_568_o3_berry_line` | 9 / 0 |
| `qa_560_d34_cove_pill` | 16 / 0 |
| `qa_560_d35_hourglass_hint` | 20 / 0 |
| `qa_553_d29_star_seed` | 19 / 0 |
| `qa_555_d30_named_front` | 28 / 0 |
| `qa_555_d30_falls_berry` | 23 / 0 |
| `qa_555_d31_named_clear` | 17 / 0 |
| `qa_556_d32_back_turn` | 41 / 0 |
| `qa_voice_channel` | 8 / 0 |

Logs `docs/qa/574/logs/reg-*`.

## 9. Suite on `f5f63d2` (code `b970f5b` + the four guards in `run_suite.sh`)

Run: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/574-suite` on a quiet machine,
24 Dec 2026 15:33–16:06 UTC. `suite-summary.txt` (`docs/qa/574/logs/`):

```
suite run 2026-12-24 16:05:59 UTC
commit=f5f63d2ddd6aaf2fe3265089eaaf190f3ff191ce
tree=clean
entries=102
pass-lines=4663
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**102 entries (baseline 98 + the four `audit574_*` window entries), 4,663 pass
lines (baseline 4,624 + 11 + 11 + 11 + 6), 0 fail lines, exit 0.** In the suite
the four new entries gave `audit574_a2` 11/0 11 s, `audit574_a3` 11/0 14 s,
`audit574_a5` 11/0 11 s, `audit574_a6` 6/0 12 s. No race appeared:
`finds` (`qa_238_secrets`) 83/0 101 s, `third_person` 53/0 29 s. The run log has
0 `FAIL` lines. Full log: `docs/qa/574/logs/suite-run.log`; the suite entry
logs are in `godot/build/qa/574-suite/` (ignored `build/`).

## 10. What could not be proven

- **Hand walk:** none. The guards drive the game by injected input; no child,
  gamepad, touch, second resolution or pause menu was tried.
- **A2 in natural play:** not reached; the probe sets the target's layer to 0.
  No natural state that shows the pill with a layer-0 target was found.
- **A3 with live Honey quips:** the guard calls `_speak(null, …)` directly, as
  572's hard check did. No real Honey idle-quip pair was walked.
- **A5 with a real second clickable near the glade seed:** none exists today;
  the guard uses a test target. That other clickables would be pulled is shown
  by the guard on the old code (the seed won over the dummy).
- **A6 under real frame lag:** the guard calls `tick(0.016)` directly on an
  expired field; the snap is proven there and in the six live runs. A heavy
  frame drop scenario was not forced; `Engine.time_scale` is never changed in
  play (only the developer tool).
- **Sound:** Dummy audio driver; captions and narration-log events only.
- **No sealed build:** none of this is in `godot-alpha.11.96`; it is in the main
  tree at `b970f5b` only.
