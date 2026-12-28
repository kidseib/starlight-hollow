# 645 - the closing card on screen (fix for the 11.113 off-screen card)

Piece 645, 28 December 2026. Branch `godot-development`, start HEAD `85addcd`. Files changed: `godot/ui/hud.gd`, `godot/tools/qa/qa_644_ending_stills.gd`, this record, evidence in `docs/qa/645/`. No version bump, no export, no gate run.

## Cause
`hud.show_ending_card()` (643 code) built a `PanelContainer` whose VBox holds two autowrapped `Label`s, then `_open_modal()` called `panel.reset_size()` before the wrapped labels had any width. With width ~0 the wrapped labels measured one character per line, so the panel's minimum height came out 2471 px. The panel was centred on that height (top at y -904.5 in a 1200x690 window), it stretched the VBox to 2445 px, the labels then wrapped to their real heights (43 / 31 / 24 px) but stayed at the top of the tall VBox, and nothing called `reset_size()` again. Result: the card showed an empty dark column 460 px wide and the words sat above the top edge. The card's label text was correct in the nodes, which is why `qa_643_ending` (`_card_labels`, node text only) passed.

## Change (`godot/ui/hud.gd`)
- `show_ending_card()`: the stack width is stored once (`card_width = clampf(size.x - 78.0, 220.0, 416.0)`) and each wrapped label gets `custom_minimum_size.x = card_width` before it is added, so the panel's first `reset_size()` measures the text at the width it is drawn at.
- New `_refit_ending_card()` called deferred from `show_ending_card()`: after one `process_frame` (labels laid out), if the card is open it calls `ending_card.reset_size()` and `_center_modal(ending_card)` again, so the panel is the size of its own content and centred in the viewport.
- Unchanged: the card's words, hold time (`seconds` / `ending_card_left`), colours, font sizes, button, and the ending's timing. No other modal or HUD path changed.
- One fix attempt was needed; it worked at both resolutions on the first measured run. (The first probe run failed to parse because `qa_base.gd` extends `SceneTree`, so the viewport rect is `root.get_visible_rect()`; that was a probe fault, not a second fix attempt.)

## On-screen rect check (`godot/tools/qa/qa_644_ending_stills.gd`)
At 2.2 s after the card opens the probe reads `root.get_visible_rect()` and, for the card panel, each of the 3 labels and the button, fails the probe unless the control is visible and its whole `get_global_rect()` lies inside the viewport rect (`pos.x >= vp.x`, `pos.y >= vp.y`, `end.x <= vp.end.x`, `end.y <= vp.end.y`). It also checks the card holds 3 labels and 1 button, and prints every rect as `END645_CARD ...`. The probe now has 12 checks (5 rect checks, the count, the all-inside summary, the 4 stills, the save/once checks).

## Rects before (11.113 EXE `a55faef7...`, old card code, new probe, 1200x690)
`docs/qa/645/exe-11.113-1200/qa_644_ending_stills.log`: 12 checks, **6 failures**; viewport `P(0, 0) S(1152, 662)`.

| control | rect | inside |
|---|---|---|
| card panel | P(346.0, -904.5) S(460.0, 2471.0) | false |
| label "Starlight Hollow" | P(368.0, -891.5) S(416.0, 43.0) | false |
| label "Every lantern is lit..." | P(368.0, -837.5) S(416.0, 31.0) | false |
| label "You brought the light home..." | P(368.0, -795.5) S(416.0, 24.0) | false |
| button "Back to the title" | P(368.0, -760.5) S(416.0, 37.0) | false |

Before at 1280x720 (editor build, 11.113 card code, stills probe run of piece 644): viewport `S(1152, 648)`; panel P(346.0, -911.5) S(460.0, 2471.0); labels P(368.0, -898.5) S(416, 43), P(368.0, -844.5) S(416, 31), P(368.0, -802.5) S(416, 24); button P(368.0, -767.5) S(416, 37).

## Rects after (editor build with the fix)
1200x690, `docs/qa/645/stills-1200/qa_644_ending_stills.log`: 12 checks, 0 failures; viewport `P(0, 0) S(1152, 662)`.

| control | rect | inside |
|---|---|---|
| card panel | P(346.0, 234.0) S(460.0, 194.0) | true |
| label "Starlight Hollow" | P(368.0, 247.0) S(416.0, 43.0) | true |
| label "Every lantern is lit..." | P(368.0, 301.0) S(416.0, 31.0) | true |
| label "You brought the light home..." | P(368.0, 343.0) S(416.0, 24.0) | true |
| button "Back to the title" | P(368.0, 378.0) S(416.0, 37.0) | true |

1280x720, `docs/qa/645/stills-1280/qa_644_ending_stills.log`: 12 checks, 0 failures; viewport `P(0, 0) S(1152, 648)`.

| control | rect | inside |
|---|---|---|
| card panel | P(346.0, 227.0) S(460.0, 194.0) | true |
| label "Starlight Hollow" | P(368.0, 240.0) S(416.0, 43.0) | true |
| label "Every lantern is lit..." | P(368.0, 294.0) S(416.0, 31.0) | true |
| label "You brought the light home..." | P(368.0, 336.0) S(416.0, 24.0) | true |
| button "Back to the title" | P(368.0, 371.0) S(416.0, 37.0) | true |

Panel: 460 x 2471 -> 460 x 194 at both resolutions (top -904.5 -> 234.0 at 1200x690, -911.5 -> 227.0 at 1280x720). All four text controls moved from y -891..-723 (above the screen) to y 240..415 (on screen).

## Stills
- After, editor build at 1200x690: `docs/qa/645/stills-1200/644-ending-card.png` (words and button on screen in the centred card, gold rim, over the ending-night Meadow). Same folder: `644-ending-star.png`, `644-ending-moss.png`, `644-ending-title.png`.
- After, editor build at 1280x720: `docs/qa/645/stills-1280/644-ending-card.png` (checked by eye: title line, both sentences and the "Back to the title" button all visible), plus the other three stills.
- Before, 11.113 EXE at 1200x690: `docs/qa/645/exe-11.113-1200/644-ending-card.png` (empty dark column, no words).
- The after stills are from the editor build, not from an EXE: the 11.113 EXE carries the old card code and a new EXE was not cut in this piece. The 11.113 EXE was run only to prove the new rect check fails on the old code (6 failures).

## Open finding recorded by decision: `qa_opening_loop` at 1200x690
- At 1200x690 on the 11.113 EXE (`docs/qa/644/logs/probes/qa_opening_loop-windowed.log`, 37 checks / 5 failures): `DESTINATION_SPAWN: visible=true screen=(336,76) rect=true frustum=true behind=false occluded=false`; `DESTINATION_ONE-THIRD_GROVE: visible=false screen=(333,663) rect=false frustum=false behind=false occluded=false`; `DESTINATION_TWO-THIRDS_WORDS: visible=false screen=(333,665) rect=false frustum=false behind=false occluded=false`.
- At 1280x720 (11.112 seal, `docs/qa/641b/probes-d/qa_opening_loop-windowed.log`): `ONE-THIRD_GROVE: visible=true screen=(359,645) rect=true`; `TWO-THIRDS_WORDS: visible=true screen=(358,647) rect=true`.
- Ruling: run `qa_opening_loop` at 1280x720, the resolution it was written for; do NOT change its destination rect for 1200x690. The probe's destination checks were not touched in this piece. The 37/5 also includes the already-known payoff frame check (`PAYOFF_FRAME max=38.15 over_budget=19`) and two caption checks; see `docs/qa/644-build-11.113.md`.

## Not proven
- No still or rect check yet from an EXE with the fix: needs a new build (11.114) with this `hud.gd` change, gated and exported.
- The 1280x720 before rects come from the 11.113 card code in the editor build (piece 644 probe run), not from an EXE.
- No human play; the card was checked by rects and by two stills viewed by the agent.
