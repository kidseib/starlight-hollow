# Piece 568 — honest prompt pills and the carried low items (O8, O9, O3, O4, O5)

24 December 2026. Branch `godot-development`, start HEAD `c5a1447` (the 567
record, tree clean). Fix + guards commit `29ffc47`; this record and its stills
are the follow-up commit. `godot/VERSION` stays `godot-alpha.11.75`; no export
and no build stamp. The fixes are in the main tree only: the sealed 11.94 EXE
does not contain them, so no fix is proven in a sealed build.

**STATUS: all five items were real gaps and all five are fixed.** Five guards,
one per item, each red on the old code (fix stashed) and green on `29ffc47`.
Nine existing guards still pass (one of them, `qa_523_grove_clarity`, 67/0).
The full suite ran on the committed tree: 98 entries / 4,624 pass-lines / 0
fail-lines / exit 0, SUITE PASSED (section 5).

## 1. The five items

### O8 — the Sun Arch place pill lies when the child's back is turned

- **Was it a real defect?** Yes. Seen by hand in 567 twice (S and U with the
  arch behind the child).
- **Cause.** `island_quest.nearby_prompt()` (`godot/world/adventure/island_quest.gd`,
  letters branch) returned `Click  place the letter %s in the Sun Arch` and set
  `prompt_target = target_zap` from one test only: carrying a letter, Leafwhisk
  stowed, child within 5.0 m of the arch target. The click itself only lands
  when `explorer._named_target_ok()` passes: the child within 60 degrees of the
  arch (`NAMED_CHILD_FACING_COS 0.5`), the camera within 30 degrees
  (`NAMED_PROMPT_COS 0.866`), in range (5.0 m) and in line of sight. With the
  arch behind the child the pill said Click and the click did nothing.
- **Fix (smallest honest one; the aim rules are not touched).**
  `explorer.named_click_lands(target, anchor, range_m)` is a public ask of the
  same `_named_target_ok` test. In the letters branch, with the Leafwhisk
  stowed, `nearby_prompt` asks it: when it passes the pill is the old
  `Click  place the letter %s in the Sun Arch` and the named target is set as
  before; when it fails the pill reads
  `↻  Turn to the Sun Arch  •  then Click: place the letter %s` and the named
  target stays null (so the click stays refused, as it already was). The
  Leafwhisk-out pill (`Q  Stow the Leafwhisk  •  then Click: …`) is unchanged:
  its first step is the stow. The Story Stage branch, the chest, the ranges,
  `_named_target_ok` and `_named_line_of_sight` are unchanged (the 555/557
  guards are green, see section 4).

### O9 — the Grove Star Seed has no prompt pill

- **Was it a real defect?** Yes as a gap: at the glade seed the pill band is
  empty while every other clickable thing names itself. But it was **not a
  lost pill**: 552's record listed a "pill `Click` + star (`Click  plant…`
  -style prompt from the star seed)". The 552 still
  `docs/qa/552/stills/14-star-seed-prompt.png` shows the empty pill band; the
  "Click + star" in it is the **bottom control-hint bar** (`Click  ✦  F  Q  R  C
  Esc`), not a prompt. `grove_story.gd` has never had a prompt in its history
  (checked every commit that touches the file) and no `meadow.gd` prompt ever
  named the glade seed. So nothing was removed; the pill was never there.
- **Cause of the empty band.** The glade seed is `grove_story.star_target`, a
  `ZapTarget` of its own (taken by the reticle and a click). `meadow.gd
  _update_prompt()` has prompt branches for the Meadow plant spot and for the
  Starberry, but none for the Grove seed; once the letters quest is complete
  `island_quest.nearby_prompt()` returns `""` (`complete`), so the band is
  empty at the seed.
- **Fix.** A branch in `meadow._update_prompt()` beside the plant/berry ones:
  in the Grove, glade open and seed not taken
  (`grove_story.is_waiting_for_star()`), within 3.6 m of the seed (same reach as
  the Meadow plant spot), the pill reads `Click  take the Star Seed` with
  `named = grove_story.star_target` (anchor the seed, range 3.6), and with the
  Leafwhisk out `Q  Stow the Leafwhisk  •  then Click: take the Star Seed`
  (a whisk swing does not take the seed). The card ("Find the Star Seed beyond
  the Sun Arch") and its arrow are unchanged.

### O3 — the forced berry line cuts a line already playing and is never replayed

- **Was it a real defect?** Yes (audit 561 O3). The Starberry caption must show
  at once (560 D36), so the berry line takes the channel; the clip it cut was
  simply lost.
- **Cause.** `meadow._say_berry_line()` speaks with `force = true`
  (`_speak(..., true)` → `voice.stream = clip; voice.play()`), which restarts
  the one voice player. Nothing remembered what was on the channel, and
  `_finish_recording()` (the `voice.finished` handler) went straight to the
  parked story line or the line queue; the cut clip never played again.
- **Fix.** `meadow.gd` keeps the caption of the voice clip on the channel
  (`_voice_caption`, set in `_speak`). `_say_berry_line` records the clip that
  is playing when it takes the channel (`berry_cut_line = [clip id, caption]`,
  `berry_cut_clip = the berry clip`). In `_finish_recording`, when the finished
  clip is the berry clip and a cut line is stored, the cut line is replayed
  whole (`_record(again)`) before anything parked or queued. `_cancel_narration`
  (travel, ending) drops the stored line. The berry caption still shows at the
  moment of pickup, exactly as in 560 D36.

### O4 — `mossy_greet_cd` does not tick down while the Meadow is cached elsewhere

- **Was it a real defect?** Yes (audit 561 O4).
- **Cause.** `meadow._mossy_tick()` decremented `mossy_greet_cd` after the
  560 (D36) early return `if island.id != "meadow": return`. The Meadow stays
  in the tree and its `_process` (and `_mossy_tick`) runs in every land, so the
  cooldown froze in the other lands: a greet that was mid-cooldown (11 s) when
  the child left waited out its remaining seconds after the return.
- **Fix.** The decrement now runs first, before the validity checks and the
  island check: the cooldown runs in real time in every land. The 560 guard
  "the hub Puff does not greet in Peaks and Cove" is untouched (`greet_cd`
  still stays 0.0 there because no greet can start; it just keeps counting
  down when a cooldown is already running).

### O5 — travel away and back inside 2.5 s of a bell rebuilds Hollow and resets `bell_hint_hold`

- **Was it a real defect?** It was a real gap in the code (audit 561 O5,
  called theoretical): the hold lived only on the `WishingLights` instance,
  and the Hollow is rebuilt on travel, so a rebuilt Hollow started at 0.
  **Reachability:** a travel in the headless game costs about 2.5 s one way
  (measured here: two direct `_travel` calls took 5.12 s), and the veiled game
  travel is 1.8-4.1 s each, so a real away-and-back round trip is longer than
  the 2.5 s hold. No player can meet the window; the fix makes the hold
  correct regardless of how fast a rebuild happens.
- **Cause.** `wishing_lights.bell_hint_hold` (`BELL_HINT_HOLD := 2.5`) is set
  in `_ring_bell` and decremented in `tick`, all on the instance.
  `island_runtime` rebuilds `WishingLights` and `IslandHour` on every load of
  the Hollow.
- **Fix.** `AdventureSave` has a runtime-only field `bell_hint_hold_until_msec`
  (wall-clock end in `Time.get_ticks_msec()`, never written to disk; the save
  writer only writes its named keys). `_ring_bell` sets it beside
  `bell_hint_hold`; `build()` takes over whatever is left of it
  (`maxf(bell_hint_hold, (until - now) / 1000)`). The rebuilt Hollow therefore
  keeps the rest of the hold, and `hour_hint_hold()` feeds it to
  `IslandHour.hold_hint` as before. The D35 rule (hold while the bell card is
  up, 2.5 s after a bell, then fire once the first quiet time) is unchanged
  (`qa_560_d35_hourglass_hint` 20/0).

## 2. Code changed (`29ffc47`)

- `godot/player/explorer.gd`: `named_click_lands()` (O8).
- `godot/world/adventure/island_quest.gd`: letters branch asks
  `named_click_lands`; turn pill when it fails (O8).
- `godot/world/meadow.gd`: Grove seed branch in `_update_prompt` (O9);
  `berry_cut_line`/`berry_cut_clip`/`_voice_caption`, `_say_berry_line`,
  `_finish_recording`, `_cancel_narration`, `_speak` (O3); `_mossy_tick`
  decrement moved above the early returns (O4).
- `godot/world/adventure/adventure_save.gd`: `bell_hint_hold_until_msec` (O5).
- `godot/world/adventure/wishing_lights.gd`: `build()` restores the hold,
  `_ring_bell` sets the wall-clock end (O5).

5 files, +74 / -1 lines (before this record). No save format change, no
wording change to any other prompt, no range or aim change, no perf ceiling
touched.

Guards (standalone, new `+ .uid`, not added to `run_suite.sh`, as with the
553/555/556/557/560 guards). **Mode, corrected in 571 (L2):** these five were
run through `qa.ps1 -Scenario`, which starts a **windowed** game (no
`--headless`); the 568 record called them "headless" and that was wrong. 569's
audit showed the same: windowed runs, and `qa_568_o3_berry_line` failed
headless 9/2 on its wait loop. 571 changed that wait loop to read the
narration log, so `qa_568_o3_berry_line` now passes windowed 9/0 and headless
9/0 with the same assertions. `qa_568_o8`, `o9`, `o4`, `o5` were run windowed
in 568 and in 570's sealed probes (570's probe table is right; it was taken
from `--headless` probes only for the guards it lists as headless): `godot/tools/qa/qa_568_o8_arch_pill.gd`,
`qa_568_o9_seed_pill.gd`, `qa_568_o3_berry_line.gd`, `qa_568_o4_greet_cd.gd`,
`qa_568_o5_bell_hold.gd`. Fixtures: the 523 Grove save as it is (O8), the same
save with the letters quest complete (O9), the 560 D36 save (O3; O4 with zone
meadow and `star-lantern-lit`), the 560 D35 Hollow save (O5).

## 3. Guards — red then green

Red: the game fix stashed onto `c5a1447` code (`git stash push -- godot/world
godot/player`), same guards, same `qa.ps1 -Scenario` runs (`build/qa/568/red-*`).
Green: the fixed tree (`build/qa/568/green-*`). Logs copied to
`docs/qa/568/logs/{red,green}-<item>.log`. **Both sides were windowed runs**
(`qa.ps1 -Scenario` has no `--headless`; 571 L2): the "runtime" column below is
wall-clock of that windowed run.

| guard | `c5a1447` (red) | `29ffc47` (green) | runtime |
|---|---|---|---|
| `qa_568_o8_arch_pill` | **12 / 2 failures**, exit 1 | **12 / 0**, exit 0 | 15 s |
| `qa_568_o9_seed_pill` | **9 / 3 failures**, exit 1 | **9 / 0**, exit 0 | 12 s |
| `qa_568_o3_berry_line` | **9 / 2 failures**, exit 1 | **9 / 0**, exit 0 | 13-14 s |
| `qa_568_o4_greet_cd` | **9 / 2 failures**, exit 1 | **9 / 0**, exit 0 | 24 s / 23 s |
| `qa_568_o5_bell_hold` | **13 / 2 failures**, exit 1 | **13 / 0**, exit 0 | 18 s / 17 s |

Red failures and what changed:

- **O8 (2):** at 4.6 m south of the Sun Arch with S carried and the arch behind
  the child, old pill `Click  place the letter S in the Sun Arch` (new:
  `↻  Turn to the Sun Arch  •  then Click: place the letter S`), named target
  null. Green also shows: facing the arch the pill is the old Click pill and
  the named target resolves; back turned a press places nothing; turned back,
  one press places S (`placed=true`, pill `✦  Bring a lost letter to the Sun
  Arch`).
- **O9 (3):** at 2.4 m from the glade seed facing it, old pill `''`, named
  target not set (new: `Click  take the Star Seed`, named target is the seed's
  own target); with the Leafwhisk out old pill `''` (new:
  `Q  Stow the Leafwhisk  •  then Click: take the Star Seed`). Green also
  shows: one press takes the seed (`star-shard`), the pill goes (`''`).
- **O3 (2):** with `story-peaks-arrive` playing, at the Peaks Starberry pickup
  the caption is the berry line in both runs (D36 stays); then after the berry
  clip: old `vid=call-site-05b38371` (`You found this island's Starberry. Walk
  back…`, the next queued line), new `vid=story-peaks-arrive` with caption
  `Pattern Peaks remembers every step. Watch, then copy the pattern.` again
  (the cut clip replayed from its start).
- **O4 (2):** after greeting at home, 6 s in Words and back: old
  `greet_cd=10.30` (frozen), new `greet_cd=4.46`; standing at the Puff: old
  no greet (`greet_cd=5.30` at the end of the wait, caption a Honey line), new
  greet fires (`greet_cd=11.00`, caption `This is a Mossy Puff. A Mossy Puff
  eats sunbeams for breakfast. Munch munch!`).
- **O5 (2):** three bells rung (hold 2.18 s left), then the Hollow rebuilt
  within the hold (a new `WishingLights.build(progress, _ground_at)` on the
  same save, the call `island_runtime` makes): old `hold=0.00`,
  `hour_hint_hold=0.00`; new `hold=2.18`, `hour_hint_hold=2.18` (elapsed
  0.01 s). Green also shows: standing at the hourglass within the hold the
  hint does not fire yet (`hint_hold=1.73`, `hinted=false`), then the hint
  fires once the hold runs out and the caption
  `A little hourglass! Zap it and the whole island tries a different time of
  day.` comes up. A real travel round trip is 5.12 s in headless (two direct
  `_travel` calls), longer than the hold, so the guard rebuilds the instance
  directly instead of travelling; the first version of the guard that
  travelled gave `hold=0.46` from the 0.5 s bell-card floor only, which did
  not test the restore, so it was changed.

## 4. Existing guards re-run on `29ffc47` (windowed, `-Scenario`; corrected by 571 L2 — `qa.ps1 -Scenario` starts a windowed game. Corrected by 574 A4: the 570 probes did not re-run all of these headless — 570's probe table (§8) lists `qa_556_d32_back_turn`, `qa_555_d30_named_front`, `qa_555_d31_named_clear`, `qa_560_d34_cove_pill`, `qa_560_d35_hourglass_hint`, `qa_560_d36_berry_caption` and `qa_553_d29_star_seed` headless, `qa_540_prompt_order` windowed, and does not include `qa_523_grove_clarity` at all)

| guard | result |
|---|---|
| `qa_523_grove_clarity` (Grove cards, cues, S/U/N prompts and places) | 67 / 0 |
| `qa_556_d32_back_turn` (60-degree child facing, back-to scans, seed and Falls berry) | 41 / 0 |
| `qa_555_d30_named_front` (named front cone, ranges) | 28 / 0 |
| `qa_555_d31_named_clear` (named target clearing) | 17 / 0 |
| `qa_560_d34_cove_pill` | 16 / 0 |
| `qa_560_d35_hourglass_hint` | 20 / 0 |
| `qa_560_d36_berry_caption` | 18 / 0 |
| `qa_540_prompt_order` | 24 / 0 |
| `qa_553_d29_star_seed` | 19 / 0 |

`qa_556_d32_back_turn` still expects the Meadow plant pill to show with the
back turned (`pill.contains("plant the Star Seed")`); that pill was not
changed (O8 is the Sun Arch letters pill only). Logs in `docs/qa/568/logs/reg-*`.

## 5. Suite on the committed tree (`29ffc47`)

`powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/568-suite` on the committed tree
`29ffc47`, quiet machine, desktop idle (no game window, no other job during
the run). Summary `docs/qa/568/logs/suite-summary.txt`:

```
suite run 2026-12-24 06:29:51 UTC
commit=29ffc4709ab2ff93d24d749992b002aad46b0688
tree=dirty
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=98 / pass-lines=4,624 / fail-lines=0 / exit=0 — SUITE PASSED.** Same
counts as 560, 562 (clone gate) and 566; entry count unchanged (the five new
guards are standalone, not in `run_suite.sh`). `tree=dirty` in the summary is
only the untracked `docs/qa/568-prompts.md` and `docs/qa/568/` (this record)
written while the run was going; `git status --short` held no tracked change
before, during or after, and HEAD stayed `29ffc47`.

The two racy scripts of 566 both passed in this run:

- `finds` (`qa_238_secrets`, windowed entry): **83 checks, 0 failures, 101 s**
  (`build/qa/568-suite/finds.log`).
- `third_person` (`qa_third_person`, headless entry): **53 checks, 0 failures,
  28 s**, `ASSIST band third=0.92 first=0.96`, ledge camera 0 hits.

No script failed (`grep "^FAIL"` on the suite log: none; 98 `ok` lines).

## 6. Hand proof

**None of the five fixes was proven on screen by hand in this piece.** They
are proven by the automated guards above only (windowed runs; corrected by 571
L2 — this record first said "headless"). The fix exists only in the main
tree, so the sealed 11.94 EXE (the 566/567 scratch copy) cannot show any of
them, and no windowed walk reached a fix before the clock ran out.

What was tried: a windowed run of the repo tree at `29ffc47`
(`.toolchain/Godot_v4.7.2-stable_win64.exe --path godot --windowed
--rendering-driver d3d12 --resolution 1200x690 --position 0,0 -- --data-root=…`,
real mouse and keys through `mouselook.ps1`), data root
`C:/Users/error/freebuff/build/qa/568-hand/` with the same Grove fixture the O9
guard uses (letters quest complete, glade open, seed waiting).

| still | shows |
|---|---|
| `01-hand-grove-arrive.png` | repo tree at `29ffc47`: Grove arrival, card `Find the Star Seed beyond the Sun Arch / Letters 3/3` |
| `02-hand-grove-past-arch.png` | walked north (`W`) through the open Sun Arch, the glade ahead |
| `03-hand-seed-approach.png` | walked further north; the seed pedestal ahead on the left of the path, caption `The storybook is keeping something warm. Look for the little gold curl.` over the band |
| `04-hand-after-more-walking.png` | after more `W`; the child is among the S/U/N markers near the arch, caption `Don't tell the tree. The tree worries.` over the band; the seed pill was not photographed |

What went wrong in the try: the dev console `report` was used once and its
`esc` left the pause card up; clicking it opened the Grown-ups gate, which
could not be clicked closed; the run was restarted without the console, and
without a position readout the walk overshot the seed pedestal and the pill
band was under captions whenever a still was taken. **O9 stays an
automated-guard proof only** (windowed guard run; hand proof on the sealed
11.95 build came later in 570). O3 (a clip playing at the moment of berry pickup), O4 (a 6 s
trip away and back) and O5 (a rebuild inside 2.5 s of a bell) were not tried
by hand at all; O8 (free S at the vines, carry it to the arch, turn the back)
was not reached. A windowed hand proof on the repo tree is the open follow-up
for all five.

## 7. What could not be proven

- **No sealed build**: the fixes are in the main tree only. None was tried in
  the sealed 11.94 EXE (it does not contain them).
- **Stills are the repo-tree dev build** (`--path godot`, windowed D3D12
  1200x690, dev profile), not the sealed EXE.
- **O5 by real travel**: a real away-and-back round trip is about 5 s
  headless (and longer veiled), longer than the 2.5 s hold, so the guard
  proves the restore with the same `build()` call a rebuilt Hollow makes.
- **O3 in the sealed game by hand**: the case needs a clip playing at the
  moment the Starberry is taken; no hand attempt was made.
- **Story Stage pill**: the same "Click with the back turned" shape exists in
  the `story` branch of `nearby_prompt` (the Words stage); it was not changed
  (O8 named the Sun Arch). Not tested by hand or guard.
- **Sound** (captions and narration-log events read, not heard), gamepad,
  touch, other resolutions and other languages were not tested.
- Suite races (`finds`, `third_person`) are not edited by this piece.

## 8. Stills (`docs/qa/568/stills/`)
Four repo-tree stills (`01`-`04` above, windowed 1222x746, repo tree at
`29ffc47`), copies of the hand-proof attempt. No guard stills; the guard logs
are in `docs/qa/568/logs/`.

A windowed hand proof on the repo tree (O8 back-turn, O9 seed pill, O3 berry
line over a playing clip, O4 greet after a trip, O5 rebuild inside the hold)
was not completed and is the next step if the owner wants it.
