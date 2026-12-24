# Piece 575 — independent pre-build audit of 574 (GO for `godot-alpha.11.97`)

24 December 2026. Branch `godot-development`, audit HEAD **`fbc9a5b`**
("574: record, logs, and the false 568/571 record lines corrected (A4)") on top
of code `b970f5b` and suite wiring `f5f63d2`; last build `godot-alpha.11.96`
from `f200fd4`. Work was read-only: no game code, guard, scene, threshold or
other document than this record and its logs was changed. `godot/VERSION` stays
`godot-alpha.11.75`; no export, no build stamp, Desktop untouched.

**VERDICT: GO for exporting `godot-alpha.11.97` from this tree.** All six 574
claims (A1–A6) hold on the code, on the guards and on my own re-runs. No
blocking or medium defect. Three new low observations (B1–B3, guards and one
pre-existing cut edge) below; none affects play or the suite.

## 1. Diff review, file by file (`f200fd4..b970f5b`)

`git diff --stat f200fd4..b970f5b`: game code only in `explorer.gd` (+10/-4),
`island_quest.gd` (+13/-4), `wishing_lights.gd` (+7/-1), `meadow.gd` (+24/-9);
four new guards `qa_574_a2/a3/a5/a6` + `.uid`; nothing else. `f5f63d2` adds the
four guards to `godot/tools/qa/run_suite.sh` as `window` entries
(`audit574_a2/a3/a5/a6`). `fbc9a5b` is docs/logs only. No constant, range,
line-of-sight rule, perf number or test threshold moved.

### A1 + A6 — `wishing_lights.tick` (`wishing_lights.gd:380-388`)

- Code: after `bell_hint_hold = maxf(0.0, bell_hint_hold - delta)`, the existing
  571 wall-clear branch now also sets `bell_hint_hold = 0.0` (`line 388`):
  `if save != null and save.bell_hint_hold_until_msec > 0 and
  Time.get_ticks_msec() >= save.bell_hint_hold_until_msec:` → field 0 and hold
  0. On a live field the branch does not run and the hold only loses one delta.
- Safe? Yes. The field is only ever set in `_ring_bell` (`wishing_lights.gd:297-298`)
  to `now + 2500` together with `bell_hint_hold = 2.5`, so at the moment the
  branch fires there is no fresh bell; a new ring in the same frame sets a future
  end. `build()` (`44-50`) still restores from the field and clears an expired
  field; its `until` was read before the clear. `hour_hint_hold()` (`363-370`)
  reads only `bell_hint_hold` and the bell count, so the hint fires on the clear
  tick (never never, never negative). On fast frames the hold can reach 0 a
  little before the wall end; it stays 0 and the field clears at the end — both
  agree. Worst change: a sub-frame residual (milliseconds) is dropped one frame
  earlier at the wall end. The bell-card floor `maxf(hold, 0.5)` for fewer than
  three bells and `BELL_HINT_HOLD := 2.5` are untouched. No other caller sets
  the field. No early end beyond that residual and no hint can be skipped.
- Guard `qa_571_l6_bell_field` is unchanged and strict (field 0 and hold
  `<= 0.0` on the same frame, expired rebuild, no `bell_hint`/`until_msec` in
  the written file).

### A2 — `gone` named target (`island_quest.gd:238-251`; `meadow.gd:3527-3531, 3547-3551, 3572-3576`)

- Code: `_click_pill` gives the Click pill only for an empty block; for
  `"gone"` it clears `prompt_target` and returns `""`. The Meadow plant,
  Starberry and Grove seed branches do the same with `named = null` and empty
  message. With `explorer == null` (bare harness) `block` stays `""` and the old
  Click pill remains, as stated.
- Can a pill be lost in normal play? No reachable case found. When the plant is
  planted `star_reward.visible` fails the outer branch; the Starberry is hidden
  when taken and the Grove branch requires `grove_story.is_waiting_for_star()`;
  a taken/hidden target is layer 0 and was already unclickable. A layer-0 or
  out-of-tree target cannot take the named click (`named_click_block` returns
  `"gone"` first), so hiding the pill is the honest result. `_name_prompt`
  passes `named` to `explorer.name_prompt_target`, which validates with the same
  block; a gone target would have been cleared to `prompt_target = null` anyway.
  No new call, no new condition in the click rule; `named_click_block` /
  `_named_target_ok` are untouched. The caller in `island_quest.nearby_prompt`
  returns the `""` and `_update_prompt` falls through as for any empty prompt.
- With the whisk out the plant/berry branches do not run the block test (they
  show the stow line, as before); the Grove seed sets `named` before the whisk
  check as 571 L5 designed and `_name_prompt` still clears `prompt_target` if
  the target is gone. Unchanged by 574.

### A3 — chirp replaces chirp (`meadow.gd:1497-1505`, `_capture_cut`)

- Code: in the chirp-caption branch, `if by == CUT_CHIRP: return` before
  `cut_line = ["", _voice_caption]`. `by` is `next_id` for a clip and
  `CUT_CHIRP` only for a chirp (`next_id == ""`).
- Story/voice cut still keeps a chirp: a clip calls `_capture_cut(clip_id)`,
  `by != CUT_CHIRP`, so the chirp caption is kept and replayed by
  `_finish_recording` after the clip (`ended_id` = the clip id = `cut_clip`).
  571 L3 holds: `qa_571_l3_cut_speech` 15/0 in my run.
- A chirp that cuts a clip still keeps the clip (first branch, `cut_clip =
  CUT_CHIRP`, replayed on the chirp's timer). A forced chirp is also a chirp
  (`_speak(null, …, true)` still calls `_capture_cut("")`), so it follows the
  same newest-wins rule against an older chirp — consistent with the chosen
  rule, and a forced chirp still keeps a cut clip. No forced-chirp-replaces-
  chirp path was found in play that would want the old quip.
- Side note B3 below: a chirp replacing a chirp that had cut a clip drops that
  clip (pre-existing since 571, not a 574 regression).

### A5 — whisk-out aim redirect (`explorer.gd:1147-1155`)

- Code: the redirect `target = named; aim_blocked = false` now runs only when
  `not using_whisk or named.has_meta("whisk")`. Stowed behaviour is identical.
- Does it skip a target the player needs with the whisk out? No. Every
  `prompt_target` set while `using_whisk` is either:
  - the chest (`island_quest.gd:404` sets `whisk` for `kind == "treasure"` and
    the wheel), or a rescue letter (`_authored_rescue_prompt` whisk branch;
    item targets get `set_meta("whisk", true)` when `item.whisk` at
    `island_quest.gd:699`), which carry the meta and keep the redirect;
  - the Grove seed (`meadow.gd` seeds branch, 571 L5), with no meta, correctly
    not redirecting (the press only swings, so pulling aim from a clickable to
    it was the A5 defect).
  The Sun Arch, Story Stage and story-page pills return the stow line with no
  `named` target while the whisk is out, and redirect normally when stowed
  (`not using_whisk`). Other `set_meta("whisk")` sites (Falls sluice, lessons,
  garden, market, fun pass, endings, sky writer, clock, wishing lights) do not
  set `prompt_target`. The seed is still the pill's named target with the whisk
  out (`prompt_target` and `_named_prompt_target()` resolve to it), as 571 L5
  requires. The `aim_assist` branch already required `not using_whisk`.
- Guard `qa_574_a5` uses a dummy target (no real clickable exists in the glade
  seed's reach); its red proves the old pull.

### A4 — documents (`docs/qa/568-prompts.md` §4 heading, `docs/qa/571-low-items.md` §4/§5)

Checked against `docs/qa/570-build-11.95.md` §8 and `run_suite.sh`:
- 570 §8 lists `qa_556_d32_back_turn`, `qa_555_d30_named_front`,
  `qa_555_d31_named_clear`, `qa_560_d34_cove_pill`, `qa_560_d35_hourglass_hint`,
  `qa_560_d36_berry_caption`, `qa_553_d29_star_seed` as headless;
  `qa_540_prompt_order` as windowed; `qa_523_grove_clarity` is not in the table
  at all (grep in 570 record: no mention). The corrected 568 §4 heading matches.
- `run_suite.sh`: `speech_gaps||tools/qa/qa_434_speech_gaps.gd` is the only one
  of the three in the suite (`docs/qa/571/logs/suite-run.log:79 ok speech_gaps
  (0 failures)`); no entry for `qa_529_prompts` or `qa_321_speech`; no entry
  for `qa_556_d32_back_turn` or `qa_568_o3_berry_line`. The corrected 571 §4/§5
  sentences match. No other false sentence found in either file.

## 2. The four new guards: what they really assert

All four read in full; they use the same `qa_base.gd` harness and real fixtures
(no mocked game code). Red was re-run by me on a temporary detached worktree at
`f200fd4` (`.worktrees/575-red`, imported once with `--import`, removed after):
same guards copied in, windowed 1280x720. Counts match 574 exactly and the
`ERROR: FAIL` lines are the intended assertions, not crashes:

| guard | red `f200fd4` (mine) | green `fbc9a5b` (mine) | what it asserts |
|---|---|---|---|
| `qa_574_a2_gone_target` | 11 / 3, exit 1 | 11 / 0, exit 0 | live Click pill named; layer 0 → block `gone`, no Click pill, `prompt_target` null, press plants nothing; layer 2 → pill and name back; `IslandQuest._click_pill` on a fresh layer-0 target returns `""` and null target |
| `qa_574_a3_chirp_replaces_chirp` | 11 / 3, exit 1 | 11 / 0, exit 0 | chirp 1 then chirp 2 via `_speak(null, …)`; newer caption on channel; after its hold the narration log has chirp 1 once only (old: twice, after chirp 2) and the old caption is not back; check 3 (cut by a voice line) is weak — B1 |
| `qa_574_a5_seed_aim_redirect` | 11 / 2, exit 1 | 11 / 0, exit 0 | dummy on the camera ray before the glade seed; stowed: ray hits dummy, seed wins `current_target`; whisk out (Q): stow pill, ray still dummy, `current_target == dummy`, seed still `prompt_target`; stowed again: seed wins |
| `qa_574_a6_hold_timebase` | 6 / 1, exit 1 | 6 / 0, exit 0 | expired field (−5 ms) with hold 0.40: `tick(0.016)` leaves field 0 and hold ≈0 (old 0.384); live field (+1500 ms): field kept, hold 0.384 |

None can pass on the old code by accident: each red fails exactly the changed
behaviour (A2: pill still Click and `_click_pill` still Click with a named
target; A3: chirp 1 heard twice and its caption back; A5: seed wins over the
dummy; A6: hold 0.384 left). The `qa_574_a3` check 3 is effectively vacuous
(B1), but checks 1–2 carry the A3 claim; A2 covers the plant branch and
`_click_pill` but not the Starberry/Grove seed gone branches (B2).
`qa_571_l6_bell_field` itself was not changed (strict `bell_hint_hold <= 0.0`).

## 3. My re-runs on `fbc9a5b` (windowed 1280x720, Dummy audio; logs in `docs/qa/575/logs/`)

- `qa_571_l6_bell_field` ×5: **10 / 0 every time** (14–19 s), exit 0:
  `logs/l6-run-1..5.log`; each shows `L6 expiry field=0 hold=0.00`, clear
  17–30 ms after the wall end, expired rebuild 0/0, file 2659 bytes no
  `bell_hint`. Six green runs in the 574 logs also all 10/0.
- Four new guards: a2 11/0 (12 s), a3 11/0 (16 s), a5 11/0 (14 s), a6 6/0
  (15 s), all exit 0.
- 19 regression guards, all exit 0, all 0 failures and all matching the 574
  table: `qa_571_l1_words_pills` 15, `qa_571_l1_grove_pills` 11,
  `qa_571_l1_cove_chest` 11, `qa_571_l1_meadow_pills` 17,
  `qa_571_l3_cut_speech` 15, `qa_571_l4_block_wording` 15,
  `qa_571_l5_seed_whisk_target` 10, `qa_568_o3_berry_line` 9,
  `qa_568_o5_bell_hold` 13, `qa_568_o8_arch_pill` 12, `qa_568_o9_seed_pill` 9,
  `qa_553_d29_star_seed` 19, `qa_555_d30_named_front` 28,
  `qa_555_d30_falls_berry` 23, `qa_555_d31_named_clear` 17,
  `qa_556_d32_back_turn` 41, `qa_560_d34_cove_pill` 16,
  `qa_560_d35_hourglass_hint` 20, `qa_voice_channel` 8.
  Logs `logs/reg-*.log`, summaries `logs/{green,reg,red}-summary.txt`.
- Full suite: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File
  godot/tools/qa/windows/qa.ps1 -Out build/qa/575-suite` on `fbc9a5b`, quiet
  machine, 24 Dec 2026 16:28–17:01 UTC (`logs/suite-summary.txt`,
  `suite-run.log`):

```
suite run 2026-12-24 17:01:08 UTC
commit=fbc9a5b052286eda883b852e63acb61413970a0b
tree=clean
entries=102
pass-lines=4663
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**102 entries, 4,663 pass lines, 0 fail lines, exit 0, SUITE PASSED, tree
clean.** 102 `ok` lines, 0 `FAIL`; `audit574_a2` 11/0 11 s, `audit574_a3` 11/0
14 s, `audit574_a5` 11/0 12 s, `audit574_a6` 6/0 12 s in the suite. No race:
`finds` (`qa_238_secrets`) 83/0 100 s, `third_person` 53/0 29 s; no re-run
needed.

## 4. Player-visible change

574 does change behaviour a player can meet, all small and all right:
- **A3:** when a second Honey quip (chirp) replaces a still-showing first quip,
  the first is no longer replayed afterwards; the newest quip stays. That is
  the right answer for a quip about where the child is now. A quip cut by a
  voice line still returns after that line (571 L3 unchanged).
- **A5:** with the Leafwhisk out near the glade Star Seed, a clickable under the
  reticle keeps the aim (the whisk swing hits it if it accepts the whisk);
  before, the aim snapped to the seed, which the whisk cannot take. Stowing
  restores the old redirect. Right.
- **A1/A6:** the hourglass hint can start up to one frame's residual (a few ms)
  earlier at the wall-clock end, so the hint and a rebuilt Hollow agree. Not
  noticeable; no hint skipped.
- **A2:** not reachable in natural play (only a gone target loses its pill);
  honest if it ever happens.
- **A4:** documents only.
No change is a mistake for the player.

## 5. New observations (low)

1. **B1 (low, guard):** `godot/tools/qa/qa_574_a3_chirp_replaces_chirp.gd:91-107`
   — check 3 ("a chirp cut by a voice line still plays again") cannot fail on a
   missing replay. `mark2` is taken at line 91 before `game._speak(null, third)`
   at line 92, which itself logs `NarrationLog.add("playing", "chirp", …,
   "captioned", third.left(56))` (`meadow.gd:_speak` chirp branch). The scan at
   99-102 accepts any `playing`/`chirp` event with that reason from `mark2` on,
   so the first chirp's own event sets `third_again = true` even if nothing is
   replayed after the voice clip. Seen in the code and confirmed in the red log:
   the check prints PASS on `f200fd4` too. The L3 behaviour itself is real and
   proven by `qa_571_l3_cut_speech` 15/0; the 574 record's wording that this
   guard shows it is too strong. Fix: mark after the voice line's event and
   require the chirp event to come after it.
2. **B2 (low, guard):** `godot/tools/qa/qa_574_a2_gone_target.gd:74-103` checks
   the Meadow plant branch and `IslandQuest._click_pill` only. The Meadow
   Starberry (`meadow.gd:3547-3551`) and Grove seed (`3572-3576`) `gone`
   branches were changed the same way but have no direct check. Read by eye:
   both follow the plant pattern exactly; the shared `named_click_block` is
   exercised. Low.
3. **B3 (low, pre-existing since 571, unguarded):**
   `godot/world/meadow.gd:1483-1505` — `_capture_cut` clears `cut_line` /
   `cut_clip` at the top (1484-1486); when chirp B replaces chirp A that had
   itself cut a voice clip, line 1504 returns before storing anything, so the
   cut clip is not replayed after B. On 571 the clip was already lost (cut_line
   was overwritten with A's caption), so 574 does not regress it; with the new
   rule the clip is simply dropped without the stale quip. Not exercised by any
   guard. Low.

## 6. What could not be proven here

- No sealed build: none of 574 is in `godot-alpha.11.96`; this audits the main
  tree at `fbc9a5b` only. Build `11.97` from a stamped clone as usual.
- No hand walk, no sound by ear (Dummy audio driver; captions and narration-log
  events only), no gamepad, touch, second resolution, pause menu or child.
- A2's `gone` state was reached only by setting a target's layer to 0 in the
  guard; no natural play state shows a gone target with its pill.
- A3 was driven by direct `_speak(null, …)` calls; live Honey idle-quip pairs
  that replace each other were not walked, and B3's clip case was not run.
- A5 was proven with a dummy clickable (none exists in the glade seed's reach
  today); B1's replay proof rests on `qa_571_l3_cut_speech`, not on the a3
  guard's third check.
- A6 under real frame lag was not forced; the delta snap was proven in the
  unit-style guard and settled in the five live L6 runs.
- Windows hardware FPS was not measured; no frame-rate claim.
