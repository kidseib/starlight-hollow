# Piece 569 — independent pre-build audit (GO/NO-GO) of `29ffc47` before build `godot-alpha.11.95`

24 December 2026. Branch `godot-development`. Audit HEAD `24f791f` (docs
record on top of code commit `29ffc47`); parent code `c5a1447`. Read-only
audit: no game code, test or doc was changed except this record.
`godot/VERSION` stays `godot-alpha.11.75`; no export, no stamp.

Work was done in two scratch worktrees, `.worktrees/569-green` (detached
`24f791f`) and `.worktrees/569-red` (detached `c5a1447`, with the five 568
guards copied in uncommitted). Both were removed after the audit. Main tree
was not edited.

**VERDICT: GO for build `godot-alpha.11.95`.** All five claims are proven by
the code, the diff and my own re-runs (red on `c5a1447`, green on `24f791f`).
No blocking or medium defect found. Low observations L1-L6 below; none blocks
the build. D33 from 556 stays open as before and is not re-numbered.

## 1. Claims, judged one by one

| # | Claim | Verdict |
|---|---|---|
| O8 | Sun Arch place pill only says Click when the named click lands; aim rules and ranges unchanged | **PROVEN** |
| O9 | Grove Star Seed prompt pill added (stow variant with Leafwhisk out); card/arrow stay; seed never had a pill | **PROVEN** |
| O3 | Starberry line still takes the caption at once; the cut clip is stored and replayed after | **PROVEN** (see L2/L3) |
| O4 | `mossy_greet_cd` ticks down in every land | **PROVEN** |
| O5 | runtime-only `bell_hint_hold_until_msec` restores the hold on a rebuilt Hollow; never in a save file; format/revision unchanged | **PROVEN** |

### O8 — proven

- Code: `godot/player/explorer.gd:1628` `named_click_lands()` is one line,
  `return _named_target_ok(target, anchor, range_m)`; `_named_target_ok`
  (`explorer.gd:1669`) and `_named_line_of_sight` are not edited, constants
  `NAMED_PROMPT_COS 0.8660254` and `NAMED_CHILD_FACING_COS 0.5`
  (`explorer.gd:118-119`) are unchanged. `godot/world/adventure/island_quest.gd:191-197`:
  in the letters branch with the Leafwhisk stowed, the old Click pill and
  `prompt_target = target_zap` are returned only when
  `named_click_lands(target_zap, target_node.global_position, 5.0)` passes;
  otherwise the pill is `↻  Turn to the Sun Arch  •  then Click: place the
  letter %s` and `prompt_target` stays null. The 5.0 m pill range is the same
  number as before.
- Red (`c5a1447`, `.worktrees/569-red`, windowed): `qa_568_o8_arch_pill`
  **12 checks, 2 failures**; log `P568_O8 back pill='Click  place the letter
  S in the Sun Arch' named=false prompt_target=false` — the pill claimed the
  click with the arch behind the child.
- Green (`24f791f`): **12 checks, 0 failures**; log `P568_O8 front pill='Click
  place the letter S in the Sun Arch' named=true`, `P568_O8 back pill='↻  Turn
  to the Sun Arch  •  then Click: place the letter S' named=false
  prompt_target=false`, `placed placed=true carrying='' pill='✦  Bring a lost
  letter to the Sun Arch'`.
- Not loosened: diff adds no line to `explorer._named_target_ok`, no constant
  changed, `qa_555_d30_named_front` 28/0, `qa_555_d31_named_clear` 17/0,
  `qa_556_d32_back_turn` 41/0, `qa_560_d34_cove_pill` 16/0 on `24f791f`.
- Low (L4): the turn pill is the answer for every failure of the named test
  (child facing, camera 30 degrees, range, line of sight). With a blocked line
  of sight or a turned camera the pill still says "Turn to the Sun Arch".

### O9 — proven

- Code: `godot/world/meadow.gd:3470-3485`, a branch in `_update_prompt()`
  after the Starberry branch: only when `message` is still empty, the land is
  `grove`, `grove_story.is_waiting_for_star()` (`grove_story.gd:780`) and
  `grove_story.star` is valid; within 3.6 m horizontal and 3.0 m vertical of
  the seed. Pill `Click  take the Star Seed`, `named =
  island.grove_story.star_target`, anchor the seed, range 3.6; with the
  Leafwhisk out `Q  Stow the Leafwhisk  •  then Click: take the Star Seed` and
  `named` stays null. The 3.6 m reach is the same as the Meadow plant spot
  (`meadow.gd:3439`). The card/arrow code is not touched (diff has no other
  file or line).
- The seed never had a pill: `git log` shows 12 commits touching
  `grove_story.gd`; every one of those versions has 0 lines matching
  `prompt`; `c5a1447:godot/world/meadow.gd` has `star_target` only for the
  Meadow Star Tree plant spot, not for `grove_story.star_target`. 552's
  record (`docs/qa/552-grove-prompts.md:124`) recorded "pill `Click` + star";
  that was not a pill in code.
- A Leafwhisk click with the whisk out does not take the seed:
  `explorer.gd:1240` only zaps a whisk hit that has meta `whisk`;
  `grove_story.gd:732-734` makes `star_target` with no such meta. The stow
  instruction is true.
- Red: `qa_568_o9_seed_pill` **9 checks, 3 failures**; log `P568_O9 seed
  pill='' named_seed=false target_seed=true` and `whisk pill=''`.
- Green: **9 checks, 0 failures**; log `P568_O9 seed pill='Click  take the
  Star Seed' named_seed=true target_seed=true`, `whisk pill='Q  Stow the
  Leafwhisk  •  then Click: take the Star Seed'`, `taken shard=true
  waiting=false pill=''`.
- Guards: `qa_523_grove_clarity` 67/0, `qa_553_d29_star_seed` 19/0,
  `qa_540_prompt_order` 24/0 on `24f791f`.

### O3 — proven

- Code: `godot/world/meadow.gd:105-110` (`berry_cut_line`, `berry_cut_clip`),
  `_speak` stores `_voice_caption = caption` (`meadow.gd:1387`),
  `_say_berry_line` (`meadow.gd:3282-3294`) resets both and, when a voice clip
  is playing and is not paused and is not the berry clip itself, stores
  `[cut clip id, caption]` and the berry clip id; `_finish_recording`
  (`meadow.gd:1467-1474`) replays the stored line whole via `_record(again)`
  before the parked/queued lines; `_cancel_narration` (`meadow.gd:1458-1460`)
  drops the stored line on travel/ending. `_speak(..., true)` still forces the
  berry caption at pickup, so 560 D36 is unchanged.
- Red: `qa_568_o3_berry_line` **9 checks, 2 failures**; log `P568_O3 after
  waited=210 playing=true vid=call-site-05b38371 caption='You found this
  island’s Starberry…'` — the next queued line played, the cut clip was lost.
- Green: **9 checks, 0 failures**; log `P568_O3 pickup caption='The peaks are
  steady again! One Starberry is yours.' vid=story-peaks-complete star=true`
  then `P568_O3 after waited=211 playing=true vid=story-peaks-arrive
  caption='Pattern Peaks remembers every step. Watch, then copy the pattern.'`
  — the cut clip replayed from its start with its caption.
- `qa_560_d36_berry_caption` 18/0 on `24f791f` (caption at pickup kept).
- Low L2: the guard is windowed only. On `24f791f` headless the same guard
  gave **9 checks, 2 failures** (`waited=817 … vid=story-cove-arrive`): in
  headless the finish handler replays the cut clip in the same tick, so the
  guard's `while game.voice.playing` exits only after the replay and the next
  queued line have also ended. The replay did happen (the headless log shows
  the Honey drop `SPEAK388 drop … playing=story-peaks-arrive` right after
  pickup). Windowed, the gap frame lets the guard stop on the replay. The 568
  record calls the guards "headless"; the committed logs (and my passes) are
  windowed D3D12 runs.
- Low L3: only a playing voice clip is remembered. A cut caption with no clip
  (Honey chirp, `_speak(null, …)`) or a paused clip (`voice.stream_paused`)
  is not stored and not replayed.

### O4 — proven

- Code: `godot/world/meadow.gd:2680-2684`, `mossy_greet_cd = maxf(0.0,
  mossy_greet_cd - delta)` is now the first line of `_mossy_tick`, above the
  `is_instance_valid(mossy_creature)` and `island.id != "meadow"` returns.
  `_mossy_tick` is called every frame from `_process` (`meadow.gd:2157`), and
  the Meadow node keeps processing while cached in another land (red shows a
  frozen cooldown, green shows it running — same guard, same code path).
- Red: `qa_568_o4_greet_cd` **9 checks, 2 failures**; log `P568_O4 return
  greet_cd=10.31` after 6 s in Words and `again greeted=false … greet_cd=5.32`.
- Green: **9 checks, 0 failures**; log `P568_O4 return greet_cd=4.59` and
  `again greeted=true caption_said=true greet_cd=11.00 caption='This is a
  Mossy Puff…'`.
- `qa_560_d36_berry_caption` 18/0: the hub Puff still does not greet in Peaks
  or Cove (`greet_cd` stays 0 there because no greet starts).

### O5 — proven (include the save-object hard check)

- Code: `godot/world/adventure/adventure_save.gd:5-8` adds runtime field
  `bell_hint_hold_until_msec := 0`; `write()` (`adventure_save.gd:216-239`) is
  unchanged and writes a fixed dictionary of named keys, not this field.
  `godot/world/adventure/wishing_lights.gd:292` `_ring_bell` sets the
  wall-clock end; `build()` (`wishing_lights.gd:39-44`) takes over what is
  left (`maxf(bell_hint_hold, maxf(0, (until - now) / 1000))`).
  `hour_hint_hold()` (`wishing_lights.gd:363-370`) is unchanged.
- Red: `qa_568_o5_bell_hold` **13 checks, 2 failures**; log `P568_O5 rebuilt
  elapsed=0.01 hold=0.00 left=2.49 hour_hint_hold=0.00`.
- Green: **13 checks, 0 failures**; log `P568_O5 rebuilt elapsed=0.00
  hold=2.16 left=2.50 hour_hint_hold=2.16`, `held hinted=false
  hint_hold=1.70`, then `fired hinted=true caption='A little hourglass!…'`.
- `qa_560_d35_hourglass_hint` 20/0 on `24f791f`: the D35 rule is unchanged.
- Save hard check (my own script, headless on `24f791f` and on the same
  fixtures; the red tree has no field so the script does not load there):
  for each fixture loaded as slot 0, then with
  `bell_hint_hold_until_msec = now + 2500` and `write()`:
  - the written slot file contains no `bell_hint` / `until_msec`;
  - revision goes N to N+1 in slot (N+1) % 2, and the other slot keeps the
    old revision (seen on `hollow-live` 904 -> 905 in slot 1, slot 0 stayed
    904);
  - a fresh `AdventureSave` reloaded from the same files has revision N+1
    and `bell_hint_hold_until_msec == 0`, and identical counts;
  - a fresh save has hold 0, revision 1 written to slot 1, slot 0 absent.
  All checks passed (`WALK_RESULT ok=true`).
- Fixture counts loaded on `24f791f` (load only; the 8 walk saves):

| fixture | rev | ended | zone | stars | solved | disc | quests | qitems | gates | story | lan | ret |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| `words-live` | 901 | false | words | 4 | 1 | 8 | 4 | 12 | 7 | 17 | 0 | 0 |
| `peaks-live` | 902 | false | peaks | 4 | 0 | 8 | 4 | 12 | 7 | 17 | 0 | 0 |
| `hollow-live` | 904 | false | hollow | 5 | 0 | 8 | 5 | 15 | 3 | 18 | 1 | 0 |
| `hollow-path` | 906 | true | hollow | 5 | 1 | 8 | 5 | 15 | 3 | 18 | 1 | 0 |
| `cove-live` | 903 | false | cove | 4 | 1 | 8 | 4 | 12 | 7 | 17 | 0 | 0 |
| `falls-open` | 501 | false | falls | 4 | 0 | 8 | 4 | 12 | 6 | 16 | 0 | 0 |
| `sluice-565` | 950 | false | falls | 1 | 0 | 5 | 2 | 6 | 0 | 11 | 0 | 0 |
| `grove-567` | 961 | false | grove | 4 | 1 | 8 | 4 | 12 | 8 | 13 | 0 | 0 |

  Revisions match the docs (559: words 901, peaks 902, hollow 904, hollow-path
  906; 567: grove-567 rev 961). `bell_hint_hold_until_msec` is 0 on every one
  and never enters a file. Paths used: `.../559-scratch/data/walk/{words,peaks,hollow}-live.json`,
  `hollow-path.json`, `cove-live.json`, `.../559-scratch/data/fixtures/falls-open.json`,
  `.../563-scratch/data/walk/sluice-565.json`, `.../567-scratch/data/walk/grove-567.json`.
- Low L6: the field stays on the save object after it expires (harmless: it
  is compared with `Time.get_ticks_msec()` on every build and the hint hold
  only matters when ended, welcome lit and fewer than three bells). A real
  away-and-back trip is longer than the 2.5 s hold in the shipped speeds, so
  no player can reach the window; the fix is correctness only (as 568 says).

## 2. Guards — my runs

Green = `.worktrees/569-green` at `24f791f`; red = `.worktrees/569-red` at
`c5a1447` with the five 568 guards copied in. Windowed, same Godot arguments
as `qa.ps1 -Scenario` (no `--headless`, Dummy audio, 1280x720,
`--qa-no-focus-pause`), output in `build/qa/569/win-{green,red}`.

| guard | red `c5a1447` | green `24f791f` | claimed |
|---|---|---|---|
| `qa_568_o8_arch_pill` | 12 / 2 failures, exit 1 | 12 / 0, exit 0 | 12/2 -> 12/0 |
| `qa_568_o9_seed_pill` | 9 / 3 failures, exit 1 | 9 / 0, exit 0 | 9/3 -> 9/0 |
| `qa_568_o3_berry_line` | 9 / 2 failures, exit 1 | 9 / 0, exit 0 | 9/2 -> 9/0 |
| `qa_568_o4_greet_cd` | 9 / 2 failures, exit 1 | 9 / 0, exit 0 | 9/2 -> 9/0 |
| `qa_568_o5_bell_hold` | 13 / 2 failures, exit 1 | 13 / 0, exit 0 | 13/2 -> 13/0 |

Re-run guards on `24f791f` (windowed):

| guard | result | claimed |
|---|---|---|
| `qa_523_grove_clarity` | 67 / 0 | 67/0 |
| `qa_556_d32_back_turn` | 41 / 0 | 41/0 |
| `qa_555_d30_named_front` | 28 / 0 | 28/0 |
| `qa_555_d31_named_clear` | 17 / 0 | 17/0 |
| `qa_560_d34_cove_pill` | 16 / 0 | 16/0 |
| `qa_560_d35_hourglass_hint` | 20 / 0 | 20/0 |
| `qa_560_d36_berry_caption` | 18 / 0 | 18/0 |
| `qa_540_prompt_order` | 24 / 0 | 24/0 |
| `qa_553_d29_star_seed` | 19 / 0 | 19/0 |

All counts match the 568 record. Note (`L2`): a headless run of
`qa_523_grove_clarity` does not finish (it waits on a windowed aim step), and
headless `qa_568_o3_berry_line` fails 2 checks on the replay gap; the guards
as committed are windowed runs even though the record calls them headless.

## 3. Suite on `24f791f` (own run, clean tree)

`powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/569/suite -Godot <abs console exe>`
in `.worktrees/569-green` (clean tracked tree, `24f791f`):

```
suite run 2026-12-24 07:37:57 UTC
commit=24f791f48ee132306a8788b783777dde961f0a16
tree=dirty
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**98 entries / 4,624 pass-lines / 0 fail-lines / exit 0 — SUITE PASSED** (same
counts as 560, 562, 566 and 568; the five new guards are standalone and are
not in `run_suite.sh`). `tree=dirty` in the summary is the runner's own
`--import` step: it rewrote line endings in 1,024 tracked `.import` files
(`git status` showed 1,024 M entries, all `.import`, `git diff` empty, 0
non-`.import` entries; restored with `git checkout -- .` after the run). No
tracked code or doc was modified during the run; HEAD stayed `24f791f`.

The two racy scripts both passed:

- `finds` (`qa_238_secrets`, windowed entry): **83 checks, 0 failures, 102 s**.
- `third_person` (`qa_third_person`, headless entry): **53 checks, 0 failures,
  29 s**.

No script failed: 98 `ok` lines in the runner console, 0 `^FAIL` lines in any
of the 98 logs.

## 4. Diff scope

- `29ffc47` (code): exactly 5 game files, **+74 / -1**, plus the 5 new guards
  and their 5 `.uid` files (15 files total). `git diff --numstat
  29ffc47^..29ffc47`: `explorer.gd 8/0`, `adventure_save.gd 4/0`,
  `island_quest.gd 7/0`, `wishing_lights.gd 5/0`, `meadow.gd 50/1`. The one
  removed line is the old `mossy_greet_cd = maxf(...)` position in
  `_mossy_tick` (moved, not dropped).
- `24f791f` (record): only `docs/qa/568-prompts.md`, `docs/qa/568/logs/` (19
  logs + `suite-summary.txt`) and `docs/qa/568/stills/` (4 stills). No code
  change between `29ffc47` and `24f791f` (`git diff --stat 29ffc47..24f791f --
  godot` is empty).
- Nothing outside that: `godot/tools/qa/run_suite.sh` unchanged (98 entries,
  no 568 guard), `godot/VERSION` `godot-alpha.11.75`, no export preset, no
  scene, no content JSON, no save writer change.
- No loosened test: `_named_target_ok`, `_named_line_of_sight` and the
  constants are untouched; no range, front-facing or line-of-sight number was
  changed; no perf ceiling or budget changed; no test or fixture was edited to
  match a new number (the only new number is the O9 3.6 m reach, equal to the
  existing Meadow plant-spot reach, and no existing guard was changed).

## 5. Low observations (not blockers)

- **L1 — the Story Stage pill still has the O8 lie.** In
  `island_quest.gd:167-177` (`kind == "story"`, carrying a page, Leafwhisk
  stowed, within 5.0 m) the pill sets `prompt_target = target_zap` and returns
  `Click  place the %s page on the Story Stage` from distance only; there is
  no `named_click_lands` check. With the Stage behind the child, or the
  camera more than 30 degrees off it, or the line of sight blocked,
  `explorer.name_prompt_target()` (`explorer.gd:1640-1644`) evaluates
  `_named_target_ok` and sets `prompt_target = null`; the press then does
  nothing (unless the centre ray catches another target). So yes: a player
  with the back turned sees a Click pill that does not land — the same
  player-visible lie 568 fixed for the Sun Arch, left in place on purpose
  (568 named O8 only; the 568 record lists it under "what could not be
  proven").
  **Cost to fix:** small and local, ~8 lines in the story branch (the same
  `explorer.named_click_lands(target_zap, target_node.global_position, 5.0)`
  test, a turn pill such as `↻  Turn to the Story Stage  •  then Click: place
  the %s page`, and `prompt_target` left null when it fails), plus a guard
  copied from `qa_568_o8_arch_pill` (~100 lines) and a red/green run. The
  existing `qa_526_clarity` and `qa_545_press_tolerance` aim at the Stage, so
  they should stay green; one wording must keep "Click", "place the", "page"
  and "Story Stage" when facing (qa_526 checks those words).
  The same unconditional-Click shape is also still in other branches:
  `island_quest.gd:216-220` (treasure chest place `Click  place the %s at the
  %s`), `island_quest.gd:247-253` (`Click  pick up the %s page`),
  `island_quest.gd:283-292` (Leafwhisk `Click  zap the letter %s free`), and
  `meadow.gd:3439-3465` (Meadow star plant spot and Starberry pill;
  `qa_556_d32_back_turn` explicitly expects the plant pill to show with the
  back turned). Fixing only the Story Stage leaves those; a complete fix
  would cover every Click branch and revisit that qa_556 expectation. Low;
  follow-up piece, not a blocker for 11.95.
- **L2 — guard mode:** the 568 guards are windowed runs, not headless as the
  commit/record say; O3's and qa_523's checks depend on windowed timing (see
  section 2).
- **L3 — O3 edges:** cut captions without a voice clip (Honey chirp) and
  paused clips are not remembered/replayed.
- **L4 — O8 wording:** "Turn to the Sun Arch" is shown for any failed
  named-target test, including a blocked line of sight or a camera turned
  more than 30 degrees.
- **L5 — O9:** the named target is set only with the Leafwhisk stowed (same
  as the plant/berry branches); the reticle click still works normally.
- **L6 — O5:** runtime field stays on the save object after it expires
  (harmless); a real trip is longer than the hold.

## 6. What I could not prove

- **No hand proof on screen:** none of the five fixes was tried by hand in a
  windowed walk (568 did not complete one either). My proofs are the code,
  the diff and the automated guards. The fixes are in the main tree only; the
  sealed 11.94 EXE does not contain them.
- **Sound:** captions and narration-log events only (Dummy audio); nothing
  heard. Gamepad, touch, other resolutions and other languages were not
  tested.
- **O5 by real travel:** the guard (and I) rebuild `WishingLights` directly
  with the same `build(checkpoint, _ground_at)` call a rebuilt Hollow makes;
  a real away-and-back trip was not timed against the hold here.
- **L1 by guard:** the Story Stage back-turn lie is reasoned from the code;
  I ran no guard for it.
- **Suite races:** the suite run is on a quiet machine, but if `finds` or
  `third_person` fails it is the known race, not this change.
- **D33** (556, low, open) is not covered by 568 and not re-checked here.

## 7. Artifacts

Scratch logs are outside the repo (or gitignored):
`C:/Users/error/freebuff/build/qa/569/{win-green,win-red,suite}`, `walk-green.log`,
`walk-red.log`, and `godot/build/qa/569/` (ignored scripts: `save_walk.gd`,
`run_guards*.sh`, `guards-win-console.log`). Nothing of this audit is tracked
except this record.
