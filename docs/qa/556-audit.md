# Piece 556 — independent pre-build audit of the tree before build `godot-alpha.11.93`

23 December 2026. Branch `godot-development`, start HEAD `ff11f247ab0a1d38ecebc2c4eafdffc57e0cd042`
(pulled, `git status` clean). No game code, probe, art, bench, wheel, sound, version or stamp was
changed in this piece. No export, no build stamp. Only this record was written and committed.

## Verdict: **NO-GO for the 11.93 Windows build while D32 is open**

The 555 fix closes D31 and closes the broad D30 case (facing away with a ground look, through a
big wall, from >1 m; the 555 guards are green and the full suite is green on the clean tree). The
named target now needs 30° of camera forward, the pill's own horizontal range, and a camera line of
sight that only small scenery (≤ 2.0 m on every axis) passes. The 545, 548, 540, 553 and 529 rules
still hold. **But the "in front" test is measured from the chase camera, not from the child, and the
camera sits 4 m behind the child.** With the child's back to the Star Seed at 0.6–1.0 m from it
(the seed sits between the camera and the child), the seed is inside 30° of camera forward
(25.9–29.9°), the line of sight is clear, and the aim ray is stopped by the ground: the named target
resolves and **one ordinary press plants the seed behind the child's back** (proven headless). That
is the same failure class D30 was raised for (a press landing on a target the child is not facing),
so it must be fixed and re-proven before the build. A second, low defect: the 2.0 m size rule
ignores any opaque solid ≤ 2.0 m on every axis, so a synthetic 1.9 m cube in front of the seed or
the Starberry is clicked through (no natural such solid sits between the child and either target in
the shipped scene); it can be tightened with D32.

---

## 1. Diff `fa478df..ff11f24` — what changed

Four commits:

- `366aa58` — the fix and the three guards. `godot/player/explorer.gd` (+138): `prompt_target_anchor`,
  `prompt_target_range`, `NAMED_PROMPT_COS = 0.8660254` (30°), `NAMED_SMALL_PROP_MAX = 2.0`;
  `name_prompt_target(target, anchor, range_m)` stores only if `_named_target_ok` passes, else null;
  `clear_prompt_target()`; `_named_prompt_target()` re-runs `_named_target_ok` every tick and a
  physics tick sets `prompt_target = null` when it returns null; `_named_target_ok` checks valid /
  in tree / layer != 0, horizontal child→anchor `< range_m`, camera forward vs camera→target centre
  `>= NAMED_PROMPT_COS`, and `_named_line_of_sight`; `_named_line_of_sight` casts mask 3 (explorer
  excluded) from the camera to the target centre, skipping the target and up to 12 bodies for which
  `_is_small_scenery` is true, else stopping; `_is_small_scenery` / `_shape_extent` /
  `_points_extent` measure every shape (Box, Sphere, Capsule, Cylinder, convex, concave) with body
  and owner scale; an unmeasurable shape or a body with no shape counts as big. `godot/world/meadow.gd`
  (+34): `_update_prompt` calls `clear_prompt_target()` at the top, carries `named_anchor` /
  `named_range` for the seed (`star_reward.position`, 3.6), the berry (`island.berry.position`,
  4.2) and quest targets (`island.quest.prompt_anchor`, `prompt_range`); `_name_prompt` names or
  clears. `godot/world/adventure/island_quest.gd` (+16): `prompt_anchor` / `prompt_range`, cleared
  at the top of `nearby_prompt`, set for the five `Click …` lines: Story Stage place page (`target_node`, 5.0),
  Sun Arch place letter (`target_node`, 5.0), treasure chest place (`target_node`, 5.0), story page pick up
  (item node, 4.6), `Click  zap the letter X free` (item node, 4.6). New guards
  `godot/tools/qa/qa_555_d30_named_front.gd`, `qa_555_d30_falls_berry.gd`,
  `qa_555_d31_named_clear.gd` (+ `.uid` each).
- `5330201` — 9 hand-proof stills in `docs/qa/555/stills/`.
- `e1a017c` — 555 record, `HANDOFF.md`, `MISSION_STATE.md`.
- `ff11f24` — 555 record: suite numbers.

No asset, credit, licence, `godot/VERSION` or `project.godot` change. `git diff --stat` total: 21
files, 791 insertions, 11 deletions (code, guards, stills, docs).

The quotient rule is unchanged: only a pill that literally shows `Click …` hands over a target;
`Q  Stow the Leafwhisk  •  then Click: …` and all `✦` lines hand over nothing.

## 2. Code judgement — D31 closed, D30 closed except D32

- **D31 (stale target) — closed.** `_update_prompt` clears at the top of every frame and
  `_name_prompt` clears when the pill is empty or names no target; `name_prompt_target` stores null
  if the target fails the tests; `_named_prompt_target` re-checks every physics tick and the tick
  drops `prompt_target` to null. `qa_555_d31_named_clear` (headless): **17 / 0**, including the
  instant 2.0 → 6.0 m move with a press in the same tick (nothing plants, `prompt_target` null) and
  the used seed (layer 0 → named null at once). My own same-tick step-away check is covered by that
  guard; no stale named target was found.
- **D30 — closed for the tested cases, not closed for D32.**
  - Facing away with a ground look (2.0, 2.8, 3.4 m; the 554 probe stance): the seed no longer
    resolves (555 guard 28 / 0; 553 guard 19 / 0; my front traces at 2.0, 2.6, 3.4 m resolve as
    intended, LOS straight to the seed target).
  - Through a big solid: a 4×4×0.4 wall blocks the ray and the named target; a synthetic 2.1 m cube
    in front of the seed blocks it (`named_is_seed=false target_is_seed=false`, LOS
    `QA556Cube21(BLOCK)`). Walls and floor slabs/terraces are larger than 2.0 m on an axis, so
    `_is_small_scenery` is false and the LOS ray stops on them; a 0.8 m × 4 m low wall between the
    child and the seed did not block the ray because the seed target box (2.4 m high, centre y 0.66)
    is visible above it (the ray hit the seed target itself) — not a through-wall case.
  - >5 m / another zone: unchanged (named target only exists while the pill shows; pill ranges
    3.6 / 4.2 / 5.0 / 4.6 m; prompts are built from the current island only).
  - **The break:** the camera-forward cone is measured from the chase camera (behind, up and to the
    side of the child: `CAM_DISTANCE 4.0`, `CAM_HEIGHT 1.8`, `CAM_SIDE 0.85`). When the child is
    close to a target and has their back to it, the target sits between the camera and the child,
    inside 30° of the camera forward direction. See D32 in §6.
  - **A solid ≤ 2.0 m on every axis is ignored.** See D33 in §6.
  - Natural props near the named targets (fresh survey, `godot/build/qa/556-work/break_probe.gd`,
    logs `godot/build/qa/556/break-meadow3.log`, `break-falls.log`):
    - Seed (22 bodies within 6 m): the Star Tree trunk 2.9 × 5.0 × 2.9 (big, blocks), the six
      Tree Workshop ornament hooks 1.09 × 1.09 × 0.64 (small, ignored — the D29 case, guard green),
      FunPickup targets 1.0 (targets), HoneyNest 1.35 (ignored), bucket 0.38 and cloth 0.55
      (ignored, ~5.5 m away), a `0.6 × 2.2 × 0.6` static body at `(-2.2, -0.62, 10.2)` 2.2 m NW of
      the seed (height 2.2 → big, blocks only if it is directly between camera and seed; off the
      southern approach), an inactive layer-0 target and a layer-128 camera occluder (not in mask 3).
    - Berry (5 bodies within 6 m): an inactive layer-0 stall, three inactive layer-0 letter targets,
      and the berry target itself. No obstacle stands between a child and the berry.
    - A prop > 2.0 m on one axis (the 2.2 m post) does count as big; no natural > 2.0 m prop stands
      in front of the seed on the normal southern approach or the D29 hook stance, and none stands
      in front of the berry, so **D29 has not recurred** in the shipped scene.
- **545 tolerance, 548 double-zap, prompt hold:** unchanged in code (same `pending_zap` →
  `zap_buffer` / `zap_reach` path; the 555 override only changes `target` before that path). Re-runs
  confirm (see §3). One observation about the 545 kept-reach after a turn: see O1 in §6.

## 3. Re-runs on the clean tree `ff11f24` (my own runs)

All logs under the gitignored `godot/build/qa/556/` (guards `guards/`, windowed `545/`, `548/`,
`540/`, `529/`, probes `scan-seed.log`, `scan-berry.log`, `behind.log`, `turn.log`, `break-*.log`).

| guard / probe | mode | checks / failures | time | log |
|---|---|---|---|---|
| `qa_553_d29_star_seed` | headless | **19 / 0** | 7 s | `guards/qa_553_d29_star_seed.log` |
| `qa_555_d30_named_front` | headless | **28 / 0** | 11 s | `guards/qa_555_d30_named_front.log` |
| `qa_555_d30_falls_berry` | headless | **23 / 0** | 13 s | `guards/qa_555_d30_falls_berry.log` |
| `qa_555_d31_named_clear` | headless | **17 / 0** | 7 s | `guards/qa_555_d31_named_clear.log` |
| `qa_545_press_tolerance` | windowed (`qa.ps1`) | **32 / 0** | 24 s | `545/qa_545_press_tolerance/…log` |
| `qa_548_d1_double_zap` | windowed (`qa.ps1`) | **13 / 0** | 21 s | `548/qa_548_d1_double_zap/…log` |
| `qa_540_prompt_order` | windowed (`qa.ps1`) | **24 / 0** | 24 s | `540/qa_540_prompt_order/…log` |
| `qa_529_prompts` | windowed (`qa.ps1`) | **55 / 1** | 35 s | `529/qa_529_prompts/…log` |

`qa_553_d29_star_seed` is green (19 / 0), as are the three 555 guards. `qa_529_prompts` shows the one
expected failure: `FAIL: D16: away from both posts the choice prompt is empty ('✦  Share the shade')`
— the same 0.30 s prompt-hold probe timing item as 554/555; the probe was not changed.

## 4. Full suite on `ff11f24` (clean tree)

`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/556-suite`
on the clean tree `ff11f24` (scratch probes live in the gitignored `godot/build/qa/556-work/`).
Summary `godot/build/qa/556-suite/suite-summary.txt` verbatim:

```
suite run 2026-12-23 15:06:44 UTC
commit=ff11f247ab0a1d38ecebc2c4eafdffc57e0cd042
tree=clean
entries=98
pass-lines=4624
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**entries=98 / pass-lines=4624 / fail-lines=0 / exit=0 / tree=clean.** Read back from the folder:
98 `*.log`, 98 `ok` entry lines, 0 `FAIL` entry lines, 4,624 lines beginning `PASS`, 0 lines
beginning `FAIL`; console `SUITE PASSED`. The suite list does not include the 552/553/555 guards;
they were run by hand (above). `version_stamp` is in the suite and passed.

## 5. Do the 555 numbers match its record and own logs? — **yes**

- Green logs (`godot/build/qa/555/green/`): `qa_555_d30_named_front` 28 / 0 (10 s),
  `qa_555_d30_falls_berry` 23 / 0 (11 s), `qa_555_d31_named_clear` 17 / 0 (7 s),
  `qa_553_d29_star_seed` 19 / 0 (6 s). Match §3 of the 555 record.
- Red logs (`godot/build/qa/555/red/`): 28 / 12, 6 / 3, 17 / 7. Match §3. (The red logs do not print a
  commit hash; "fix stashed onto `fa478df`" is not re-readable from the log alone — same limitation
  as 553's red log.)
- Probe logs (`godot/build/qa/555/probes/`): 545 32 / 0 (25 s), 548 13 / 0 (22 s), 540 24 / 0 (24 s),
  529 55 / 1 (34 s), 553 19 / 0 (6 s). Match §4.
- Suite (`godot/build/qa/555-suite/suite-summary.txt`): `commit=e1a017c…`, `tree=clean`,
  `entries=98`, `pass-lines=4624`, `fail-lines=0`, `exit=0`, `SUITE PASSED`, run
  2026-12-23 14:32:00 UTC; 98 logs, 4,624 `^PASS`, 0 `^FAIL`. Match §6.
- Hand-proof stills: 9 PNG tracked in `docs/qa/555/stills/`, matching §5. My re-runs on `ff11f24`
  reproduce all of 555's green numbers.

## 6. Defects and observations

### D32 (blocking, new): named target resolves and is clicked while the child's back is to it, within ~1 m

- **Where:** `godot/player/explorer.gd` `_named_target_ok` (camera forward `-camera.global_basis.z`
  vs camera→target centre ≤ 30°, plus horizontal child→anchor `< range_m`, plus camera LOS). Nothing
  tests the child's own facing. The pill for the seed shows on range alone (`< 3.6 m`), and the
  chase camera is 4 m behind the child, so a seed 0.6–1.0 m behind the child (between camera and
  child) is inside the camera cone.
- **Proven (headless, GROVE fixture, third person, whisk stowed; `behind.log`, `scan-seed.log`):**
  child at `(0, ground, 9.6 + 0.8)` (0.8 m south of the seed), facing south directly away from the
  seed (child forward · child→seed target = −0.54; horizontal dot −1.0), `look_pitch = -0.15 rad`
  (looking slightly down at ground ahead): camera→seed angle **29.5°**, pill
  `Click  plant the Star Seed`, `named=true`, `current_target=seed_target`; one `KEY_E` tap →
  **`planted=true`, `stars.grove=true`**.
- **Extent (`scan-seed.log`, 47 hits in the grid):** south side (facing south) `dz` 0.6, 0.8, 1.0 m
  and `dx` 0.0 / 0.6 / 1.2 m at pitch −0.05 … −0.40 rad; north side (facing north) `dz` 0.6 m,
  `dx` 0.0, pitch −0.05 … −0.40. Camera angle 25.9–29.9°, `named=true` in all 47; `current_target`
  becomes the seed (the override fires) at pitch −0.15 and steeper on the south side and at −0.15 …
  −0.40 on the north side (at −0.05 / −0.10 the named target is still valid but the aim is not
  blocked, so no override). No hit at `dz ≥ 1.4 m`. The same geometry does not occur at the
  Starberry: a scan of facing-away stances 2.5–4.0 m east of the berry (closer is not reachable —
  proximity pickup takes the berry within 2.3 m) gives **0 hits** (`scan-berry.log`), and the
  published/quest `Click` targets share the same code path.
- **Why it must be fixed:** it is the D30 failure (a press lands on a target the child is not
  facing; here the seed is behind the child's back) inside the new rule's blind spot, and it is a
  normal stance (walk to the Star Tree and stand with your back to the seed; the pill still shows).
- **What a fix must do:** add a child-facing test to `_named_target_ok` (for example require the
  horizontal direction from the child to the pill anchor / target centre to have a positive dot with
  the child's horizontal forward, or be within a child-facing half-angle), so a target behind the
  child's back never wins even when it is inside the camera cone; keep the D29 hook stance and the
  front stances working; add a guard for the close behind-the-back stance (south and north, press
  plants nothing); re-run `qa_553_d29_star_seed`, `qa_555_*`, `qa_545_press_tolerance`,
  `qa_548_d1_double_zap`, `qa_540_prompt_order`, `qa_529_prompts` and a clean-tree full suite.

### D33 (low, new; may be fixed with D32): any opaque solid ≤ 2.0 m on every axis is ignored by the line of sight

- **Where:** `NAMED_SMALL_PROP_MAX = 2.0`, `_is_small_scenery` / `_named_line_of_sight`: the rule is
  size-only (max shape extent ≤ 2.0 m with scale), not type, so a solid up to 2.0 m cube-like in
  front of the named target is skipped.
- **Proven (headless, synthetic `StaticBody3D` box, layer 1):**
  - Seed: 1.9 m cube 1.2 m in front of the seed, child 2.6 m south facing it, reticle on the seed:
    aim ray hits `QA556Cube19`, LOS `QA556Cube19(small)>seed`, `named_is_seed=true`,
    `target_is_seed=true` (a press would plant; the same path presses the target).
  - Berry: 1.9 m cube 1.5 m from the berry, child 3.0 m east: `named_is_berry=true`,
    `target_is_berry=true`, aim hit the cube; one `KEY_E` tap → **`berry_valid=false`,
    `stars.falls=true`** (the berry was taken through the 1.9 m cube).
  - Control: a 2.1 m cube in the same spot blocks (`named=false`, `target=false`, LOS `(BLOCK)`).
- **Severity:** the shipped scene has no such blocker between the child and the seed or berry (see
  the survey in §2); the rule does keep the 1.09 m ornament hooks working (D29 guard green). It is a
  real click-through of a big opaque prop if one is ever placed there, and it is larger than the
  props the ignore was made for. Low; a fix should gate the ignore to the known small props (or cap
  it below the hook/sign size) while keeping D29 green, and check the other `Click` targets.

### Observations (not counted as defects)

- **O1 — 545 kept-reach after turning away.** In the 545 kept-press window a press can still take
  the target that was just under the reticle: face the seed at 2.0 m (`current_target=seed`,
  `zap_reach_left=0.30`), turn 180° to a level view, press. Same tick and 1–3 physics frames after
  the turn: no plant (the camera is still swinging; the aim is blocked by the ground, which clears
  the reach). A press 6 physics frames (~0.1 s) after the turn: **`planted=true`, `stars.grove=true`**,
  with `named_is_seed=false` and `prompt_target=null` at the press tick (`turn.log`). This is the
  deliberate 545 0.30 s kept-reach memory (`zap_reach_target`), unchanged by 553/555 and required by
  `qa_545_press_tolerance` (a press just after the reticle leaves still takes the target); it
  applies to any clickable, not just named targets. The named target itself clears in one tick. The
  owner may decide whether the reach should drop when a named `Click` target is turned away from.
- **O2 — natural 2.2 m post near the seed.** A `0.6 × 2.2 × 0.6` static body at
  `(-2.2, -0.62, 10.2)` (2.2 m NW of the seed) counts as big and will block the line of sight from
  the narrow NW line right beside it; it is off the normal southern approach and does not affect
  the front or D29 hook stances. Worth a glance in the next hand proof.

No other new defect. D29 is fixed (553 guard 19 / 0); D1/545/548/540/552 rules still pass; D31 is
closed.

## 7. The two hand-proof gaps 555 declared — judgement

- **Wall through-line not tested by hand (headless with a synthetic wall only): not a blocker.**
  The line of sight is a single physics ray in the shared game code; the same code runs in the
  windowed build (the 555 guards and my probes run inside the real game scene). The hand proof
  already covers the facing-away refusal and the first-click plant at the Star Tree and the Falls,
  and the big-solid block is covered headless (4×4×0.4 walls, 2.1 m cube); the natural trunk is a
  big solid of the same kind. It would still be good to make one by-hand press with a natural big
  blocker (e.g., the Star Tree trunk or the 2.2 m post) between camera and seed in the next hand
  proof / build piece, but the gap alone does not block the build.
- **Berry hand test on a Falls fixture save (not a hand-played wheel quest): acceptable for the
  build.** The fixture sets exactly the save flags the wheel quest writes (`zone=falls`,
  `gates=[falls-mill-sluice]`, `quests` incl. `falls-wheel-repair`, `stars=[grove]`, `story` with
  `star-planted` / `story-falls-arrive`); the berry prompt, pickup and target read only that state.
  The hand test still drove the real game window with real mouse and keyboard and showed the pill,
  the refusal facing away, and the first-click take. The wheel quest path that produces the state is
  covered by `qa_540_prompt_order`, the wheel quest tests and the suite. No game logic is bypassed
  other than the quest steps before the berry becomes available.

## 8. Version, repo, stray files

- `godot/VERSION` = `godot-alpha.11.75`; `godot/project.godot` `config/version` =
  `godot-alpha.11.75`; no 11.93 stamp (tracked `BUILD.txt` only the old
  `docs/qa/builds/11.35-look`; `godot/tests/version_stamp_smoke.gd` is the stamp test, suite green).
- `git status --porcelain` empty before and after my runs; `git ls-files --others --exclude-standard`
  empty. Tracked files under `godot/build/` are only the two old `343` QA notes. New tracked files
  since `fa478df` are the three 555 guards + `.uid`, the 9 stills and the 555 record only.
- All my scratch (probes `break_probe.gd`, `turn_probe.gd`, `behind_probe.gd`, `behind_scan.gd`;
  logs under `godot/build/qa/556/`, `godot/build/qa/556-work/`, `godot/build/qa/556-suite/`) is in
  the gitignored `godot/build/`; no scratch file is tracked or untracked in the repo.
- Credits/licences unchanged since 554: `docs/ASSET_CREDITS.md`, `godot/ASSET_CREDITS.md`,
  `godot/licenses/` (7 files), all tracked; `build.ps1` copies them as before.

## 9. Grade / next piece

**NO-GO for `godot-alpha.11.93` while D32 is open.** Proven on `ff11f24`: diff effects; D31 closed
(17 / 0 and same-tick step-away); D30 closed for facing-away-with-ground-look, big walls, >1 m
distances and the D29 hook stance, but open for D32 (back to the seed at 0.6–1.0 m, 47 grid hits,
29.5° camera, press planted); D33 low (1.9 m cube clicked through; 2.1 m blocks); 553 19 / 0, 555
guards 28 / 0, 23 / 0, 17 / 0; 545 32 / 0, 548 13 / 0, 540 24 / 0, 529 55 / 1 (D16 prompt hold,
probe untouched); suite 98 / 4624 / 0 / exit 0 / tree clean on `ff11f24`; 555's numbers and logs all
match; version 11.75, no stamp, clean tree, no stray files. Not proven: a hand press for the wall
case and for D32, and the wheel quest played by hand. **The next piece is not the 11.93 build: fix
D32 (and, if wanted, D33), add the close behind-the-back guard, re-prove, then build.**
