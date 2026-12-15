# 337 — Pond bridge model rebuilt and made visible

Date: 15 December 2026
Branch: `godot-development`
Start HEAD: `db4cee4` (version `godot-alpha.11.64`; no version bump, no export, no seal folder touched)
Code commits: `62ccd1e` (builder, GLB, world), `5ef75db` (probes); this record is the following docs commit.

## 1. Result

- Paths found before any edit: `.toolchain/blender-4.5.3-windows-x64/blender.exe`
  exists and runs (`--background --version` → `Blender 4.5.3 LTS`, hash
  `67807e1800cc`, built 2025-09-09, exit 0), and
  `tools/blender/build_pond_bridge.py` exists (13,636 bytes).
- Chosen **(a)**: fixed the builder's box axis mapping, rebuilt
  `godot/assets/models/meadow-pond-bridge.glb` with the portable Blender, made the
  authored mesh the visible bridge body, and removed the 334 code-built bridge
  body (`_bridge_body_read`). The authored bridge is now the visible bridge.
- `qa_337_bridge.gd`: **14 checks / 0 failures**; visible authored mesh = 1,
  hidden = 0, 7 surfaces; extents along the path **13.12 m**, across **4.39 m**,
  height **6.09 m**; four stills written and viewed.
- `qa_bridge_capture.gd`: **6 checks / 0 failures**; reads only visible meshes:
  `visible=1 hidden=0 surfaces=7 span=11.62 m` at `PondBridge`; cameras now follow
  path 4 and look at the far gate.
- `qa_334_places.gd` re-run on the 337 tree: **10 checks / 0 failures**.
- `bridge_cross`: **8 checks / 0 failures**; child walks from +7.0 m to −6.0 m,
  never falls through (`y_min -1.61`), stays inside the parapet (`0.03 m`), deck
  step `0.10 m`, camera crown jump `0.04 m`.
- Reachability: `REACH327_SUMMARY taken=126/126 failures=0` (128 checks / 0
  failures).
- Full suite (`qa.ps1 -Out build/qa/337`): **75 entries / 3,459 pass / 0 fail /
  exit 0 / SUITE PASSED**, tree clean at `5ef75db`.
- The two 334/335 record errors are corrected (see §7).

## 2. What was found and what was rebuilt

Before:

- `.toolchain/blender-4.5.3-windows-x64/blender.exe` exists and runs headless.
- `tools/blender/build_pond_bridge.py` exists. Its helper `box()` passed the
  authored `(x, height, depth)` size straight into Blender's `obj.scale`, while
  `place()` correctly mapped `(x, height, depth)` to Blender `(x, depth, height)`.
  Decks, parapets, voussoirs and kerbs were therefore exported with height and
  depth swapped, so the old deck was 0.24 m wide × 3.4 m tall.
- `godot/assets/models/meadow-pond-bridge.glb` was 582,720 bytes, sha256
  `236b3836dc89aa72f407fb175687c0c8d8061d68576bb2a6f8a80ee56750a1f4`, with a node
  translation/rotation inherited from whichever piece was active at join.

Builder fixes in `tools/blender/build_pond_bridge.py`:

- `box()` now scales `(size[0], size[2], size[1])` (authored height/depth mapped
  to Blender depth/height), matching `place()`.
- `KeystoneMedallion` no longer carries the old `rot=(pi/2, 0, 0)` workaround;
  it is upright on the parapet face with the corrected size mapping.
- `join_all()` applies location/rotation/scale before export, so the exported
  node has identity transform and the authored origin is the bridge centre.
- The docstring's run path now uses `.toolchain/blender-4.5.3-windows-x64`.

Rebuild command and result:

```
./.toolchain/blender-4.5.3-windows-x64/blender.exe --background --python tools/blender/build_pond_bridge.py
```

Exit 0; log `godot/build/qa/337/blender-build.log`:
`TRIANGLES 9056`, `SURFACES 7`, `WROTE ...meadow-pond-bridge.glb 582584`, `DONE`.

New GLB: 582,584 bytes, sha256
`b89389cdfd135e7f0763ec145e901bf80c7544d491cd9020ba8af4c4e0e029a8`.
GLB JSON has one node `MeadowPondBridge` with no transform (identity); 7
primitives/materials (`BridgeStoneLight`, `BridgeStoneDark`, `BridgeStone`,
`BridgeCopper`, `BridgeGlow`, `BridgeTimber`, `BridgeMoss`); combined bounds
x `[-6.56, 6.56]` (along the bridge), y `[-2.83, 3.26]` (height), z
`[-2.38, 2.01]` (depth/across). Godot `--headless --path godot --import` exited 0
and kept `meadow-pond-bridge.glb.import` unchanged; the imported mesh is
`MeadowPondBridge`, 7 surfaces, under `PondBridge`.

## 3. Choice and why

Chose **(a) authored model visible** rather than (b) keep the code-built body and
delete the hidden GLB path.

- The fixed model looks at least as good as the 334 stand-in in the same 12 m and
  8 m cameras, and adds the authored stone arch/voussoirs, keystone medallion,
  moss, copper and timber detail visible from the deck and far bank. In the 8 m
  view the pale stone deck, kerbs/parapets and red chevrons read the same as 334,
  with no water gap between parapets; deck and ramps align with the walk route.
- The 334 code-built bridge body is removed: `_bridge_deck_y` and
  `_bridge_body_read` are gone, the visibility-hiding loop is gone, and the
  authored mesh is added to the `bridge_arch` group. `meadow_world.gd` changed
  +10/−137 lines in the code commit.
- The `PondBridgeRead` node still exists only as the 334 approach/gate dressing
  container (gate posts/beam/banner/crest/flags/lantern, red deck chevrons, entry
  lantern posts/ropes, stepping slabs); it carries no bridge deck, kerbs,
  parapets, handrails, piers or ramps. `PondBridgeRead` is kept so
  `qa_334_places.gd` still passes (10/0).
- The collider is untouched: `PondBridgeDeck` box `(8.2, 0.18, 3.36)` at
  `CENTRE + (0, -0.08, 0)`, YAW and both ramp shapes are the same code as before
  (checked by `qa_337_bridge.gd`). The walk route, pickups, portal clearance,
  sign, take/puff reach, movement, camera, saves, story and input actions were not
  edited; code commit `62ccd1e` touches only the builder, GLB and
  `meadow_world.gd`, and `5ef75db` touches only QA probes.
- Frame cost: the authored mesh is 7 draws/9,056 triangles in place of the
  stand-in's merged 7 draws; the visible-vs-hidden control in §6 shows no
  measurable authored-model cost, so the lighter alternate (b) was not needed.

## 4. Stills viewed

All four were captured at 1280×720, HUD hidden, child eye height (ground + 1.45 m
or deck + 1.45 m), fov 70, by
`qa.ps1 -Out build/qa/337/stills -Scenario tools/qa/qa_337_bridge.gd`:

- `337-bridge-12m.png` — path 4 at 12 m from the near deck end (16.2 m from
  centre), looking at the far gate. The pale stone bridge and its parapets/rail
  posts sit centred beyond the path dressing and bright pickup orbs; the far gate
  banner/crest and the tall white spire show above; foreground glows/lanterns and
  the market canopy frame the view. Compare 334's 12 m after still: same camera
  line and the bridge reads the same or slightly richer.
- `337-bridge-8m.png` — path 4 at 8 m. The pale stone span is clear in the centre
  with two red chevrons on the deck, pale kerbs/parapets, timber posts and ropes;
  entry lanterns and flower pots flank it; the opening-quest green vine tangle
  stays in the left foreground, unchanged; the far gate crest, flags and spire
  rise beyond. Compared with 334's 8 m after still the bridge is the same shape
  and colour, now the authored mesh.
- `337-bridge-on-deck.png` — standing on the deck 2.4 m toward the near side of
  the crown, looking across to the far gate. Shows the full pale stone deck with
  two red chevrons, stone parapets with cream caps, timber handrails/posts on both
  sides, pond water on the right and left, dark hanging lantern brackets, and the
  far gate's ochre/cream banner, red/amber flags, crest orb and spire, with the
  story vines behind the gate.
- `337-bridge-far-bank.png` — standing at the far ramp foot on the far bank
  (`RAMP_OUT + 0.05` m from centre), looking back across the deck. Shows the whole
  deck receding to the near bank with red chevrons in the centre, stone parapets
  with pale caps and timber rails/posts, water on the right, and the near-bank
  market lights/structures beyond. A large story vine leaf and gate-post lantern
  frame the left foreground; the bridge itself is unobstructed.

`qa_bridge_capture.gd` now also shoots its before/after pair (placeholder rebuilt
in the current bridge frame), 8 m, 4 m and three-quarter stills from path 4 /
near-bank cameras. I viewed the new after 8 m, after before-placeholder, and
three-quarter stills: the placeholder is the old plank/rail deck; the after 8 m
shows the authored stone bridge and gate; the three-quarter shows the stone deck,
parapets, pier and arch/ramp side with the gate lantern above.

## 5. Collider, route and probe checks

- `qa_337_bridge.gd` (log `godot/build/qa/337/stills/qa_337_bridge.log`):
  `BRIDGE337 visible=1 hidden=0 surfaces=7 meshes=MeadowPondBridge`;
  `extents along=13.12 across=4.39 height=6.09`;
  still draws/prims: 12 m `415/779,914`, 8 m `238/731,765`, on-deck
  `142/594,783`, far-bank `777/1,076,714`; `bridge_arch=48`, `deck_chevron=10`.
  Checks: visible mesh exists, no hidden bridge mesh, 7 surfaces, along > 11 m,
  across > 3 m, `_bridge_body_read` absent, deck collider size and position
  unchanged.
- `qa_bridge_capture.gd` (log `godot/build/qa/337/bridge-capture/qa_bridge_capture.log`):
  `BRIDGE node=PondBridge visible=1 hidden=0 surfaces=7 span=11.62 at=(-13.0, -1.0, 8.0)`;
  `eye8=(-5.0, 1.0, 17.0) eye4=(-8.0, 0.0, 14.0) look=(-18.0, 0.0, 2.0)`;
  6 checks / 0 failures, including no placeholder plank.
- `qa_334_places.gd` (log `godot/build/qa/337/qa334-check/qa_334_places.log`):
  10 checks / 0 failures; `PondBridgeRead` exists, `deck_chevron=10`.
- `bridge_cross` (suite log `godot/build/qa/337/bridge_cross.log`): 8 checks /
  0 failures; walk starts 7.0 m before the near end, reaches −6.0 m by walking,
  `y_min -1.61`, carried 76 frames, max parapet excursion `0.03 m`, deck step
  `0.10 m`, camera crown jump `0.04 m`.
- `reachability` (suite log `godot/build/qa/337/reachability.log`):
  `REACH327_SUMMARY taken=126/126 failures=0`, 128 checks / 0 failures, 213 s.
- Full suite `build/qa/337/suite-summary.txt`:

```
suite run 2026-12-15 17:03:18 UTC
commit=5ef75db62076f3d60a75da18672732a4c31d7c25
tree=clean
entries=75
pass-lines=3459
fail-lines=0
exit=0
verdict=SUITE PASSED
```

## 6. Performance (Low preset, 1920×1080 window, warm cache)

All runs used `qa.ps1 -Scenario tools/qa/qa_331_perf.gd`; the script reports
`quality=low window=1920x1080 viewport=1152x648` (Low preset scale), vsync off,
warm cache (`cold=false`), user dir
`C:/Users/error/AppData/Roaming/Godot/app_userdata/Starlight Hollow/`.
Host load was sampled before and after each run
(`cpu_load / processes / free_mb`):

| Run | Cache | Host before → after | idle fps | pickups fps | relight fps |
|---|---|---|---|---|---|
| Before (`before-perf`) | `cold=false imported_files=16508 user_shader_cache_files=269` | 8% / 269 / 4712 MB → 22% / 268 / 4800 MB | 65.9 | 64.3 | 97.8 |
| After run 1 (`after-perf`) | `cold=false imported_files=16580 user_shader_cache_files=269` | 15% / 265 / 4616 MB → 43% / 266 / 4731 MB | 54.9 | 52.9 | 78.6 |
| After run 2 (`after-perf-2`) | `cold=false imported_files=16580 user_shader_cache_files=269` | 12% / 265 / 4708 MB → 31% / 265 / 4840 MB | 59.5 | 57.0 | 85.4 |
| Hidden authored bridge control (`perf-hidden`, temporary env check, not committed) | `cold=false imported_files=16580 user_shader_cache_files=269` | 32% / 265 / 4893 MB → 15% / 265 / 4870 MB | 56.3 | 55.0 | 82.8 |

- The **45 fps floor is met** in every phase of every run (lowest after value
  52.9 fps pickups; lowest idle 54.9 fps; relight 78.6 fps).
- The **75 fps aim is not raised or newly claimed**: as in 334 it is met only in
  relight; idle and pickups remain below 75.
- After runs are lower than the before run, but host load was also higher
  (before run started at 8% CPU; after runs started at 12–15% and ended at
  31–43%; the hidden control started at 32%). With the authored bridge hidden on
  the same tree, the control measured 56.3 / 55.0 / 82.8 fps — not faster than the
  visible after run 2 (59.5 / 57.0 / 85.4) — so the authored mesh has no
  measurable frame cost in this test; the variance is host drift, and the lighter
  option (b) was not required. Draws/primitives at the 8 m stand are +~7 draws
  and +~6k primitives over 334 (334 after: 230 draws / 725,397 prims; 337
  334-probe rerun: 237 draws / 731,381 prims).

Detailed over-budget lines: before/after relight had 1 frame over 22 ms (before
`max 22.86 ms`; after run 2 `max 24.68 ms` at relight frame 96); idle and pickups
had 0 frames over 22 ms in all runs. Full logs are under
`godot/build/qa/337/{before-perf,after-perf,after-perf-2,perf-hidden}/qa_331_perf.log`.

## 7. Record corrections (docs only)

- `docs/qa/334-open-affordances.md` §8: replaced the false "Blender is not
  installed on this machine" claim with the true reason (Blender was not on PATH
  and the portable toolchain copy went unchecked, leaving the builder defect
  unfixed), and noted the model was rebuilt in 337 and the capture probe fixed.
- `docs/qa/335-cut-11.64.md` §8: same correction for the 11.64 cut, keeping the
  cut's historical hidden-GLB state explicit and noting 337.
- `docs/qa/335-cut-11.64.md` §7: corrected the line counts to `meadow_world.gd`
  **+562 / −28**, `meadow_lanterns.gd` **+1 / −1**, commit total **+563 / −29**.
  Checked the other rows: the five pack-file rows match the 336 audit, and the
  other 334 commits are `4067a92` (`qa_334_places.gd` +136/−0, `.uid` +1/−0) and
  `f73a312` (`CHANGELOG.md` +1/−0, `HANDOFF.md` +2/−0, `MISSION_STATE.md`
  +3/−1, `docs/qa/334-open-affordances.md` +269/−0). Only the §7 line-count
  attribution sentence needed correction; no other file count was changed.

## 8. Could not prove / caveats

- No export or seal was made in 337, and the version stays `godot-alpha.11.64`;
  the sealed 11.64 pack still contains the 334 code-built bridge body, so this
  change is in the development tree for the next cut, not in the 11.64 EXE.
- No child or human playtest, controller/touch/ROG Ally run, audio listening, or
  motion review; the bridge was judged from the four 1280×720 stills and the
  capture probe stills. The far-bank still keeps the story vine leaf in the left
  foreground because it is an existing gameplay/story object.
- Perf is one warm run per side plus two after runs and one hidden-body control on
  a noisy host; the after numbers sit below the before baseline and host load
  differed. The hidden control shows no measurable authored-model cost, but there
  was no quiet-host A/B or GPU profile.
- The authored model was not inspected from a full turntable or underwater; the
  three-quarter capture still shows its side/arch/ramp, and the four required
  stills show approach, deck and far-bank views.
- `qa_334_places`, `qa_bridge_capture` and `qa_337_bridge` are probes outside the
  75-entry suite (the suite still contains `bridge_cross` and `reachability`,
  which both pass).
