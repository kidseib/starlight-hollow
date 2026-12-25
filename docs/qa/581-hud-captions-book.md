# Piece 581 — HUD legibility at 1200x690, captions clear of the prompt, Celebration Book named click

24 December 2026. Branch `godot-development`, start HEAD `6bb2764` (579 record,
tree clean and level with origin). Code, guards and stills commit **`3720e92`**
("581: legible HUD at 1200x690, captions clear of the prompt, book named click
in both views"); `godot/tools/qa/qa_238_secrets.gd` (the `finds` prompt rule)
and its logs followed in **`2429bf5`**; the record draft is `4518752` and the
suite numbers are in `a92772d`. `godot/VERSION` stays
`godot-alpha.11.75`. No export, no build, nothing on the Desktop changed. The
playable compare build is still
`C:\Users\error\Desktop\StarlightHollow-11.97-2026-12-24` (source `a25e393`).
`1051e69`/`a25e393` (11.97) and `6bb2764` have the same caption code, but not
the same HUD code: `6bb2764` carries 579's reticle change (clear dot 3.2 → 4.4
px on ink 8 → 10, ring 4.6 → 6.0 px at 2.0 → 2.4 wide, centre 1.2 → 1.6 px,
alphas 0.55/0.55/0.35 → 0.62/0.72/0.50). The three 581 guards never inspect the
reticle, and the book redirect line on `6bb2764` is
`if named != null and named != target and (target != null or third_person or aim_blocked):`,
where 11.97 had `... or (third_person and aim_blocked))` (stricter, so the
first-person dead press is the same or worse there). The old red counts were
measured on `6bb2764`; they were not re-run on 11.97's exact code.

Items 3, 4 and 5 of `docs/qa/578-walk-11.97.md` §4. Items 1 and 2 (aim on
quest objects, opening vines beacon) from 579 are untouched: `audit579_aim` and
`audit579_pointer` stay green (section 5).

## 1. Item 3 [polish] — HUD legibility at 1200x690

### Cause

`godot/ui/hud.gd` drew the HUD in small, light type on a 38 px badge whose fill
was 0.875 alpha, with no outline:

| What | Old (`6bb2764`) | New |
|---|---|---|
| Prompt font | 17 px | 21 px (23 px when `large_ui` is on) |
| Control strip font | 16 px | 18 px (22 px when `large_ui` is on or in the movement practice) |
| Adventure card title/goal/status | 20/16/17 px | 22/19/19 px |
| Guide card objective/step/prompt | 21/19/19 px | title 23, objective 22, step 20, prompt 20 px (compact 22/21/19/20) |
| Text outline | none | 4 px `#181a2c` under every `_text()` draw |
| Badge fill alpha | 0.875 (`#25273e` at `de`) | 0.949 (`#25273ef2`) |
| Badge rim / height / side pad | `#726582` / 38 px / 32 px | `#8b7ba3` / 42 px / 40 px |
| Prompt text worst contrast over white | 7.69:1 | 9.81:1 |
| Tally chip / streak | 22 px / 18 px | 24 px / 20 px, chip moved to `(size.x-82, 52)` |

`PROMPT_FONT_LARGE` (23 px) is used only when the `large_ui` comfort setting is
on (`hud.gd:804`); `CONTROL_FONT_LARGE` (22 px) is used when `large_ui` is on
or the one-time movement practice is active (`practice_step >= 0`, `hud.gd:808`).
The badge rim colour changed from `#726582` to `#8b7ba3` (new `BADGE_RIM`;
the `_badge` draw and the guide prompt now use it, while the adventure card
and the other panels still use `#726582`).

Measured on the grabbed 1200x690 frame (guard `audit581_hud`, caption hidden so
no caption text is counted): prompt badge 216x38 → 267x42, glyph strokes 187 →
304 frame pixels, glyph span 13 → 16 frame pixels; control strip 331x38 →
376x42, glyph strokes 175 → 258, span 13 → 15.

### Fix

New named constants in `hud.gd` (`PROMPT_FONT`, `CONTROL_FONT`,
`CARD_TITLE_FONT`, `CARD_GOAL_FONT`, `CARD_STATUS_FONT`, `TALLY_FONT`,
`STREAK_FONT`, `WHISK_CHIP_FONT`, `TEXT_OUTLINE_SIZE`, `TEXT_OUTLINE`,
`BADGE_HEIGHT`, `BADGE_PAD_X`, `BADGE_RIM`), `_text()` draws a dark outline then the
string, the prompt and control badges grow to 42 px with 40 px side pad, the
badge fill is denser, the adventure card is 22/19/19 px (104 px tall) and the
guide card is one step larger. The prompt badge centre stays at
`size.y - 76` (the `qa_232` `_badge_box` position). The badge is not made
huge or loud: it grows 38→42 px tall and 216→267 px wide for the Meadow
prompt. The unlabelled edge chips from the walk notice (§1 "Things noticed")
are touch controls and were not touched: that is item 15, not item 3.

### Guard — `qa_581_hud_legibility.gd`, alias `audit581_hud`

Boots a fresh Meadow, resizes the window to 1200x690 (logical HUD canvas
1152x662), stands at the bundle prompt, checks the HUD's own font constants,
badge rects, guide sizes, fill alpha and contrast over white; then grabs the
1200x690 frame and counts glyph pixels and glyph span inside the prompt badge
and the control strip, mapped through the canvas scale. 19 checks.
- On `6bb2764`: **13 failure(s) of 19** (`docs/qa/581/logs/old-hud.log`):
  font constants 0, guide 21/19/19, alpha 0.875, contrast 7.69, badge 38 px,
  no badge-rect method, prompt glyphs 187 < 250, span 13 < 15, strip 175 <
  220, span 13 < 14.
- After: **19 checks, 0 failure(s)** (`docs/qa/581/logs/new-hud.log`).

## 2. Item 4 [defect] — captions sit on the pill band and behind the prompt

### Cause

`hud.gd` drew the caption card with a bottom margin of 60 px on desktop, which
puts its bottom edge in the prompt band (prompt badge 567–605, guide prompt
519–557), and `_draw()` only painted the hint, prompt and guide prompt while
`caption_card.visible` was false (`if not caption_card.visible`).
`_fit_caption_card()` sized the card to the fixed `CAPTION_HEIGHTS` entry
(90/112/136 px), never to the wrapped words. Measured on `6bb2764` at
1200x690 with the 217-character Clapping Glade line, bundle prompt on screen:
card at y=512, h=90 (bottom 602) over the prompt badge (567–605) and the guide
prompt (519–557); the prompt badge painted **0** differing pixels while the
caption was up; the line needs 124 px of text in a 90 px card, and 230 px at the
largest caption size in a 136 px card. This is the walk's `67`, `98` and the
"dead press at the book, unreadable pill at the seed" note.

### Fix

- The prompt, hint and guide prompt stay drawn while the caption card is up
  (the `not caption_card.visible` gate is gone from the prompt/guide draw).
- New `caption_bottom_margin()` lifts the card above the prompt band:
  `PROMPT_BAND_LIFT 76 + BADGE_HEIGHT/2 21 + CAPTION_GAP 10 = 107` logical px
  on desktop, `153` when the guide's small prompt is up
  (`GUIDE_PROMPT_TOP_LIFT 124 + 19 + 10`), `317` for touch controls. The
  control strip (`CONTROL_BAND_LIFT 28`) stays below the prompt pill.
- `_fit_caption_card()` grows the card height to the wrapped text + 18 px
  (`font.get_multiline_string_size`), minimum `CAPTION_HEIGHTS`, clamped to the
  room above the margin. A short line still makes a 90 px card (so
  `tests/slice_smoke.gd:55` stays true); the 217-character line makes 142 px at
  normal size and 248 px at the largest, both ending at y=509 above the prompt
  badge top (565) and the guide prompt top (519).

Measured after (`audit581_captions`): the prompt badge paints **12,332**
differing pixels while the caption is up (old 0).

### Guard — `qa_581_captions_clear.gd`, alias `audit581_captions`

Windowed 1200x690, fresh Meadow at the bundle with a real prompt, captions
enabled, plays the longest real caption line (`content.json`, 217 chars) at
normal and at the largest caption size. Checks: card on screen; prompt still
offered; card does not overlap the prompt badge, the control strip or the guide
prompt; card sits above the prompt band; card inside the view; wrapped text
fits in the card (height − 12 px); the prompt badge is still painted under the
caption (pixel diff of the badge rect with the prompt set and cleared on a
frozen frame); the still `581-captions-prompt-long-1200x690.png`.
- On `6bb2764`: **7 failure(s) of 16** (`docs/qa/581/logs/old-captions.log`):
  overlap with prompt badge, card bottom 602 below prompt top 567, overlap with
  the guide prompt, 217-char line 124 px in a 90 px card, prompt painted 0 px,
  largest card overlaps the prompt band, 230 px text in a 136 px card.
- After: **17 checks, 0 failure(s)** (`docs/qa/581/logs/new-captions.log`).

Changed probes: `qa_232_prompt.gd` part B asserts that a visible caption holds
the prompt down (≤ `DRAWN_MIN` px); `qa_380_flow.gd` logs
`shown_now = prompt != "" and not caption visible` and `qa_386_flow.gd` treats
`hint_on` as false while a caption is up. Those three encode the old "caption
hides the prompt" behaviour, which item 4 reverses on purpose. None of them is
in `run_suite.sh`; they were not edited and not run.

The same rule also lives inside a suite entry: `qa_238_secrets.gd` (alias
`finds`) `_prompt_rule()` part B checked that a visible caption holds the
prompt down. The first suite run on `3720e92` (clean tree, stopped after 75 of
108 logs once this entry had run) failed exactly that one line:
`B: a visible caption still holds the prompt down (9164 px)`
(`docs/qa/581/logs/suite-run1-finds-old-rule.log`). Part B was amended to the
item-4 rule — the prompt must still be drawn while a visible caption is up
(`carded > DRAWN_MIN`, message "B: the prompt is still drawn while a visible
caption is up … 581 reversed the old rule") — in commit `2429bf5`; the entry
then ran **83 checks, 0 failure(s)** (`docs/qa/581/logs/new-finds.log`,
`S238_DRAW tag=card_up … px=9164 drawn=true`). The full suite was then run
again from the clean tree at the final commit (section 5).

## 3. Item 5 [defect] — Celebration Book press not forgiving

### Cause

The book already has a named target and named rules from 579
(`named_click_block`, `Click  read the celebration book` / `↻  Turn to…` /
`↻  Find a clear view…`). In `godot/player/explorer.gd` the named target only
won the aim when `target != null or third_person or aim_blocked`. In first
person the aim ray starts at the eye and the `page_post` box is small, so with
the reticle just off it the pill said `Click  read the celebration book` and
`named_click_block` was `""`, but `_named_prompt_target()` was not taken as the
press target while the child was turned toward the book: the press fell through
to the ray, hit the scenery or nothing, and did nothing. The old guard run
prints exactly that: first person, 2.4 m from the book, reticle beside it:
pill `Click  read the celebration book`, block `''`, ray `none`, named target
found, `current_target` not the post, **opened=false**. This is the 578 dead
press (the walk stood about 0.6 m from the book after two presses).

A scratch sweep probe (now deleted; its counts cannot be rechecked) reported
first-person dead presses on `6bb2764`. In third person every pill-Click case
already opened the book. Not fixed and left as it is (per "do not weaken
`named_click_block`"): in third person close to the book aiming at it, the
pill can show `↻  Turn to the celebration book` while the raw ray hits the box
and a press still opens it, because the child-facing-to-base-anchor rule fails
that close; the wording is stricter than the press there, never dead. The 582
audit's own probe (54 cases, `docs/qa/582-audit-581.md` check 3) measured that
mismatch: 19 Turn-pill cases where the press opens, 28 Click-pill cases that
open, 0 dead Click presses, `cam_dot` 0.989–0.999 and `child_dot` 0.455 or
less.

### Fix

`explorer.gd`: the named redirect is now `if named != null and named != target:`
(the named target wins in both views whenever the named rules pass). No radius,
angle, reach or cone was widened; `named_click_block` is unchanged; the 574 A5
whisk rule is kept (`qa_574_a5_seed_aim_redirect` green, 11/0). Third person
behaviour is unchanged for every case the old code handled.

### Guard — `qa_581_book_named_click.gd`, alias `audit581_book`

Windowed 1200x690. Boots a finished Lantern Hollow from an inline save fixture
(zone `hollow`, five stars, the five Hollow gates, the lantern pattern solved;
in the scenario it sets `ended`, stars, gates, solved, calls `wl._refresh()`
and enables captions). 23 checks:
1. the Hollow and its Celebration Book build; page post on click layer 2.
2. Third person, 2.2 m south, reticle on the book: pill `Click  read the
   celebration book`, named target = page post, reticle `clear`, one E press
   opens the celebration book.
3. Third person, reticle just beside the book (centre ray hits the walkable
   ground, not the post) with the named rules passing: block `''`, pill Click,
   named target wins, one press opens.
4. Third person, back turned (after the 0.30 s keep-window): pill
   `↻  Turn to the celebration book  •  then Click: read the celebration book`,
   no named target, a press opens nothing.
5. Third person, a solid slab between camera and book: pill
   `↻  Find a clear view of the celebration book  •  then Click: read the
   celebration book`, no named target, a press opens nothing.
6. First person, reticle just beside the book with the named rules passing:
   block `''`, eye ray misses the post (`none`), pill Click, named target
   resolves, **one press opens** (old: dead press), and `current_target` is
   the post.
7. First person, reticle on the book: one press opens.
8. With a caption playing: caption up, pill still Click, first press opens.
- On `6bb2764`: **1 failure(s) of 23** (`docs/qa/581/logs/old-book.log`):
  `book581 first beside: a Click pill lands in first person too (old: dead
  press)` (old: pill Click, block `''`, ray `none`, named=true,
  target_is_post=false, opened=false). Everything else on the old tree already
  passed: this guard now proves the book's named pill and click in a real run,
  the gap the 580 audit listed.
- After: **23 checks, 0 failure(s)** (`docs/qa/581/logs/new-book.log`).

## 4. Stills (`docs/qa/581/stills/`, all windowed 1200x690 from this tree except the `581-old-*` ones from the `6bb2764` worktree)

| Still | What it shows |
|---|---|
| `581-new-hud-legibility-1200x690.png` | Item 3, new: Meadow bundle prompt `✦  Hold to lift the bundle` in the 42 px outlined pill, the control strip below, the guide hint strip, the adventure card `SUNBEAM MEADOW / Free Mossy Puff… / 0 of 3 sunbeams lit`, and a caption card (`Ooh! Something is sparkling…`) sitting **above** the hint strip, pill and control strip. All three bands are readable and do not overlap. |
| `581-old-hud-legibility-1200x690.png` | Item 3+4, old: the same stand on `6bb2764`. The caption card sits over the prompt band and the prompt pill is covered; the type in the card, strip and pill is visibly smaller. |
| `581-captions-prompt-long-1200x690.png` | Item 4, new: the 217-character Clapping Glade line in a 4-line caption card above the hint strip, with the prompt pill and control strip fully visible below it. |
| `581-old-captions-prompt-long-1200x690.png` | Item 4, old: the same long line on `6bb2764` overflows its 90 px card and the card covers the prompt band. |
| `581-book-named-click-1200x690.png` | Item 5, new: Lantern Hollow, third person facing the Celebration Book (label `Celebration book`, reticle `clear` on it), pill `Click  read the celebration book`, a caption card above the pill. |
| `581-book-first-beside-1200x690.png` | Item 5, new: first person right beside the book, reticle beside the page post (not on it), pill still `Click  read the celebration book`; the guard's press in this state opens the book (old: nothing). |
| `93-hollow-book-near.png`, `98-hollow-book-e.png`, `99-hollow-book-e2.png`, `67-grove-seed-whisk-out.png` | Copies of the 11.97 hand-walk stills from `docs/qa/578/stills/` for side-by-side comparison: the small/faint 11.97 HUD, the caption over the pill band with the prompt hidden (`98`, `67`), the book close up (`93`) and the closing card (`99`). |

No new hand-walk stills exist: 11.97 predates this code and no build was made
(code and docs only).

## 5. Suite

Full suite run through `qa.ps1` from a clean tree at HEAD `4518752`. Logs in
`godot/build/qa/581-suite3/`, console
`godot/build/qa/581-suite3-console.log`. Summary
`godot/build/qa/581-suite3/suite-summary.txt` (values copied as they are):

```
suite run 2026-12-25 01:25:46 UTC
commit=4518752dcbf777e484dc7492f473fee0d5cf56d2
tree=clean
entries=108
pass-lines=4784
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=108 / pass-lines=4784 / fail-lines=0 / exit=0 — SUITE PASSED** (console
log: 108 `ok` lines, 0 `FAIL`; `guard_fixture` is the expected loud crash).

Entries named for this piece, with their real counts from the same run:

| entry | log | checks / failures | state |
|---|---|---|---|
| `audit579_aim` | `audit579_aim.log` | 21 / 0 | green |
| `audit579_pointer` | `audit579_pointer.log` | 12 / 0 | green |
| `third_person` (`qa_third_person`) | `third_person.log` | 53 / 0 | green (headless) |
| `look_cuts_3` (`qa_445_look_cuts_3`) | `look_cuts_3.log` | 28 / 0 | green |
| `audit581_hud` | `audit581_hud.log` | 19 / 0 | green |
| `audit581_captions` | `audit581_captions.log` | 17 / 0 | green |
| `audit581_book` | `audit581_book.log` | 23 / 0 | green |
| `finds` (`qa_238_secrets`, amended in `2429bf5`) | `finds.log` | 83 / 0 | green |
| `qa_534_whisk_clicks` | no log, not in `run_suite.sh` | — | **did not run** |

`qa_534_whisk_clicks` is **not green in this run: it did not run**. The script
`godot/tools/qa/qa_534_whisk_clicks.gd` exists but it is not listed in
`godot/tools/qa/run_suite.sh`, so the suite has no entry or log for it.
Section 6 records that it did not run.

## 6. What could not be proven

- **By hand on a build with `3720e92`.** No build was made and the Desktop
  playable is 11.97 (`a25e393`). The proof rests on the three windowed guards
  and their stills; how the new sizes feel by eye at 1200x690, or with a real
  mouse at the book in real play, was not measured.
- **The close first-person dead-press range as a walk path.** The guard
  presses at 2.4 m in first person from the side; the deleted scratch sweep's
  distances cannot be rechecked. The fix is view-wide, not distance-wide.
- **The third-person close-range wording mismatch** (pill says Turn while the
  raw press opens) is observed, unchanged and not guarded.
- **Touch and pad layouts.** The caption margin, badge lifts and larger fonts
  have touch/pad values in `hud.gd`; no touch or gamepad run was made.
- **Guide card width growth** (larger guide fonts) was checked for overlap at
  the Meadow stand only; `qa_495_first_guide` is green (89/0) and checks the
  card covers ≤ 0.16 of the view, but no other land was re-shot.
- **The old probes that encode "caption hides prompt"** (`qa_232_prompt.gd`,
  `qa_380_flow.gd`, `qa_386_flow.gd`) are not in the suite and were not
  updated or run; they will fail or log wrongly if run as they are. The copy of
  that rule inside `qa_238_secrets.gd` (suite alias `finds`) was updated to the
  new rule (section 2).
- **`qa_445_look_cuts_3`, `audit579_aim`, `audit579_pointer`** ran green
  (section 5); `qa_534_whisk_clicks` did not run (section 5); no other standing
  probe was changed.
- **Sound, touch, gamepad, Ally hardware and uncapped frame time** were not
  tested in this piece.

## 7. State

- Code, guards, `.uid`s and stills: commit `3720e92` on `godot-development`,
  pushed.
- `godot/tools/qa/qa_238_secrets.gd` and its logs
  (`docs/qa/581/logs/new-finds.log`, `suite-run1-finds-old-rule.log`) came in
  `2429bf5`, pushed.
- This record draft `4518752` and the suite numbers in `a92772d`, pushed.
- Scratch removed: `qa_581_probe_tmp.gd`, `qa_581_sweep_tmp.gd` (+ `.uid`),
  `_save581.json`; old-tree worktree `C:\Users\error\freebuff\build\qa\581-old`
  removed (`git worktree prune` left two older foreign worktree entries
  `before-src`, `w09-before` that are not from this piece). Scratch logs under
  `godot/build/qa/581*` are ignored build output.
- `godot/VERSION` stays `godot-alpha.11.75`. No Desktop file touched.

## 8. Handoff (if the 110 minutes ran out)

Items 3, 4 and 5 are implemented, guarded red → green, registered in
`run_suite.sh` (`audit581_hud`, `audit581_captions`, `audit581_book`) and in the
suite. Open for the next piece: a hand walk on a build with `3720e92` to check
the new HUD by eye at 1200x690 (Meadow, Peaks, Hollow, with a caption up), the
book press by mouse in first person beside the book, and the guide card width
in the other lands. Also decide whether the three old "caption hides prompt"
probes get retired or updated, and whether the third-person close-range
wording gets a turn-then-click line that matches the raw press.
