# Piece 587 — the celebration book prompt at close range, and test debt

25 December 2026. Branch `godot-development`, start HEAD `ad75b2b` (586
record, tree clean and level with origin). Read first:
`docs/qa/585-aim-through-scenery.md`, `docs/qa/581-hud-captions-book.md`,
`docs/qa/582-audit-581.md`.

No build, no Desktop change, no version stamp. `godot/VERSION` stays
`godot-alpha.11.75`. No aim rule, assist, named-target order, cone, reach,
angle or tolerance constant was changed, and the press was not made stricter.

## 1. The real defect — the book prompt at close range

Before (HEAD `ad75b2b`): standing close to the Lantern Hollow Celebration Book
in third person, about 0.2–0.8 m away with the reticle on the page post, the
pill said `↻  Turn to the celebration book  •  then Click: read the celebration
book` while one press already opened the book. `named_click_block` returned
`"turn"` because the child-facing-to-base-anchor rule fails that close in
(the page post and the book anchor are offset), while the raw aim ray was on
the page post and the press opened the book. The words were stricter than the
press, not dead, but the prompt named the wrong action.

The 587 sweep guard on the old code (68 poses: 64 around the book at 0.2–1.2 m
in 8 bearings, plus 4 back-turned): **22 poses said Turn while the press
opened the book** (`turn_open=22`), 32 said Click and opened, 14 said Turn and
did not open (10 close poses where the ray missed the post, plus the 4
back-turned). 75 checks, 23 failures (the 22 pose checks plus the aggregate
`turn_open == 0` check), exit 1, log
`docs/qa/587/probes/qa_587_book_prompt_sweep-old.log`.

## 2. Fix

`godot/world/meadow.gd` (book prompt branch only, about 12 lines): after
`named_click_block`, compute the press's real outcome
`book_press_opens = explorer.current_target == named and not explorer.aim_blocked`
(the same test `_zap_target_in_reach` uses: the current target is the book's
page post and the aim is not blocked). When the block is empty or the press
would open the book now, the pill says `Click  read the celebration book` and
never asks to turn. `"gone"` still clears the prompt. Any other case keeps
`IslandQuest.turn_pill(...)` — so a pose where the press really cannot open
the book (for example the back is turned) still shows the turn hint. Aim
rules, `named_click_block`, the named-target order, cone, reach, angle and
tolerance are unchanged.

After the fix, the same sweep: **68 poses, 54 Click-and-open, 0 Turn-while-open,
0 Click-that-fails, 14 Turn-and-closed (10 close poses whose ray misses the
post plus 4 back-turned)**, 75 checks, 0 failures, exit 0, log
`docs/qa/587/probes/qa_587_book_prompt_sweep.log`. The 4 back-turned poses
assert the turn hint is still shown where the press cannot open the book.

## 3. New guards and stills

- `godot/tools/qa/qa_587_book_prompt_sweep.gd` (+ `.uid`, headless, not in
  `run_suite.sh`): the 68-pose sweep above, one real E press per pose, a check
  that `Click` iff the press opens the book, plus the aggregate checks and the
  4 back-turned turn-hint checks.
- `godot/tools/qa/qa_587_book_prompt_stills.gd` (+ `.uid`, windowed
  1200x690, standalone): third person at the book, 0.4 m and 1.0 m south;
  checks the pill says `Click  read the celebration book`, never says Turn,
  and one press opens the book; captures the two stills. 7 checks / 0
  failures, exit 0, log `docs/qa/587/probes/qa_587_book_prompt_stills.log`.
- Stills (`docs/qa/587/stills/`):
  - `587-book-0.4m.png` — the book about 0.4 m away, pill
    `Click  read the celebration book`.
  - `587-book-1.0m.png` — the book about 1.0 m away, pill
    `Click  read the celebration book`.

## 4. Test debt

- **`qa_534_whisk_clicks` registered.** Added to `godot/tools/qa/run_suite.sh`
  as `whisk_clicks` (`whisk_clicks||tools/qa/qa_534_whisk_clicks.gd`, headless).
  Standalone run: 59 checks, 0 failures, exit 0, log
  `docs/qa/587/probes/qa_534_whisk_clicks.log`. The sealed probe set is not a
  tracked file; it is the per-build probe list written in each build record
  (for example `docs/qa/586-build-11.99.md` §10). No file to edit there, so
  its proper standing home is the suite, where it now runs on every suite run
  and can be picked for a future build's sealed probe run.
- **`qa_232_prompt.gd` part B updated to the 581 rule.** The old check
  asserted a visible caption holds the prompt down (`card_px <= DRAWN_MIN`).
  Part B now asserts the caption card is clear of the prompt badge and above
  the prompt band (`caption_card.get_rect()` against
  `hud.prompt_badge_rect()`), and that the prompt is still drawn under the
  caption (`card_px > DRAWN_MIN`). The badge box for the pixel diff now uses
  the HUD's own badge rectangle instead of the old 38 px geometry. Part C now
  drains the whole caption queue and freezes a cardless frame for its prompt
  diff and still (a Meadow story line used to start during the measurement).
  The probe also now calls `_complete()` (it predated the piece-401 stamp).
  Run: 21 checks, 0 failures, exit 0.
- **`qa_380_flow.gd` updated.** The `shown_now` log line now reports the
  current rule (`shown_now = prompt != ""`, with `card_up` logged beside it)
  instead of `prompt != "" and not caption visible`.
- **`qa_386_flow.gd` updated.** `_hud_quiet` hint rule, the `shown_now` log,
  and the `hint_drawn`/`prompt_shown` watcher no longer treat a visible caption
  as hiding the hint or prompt; `hint_shown_at_gate` is `hint != ""`. The
  1500 ms hint-drawn threshold is unchanged and now counts the time the hint
  is really drawn (including under a caption, as 581 made it).
- **`qa_380_flow` and `qa_386_flow` are still red on pre-existing route
  checks, not on the caption rule.** Both natural opening-flow probes were
  last run long before this piece and are not suite entries. After the update
  `qa_380_flow` ran **12 checks / 6 failures** and `qa_386_flow` **14 checks /
  6 failures** (same opening route failures: first sunbeam, third sunbeam,
  three sunbeams, first lantern, Grove arrival; `qa_386` also Grove storybook
  wick). To show these are not caused by 587, the unmodified HEAD copy of
  `qa_380_flow.gd` (`git show ad75b2b:godot/tools/qa/qa_380_flow.gd`) was run
  the same way: **12 checks / 6 failures**, the same six lines
  (`docs/qa/587/probes/qa_380_flow-on-HEAD.log`). The caption-rule checks and
  logging these probes own for 587 are updated and consistent; their route
  drift is recorded here as open probe debt, not fixed in this piece. Neither
  probe is in the suite.

## 5. Required guards and probes

All counts from this tree, logs in `docs/qa/587/probes/`:

| probe | checks / failures | exit |
|---|---|---|
| `qa_581_book_named_click` (windowed) | 23 / 0 | 0 |
| `qa_585_assist_line_of_sight` (headless) | 20 / 0 | 0 |
| `qa_556_d33_small_solid` (headless) | 20 / 0 | 0 |
| `qa_579_aim_quest_objects` (windowed) | 21 / 0 | 0 |
| `qa_579_vines_pointer` (windowed) | 12 / 0 | 0 |
| `qa_581_hud_legibility` (windowed) | 19 / 0 | 0 |
| `qa_581_captions_clear` (windowed) | 17 / 0 | 0 |
| `qa_587_book_prompt_sweep` (new, headless, old code / new code) | 75 / 23 → 75 / 0 | 1 → 0 |
| `qa_587_book_prompt_stills` (new, windowed) | 7 / 0 | 0 |
| `qa_534_whisk_clicks` (headless, now in suite) | 59 / 0 | 0 |
| `qa_232_prompt` (windowed) | 21 / 0 | 0 |
| `qa_380_flow` (windowed, updated) | 12 / 6 (pre-existing route debt) | 1 |
| `qa_386_flow` (windowed, updated) | 14 / 6 (pre-existing route debt) | 1 |

## 6. Full clean-tree suite

Run through the real Windows harness from `godot/`:
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Out build/qa/587-suite2`, on the clean tree at commit `f5f492a`. Summary in
`docs/qa/587/suite/suite-summary.txt` (values copied as they are):

```
suite run 2026-12-25 08:00:21 UTC
commit=f5f492a405a6cf6b617a1e54a7ae6f7d53461c69
tree=clean
entries=110
pass-lines=4863
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=110 / pass-lines=4863 / fail-lines=0 / exit=0 / tree=clean — SUITE
PASSED.** The entry count grew from 109 to 110 by the newly registered
`whisk_clicks` (`qa_534_whisk_clicks`). Selected suite logs are in
`docs/qa/587/suite/`: `whisk_clicks` 59/0, `audit585_assist` 20/0,
`audit581_book` 23/0, `audit581_hud` 19/0, `audit581_captions` 17/0,
`audit579_aim` 21/0, `audit579_pointer` 12/0; `aim_491` 41/0. No suite log has
a `FAIL` line.

## 7. What is still not proven

- No build and no hand walk: the fix is proven by the headless sweep, the
  windowed still guard and the suite guards, not by a person at a keyboard. The
  sealed Desktop build (11.99) still has the old book prompt.
- The sweep covers the 64 poses around the book at 0.2–1.2 m aimed at the post
  and 4 back-turned poses; other paths and the Leafwhisk held are not swept.
- `qa_380_flow` and `qa_386_flow` remain red on their six pre-existing route
  checks (same on unmodified HEAD); that route drift is not diagnosed or fixed.
- No frame timing, touch, gamepad, sound or Ally hardware test was made.
