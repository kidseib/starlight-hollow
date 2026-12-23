# Piece 554 — independent pre-build audit of the tree before build `godot-alpha.11.93`

23 December 2026. Branch `godot-development`, start HEAD `f0d3c3c199a6e155bf4b7142d50512586597caed`
(pulled, `git status` clean). No game code, probe, art, bench, wheel, sound, version or stamp was
changed in this piece. No export, no build stamp. Only this record and the handoff/state entries
were written.

## Verdict: **NO-GO for the 11.93 Windows build while D30 is open**

The 553 fix does what it was made for (the Star Seed plants on one ordinary press, the 553 guard is
19 / 0 and the full suite is green on the clean tree), and the 545 press tolerance, 548 double-zap
rule, prompt hold and walking-away cancel still hold. **But the new named-target rule fails check 2
of this brief: with a `Click …` pill showing, one press lands on the named target while the child
is facing away from it (the ray hits the ground behind the child), and the press also reaches the
target from the other side of the Star Tree.** Proven headless: at the Star Tree the Star Seed
planted on one press while looking away at the ground at 2.0, 2.8 and 3.4 m (and from the north
side facing away at 2.0 m); at the Falls the Starberry was taken on one press while looking away at
3.0 m. That violates "the new named-target rule must not let a child click something that is not in
front of them". The fix is small (require the named target to be roughly in front of the child or
under the ray's line, or check line of sight), but it is a code change and must be made and
re-proven before a playable build. D31 (a stale named target usable in the same tick after the
pill's range is left) is low severity and can go with it. The owner decides.

---

## 1. Diff `cc8b3dd..f0d3c3c` — what each change does

Code changes (all in `43f138c`; `8af6afa` is docs only, `b914a62` adds 8 stills, `6de07ab` and
`f0d3c3c` are the record/handoff/state):

- `godot/player/explorer.gd` (31 lines): two new fields `prompt_target` and `prompt_target_frame`
  (line 105-106); `name_prompt_target(target)` stores the target and stamps the process frame
  (1608-1610); `_named_prompt_target()` returns it only if still valid, inside the tree,
  `collision_layer != 0` and stamped within 2 process frames (1613-1620). In `_physics_process`,
  after the centre-ray aim and `aim_blocked`, if a named target exists and differs from the ray
  target, and the ray either hit another clickable (`target != null`) or is stopped by scenery in
  third person (`third_person and aim_blocked`), `target = named` and `aim_blocked = false`
  (1127-1133). First person with a blank ray is unchanged.
- `godot/world/meadow.gd` (29 lines): `_update_prompt` now carries `named: ZapTarget` and fills it
  only for `Click …` pills: the Star Seed (`star_target`, line 3395), the Starberry
  (`_berry_target()`, 3405), and quest `Click …` prompts via `island.quest.prompt_target`
  (3428, 3457, 3467); `_name_prompt(message, named)` hands it to the explorer only when the message
  is non-empty (3488-3491); `_berry_target()` finds the berry's `ZapTarget` child (3495-3501). The
  552 `grove_listen` exception in `_on_island_narrated` is from `cc8b3dd` (unchanged by 553).
- `godot/world/adventure/island_quest.gd` (18 lines): new `prompt_target` (42); `nearby_prompt`
  clears it at the top (156) and sets it only for the `Click …` lines: Story Stage place page
  (170), Sun Arch place letter (184), treasure chest place (192), story page pick up (206), and
  `Click  zap the letter X free` with the Leafwhisk out (240); `_item_target(id)` finds the item's
  `ZapTarget` (146-153).
- `godot/tools/qa/qa_553_d29_star_seed.gd` (+ `.uid`): the 553 guard (headless), 19 checks.
- The quotient rule: only lines that literally show `Click …` hand over a target; `Q  Stow the
  Leafwhisk  •  then Click: …` and all `✦` lines hand over nothing.

## 2. Named-target reach: distances and direction (check 2) — **FAIL, D30**

Fresh headless probes on `f0d3c3c` (`godot/build/qa/554-work/name_probe.gd`, `berry_probe.gd`,
logs `name-*.log`, `berry-*.log`, ignored build folder). Third person, whisk stowed, reticle aimed
at the ground in front of the child's feet so the centre ray faces **away** from the named target;
the pill is the real HUD pill and `target_is_seed` / `target_is_berry` read `explorer.current_target`.

**Star Seed (Meadow fixture with `star-shard`, Star Seed at `(0, -0.54, 9.60)`):**

| plan distance from the seed | pill | `current_target` = seed | press result |
|---|---|---|---|
| 2.0 m, facing away (south) | `Click  plant the Star Seed` | yes | **one press planted it** (`story['star-planted']=true`, `stars['grove']=true`, Falls unlocked) |
| 2.8 m, facing away | pill | yes | (same stance; press not repeated) |
| 3.4 m, facing away | pill | yes | (same stance) |
| 2.0 m, north side, facing away (north) | pill | yes | the seed resolves with the child facing away from the tree and seed |
| 3.6 m, 3.7 m | none | no | nothing |
| 5.0 m, 8.0 m | none | no | nothing |

The seed pill's own gate is plan distance `< 3.6 m` and `|dy| < 3.0 m`; at 3.60 m the pill is
already gone and the named target does not resolve. So the press lands at 0–3.60 m (also while
facing away) and stops at 3.6 m and beyond. **Press at 6.0 m:** after an instant move to 6.0 m, a
press in the same tick still planted the seed (0.00 s to 1 physics tick; see D31).

**Falls (fixture with the sluice gate open and the wheel quest done enough for the Starberry;
Starberry at `(15.2, 1.6, 6.6)`):**

| plan distance from the berry | pill | `current_target` = berry | press result |
|---|---|---|---|
| 2.5 m, 3.2 m, 4.0 m, 4.2 m, facing away (east) | `Click  take the Starberry` | yes | at 3.0 m facing away **one press took the berry** (`island.berry` freed, `stars['falls']=true`) |
| 4.40 m, 5.5 m | none | no | nothing |

The berry pill's gate is plan distance `< 4.2 m` and `-1.6 < dy < 3.2`; at 4.40 m the pill is gone.
**Falls counting wheel:** no `Click …` pill; its lines are `✦  Fit paddle …` / `✦  Find paddle …`
(`qa_540_prompt_order` shows `✦  Fit paddle 1 to the wheel`), so no named target is handed over
there. The Falls `Click …` pill in this piece is the Starberry only.

**Answers to the brief's three cases:**

- **More than about 5 m away:** no. No named target can exist beyond the pill's own range (seed
  3.6 m, berry 4.2 m, quest `Click` target 5.0 m / item 4.6 m in `island_quest.gd:161,196`). At 5.0
  and 8.0 m the seed pill is gone and the press does nothing.
- **Another zone:** no. The prompts are built from the current island only (`island.id == "meadow"`
  for the seed, `island.id != "meadow"` for the berry, `island.quest` for the quest) and the pill
  never shows for a target in another zone.
- **Through a wall / an object:** **yes, within the pill range.** The rule does not look at what
  blocks the ray: when the third-person ray is stopped by scenery (`aim_blocked`) or hits another
  clickable, the aim is rewritten to the named target and `aim_blocked` is cleared. Proven with the
  child facing away at the ground (a solid stop) at 2.0–3.4 m for the seed and 2.5–4.2 m for the
  berry; the same code path runs for any wall, tree or prop between the child and the target as long
  as the pill is up. The seed also plants from the north side of the Star Tree facing away at 2.0 m.
  **This is D30.**

## 3. 545 tolerance, 548 double-zap, prompt hold, walking-away cancel (check 3) — **PASS**

Re-run on `f0d3c3c` (headless unless noted, logs `godot/build/qa/554-work/554-work-*.log`,
`godot/build/qa/554/540/`):

| probe | result | checks that prove each rule |
|---|---|---|
| `qa_545_press_tolerance` | **32 / 0**, 17 s, exit 0 | `ZAP_TOLERANCE` is 0.30 s; an early press 0.24 s before the reticle lands still takes the page and it zaps once; a press just after the reticle leaves still takes the page and it zaps once; the prompt stays up just after stepping out and clears after the window; a press older than the window takes nothing; two early presses take the page once and there is no second zap afterwards; the page leaves the world once taken. |
| `qa_548_d1_double_zap` | **13 / 0**, 12 s, exit 0 | off-target press leaves a live buffer (~0.267 s) and activates nothing; the second press lands on the bench target and activates it once; the press spends the live buffer (`0.000 s`); the next tick adds no second activation; one press pair gives exactly one activation after the window; a single press activates once. |
| `qa_540_prompt_order` (windowed, `qa.ps1 -Scenario`) | **24 / 0**, 26 s, exit 0 | at three spots inside both ranges with the reticle on the wheel the sluice text is not shown and the wheel's own prompt is shown; a real Leafwhisk click on the wheel still fits paddle 1; the next pill is `✦  Find paddle 2`; aiming at the sluice handle keeps the sluice line. |

The named-target change does not bypass any of these: the named target goes through the same
`pending_zap` → `zap_buffer` / `current_target` path; `name_prompt_target` is only called on a
non-empty `Click …` message; the 545 kept-press and reach memory and the 548 buffer spend are
unchanged in code (lines 1178-1217 vs `cc8b3dd`: only the 553 block at 1127-1133 and the two
helper functions were added). `qa_553_d29_star_seed` re-run on `f0d3c3c`: **19 / 0**, 7 s
(`build/qa/554-work/553-guard.log`). Note: the 552/553 guards are not in the 98-entry
`run_suite.sh` list, so the full suite does not cover them; they were run by hand here.

## 4. Clearing the named target — **stale target possible for one tick; D31 (low)**

- **When the pill clears:** `_name_prompt` is called only while the message is non-empty, so when
  the child leaves the pill range the frame stamp stops being refreshed. `_named_prompt_target()`
  rejects the stamp once `Engine.get_process_frames() - prompt_target_frame > 2`. In the headless
  probe the named target was gone within the first physics tick after the move (`named_is_seed=false`
  from frame 0's print on). **But** `explorer.prompt_target` itself is never set back to `null`:
  after the pill clears, `prompt_target` still points at the seed (and after the plant it stays on
  the layer-0 seed node). It is harmless after the stamp expires because of the age, validity,
  in-tree and `collision_layer != 0` checks.
- **Same-tick stale press (D31, low):** the stamp still passes for the tick in which the child
  crosses out of the pill range. Probe `stale`: standing at 2.0 m with the pill up, the child is
  moved to 6.0 m and a press is sent at once: at frame 0 the seed still resolved and
  **`planted=true`** from 6.0 m; by frame 1 `target_is_seed=false` and later frames do nothing. The
  reach memory (`zap_reach_target`) was cleared on the next blocked tick (tested 8 physics frames
  later at 6.0 m: `reach_left=0.000`, press planted nothing). So a press in the first tick (about
  1–2 process frames, ~17–50 ms) after leaving range can still land on the named target. Real
  walking covers only a few centimetres in that time, so this is very unlikely by hand, but it is a
  stale window; clearing `prompt_target` (and rejecting a press when the pill is no longer shown)
  would close it.
- **When the item is used:** after the plant, `seed_target.collision_layer` is `0`; the target is
  still in the tree but `_named_prompt_target()` returns `null` immediately (`named=<null>` in the
  `used` probe) and `current_target != seed_target`. The Starberry is freed (`berry_valid=false`),
  so `is_instance_valid` rejects it. No stale press after use.
- **Can a later press land on the wrong thing?** Beyond the one-tick window above, no case was
  found. A new `Click …` pill overwrites `prompt_target` and its stamp every frame; a non-click
  prompt does not refresh the stamp, so the old target expires; when the item is used the layer is 0
  or the node is freed. The pointer itself is left stale (see above) but gated.

## 5. Full suite on `f0d3c3c` (check 5) — **PASS**

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/554-suite`
started on the clean tree `f0d3c3c` (no tracked file was touched while it ran; scratch probes are in
the gitignored `godot/build/qa/554-work/`). Summary
`godot/build/qa/554-suite/suite-summary.txt` verbatim:

```
suite run 2026-12-23 13:12:00 UTC
commit=f0d3c3c199a6e155bf4b7142d50512586597caed
tree=clean
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=98 / pass-lines=4624 / fail-lines=0 / exit=0 / tree=clean.** Read back from the folder:
98 `*.log`, 98 `ok` entry lines, 0 `FAIL` entry lines, 4,624 lines beginning `PASS`, 0 lines
beginning `FAIL`; `SUITE PASSED` in the console output. The suite does not list the 552/553
guards; `qa_553_d29_star_seed` was run by hand (19 / 0).

## 6. 553's numbers against their own logs (check 6) — **all match**

- **Guard red/green:** `godot/build/qa/553/d29-red.log` ends `QA qa_553_d29_star_seed: 19 check(s),
  7 failure(s), 6 s` (the seven FAIL lines are the ones 553 lists: hook-under-ray plant target,
  scenery-stop plant target, press plants, grove star, Falls unlock, seed reward leaves, pill
  clears after the hold); `d29-green.log` ends `19 check(s), 0 failure(s), 6 s`. **19 / 7 and 19 / 0
  match.** The log does not print the git commit, so "red on `8af6afa`" is 553's claim about how the
  red log was made (fix stashed) and cannot be re-read from the log alone; the green run is
  re-confirmed here on `f0d3c3c` (19 / 0, 7 s).
- **Four probes** (`godot/build/qa/553/final-summary.txt` and each log): `qa_545_press_tolerance`
  32 / 0, 26 s; `qa_529_prompts` 55 / 1, 34 s (the one failure is the D16 away check, the 0.30 s
  prompt hold); `qa_540_prompt_order` 24 / 0, 24 s; `qa_526_clarity` 81 / 0, 69 s. **All four match.**
- **Smoke numbers in 553 §5:** `qa_552_d8_third_person_prompt` 11 / 0, `qa_552_d28_grove_carry_s`
  26 / 0, `qa_548_d1_double_zap` 13 / 0 — logs in `godot/build/qa/553/smoke/` match.
- **Suite run 1** (`godot/build/qa/553-suite/suite-summary.txt`): `commit=b914a62…`, `tree=dirty`,
  `entries=98`, `pass-lines=4624`, `fail-lines=0`, `exit=0`, `verdict=SUITE PASSED`, run
  2026-12-23 12:02:26 UTC. Logs: 98 files, 4,624 `^PASS` lines, 0 `^FAIL` lines. **Matches** the
  record, including its note that the tree was dirty while the record was being written.
- **Suite run 2** (`godot/build/qa/553-suite2/suite-summary.txt`): `commit=6de07ab…`,
  `tree=clean`, same 98 / 4624 / 0 / exit 0, SUITE PASSED, run 12:36:50 UTC. Logs: 98 files, 4,624
  `^PASS`, 0 `^FAIL`. **Matches.**
- Nothing in 553's numbers failed to match. (The one thing not provable from a log is the commit
  named for the red guard run.)

## 7. Asset/licence records, docs/qa and version (check 7) — **in order**

- `git diff --stat cc8b3dd..f0d3c3c` touches no asset, credit, licence, `godot/VERSION` or
  `project.godot` file; the only code files are the three above and the one new QA script + `.uid`.
- Credits and licences for an export: `docs/ASSET_CREDITS.md` 13,315 B (tracked, unchanged),
  `godot/ASSET_CREDITS.md` 86,206 B (tracked, unchanged), `godot/licenses/` 7 files (Apache-2.0,
  CC0-1.0, DejaVu, MIT-Godot, MIT-StarlightHollow, OFL-Fredoka, OFL-Nunito), all tracked;
  `build.ps1:236-257` copies `docs/ASSET_CREDITS.md` → `ASSET_CREDITS.md`,
  `godot/ASSET_CREDITS.md` → `RUNTIME_CREDITS.md` and `godot/licenses/` → `licenses/`. All present
  and unchanged since the 11.92 audit.
- `docs/qa`: 552 record + stills, 553 record + 8 stills (`docs/qa/553/stills/` all tracked), 554
  record (this file); no untracked record files; `git status --short` clean at start.
- `godot/VERSION` = `godot-alpha.11.75`; `godot/project.godot` `config/version` =
  `godot-alpha.11.75`; no 11.93 stamp (`BUILD.txt` tracked only for old
  `docs/qa/builds/11.35-look`; `godot/tests/version_stamp_smoke.gd` is the stamp test).

## 8. Defects

- **D30 (blocking, new): the named-target rule lands on a target the child is not facing.**
  `godot/player/explorer.gd:1127-1133` stops at "the ray hit another clickable OR third-person
  ray stopped by scenery" and never checks that the named target is near the ray, in front of the
  child, or even in line of sight. With any `Click …` pill up (Star Seed `< 3.6 m`, Starberry
  `< 4.2 m`, quest `Click` target `< 5.0 m` / item `< 4.6 m`) one press fires the named target:
  proven headless at the Star Tree (press plants the seed while facing away at 2.0, 2.8, 3.4 m;
  from the north side facing away at 2.0 m) and at the Falls (press takes the Starberry while
  facing away at 3.0 m; pill up at 2.5–4.2 m). Same path for every other `Click` line (Sun Arch,
  Story Stage, treasure chest, story page, `zap the letter X free`). Not a failure/loss or save
  defect and the child can still finish, but it fails the brief's check 2 ("must not let a child
  click something that is not in front of them"), so in my judgement it must be fixed before
  11.93 goes to the Desktop. A fix should make the named target resolve only when it is in front of
  the child / near the reticle (for example: keep the 553 override only over a nearer clickable
  that is in front of the named target, and only over scenery when the named target is within the
  ray's forward cone and in line of sight), then re-run `qa_553_d29_star_seed`, `qa_545_press_tolerance`,
  `qa_548_d1_double_zap`, `qa_540_prompt_order` and a new guard for the facing-away case.
- **D31 (low, new; may be fixed with D30): stale named target in the same tick after leaving range.**
  `godot/player/explorer.gd:1608-1620` and `meadow.gd:3488-3491`: `prompt_target` is not cleared
  when the pill clears; the 2-process-frame stamp still passes for the tick the child crosses out of
  range, so a press then still fires the named target (probe: instant move 2.0 → 6.0 m, press in
  the same tick planted the seed at 6.0 m). After that tick (tested 8 physics frames later) nothing
  lands; after use the target has layer 0 or is freed. Real walking covers only centimetres in that
  time, so low severity; clearing `prompt_target` when no pill names it closes the window.

No other new defect found. D29 is fixed (guard 19 / 0). D1/545/548/540/552 rules still pass.

## 9. Grade

**NO-GO for 11.93 while D30 is open.** Proven: diff effects; 545 tolerance 32 / 0, 548 double-zap
13 / 0, prompt order 24 / 0, 553 guard 19 / 0; the named-target distances and the facing-away press
(Star Seed and Starberry); stale same-tick press and the safe used-item case; 553's guard, four
probe and two suite numbers all match their logs; version 11.75, no stamp, clean tree, credits and
licences in order. Not proven: a real hand/mouse press of the facing-away case (headless only), a
press through a building wall (proven with the ground solid and facing away; the rule ignores what
blocks the ray), the red guard's commit from its log. The suite result on `f0d3c3c` is in §5.
