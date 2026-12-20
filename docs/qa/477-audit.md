# Piece 477 — independent audit of 476 (Moss keeper in Meadow, Grove and Hollow)

Branch `godot-development`. Start HEAD = origin = `26dd969a0b206073235716da7178eded143513d1`
(piece 476 record), tree clean. Read-only on the game: no code, asset,
allowlist or document of 474–476 was edited. Only this record and one note in
`HANDOFF.md` were written. All my evidence is in the git-ignored
`godot/build/qa/477-work/` (own verify scripts and logs, own runtime probe,
focused runs) and `godot/build/qa/477-audit/`, `godot/build/qa/477-audit2/`
(the two full suite runs). Times below are UTC; commands ran on the user's
Windows desktop, AMD Radeon Graphics.

## Verdicts

| # | Item | Verdict |
|---|---|---|
| 1 | One rule, far side of the real ribbon, facing, ground snap | PASS WITH NOTE |
| 2 | Placement numbers, ribbon and capsule clearance | PASS WITH CORRECTION |
| 3 | Reduced motion on the real `ZoneLantern.tick()` | PASS |
| 4 | Visual child only, nothing new, model unchanged | PASS WITH NOTE |
| 5 | Stills (6 before, 6 after) | PASS WITH NOTE |
| 6 | Perf at the fixed stands, hidden vs shown | PASS WITH NOTE |
| 7 | Full suite on the clean tree and focused runs | **FAIL (red gate, not caused by 476):** both full suite runs on the clean `26dd969` tree printed `SUITE FAILED: 1 script(s)`, each on a different test unrelated to the keeper (`rim_wall`, then `storage_paths`); each failed test passes standalone on the same tree. Focused runs PASS. Details in item 7. |

No functional defect was found in piece 476. One stale code comment was noted
(`zone_lantern.gd:58`, item 4) and one evidence-script inaccuracy in 476's
working notes was corrected (item 2). Neither changes behaviour.

## 1. Rule, facing, ground snap — PASS WITH NOTE

What the code does (`godot/world/adventure/island_runtime.gd` lines 44–56 and
3846–3867, read at `26dd969`):

- `MOSS_KEEPER_SPOTS` = `meadow -1.35`, `grove -1.35`, `hollow +1.35` (signed
  distance along `side`), `KEEPER_TOWARD = 0.35`, `KEEPER_TURN = 0.35`.
- One block in `_add_zone_lantern` for all three zones: `keeper.position =
  side * lateral + toward_child * 0.35`; feet `keeper.position.y = _ground_at(at.x
  + keeper.position.x, at.z + keeper.position.z) - zone_lantern.position.y`;
  `face = (toward_child - side * (0.35 * sgn(lateral)))`,
  `rotation.y = atan2(face.x, face.z)`; then `moss_home = keeper.position`.
- `toward_child = -approach` points from the lantern toward the arch the child
  arrives through; `side = (approach.z, 0, -approach.x)`.

My own headless script (`477-work/verify477.gd`, log `477-work/verify477.txt`)
reads those constants from the source, reads `content.json` itself, builds the
real `IslandPaths._ribbon` mesh on flat ground (xz is height-independent) and
loads the real `moss-keeper.glb` mesh:

| Measured | Meadow | Grove | Hollow |
|---|---|---|---|
| Arch (portals[0].at) → lantern `at` | (-24.5373, -7.6239) | (0.0000, 36.0000) | (0.0000, -26.0000) |
| Offset from lantern (x, z) | (-1.3220, +0.4443) | (+1.3500, +0.3500) | (+1.3500, -0.3500) |
| World origin (x, z) | (-25.8593, -7.1796) | (1.3500, 36.3500) | (1.3500, -26.3500) |
| Distance from lantern | 1.3946 m | 1.3946 m | 1.3946 m |
| Yaw | -166.18° | -19.29° | -160.71° |
| Facing dot toward arriving child | 0.9439 | 0.9439 | 0.9439 |
| Ribbon vertex nearest the lantern: lateral / forward / alpha | +0.344 / -0.087 / 0.92 | -0.148 / -0.500 / 0.92 | +0.004 / -0.050 / 0.92 |
| Opposite-side hypothetical spot (`-lateral`): alpha under it | 0.9779 | 0.9646 | 0.9480 |

The ribbon at the lantern sits on the opposite side from the keeper in every
zone (positive lateral Meadow/Grove, negative Hollow), and a hypothetical
keeper on the other side would stand under worn trail (alpha 0.95–0.98). So
the sign in `MOSS_KEEPER_SPOTS` really is the far side of the lantern from the
real ribbon in each of the three zones.

Facing toward the lantern: the keeper-to-lantern direction has dot 0.083 with
`basis_z` in all three zones (a small turn toward the lantern from a 0.944 dot
with the arrival direction), as claimed.

Ground snap, measured in my own windowed runtime probe
(`477-work/probe477.gd`, log `477-work/probe/probe477.log`), comparing the
keeper's stored home height with the terrain under her own spot by two
independent methods (`island._ground_at`, mask 1, and `GroundProbe.height`,
terrain-only):

| Zone | lantern y | home global y | `_ground_at(spot)` | `GroundProbe.height(spot)` | home − probe |
|---|---|---|---|---|---|
| Meadow | -1.2741 | -1.2540 | -1.2540 | -1.2540 | 0.00000 |
| Grove | -0.1208 | -0.1370 | -0.1370 | -0.1370 | 0.00000 |
| Hollow | -1.3676 | -1.3789 | -1.3789 | -1.3789 | 0.00000 |

The keeper's feet (mesh y = 0) therefore rest exactly on the terrain at her
own spot; the captured live y differs only by the ±0.012 m breath.

Can the code put her inside the ribbon or the lantern's `ZapTarget` box in
any of the three zones? No. The three offsets are constants; the footprint is
0.54–0.88 m from any non-zero-alpha ribbon triangle (item 2), and the nearest
keeper vertex to the lantern's vertical axis is 1.015 m while the `ZapTarget`
box half-extent is 0.8 m (`ZapTarget` builds a `BoxShape3D` with `size` =
full size 1.6 × 1.9 × 1.6 at local y 1.72, so x,z ∈ ±0.8 and y ∈ 0.77..2.67).

**Note:** the far-side sign is chosen per zone by hand, not computed from the
ribbon at runtime. A fourth zone added to `MOSS_KEEPER_SPOTS` later must have
its sign measured the same way; the code cannot detect a wrong sign.

## 2. Placement numbers, ribbon and capsule clearance — PASS WITH CORRECTION

Independent recomputation (`477-work/verify477.gd`): unlike 476's working
script, mine computes the true polygon-to-polygon distance between the convex
hull of the keeper footprint and the ribbon triangles (hull vertex to triangle,
triangle vertex to hull, hull edge to triangle edge, with point-in-triangle),
so edges as well as vertices are covered.

| Measured | Meadow | Grove | Hollow | 476 record |
|---|---|---|---|---|
| Footprint (hull) to ribbon | 0.8780 m | 0.5387 m | 0.5422 m | 0.878 / 0.539 / 0.542 — agree |
| Alpha at closest point | 0.0000 | 0.0000 | 0.0000 | 0.0000 — agree |
| Origin to ribbon | 1.2774 m | 0.9313 m | 0.9425 m | 1.277 / 0.931 / 0.942 — agree |
| Ribbon faces / non-zero-alpha triangles | 2,712 / 2,712 | 1,984 / 1,984 | 1,416 / 1,416 | agree |
| Keeper verts inside `ZapTarget` box | 0 of 7,410 | 0 | 0 | 0 — agree |
| Nearest keeper vertex to lantern axis | 1.015 m | 1.015 m | 1.015 m | agree |
| Capsule r 0.33, every route centreline, 0.05 m steps: min centre-to-footprint | 2.0648 m (route 2, t 0.828) | 1.8778 m (route 6, t 0.289) | 1.7550 m (route 5, t 0.858) | agree |
| Capsule clearance (min − 0.33) | 1.7348 m | 1.5478 m | 1.4250 m | 1.735 / 1.548 / 1.425 — agree |
| Capsule vs whole ribbon edge (footprint-to-ribbon − 0.33) | 0.5480 m | 0.2087 m | 0.2122 m | 0.548 / 0.209 / 0.212 — agree |
| Route samples within 4 m of the keeper | 125 | 137 | 134 | — |
| Routes | 8 | 10 | 6 | agree |

No sample puts the capsule inside the keeper: the capsule centre along any
route never comes closer than 1.755 m to the keeper's convex footprint, and a
capsule anywhere on a visible trail triangle stays at least 0.209 m outside
the footprint. So no child walking the worn trail can walk into her model.

Old 474 placement, re-run by me with the old 474 code (offset `side*1.15 +
toward*0.35`, old yaw `atan2(toward − side*0.35)` = -127.60°; script
`477-work/old477.gd`, log `477-work/old477.txt`): Meadow footprint-to-ribbon
0.0000 m, alpha 0.9951 at the nearest footprint point, origin-to-ribbon 0.0000 m
(475 read 0.026 m to the ribbon centreline and alpha 0.998 at the origin), 12
unique keeper verts inside the `ZapTarget` box, deepest 0.0822 m, capsule
clearance -0.330 m. I also re-ran 475's `geometry_475.gd` myself
(`477-work/geometry475_rerun.txt`): identical output (12 verts, 0.0822 m).
So the "(was 0.000 / 0.988)", "was 12, deepest 0.082 m" and "was −0.325"
figures are confirmed in substance (alpha 0.988 vs 0.995 is the choice of
sample point on the same worn face; 475's −0.325 was its route sample, mine is
−0.330 at the hull).

**Correction (working evidence only, not the 476 record's main table):**
476's exploratory script `godot/build/qa/476-work/placement_476.gd` prints its
"old spot" rows (`G476_PICK meadow side*1.15+toward*0.35 ... yaw=-166.18deg
... zap_inside=0`) with the NEW facing yaw, so those rows understate the old
overlap; the old 12-vertex overlap is real only at the old yaw -127.60° (as
475 measured and I reproduced). The 476 record's own table (12 → 0) is correct.

Other props: at the Meadow spot the only meshes within 1.2 m are parts of the
lantern itself (nearest 0.732 m, the lantern top column; base ring 0.794 m);
nearest content point is `portal:grove` at 9.744 m. Grove's nearest content is
`spawn` at 4.555 m, Hollow's is `hollow-bell-sequence` at 2.974 m. The stills
(and the 476 record) show the Grove spot on open grass and the Hollow spot on
grass between the bell platform edge and the lantern post, clear of the blue
crystal. I did not compute exact mesh-to-mesh distances to the bell platform
or the crystal; for those two props the clearance is a visual reading of the
stills, not a measured number.

## 3. Reduced motion — PASS

Own harness (`477-work/rm477.gd`, log `477-work/rm477.txt`, zero engine errors),
calling the real `ZoneLantern.tick()` on an instance with `moss_keeper` and
`moss_home` set exactly as `island_runtime.gd:3866-3867` does, and a stub child
node that only carries `reduced_motion` and a position:

- normal, 600 ticks at 1/60 s: `rot_z` abs max 0.03500 rad (code constant
  0.035); y offset span -0.01200..+0.01200 m (code constant 0.012).
- `reduced_motion = true`: next tick `rot_z = 0.00000000`, `y = home`.
- next 601 reduced ticks: `rot_z` abs max 0.00000000, y drift 0.00000000.
- `reduced_motion = false`, 30 ticks: moves again (`rot_z = -0.03495`,
  y offset -0.00399).

All three keepers are driven by the same two fields and the same block
(`zone_lantern.gd:237-242`); the runtime probe confirmed `moss_keeper` present
in all three zones. Note: this is a stub child, not the live HUD setting
toggle, and it is not a real-time watch.

## 4. Visual child only, nothing new, model unchanged — PASS WITH NOTE

My own runtime probe (`477-work/probe/probe477.log`), all three zones:

| Zone | root / children | meshes / surfaces / tris / materials / textured | collision objects / lights / ZapTargets / prompts | keeper triangle verts inside the lantern box | basis_z |
|---|---|---|---|---|---|
| Meadow | MossKeeper / ["MossKeeper"] | 1 / 1 / 2,470 / 1 / 1 | 0 / 0 / 0 / 0 | 0 of 7,410 | (-0.239, -0.971) |
| Grove | MossKeeper / ["MossKeeper"] | 1 / 1 / 2,470 / 1 / 1 | 0 / 0 / 0 / 0 | 0 of 7,410 | (-0.330, 0.944) |
| Hollow | MossKeeper / ["MossKeeper"] | 1 / 1 / 2,470 / 1 / 1 | 0 / 0 / 0 / 0 | 0 of 7,410 | (-0.330, -0.944) |

The lantern's own `ZapTarget` exists in each zone; nothing under the keeper is
a collision object, light, target or prompt.

Diff scope (git):

- `git diff 2c4ddc6..26dd969` (474's last docs commit to 476): the only game
  file that changed is `godot/world/adventure/island_runtime.gd` (+40/−? lines,
  the keeper map, constants and block). The rest is `ASSET_CREDITS.md`,
  `qa_476_keeper_views.gd` (+ `.uid`), `docs/qa/475-audit.md`,
  `docs/qa/476-keeper-placement.md`, `CHANGELOG.md`, `HANDOFF.md`,
  `MISSION_STATE.md`.
- `git diff 135c695..26dd969` (474's start to 476): no change to
  `content.json`, `quests.json`, any save script, `godot/assets/adventure_voice/`,
  `preload.txt` or `docs/VOICE.md`. `zone_lantern.gd`'s only diff is 474's +9
  lines (two fields and the idle block); `pack_allowlist.txt`'s only diff is
  474's four rows (file still 2,250 lines, `LC_ALL=C sort -c` passes). Every
  id, save key, position of existing things, voice clip, glyph choice and
  quest hook is therefore unchanged.
- Model files (untouched since 474): `moss-keeper.glb` 63,240 bytes SHA-256
  `54c3440c60c93924b8c7a17b923994f9fd8ae137bfaf6a40013b491f4b23312d`;
  `moss-keeper_MossKeeper.png` 1,450 bytes SHA-256
  `0d6a3eeb647dd5727e5d6b3a2f100d31207930b482c1c969e6759a4c7dab492d`; builder
  `build_moss_keeper.py` SHA-256 `4b823e6d…82179d2`. No binary diff in either
  file across `135c695..26dd969`.

**Note (stale comment, not a behaviour defect):**
`godot/world/adventure/zone_lantern.gd:58` still says
`## 474: optional visual-only keeper beside the lantern (Meadow only today).`
After 476 the keeper stands in Meadow, Grove and Hollow. The comment should
read "beside the story lantern in Meadow, Grove and Hollow". Recorded in
`HANDOFF.md`; not edited by this audit.

## 5. Stills — PASS WITH NOTE

Files present in `godot/build/qa/476-work/`: `before/` and `after/` each hold
`{meadow,grove,hollow}-moss-{tp,fp}.png` (1280×720) and the probe log; 6 before
and 6 after, plus downscaled copies in `preview/`. I viewed all 12 (downscaled
previews; the PNGs are the same frames).

- Before: Meadow shows the empty lantern post with the old keeper (dark green
  shape) standing on the worn trail; Grove and Hollow show the lantern with no
  keeper.
- After, Meadow: the keeper stands on grass left of the trail, beside the
  lantern post, facing the arriving child. In first person (2.5 m) the face,
  gold star, cream face, ink eyes, rosy cheeks, moss cloak with hem leaves and
  the orange-gold chest lantern read clearly; feet on grass; trail clear to the
  left.
- After, Grove: keeper on grass right of the lantern post at the fork, clear of
  both trail branches; faces the arrival; reads clearly in TP and FP.
- After, Hollow: keeper on grass between the bell platform edge (left) and the
  lantern post (right), with the blue crystal on the other side of the post.
  She is clear of the platform, the post, the crystal and the trail. Hollow is
  at its night hour, so she is darker than in Meadow/Grove, but hood, face,
  star and chest lantern still read at 2.5 m.

No spot looks wrong: none is in shadow (no shadow maps; ambient only), half
behind a prop, or off the path. Meadow and Grove are on the far side of the
lantern from the trail; Hollow is between platform and post but the trail is
behind the post. Note: the stills were captured by 476 on this same tree
(`after/qa_476_keeper_views.log`, 32 s); I did not re-shoot them.

## 6. Perf at the fixed stands, hidden vs shown — PASS WITH NOTE

Environment: AMD Radeon Graphics, D3D12 API 12_0, window 1280×720, renderer
`forward_plus`, HUD hidden, 12 warm frames, `import_dir=true`, zone cache
cold (`CACHE221 miss` in each zone), 12 logical cores, one local Windows
desktop. My probe ran directly after the first suite run ended, with no other
job of mine running. I cannot prove what other apps were open on the desktop
during 476's run; that was not recorded there.

476's after log (`476-work/after/qa_476_keeper_views.log`), at one camera per
zone:

| Zone | camera | hidden | shown | delta |
|---|---|---|---|---|
| Meadow | (-28.0003, 3.5852, -12.3241) | 810 / 1,104,582 / 1,106 | 811 / 1,108,000 / 1,107 | +1 draw, +3,418 prims, +1 object |
| Grove | (0.2327, 4.1015, 42.1153) | 737 / 863,100 / 991 | 738 / 866,086 / 992 | +1 draw, +2,986 prims, +1 object |
| Hollow | (-1.3554, 2.9722, -31.5066) | 338 / 337,000 / 413 | 338 / 339,974 / 414 | 0 draws, +2,974 prims, +1 object |

My run (`477-work/probe477.log`, camera differs by ~3 mm because the stand is
derived from the keeper position and ground; read twice shown):

| Zone | camera | hidden | shown | shown again |
|---|---|---|---|---|
| Meadow | (-28.0027, 3.5753, -12.3341) | 810 / 1,104,702 / 1,106 | 811 / 1,107,208 / 1,107 | 811 / 1,107,928 / 1,107 |
| Grove | (0.2285, 4.0869, 42.1272) | 740 / 864,312 / 997 | 739 / 865,666 / 994 | 739 / 866,146 / 994 |
| Hollow | (-1.3564, 2.9686, -31.5096) | 337 / 337,000 / 413 | 338 / 339,182 / 414 | 338 / 339,974 / 414 |

Reading:

- Each keeper is one mesh, one material, one draw call and one object:
  476 measured +1 draw and +1 object in every zone; I measured +1 draw and
  +1 object in Meadow and Hollow. In my Grove pair the hidden read had one MORE
  draw and three MORE objects than the shown read (740/997 vs 739/994), with
  objects not matching between shown reads either — a scene transient in the
  hidden read, not keeper cost. A single-shot hidden/shown pair cannot isolate
  a +1/+1 signal when other scene elements appear and disappear between reads.
- Primitives: the model is 2,470 triangles. The hidden-to-shown primitive
  deltas in 476's run were 3,418 / 2,986 / 2,974, and in my run 2,506 /
  1,354–1,834 / 2,182–2,974. None is exactly 2,470, so those deltas carry
  scene-counter variance as well (as 475 showed with interleaved pairs, where
  7 of 8 pairs were exactly +2,470). The keeper's own primitives cost is 2,470;
  a single pair here cannot prove that to the digit.
- No frame time or FPS was measured. No claim of a frame-time change.

## 7. Suite and focused runs — FAIL (red gate, not caused by 476)

Both full suite runs on the clean committed tree `26dd969` failed one script
each, a different script each time, neither of them related to the keeper or
to any file 476 touched. I report them as red. I did not get a green full
suite in this audit and no green run is claimed.

### 7.1 First full suite run (477-audit)

`powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/477-audit` on the clean committed
tree at the start (`477-work/suite-start.txt`), log `477-suite.log`, summary
`477-audit/suite-summary.txt`:

- suite run 2026-12-20 11:00:47 UTC
- `commit=26dd969a0b206073235716da7178eded143513d1`
- `tree=clean`
- `entries=91`
- `pass-lines=4451`
- `fail-lines=0`
- `exit=1`
- `verdict=SUITE FAILED: 1 script(s)`
- failed entry: `FAIL rim_wall (exit=1 failures= error-lines=0)`. Its log
  `477-audit/rim_wall.log` ends after `PASS: Heading 14 (315 deg)` — heading 15,
  `RIM_RESULT`, the last three checks and the summary line are missing, with
  no FAIL line and no engine ERROR line. 4 pass lines short of the 4,455
  baseline (heading 15 + 3 final checks). The process ran for its normal
  duration (~53 s).

`rim_wall` is the Words rim test; it does not touch Meadow, Grove or Hollow
and does not involve the keeper. I re-ran the identical command directly on
the same clean tree (`477-work/rim_rerun/rim_wall.log`): **22 checks, 0
failures, exit 0, 52 s**, `RIM_RESULT headings=16 stayed=16 reached_rim=16
blocked=0 fell=0 rescued=0 worst_drop=-1.75`, heading 15 and all four final
checks PASS. All 14 headings printed in the failed run passed. `rim_wall`
also passed inside the second suite run (22 checks, 0 failures, 53 s). So this
was a one-off aborted process at the end of that one test, not a regression,
and it did not reproduce.

### 7.2 Second full suite run (477-audit2)

Because the first run was red, I re-ran the full suite on the same clean
committed tree into a fresh directory `build/qa/477-audit2` (log
`477-suite2.log`, summary `477-audit2/suite-summary.txt`):

- suite run 2026-12-20 11:34:23 UTC
- `commit=26dd969a0b206073235716da7178eded143513d1`
- `tree=clean`
- `entries=91` (90 `ok` lines, 1 `FAIL` line)
- `pass-lines=4451`
- `fail-lines=0`
- `exit=1`
- `verdict=SUITE FAILED: 1 script(s)`
- failed entry: `FAIL storage_paths (exit=1 failures=4 error-lines=0)`. This is
  the smoke test `godot/tests/storage_paths_smoke.gd`. Four checks failed: line
  45 (migrate legacy save + settings == 2), 87 (prepare never imports), 88
  (migrate_legacy == 1), 93 (adopt_legacy_once == 1). 30 PASS lines, 0 `FAIL` lines, 4 `ERROR` lines from the four failed checks (34 checks).
  `rim_wall` passed in this run (22 checks, 0 failures, 53 s).

Cause of the `storage_paths` failure (found and explained, pre-existing test
defect, not 476): the test builds its scratch folder name from
`Time.get_ticks_usec()` (`storage_paths_smoke.gd:4`), which is the time since
engine start, not a unique id, and the test never deletes the folder. The
failed run used `user://storage-paths-201577/`, a folder left over from
11 December 2026 00:57 that already held `migrated-save-0.json` and other
results of an older run. The copy checks then saw an existing target and
adopted fewer files. Proof:

- the leftover folder `C:/Users/error/AppData/Roaming/Godot/app_userdata/
  Starlight Hollow/storage-paths-201577/` exists with mtime 2026-12-11 00:57
  and contains `migrated-save-0.json` from that date (575 such folders exist
  in that directory from past runs).
- I re-ran the identical headless command on the same clean tree directly
  (`477-work/focused/storage_paths_rerun.log`): **34 PASS, 0 failures, exit
  0** (`Storage paths smoke: 0 failure(s)`).
- the same test passed in the first suite run of this audit (37 PASS lines
  there, 0 failures), where its random-by-start-time folder name did not
  collide.

Both red runs therefore end on a different non-keeper test, and each red
test passes standalone on the same tree. The failure is a pre-existing
flaky test in `storage_paths_smoke.gd` (scratch-folder name collision), not a
defect in piece 476. I did not make a third full suite run: it would take
about 37 more minutes past this audit's time target, and the evidence above
already separates both failures from 476. The 476 record reports a green suite
on `882ab12` (91 / 4,455 / 0, tree clean); the later commit `26dd969` is
docs-only (this record's predecessor `docs/qa/476-keeper-placement.md`).

### 7.3 Requested focused runs

- `qa_458_flicker` (in the suite): 63 checks, 0 failures, 48 s, exit 0
  (`477-audit/flicker.log`).
- `qa_175_story` (windowed scenario, `477-work/story/`): 21 checks, 1 failure,
  12 s, exit 1. The one failure is the pre-existing probe-end check; 20 PASS
  lines, the same result as on 472/474/475/476.
- Headless smokes (`477-work/focused/`): `island_hours_smoke` 290 PASS / 0 FAIL
  exit 0 (also 290/0 in the suite); `quest_smoke` (`--fixed-fps 60`) 78 / 0
  exit 0; `opening_smoke` 48 / 0 exit 0.

## What is not proven

- No export, and no human, child, controller, gamepad or touch playtest; no
  frame time or FPS.
- No real-time watch of the sway or breath: checked by direct calls to the real
  `ZoneLantern.tick()` with a stub child carrying `reduced_motion`, not the
  live HUD setting toggle. One keeper controller was exercised; the three
  keepers share the same fields and code path.
- Stills were captured by 476 on this tree and viewed by me downscaled; I did
  not re-shoot them and did not view them at full 1280×720.
- Ribbon checks use the real `IslandPaths._ribbon` on flat ground (xz, bow,
  width and alpha exact; vertex heights are not terrain heights).
- Prop clearance beyond the lantern is measured only against content points
  (nearest 9.74 / 4.56 / 2.97 m); clearances to the Hollow bell platform and
  the blue crystal rest on the stills, not on a mesh-distance measurement.
- The far-side sign per zone is a measured constant; the code cannot check a
  future zone's sign.
- Perf counters are one stand per zone, one GPU, 1280×720, opening hour, cold
  zone caches, no frame timing; single hidden/shown pairs carry scene-counter
  variance, so the exact +2,470 primitive delta was not isolated in my run.
- The first suite run's `rim_wall` abort was not diagnosed at engine level; it
  did not reproduce in a direct rerun or in the second suite run, and the cause
  is not proven.
- No full suite run of this audit ended green. Both runs were 91 entries and
  4,451 pass lines with one red script each (4 pass lines short of the 4,455
  baseline: `rim_wall` in run 1, `storage_paths` in run 2), and the reason the
  `rim_wall` process stopped after heading 14 is not known. A third full run
  was not made.
