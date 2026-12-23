# Piece 560 — D34, D35, D36: shell pill beats the chest pill, the hourglass hint waits on the bell card, the Starberry line wins the caption

Branch `godot-development`, start HEAD `99cdeea` (pulled, clean). Fix + guards commit `7dbcead`,
record + stills commit (this file). No export, no build stamp; `godot/VERSION` stays
`godot-alpha.11.75`. No art, wording, range or timing change beyond the three fixes.

## 1. The three causes and the three fixes (one line each)

**D34 (Cove) — cause:** in `island_quest.nearby_prompt()` the treasure branch with empty hands
returned the chest's 5.0 m `✦ Bring a lost piece to the Tidewreck Chest` pill before the item loop
was ever asked, and shell 3 at (-4, 21) is 5.0 m from the chest, so the chest pill hid the shell's
4.6 m `✦ Uncover the shell` pill for almost the whole approach.
**Fix:** in that treasure branch, with empty hands, a visible un-placed shell inside the item reach
(4.6 m) now wins: `_nearby_item(at)` finds the first visible item under 4.6 m and `_item_prompt(id)`
returns the same item words the loop always used (that loop is now `_nearby_item` + `_item_prompt`,
same words, same 4.6 m). With no shell in reach (placed, carried or far) the 5.0 m chest pill comes
back. Ranges unchanged (item 4.6 m, quest 5.0 m).

**D35 (Lantern Hollow) — cause:** `island_hour.tick()` fired its one-shot proximity hint whenever
the child was inside 5.4 m of the stand, with no idea that the Hollow bell-stone card
(`Make the bells sing  n / 3`) was up, so the hourglass caption landed on top of the first bell's
card.
**Fix:** `island_hour` has a `hint_hold` second counter (`hold_hint(seconds)`, longest call wins),
decremented in `tick`, and `tick` returns before the hint while it is positive. `wishing_lights`
holds `BELL_HINT_HOLD := 2.5` (`bell_hint_hold`), reloaded on every new bell in `_ring_bell`, and
`hour_hint_hold()` returns: `0` when the save is not ended, `wishing_lights_complete()` or the
welcome lantern is unlit; `max(bell_hint_hold, 0.5)` while the bell-stone card is up (welcome lit,
fewer than 3 bells); `bell_hint_hold` after the third bell. `island_runtime.tick` calls
`hour.hold_hint(wishing_lights.hour_hint_hold())` before `hour.tick`. The one-shot latch,
5.4 m radius and hint text are untouched; the hint fires the first quiet time the child is near the
hourglass.

**D36 (Peaks and Cove) — cause:** the Meadow stays cached while another island is live and the other
lands share the hub xz around the Puff's home (4.6, 9.4); `meadow._mossy_tick()` kept greeting there
and spoke the Mossy Puff fact (`This is a Mossy Puff…`), which held the caption; the berry pickup
line was recorded as a story line (`_record`) and parked behind that clip, so the fact caption was
still up at the moment of pickup.
**Fix:** `_mossy_tick` returns unless `island.id == "meadow"` (no hub greet in Peaks or Cove), and
`_collect_berry` uses `_say_berry_line(line)`, which parses the line with `SpeechPolicy.forced`,
logs it `queued`, notes it on the island and speaks it with `force = true` so the berry line takes
the channel and the caption at pickup.

## 2. Code changed (`7dbcead`)

- `godot/world/adventure/island_quest.gd`: treasure branch in `nearby_prompt()` (D34);
  `_nearby_item(at)` (visible item under 4.6 m); `_item_prompt(id)` (the former item-loop body,
  unchanged words and ranges).
- `godot/world/island_hour.gd`: `hint_hold`, `hold_hint(seconds)`, hold check in `tick` (D35).
- `godot/world/adventure/wishing_lights.gd`: `BELL_HINT_HOLD := 2.5`, `bell_hint_hold`,
  set in `_ring_bell`, decremented in `tick`, `hour_hint_hold()` (D35).
- `godot/world/adventure/island_runtime.gd`: `hour.hold_hint(wishing_lights.hour_hint_hold())`
  before `hour.tick` (D35).
- `godot/world/meadow.gd`: `_mossy_tick` meadow guard, `_say_berry_line(line)`, `_collect_berry`
  calls it (D36).

Guards (headless, new `+ .uid`, not added to `run_suite.sh` — same as the 553/555/556/557 guards,
which are standalone):
`godot/tools/qa/qa_560_d34_cove_pill.gd`, `godot/tools/qa/qa_560_d35_hourglass_hint.gd`,
`godot/tools/qa/qa_560_d36_berry_caption.gd`.

## 3. Guards — red then green

Red: fix stashed onto `99cdeea` code (`git stash push -- godot/world`), same guards, same fixtures,
same `qa.ps1 -Scenario` runs. Logs in `godot/build/qa/560/` (`d34-old`, `d35-old3`, `d36-old` for
red; `d34-newfinal`, `d35-newfinal`, `d36-newfinal` for green).

| guard | `99cdeea` (red) | `7dbcead` (green) | log (`godot/build/qa/560/...`) |
|---|---|---|---|
| `qa_560_d34_cove_pill` (Cove, third person fixture, at-shell / at-chest prompts) | **16 checks / 4 failures**, exit 1 | **16 / 0**, exit 0 | `d34-old`, `d34-newfinal` |
| `qa_560_d35_hourglass_hint` (Hollow, hourglass stand + bell stones) | **20 / 5 failures**, exit 1 | **20 / 0**, exit 0 | `d35-old3`, `d35-newfinal` |
| `qa_560_d36_berry_caption` (Peaks and Cove Starberry beside the hub Puff xz) | **18 / 6 failures**, exit 1 | **18 / 0**, exit 0 | `d36-old`, `d36-newfinal` |

Red failures and what changed:

- **D34 (4):** at (-0.99, 19.55), 3.3 m from shell three and 1.8 m from the chest, old pill
  `✦  Bring a lost piece to the Tidewreck Chest` (new: `✦  Uncover the shell`); at (-2.00, 20.20),
  2.2 m from the shell and 3.0 m from the chest, old chest pill (new: `✦  Uncover the shell`); with
  the Leafwhisk stowed at the chest old pill chest (new: `Q  Leafwhisk  •  swirl the buried shell
  free`, and no chest pill). Green also shows: from the far side of the shell (-5.40, 22.00) the
  shell pill shows (it was already right on old code); with no shell in reach (-1.00, 16.00) the
  chest pill still shows (same on old code); after the shell is placed at the chest, the chest pill
  is back at the first spot and the shell pill is gone.
- **D35 (5):** old code fired its one-shot hint at the hourglass with the bell card up
  (`Make the bells sing   0 / 3`, `hinted=true`), again after 2.6 s, right after the amber bell rang
  (card `1 / 3`, hint caption `A little hourglass! …`), right after the third bell (card `Send your
  wish to the moon`), and at the quiet time the caption was the bell card's line, not the hourglass
  line. Green: `hinted=false` and no hourglass caption with the 0/3 card, at 2.6 s, at 1/3 right
  after the amber bell, and right after the third bell; then at the quiet time `hinted=true` with
  caption `A little hourglass! Zap it and the whole island tries a different time of day.`; and with
  the welcome lantern unlit (no bell card) the hint still fires.
- **D36 (6):** old code: `peaks greet_cd=9.5`, `cove greet_cd=6.8` (hub Puff greeted in Peaks and
  Cove), and at pickup in both lands the caption was `This is a Mossy Puff. A Mossy Puff eats
  sunbeams for breakfast. Munch munch!` (voice playing) instead of the berry line. Green:
  `greet_cd=0.0` in both lands, the Puff fact is still up before the pickup (the guard triggers it),
  and at pickup the caption is `The peaks are steady again! One Starberry is yours.` (Peaks) and
  `The cove is counting again! One Starberry is yours.` (Cove), with the star and story recorded.

## 4. Suite on the clean committed tree

Full suite on the committed tree `7dbcead` (`godot/tools/qa/windows/qa.ps1 -Out build/qa/560-suite2`; summary
`godot/build/qa/560-suite2/suite-summary.txt`, copied to `docs/qa/560/logs/suite-summary.txt`), run stamped
`2026-12-23 21:12:09 UTC`:

```
commit=7dbceadc53f63574e0adcc88f0e93dd87b8513fa
tree=dirty
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=98 / pass-lines=4624 / fail-lines=0 / exit=0 — SUITE PASSED.** Entry count unchanged
(98 before and after; the three new guards are standalone and are not in `run_suite.sh`). `tree=dirty` in
that summary is only the untracked `docs/qa/560/` record folder (stills and logs were copied into the repo
while the run was going). No tracked file changed during the run: `git status --porcelain` showed only
`?? docs/qa/560/` at the end, HEAD stayed `7dbcead`, and the tracked tree was clean before and after.

An earlier run (`build/qa/560-suite`) is not the recorded one: the hand-launch script killed processes by
image name and killed 6 suite scenarios (`movement_feel`, `collision`, `bridge_cross`, `rim_wall`,
`crown_density`, `village_stalls`, all exit=-1), and it ended `SUITE FAILED: 6 script(s)`, exit 1, with
`pass-lines=4522`. No game file changed between that run and `build/qa/560-suite2` (same commit `7dbcead`).

## 5. Hand proof on the repo tree (`7dbcead`)

Launched from the repo tree at `7dbcead` (`7dbcead` = the fix + guards commit; the tree stayed
clean and no tracked file was touched during the suite run):
`.toolchain/Godot_v4.7.2-stable_win64.exe --path godot --windowed --rendering-driver d3d12
--resolution 1200x690 --position 0,0 -- --data-root=C:/Users/error/freebuff/build/qa/560/hand`.
This is the repo-tree dev build, **not** the sealed 11.93 Desktop EXE. The fixture save went to
`<data-root>/data/saves/normal/starlight-hollow-adventure-0.json` (the `--data-root` run uses the
normal profile; `developer.enabled` in the data root enables the dev profile). Real mouse and
keyboard via `godot/tools/qa/windows/mouselook.ps1` and `build/qa/560/work/act.ps1`, default third
person. Window captures 1222 × 746 in `docs/qa/560/stills/`.

**D34 — Cove fixture (quest open, no shells placed, no Cove star):**

| step | screen | what happened |
|---|---|---|
| title → Play (one click); card `The Moonlit Tide • Pebblecount Cove / Find the tidewreck shells  0 / 3` | | walked by hand (`W`, small left turn) from the Cove arrival point (0, 32) toward the lighthouse and the chest |
| at the chest: 1.8 m from it, 3.3 m from shell 3 at (-4, 21) | pill `Q  Leafwhisk  •  swirl the buried shell free` — the **shell** pill, not the chest pill — still `01-d34-cove-at-chest-whisk-stowed-shell-pill.png` | on old code this spot shows `✦  Bring a lost piece to the Tidewreck Chest` (guard red run, same spot) |
| pressed `Q` (Leafwhisk out) | caption `The Leafwhisk! Hold zap near leaves and they will swirl right up.`, pill `✦  Uncover the shell` with the chest 1.8 m away — still `02-d34-cove-at-chest-whisk-out-uncover-shell-pill.png` | |

**Not proved by hand for D34:** the place step. Taking shell 3 needed the reticle on the buried
shell's zap box; the free-mouse turns in the capture window were too coarse and no click landed on
it before the time ran out, so the shell was not placed at the chest by hand. The "after place →
chest pill is back" half is proven by the guard `qa_560_d34_cove_pill` on `7dbcead` (shell placed at
the chest → pill `✦  Bring a lost piece to the Tidewreck Chest` at (-0.99, 19.55), no shell pill).

**D35 — Hollow fixture (ended save, welcome lantern lit, no bell gates, `hollow-lantern-pattern`
solved):**

| step | screen | what happened |
|---|---|---|
| title → Play; card `The Wishing Lights • Lantern Hollow / Make the bells sing  0 / 3` | | walked by hand (`W` with a small right turn) onto the amber bell stone at (3.7, 18.2) |
| the amber bell rang: card `Make the bells sing  1 / 3` | captions empty — **no hourglass caption** — still `03-d35-hollow-bell-1of3-no-hourglass-hint.png` | no hourglass hint at the amber stone (4.8 m from the hourglass stand, inside its 5.4 m radius), where old code fires `A little hourglass! …` right after the first bell (guard red run: card `1 / 3`, `hinted=true`) |
| backed away (`S`) toward the stand, waited 2.6 s | still no hourglass caption, card still `1 / 3` — still `04-d35-hollow-bell-1of3-plus-2s-no-hourglass-hint.png` | |

**Not proved by hand for D35:** ringing the violet and jade bells and then getting the hint at the
quiet time. The full-suite run was sharing the desktop (its windowed entries pop up a window);
one took the foreground and the game paused, so the rest of the walk was dropped. The quiet-time
firing is proven by the guard `qa_560_d35_hourglass_hint` on `7dbcead`: after the third bell plus
the hold `hinted=true` with caption `A little hourglass! Zap it and the whole island tries a
different time of day.`, and with the welcome lantern unlit the hint still fires.

**D36 — Peaks fixture then Cove fixture** (zone `peaks` / `cove`, stars falls + words + grove,
quests `peaks-step-pattern` + `cove-treasure-dive`, gates incl. `cove-beacon-lit`, quest_items
peaks pads + cove shells 1-3, story without `story-peaks-complete` / `story-cove-complete`):

| step | screen | what happened |
|---|---|---|
| **Peaks:** title → Play; card `The Pattern Keeper • Pattern Peaks / Find the Starberry` | | walked by hand (small right turn, `W`) from (0, 32) past the hourglass tower to the pink Starberry; a Mossy Puff sits on the hill to the right and another by the arch; pill `Click  take the Starberry` — still `05-d36-peaks-berry-beside-puff-pill.png` |
| walked the last step in (`W`): the Starberry was taken | caption at pickup **`The peaks are steady again! One Starberry is yours.`**, card `Return through the meadow arch` — still `06-d36-peaks-berry-picked-caption.png`; 0.6 s later the next story line `You found this island's Starberry. Walk back through the glowing arch to the meadow, or stay and explore.` — still `07-d36-peaks-berry-story-line-next.png` | old code: `This is a Mossy Puff. A Mossy Puff eats sunbeams for breakfast. Munch munch!` held the caption at pickup (guard red run) |
| **Cove:** title → Play; walked by hand (`W` with a right turn) from (0, 32) to the Cove Starberry with a Mossy Puff right there | caption at pickup **`The cove is counting again! One Starberry is yours.`**, card `Return through the meadow arch` — still `08-d36-cove-berry-picked-caption.png` | old code: the same Puff fact held the caption (guard red run) |

D36 was proved by hand in both lands, at pickup, with a Mossy Puff in view.
