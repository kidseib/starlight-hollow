# Piece 579 — aiming on quest objects and a pointer to the opening vines

24 December 2026. Branch `godot-development`, start HEAD `1051e69f9e4446b4abe9358e0927469052a2b8f5`
(578 walk record, tree clean). Code and guards commit **`2653531`** ("579: quest
objects take the named click, and a golden beam marks the opening vines"); this
record and `docs/579/*` follow in a second commit. `godot/VERSION` stays
`godot-alpha.11.75`; no export, no build, nothing on the Desktop changed. The
built playable stays `C:\Users\error\Desktop\StarlightHollow-11.97-2026-12-24`,
which is source `a25e393` + the version stamp (`docs/qa/577-build-11.97.md`).
Source `a25e393` and `1051e69` have the same game code, so a red count on
`1051e69` is a red count on 11.97's code.

## 1. Item 1 — reliable aiming on quest objects

### What the 11.97 walk saw

`docs/qa/578-walk-11.97.md`: clicks on quest objects often did not land when
the object was on screen and under the reticle (Puff took about ten attempts;
the celebration book took E twice and a click that did nothing); the reticle
was a tiny dot. The walk's stills `docs/qa/578/stills/52-meadow-zap6.png`,
`60-meadow-bud-aim.png`, `93-hollow-book-near.png`, `98-hollow-book-e.png`,
`99-hollow-book-e2.png`.

### The cause in the code (measured, not guessed)

1. **The named click was refused when the centre ray met open sky.**
   `explorer.gd`, third-person aim block: the named target only won when
   `target != null or (third_person and aim_blocked)`. With the pill saying
   `Click  plant the Star Seed` and the aim 12 degrees above the seed (centre
   ray hits nothing), the named target was ignored. On the old tree the guard
   printed: pill `Click  plant the Star Seed`, named target = seed, centre ray
   `none`, `current_target` not the seed, reticle state `empty`. The pill
   promised a click that only the old head-line assist happened to deliver, and
   the reticle showed `empty` while a press would fire.
2. **The near-miss assist was skipped whenever the centre ray hit scenery or
   the ground.** The call site had `and not aim_blocked`: when the centre ray
   hit the ground or scenery before the focus, the assist never ran. Measured at
   Puff from 3.6 m with the reticle 18 degrees to his side (centre ray
   `GroundCollision` beside him, `blocked=true`): the old `_assist_target()`
   returned Puff (`assist=true`) but the press did nothing (`zapped=false`), so
   a click with the reticle on the ground right next to a low quest object could
   not land although the cone had found it. (A second observation, **not
   changed**: the cone is cast from the child's head along the look direction,
   not from the chase camera's centre ray; the two lines only meet at the 16 m
   focus. Casting the cone from the camera ray was tried in this piece and
   reverted: it changed the measured third-person near-miss band in the
   standing `qa_third_person` probe from 0.92 m to 0.60 m against 0.96 m first
   person and failed its "both views help to the same offset" check. The cone
   geometry is therefore the same as before.)
3. **Puff and the celebration book had no named target.** Puff's pill inside the
   opening was only `✦  Zap Mossy Puff` within 9 m, with no turn / move closer /
   find a clear view wording and no named click behind the pill. The book's
   prompt was `✦  Read the celebration book` within 3.7 m of the book, also
   with no named target.
4. **The reticle was small.** Third-person clear dot 3.2 px on an 8 px ink disc,
   hollow ring 4.6 px / 2.0 px thick; the walker read it as a speck against
   grass and the child's cream body.

### The fix

- `godot/player/explorer.gd`
  - The named target wins in third person whenever it validates, even when the
    centre ray hits nothing: condition `named != null and named != target and
    (target != null or third_person or aim_blocked)`; first person is unchanged
    (there `aim_blocked` is never true, so a named target still needs a ray
    target). The 574 A5 rule for the Leafwhisk is kept.
  - `_assist_target()` itself is unchanged: the same head look ray in both
    views, the same 9 offset directions at 0 / 0.42 / 0.86 / 1.22 m, the same
    `AIM_REACH` (16) and `AIM_PAST_HEAD` (0.45).
  - The assist may run when the centre ray is blocked (`and not aim_blocked`
    removed). Each assist ray still hits the first collider on its own line
    (`mask 11`, target only when the hit collider is a `ZapTarget`), so a wall
    or the ground in front of the cone still stops it; when it finds a target,
    `aim_blocked` is cleared so the press lands. `_zap_target_in_reach()` still
    refuses a blocked shot with no target.
  - **Not changed:** `AIM_REACH` (16), `AIM_PAST_HEAD` (0.45), `ZAP_TOLERANCE`
    (0.30), `NAMED_PROMPT_COS` (30 degrees), `NAMED_CHILD_FACING_COS` (60
    degrees), the assist cone geometry, and `named_click_block` (the live target,
    pill range, child facing, camera facing and line-of-sight test).
- `godot/world/meadow.gd`
  - **Mossy Puff named target** (before the `_opening_arc()` early return, so it
    shows during the opening): while the Meadow opening is not ready, 0 sunbeams
    are lit, the rescue is cleared, and the child is inside the prompt's own
    9 m reach of the creature: with the Leafwhisk out the pill asks to stow it;
    otherwise the named target is `puff_target`, anchor the creature, range 9.0,
    and the pill is `Click  zap Mossy Puff` or the `IslandQuest.turn_pill`
    wording (`Turn to Mossy Puff`, `Move closer to Mossy Puff`, `Find a clear
    view of Mossy Puff` + `then Click: zap Mossy Puff`).
  - **Celebration book named target** (in the `else` branch where
    `wishing_lights.prompt()` is read): when the prompt says `Read the
    celebration book` (within 3.7 m of the book), the named target is
    `wishing_lights.page_post`, anchor `book.global_position`, range 3.7; pill
    `Click  read the celebration book` or the `turn_pill` wording. The page post
    keeps its `whisk` meta, so the Leafwhisk can still read the book.
  - Ranges used are each prompt's own existing reach (9 m, 3.7 m); no range or
    angle was widened. The test itself is unchanged, so a pill that says
    `↻ Turn / Move closer / Find a clear view` still means the named click
    cannot land.
- `godot/ui/hud.gd`: third-person reticle clear state dot 3.2 → 4.4 px on a
  10 px ink disc; empty/blocked hollow ring 4.6 → 6.0 px radius, 2.0 → 2.4 px
  thickness, centre dot 1.2 → 1.6 px, alphas 0.55 → 0.62 / 0.72 / 0.50. The
  three states and `third_reticle_state()` are unchanged.

### What is honest about it

No radius, angle, reach or tolerance was raised. The click lands more often
because (a) the pill's named click is now honoured whenever the pill's own
rules pass, (b) a press on a blocked centre ray may use the near-miss cone when
its own ray reaches the target (it used to be skipped whenever the centre ray
touched the ground beside a low target), and (c) Puff and the celebration book
are named click targets like the seed. The cone geometry is unchanged (a
camera-ray cone was tried and reverted, see the cause list). With a solid slab
between the camera and the seed the guard still
gets `↻  Find a clear view of the Star Seed  •  then Click: plant the Star
Seed`, named target null, centre ray on the slab, and a press plants nothing.
With the child's back to Puff the pill is `↻  Turn to Mossy Puff  •  then
Click: zap Mossy Puff` and a press zaps nothing. The reticle reads `clear`
exactly when the aim has a target that will take the click (nothing can show
`clear` and not fire): with a valid named target the reticle is `clear`, and
with only an invalid one the raw ray decides.

## 2. Item 2 — a visible pointer to the opening vines

### The cause

At the spawn the only mark on the first task was the opening marker prism
0.48 × 0.64 m floating 7.8 m above the vines (~21 m from the spawn camera:
about 1–2 px on screen), and the HUD edge arrow pointed at that marker, not at
the vines. Guard 2 on the old tree measured the arrow target 8.13 m above
`opening.current_position()` (`gap=0.00 lift=8.13`). The walk's
`docs/qa/578/stills/03-meadow-settled.png` shows the vines end of the meadow
with no visible mark.

### The fix

- `godot/world/adventure/opening_quest.gd`: new `vines_beacon` (Node3D
  `VinesBeacon`) built in `_ready()` only when the save does not already hold
  `meadow-sunbeam-mossy`. At the ground under the vines (the mossy beam point's
  x and z, `_ground` height): a soft gold shaft `Scenery.column` r 0.62, height
  15 m, colour `#ffe6a6` glow 1.05, alpha 0.15; a thin core r 0.15, height
  15 m, `#fff4c8` glow 1.25, alpha 0.30; a ground ring `Scenery.ring` r 1.75,
  thickness 0.10, `#fff0b5` glow 1.35, alpha 0.80 at y 0.09; an `OmniLight3D`
  `#ffd77e`, range 5.5, pulsing 0.95 ± 0.30 in `tick()` (ring scales 1.0 ±
  0.05). Shafts and ring cast no shadow. Same warm gold and soft see-through
  look as the existing sunbeam marker veil and shafts.
  `_update_vines_beacon()` (called from `_update_marker()`, which runs on
  rescue clear, on every tangle clear and on every `collect`) shows it only
  when `_current_id() == "meadow-sunbeam-mossy"` and not `rescue_ready`, not
  `finished` and the opening is not ready. So it is gone as soon as the vines
  are free, stays gone after the first sunbeam, on the next steps, when the
  opening is finished, and is not built at all when the first sunbeam is
  already in the save.
- `godot/world/meadow.gd` `_refresh_meadow_guide()`: the opening-step guide
  target is `opening.current_position() + Vector3.UP * 1.2` (the vines, or
  Puff once he is free through `_guide_live_point`) instead of
  `opening.marker.global_position` (+7.8 m). The edge arrow now points at the
  beam at the vines.

Guard 2 measured at the spawn on the fixed tree (camera 2.71, 1.93, 33.34;
21.2 m from the beacon foot): foot projects to (576, 415), a point 7 m up the
shaft to (576, 260) in a 1152 × 648 frame — a **154.6 px** vertical span, both
on screen; card `Free Mossy Puff from the sleepy vines`, arrow visible, target
`(-7.8, 1.38, 15.2)` against vines `(-7.8, -0.03, 15.2)` (`gap=0.00 lift=1.40`).

## 3. Guards, red on `1051e69` and green after the fix

Both are windowed scripts added to `godot/tools/qa/run_suite.sh` with aliases,
after the 574/576 entries (entries 104 and 105):

- `audit579_aim|window|tools/qa/qa_579_aim_quest_objects.gd`
- `audit579_pointer|window|tools/qa/qa_579_vines_pointer.gd`

Red runs used a detached worktree of `1051e69f` with the two guard scripts
copied in and the same toolchain Godot (`Godot_v4.7.2-stable_win64_console.exe`);
the worktree was removed afterwards, so its per-entry logs are not kept, only
the counts and the failing check lines quoted here. Green runs are on the
fixed tree; logs in `docs/qa/579/logs/`.

| guard | `1051e69` (same code as 11.97) | fixed tree |
|---|---|---|
| `qa_579_aim_quest_objects` (`audit579_aim`) | **21 checks, 8 failures** | **21 checks, 0 failures** |
| `qa_579_vines_pointer` (`audit579_pointer`) | **12 checks, 8 failures** | **12 checks, 0 failures** |

Red checks on `1051e69` — aim guard (8):
- `puff front: the pill names the click ('')` and `the named target resolves to Puff` (old pill was `✦  Zap Mossy Puff`, no named target);
- `puff back: back to Puff the pill asks to turn first ('')`;
- `puff side: just above Puff the pill still says Click ('')`;
- `puff side: the named target wins the aim and the reticle reads clear (target=false blocked=false reticle=empty)`;
- `puff side: one press just above Puff zaps him (zaps=0)` (the old head-line assist flies over Puff);
- `seed sky: the named target wins the aim with the ray in the sky (target_is_seed=false blocked=false)`;
- `seed sky: the reticle reads clear under the Click pill (empty)`.

Red checks on `1051e69` — pointer guard (8):
- beacon exists (`the fresh Meadow builds the vines beacon next to the opening marker`);
- beacon visible at the spawn with its beam and ring;
- beam foot and a point 7 m up on screen;
- beam span ≥ 40 px (measured 0.0 px, no beacon);
- guide arrow targets the vines, not the marker (`gap=0.00 lift=8.13`);
- beacon hides on `rescue_ready`; stays hidden after the first sunbeam; hidden when the opening is finished (all fail on old because there is no beacon to hide; the guard requires a live beacon to read hidden).

Green checks on the fixed tree (21 + 12, all `PASS`): puff front Click + named +
reticle clear; puff back turn pill + no named + press zaps nothing; puff side
above him Click + centre ray not on his box + named target wins + reticle clear
+ one press zaps (zaps=1, `meadow-sunbeam-mossy` saved); Star Seed shows with
the shard; seed slab: pill `Find a clear view of the Star Seed`, named null,
centre ray on `Aim579Slab`, press plants nothing; seed sky 12 degrees above:
pill Click, centre ray `none`, `current_target` = seed, reticle clear, one
press plants; pointer: beacon built and visible, 3 mesh children (`VinesRing`
present), foot and top on screen, span 154.6 px, card and arrow, arrow target
the vines, hidden on rescue, hidden after the sunbeam, card moves on to
`Catch the floating sunbeam`, hidden when finished.

## 4. Hand proof and stills

**No new hand walk was made on the delivered 11.97 EXE in this piece, and no
new build was made** (the request forbids a build and a Desktop change). The
fixed behaviour is therefore shown by windowed QA runs on the fixed source
tree with injected input, not by a person at a keyboard on a rebuilt EXE.
What exists:

- **By hand on 11.97 (from the 578 walk, unchanged build):**
  `docs/qa/578/stills/03-meadow-settled.png` (spawn: no mark on the vines),
  `12-meadow-vines-approach.png`, `52-meadow-zap6.png` (Puff and the tiny
  reticle), `60-meadow-bud-aim.png`, `93-hollow-book-near.png`,
  `98-hollow-book-e.png`, `99-hollow-book-e2.png` (book: E then a click that
  did nothing). That walk is the hand evidence of the defects.
- **Old code stills (`1051e69` worktree, guard captures):**
  `docs/qa/579/stills/579-old-pointer-vines-beacon-spawn.png` (no beam; the
  edge arrow sits high above the marker),
  `docs/qa/579/stills/579-old-aim-puff-near-miss.png` (no Click pill),
  `docs/qa/579/stills/579-old-aim-seed-sky.png`.
- **Fixed tree stills (windowed guard captures, `docs/qa/579/logs/`):**
  `docs/qa/579/stills/579-new-pointer-vines-beacon-spawn.png` — golden beam and
  ring over the vines behind the signs, edge arrow on the beam, card `Free
  Mossy Puff from the sleepy vines`, `☀ 0 of 3 sunbeams lit`;
  `docs/qa/579/stills/579-new-aim-puff-near-miss.png` — Puff card, child facing
  Puff, reticle above him, pill `Click  zap Mossy Puff`;
  `docs/qa/579/stills/579-new-aim-seed-sky.png` — card `Plant the Star Seed at
  the Star Tree`, reticle above the seed, pill `Click  plant the Star Seed`.

Byte-identical copies of the guard logs: `docs/qa/579/logs/green-aim.log`,
`docs/qa/579/logs/green-pointer.log`.

## 5. Full suite

Run through `qa.ps1` on the committed code tree (HEAD `2653531`, only the
record draft untracked at run time), `-Out build/qa/579-suite`, started
2026-12-24 22:01:54 UTC and finished 22:37:13 UTC (35 min 19 s). Summary
`docs/qa/579/logs/suite-summary-run1-dirty.txt`, console
`docs/qa/579/logs/suite-run1-console.log`:

```
suite run 2026-12-24 22:37:13 UTC
commit=26535314cb5f7d6e3b21e253d0a29df5e0a76027
tree=dirty
entries=105
pass-lines=4725
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=105 / pass-lines=4725 / fail-lines=0 / exit=0 — SUITE PASSED** (105
`ok` lines, 0 `FAIL`; `guard_fixture` is the expected loud crash). 105 entries and
4,725 pass lines against the 577 clean run's 103 entries and 4,692 pass lines:
the two new guards add 2 entries and 33 pass lines (21 + 12). Pass lines are the
sum of `^PASS` lines in the 105 per-entry logs.

**`tree=dirty` in run 1 is not from `--import` rewriting `.import` files.** At
run time the record draft `docs/qa/579-aim-and-pointer.md` and `docs/qa/579/`
were untracked (`??`); `git status --short` right after the run shows only those
two paths and no `.import` change. **No `tree=clean` re-run was made**: the run
took 35 min and the piece hit its time limit. A clean-tree re-run (with the
record committed, or with the draft moved aside) is owed and has not been done.

Standing probes in this run that touch aiming, prompts or the Meadow opening
(all `ok`, 0 failures in the console log):

| entry | checks / failures | note |
|---|---|---|
| `aim_491` | 41 / 0 | third-person aim, reticle states, slab block |
| `third_person` | 53 / 0 | headless; near-miss band third 0.92 m vs first 0.96 m (rule ≤ 0.10 m) |
| `mossy_puff` | 46 / 0 | Puff creation and opening |
| `first_guide` | 89 / 0 | Meadow guide card and arrow |
| `finds` | 83 / 0 | 110 s |
| `prompt_contrast` | smoke, 0 failures | prompt pill contrast |
| `hub_clarity` | 39 / 0 | hub guide clarity |
| `zone_puffs` | 487 / 0 | zone Puff life cycles |
| `opening` | smoke, 0 failures | opening flow |
| `opening_quiet` | smoke, 0 failures | opening quiet |
| `look_cuts_3` | 28 / 0 | celebration book and page post kept |
| `audit574_a2` | 23 / 0 | gone named targets |
| `audit574_a5` | 11 / 0 | whisk/chase seed redirect |
| `audit579_aim` | 21 / 0 | new item 1 guard |
| `audit579_pointer` | 12 / 0 | new item 2 guard |

**Changed during the piece:** `third_person`. With the near-miss cone cast from
the chase camera ray (tried and reverted, see section 1) its headless band fell
to third 0.60 m vs first 0.96 m and the `both views help to the same offset`
check failed; after reverting the cone to the head look ray the suite run above
is 53 / 0 with third 0.92 / first 0.96. No other standing probe changed its
result.

## 6. What could not be proven

- **The fix was not proven by hand on a rebuilt EXE, and not by hand at all.**
  No build was allowed; the 11.97 Desktop build predates the fix. The guards and
  their stills are windowed dev-tree runs driven by injected input (`_key`,
  `pending_zap`), not a mouse-and-keyboard walk. A hand walk on a build that
  contains `2e508f3` is still owed.
- **The real-mouse feel of the new aim is unmeasured.** The guard proves a
  press with the reticle above Puff / above the seed lands and that a slab or a
  back-turn still refuses; it does not measure how often a player hits in real
  play, nor the new reticle size by eye on the delivered build.
- **The celebration book named target is not exercised by the new aim guard.**
  The guard covers Puff and the Star Seed; the book pill (`Click  read the
  celebration book` / turn wording) is code and was not measured in a run in
  this piece. The standing `qa_534_whisk_clicks` and `qa_445_look_cuts_3`
  entries ran in the suite (see section 5); no new guard check names the book
  pill words.
- **The "first sunbeam already saved, no beacon built" branch** is a direct
  early return in `_build_vines_beacon()`; no guard boots a save that already
  holds `meadow-sunbeam-mossy` and checks for the absence of the beacon. The
  old-tree guard run only proves the old code has no beacon at all.
- **The guide arrow's on-screen rotation was not asserted**; the guard checks
  its target point and visibility, and the still shows the arrow above the beam.
- **The suite's `tree=clean` re-run was not made.** Run 1 passed (105 / 4,725 /
  0 / exit 0) with `tree=dirty` from the untracked record draft, not from
  `.import` rewrites; the clean-tree re-run is owed (section 5).
- **No gamepad, touch or Ally test; nothing heard by ear** (all suite/QA runs
  use synthetic input and, where the runner does, the Dummy audio driver).

## 7. State

- Code + guards: commit `2653531` on `godot-development`, pushed with this
  record.
- Removed: the three scratch probes (`qa_579_probe_tmp.gd`,
  `qa_579_probe2_tmp.gd`, `qa_579_probe3_tmp.gd` and their `.uid`), the old-tree
  worktree `C:\Users\error\freebuff\build\qa\579-old` and the temp preview
  folder used to look at stills. Scratch logs under `godot/build/qa/579/` are
  ignored build output.
- `godot/VERSION` stays `godot-alpha.11.75`. No Desktop file was touched.

## 8. Handoff (if the 110 minutes run out)

Items 1 and 2 are implemented, guarded red → green, and in the suite list. Open
for the next piece: a hand walk on a build with `2653531` (aim on Puff by
mouse, the seed by mouse, the book by mouse; the spawn pointer and its quiet
after the rescue), and optionally a small guard check for the book pill words.
