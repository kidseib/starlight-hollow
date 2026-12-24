# Piece 576 — B1, B2 and B3 from the 575 audit closed

24 December 2026. Branch `godot-development`. Start HEAD `dcab0ba` (the 575
audit record). Code, guards and suite wiring are in commit **`db0fdf0`**. This
record and its logs are in the follow-up commit. `godot/VERSION` stays
`godot-alpha.11.75`; no export, no build stamp, Desktop untouched. No constant,
range, aim rule, perf number or test threshold moved.

Source: `docs/qa/575-audit.md` §5 (B1, B2, B3). All three are FIXED.

## B1 — `qa_574_a3_chirp_replaces_chirp.gd` check 3 could not fail

**What was wrong.** Check 3 took `mark2` before `_speak(null, third)`. That
call logs its own `playing/chirp` event with the caption as the reason, and the
old scan accepted any `playing/chirp` event with that reason after `mark2`. So
the check printed PASS even if nothing was replayed after the voice line. The
575 audit saw the same PASS on `f200fd4`.

**What changed** (`godot/tools/qa/qa_574_a3_chirp_replaces_chirp.gd:89-125`):
- Check 3 now asserts the third chirp caption is on the channel before the
  voice line (`not game.voice.playing`, caption == third).
- It finds the forced voice line's own `playing` event (id = the clip file,
  source `voice`) and accepts a chirp replay only when a `playing/chirp`
  (`captioned`) event with the third caption's words comes **after** that voice
  event (`j > voice_at`). The full log is scanned each frame, so the event
  order is checked, not just arrival.
- Two new checks were added: the voice line took the channel (`voice_at >= 0`)
  and the replayed chirp caption is back on the channel (`caption == third`).
  The guard now reports 14 checks (was 11).

**Red → green.**

| tree | result |
|---|---|
| `f200fd4` worktree, windowed 1280x720 | **14 checks, 3 failures**, exit 1 (`logs/red-qa_574_a3_chirp_replaces_chirp.log`) |
| `db0fdf0` (fixed tree) | **14 checks, 0 failures**, exit 0 (`logs/green-qa_574_a3_chirp_replaces_chirp.log`) |

The 3 red failures are the check-2 A3 failures (the older chirp heard twice,
replayed after the newer one, its caption back). Check 3 **passes** on `f200fd4`
because the 571 L3 behaviour (a voice line cutting a chirp keeps and replays
the chirp) is already present in `f200fd4`; B1 was about the check being
vacuous, not about old code dropping the chirp. To prove the fixed check 3 can
fail, a mutation run removed that behaviour from the `f200fd4` worktree
(`_capture_cut` keeps a chirp only when `by == CUT_CHIRP`, so a voice clip
cutting a chirp keeps nothing): **14 checks, 5 failures**, with
`chirp_after_voice=false` and both new check-3 assertions failing
(`logs/mut-qa_574_a3_chirp_replaces_chirp.log`). The mutation worktree was
deleted after the run.

**Behaviour proof kept.** `qa_571_l3_cut_speech` is still 15 checks / 0
failures on `db0fdf0` (`logs/reg-qa_571_l3_cut_speech.log`). The behaviour that
check 3 tests was not changed.

## B2 — `qa_574_a2_gone_target.gd` now covers the Starberry and Grove seed branches

**What changed** (`godot/tools/qa/qa_574_a2_gone_target.gd:111-198`): after the
existing Meadow plant and `IslandQuest._click_pill` checks the guard now travels
and repeats the three-step test for the two other `gone` branches:

5. **Falls Starberry** (`godot/world/meadow.gd:3547-3551`): live facing pill
   `Click  take the Starberry` with the named target; target
   `collision_layer = 0` (gone, waiting past the HUD's held-prompt window):
   `named_click_block == "gone"`, no `Click` word and no `take the Starberry` in
   the pill, `prompt_target` and `_named_prompt_target()` both null; layer 2
   again: the Click pill and the named target are back.
6. **Grove glade Star Seed** (`godot/world/meadow.gd:3572-3576`): live
   `Click  take the Star Seed` with the named target; gone: block `"gone"`, no
   `Click` word and no `take the Star Seed` in the pill, no named target; back:
   pill and named target return.

The guard now reports 23 checks (was 11).

**Red → green.**

| tree | result |
|---|---|
| `f200fd4` worktree | **23 checks, 5 failures**, exit 1 (`logs/red-qa_574_a2_gone_target.log`) |
| `db0fdf0` (fixed tree) | **23 checks, 0 failures**, exit 0 (`logs/green-qa_574_a2_gone_target.log`) |

The two new failing red lines are
`A2 berry gone: a gone Starberry shows no Click pill (old: 'Click  take the
Starberry')` and `A2 seed gone: a gone glade seed shows no Click pill (old:
'Click  take the Star Seed')`; the other 3 red failures are the 574 A2 plant
and `_click_pill` failures. Note: on `f200fd4` the two new "no named target
survives" checks already pass, because `explorer.name_prompt_target` validates
the gone target and clears `prompt_target`; the pill is the visible defect the
new checks catch. Both assertions ("no pill" and "no named target") are present
for each branch.

## B3 — a chirp replacing a chirp that had cut a voice clip dropped the clip

**Decision.** Agree with the requested read: the clip is replayed. The player
lost that voice clip to chirp A, chirp B is not a replacement for it, and
nothing newer speaks over it. The newest chirp (B) stays on the channel for its
own hold; when B's hold ends the clip plays again from its start with its
caption. The older chirp A is still not replayed (574 A3 rule kept).

**What changed** (`godot/world/meadow.gd`):
- `:118-121` new `_chirp_seq` counter: a chirp's hold timer answers only its
  own chirp.
- `:1388-1391` the chirp hold timer connects to `_finish_chirp.bind(chirp_seq)`
  instead of `_finish_recording`; `_chirp_seq` is bumped for each chirp.
- `:1493-1501` `_capture_cut`: when the new line is a chirp (`by == CUT_CHIRP`)
  and the cut record already holds a clip cut by a chirp
  (`cut_clip == CUT_CHIRP` and `cut_line` not empty), the record is kept
  instead of cleared. A voice clip cutting a chirp and a chirp cutting a clip
  are unchanged; a chirp replacing a chirp with no cut clip still does nothing.
- `:1526-1531` `_finish_chirp(seq)`: returns without doing anything when a newer
  line has replaced that chirp; otherwise calls `_finish_recording` as before.
  This stops an older chirp's timer from ending the newer chirp early or
  replaying the kept clip early.
- `:1408-1410` a voice clip starting bumps `_chirp_seq`; `:1486`
  `_cancel_narration` bumps it too, so stale chirp timers are harmless there.

**Guard.** New `godot/tools/qa/qa_576_b3_chirp_cuts_clip_chain.gd` (14 checks),
added to `godot/tools/qa/run_suite.sh:117` as the window entry `audit576_b3`
(with its `.uid`). Scenario: a Peaks voice clip plays; a forced chirp A cuts it;
chirp B replaces A (short A so its 2.2 s hold timer would fire while the long B
is still on the channel). It asserts:
1. B is the caption, the channel is quiet, and the cut record still holds the
   clip with `cut_clip == "chirp"`;
2. at ~2.6 s after B starts (past A's hold) B is still the caption, no clip
   plays and no second voice event exists (stale timer ignored);
3. after B's hold ends the clip plays again from its start with its caption on
   the channel, and chirp A is not replayed after B.

**Red → green.**

| tree | result |
|---|---|
| `f200fd4` worktree | **14 checks, 6 failures**, exit 1 (`logs/red-qa_576_b3_chirp_cuts_clip_chain.log`) — includes the 574 A3 "A replayed after B" failure, because `f200fd4` lacks 574 |
| `dcab0ba` (pre-fix 576 parent) worktree | **14 checks, 4 failures**, exit 1 (`logs/red-dcab0ba-qa_576_b3_chirp_cuts_clip_chain.log`) |
| `db0fdf0` (fixed tree) | **14 checks, 0 failures**, exit 0 (`logs/green-qa_576_b3_chirp_cuts_clip_chain.log`) |

The 4 failures on `dcab0ba` are: cut record dropped while B is on the channel;
the cut clip not replayed after B; and the two replay-state checks (no caption /
B still on the channel). Both worktrees were deleted after their runs.

## Regression guards on `db0fdf0` (windowed 1280x720, all exit 0)

| guard | checks / failures |
|---|---|
| `qa_571_l3_cut_speech` | 15 / 0 |
| `qa_571_l5_seed_whisk_target` | 10 / 0 |
| `qa_568_o3_berry_line` | 9 / 0 |
| `qa_571_l1_meadow_pills` | 17 / 0 |
| `qa_571_l1_grove_pills` | 11 / 0 |
| `qa_voice_channel` | 8 / 0 |
| `qa_555_d30_falls_berry` | 23 / 0 |
| `qa_560_d35_hourglass_hint` | 20 / 0 |

Logs: `logs/reg-*.log`.

## Full suite (`qa.ps1 -Out build/qa/576-suite`)

Clean tree at `db0fdf0`, quiet machine, 24 Dec 2026, `logs/suite-summary.txt`
and `logs/suite-run.log`:

```
suite run 2026-12-24 17:59:29 UTC
commit=db0fdf0387350d3e22557cc4be5d036911976417
tree=clean
entries=103
pass-lines=4692
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Baseline before this piece was 102 entries / 4,663 pass lines (575 audit). The
new `audit576_b3` entry adds 1 entry and 14 pass lines; the extended
`audit574_a2` (+12 checks) and `audit574_a3` (+3 checks) add 15 more:
102 + 1 = 103 entries, 4,663 + 14 + 12 + 3 = 4,692 pass lines, 0 fail lines,
exit 0. 103 `ok` lines, 0 `FAIL` lines. Suite entries: `audit574_a2` 23/0 24 s,
`audit574_a3` 14/0 19 s, `audit576_b3` 14/0 16 s. **No known race appeared:**
`finds` (`qa_238_secrets`) 83/0 100 s and `third_person` 53/0 29 s in the same
run; no re-run needed.

## What could not be proven

- No sealed build: none of 576 is in a built EXE. This is the main tree at
  `db0fdf0` only. No hand walk, no sound by ear (Dummy audio driver; captions
  and narration-log events only), no gamepad, touch, second resolution or
  child.
- B3's guard drives the chain by direct `_speak(...)` calls (a forced chirp A
  cuts the clip, chirp B replaces A), the same way the 574 A3 guard does. No
  live Honey idle-quip pair that replaces a quip which had just cut a voice clip
  was walked in play; that exact natural sequence is not proven to occur.
- B1's fixed check 3 is proven able to fail by a temporary mutation of
  `_capture_cut` in a throwaway worktree, not by a build of the game. On
  `f200fd4` itself check 3 passes honestly, because the 571 replay behaviour is
  already there.
- B2's `gone` state is still reached only by setting a target's collision layer
  to 0 in the guard; no natural play state shows a gone Starberry or glade seed
  with its pill.
- The B3 guard's mid-check depends on the 2.2 s minimum chirp hold and a ~6 s
  B hold on a quiet machine; it ran green in its standalone run and in the
  suite, but was not forced under heavy frame lag.
- Windows hardware FPS was not measured; no frame-rate claim.
