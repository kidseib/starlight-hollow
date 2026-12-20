# Piece 475 — independent audit of 474 (Moss presence)

Branch `godot-development`. Start HEAD = origin = `2c4ddc6be4dff4466b146baa9dd9412bbecec76a`
(piece 474), tree clean. Read-only on the game: no code, asset, allowlist or doc
of 474 was edited. Only this record and a defect note in `HANDOFF.md` were
written. All evidence is in the git-ignored `godot/build/qa/475-audit/`
(suite, keeper probe runs, perf probe, story probe) and `godot/build/qa/475-work/`
(measure scripts, helper probes, exports, previews). No benchmark, threshold or
check was changed. Times below are UTC; commands ran on the user's Windows
desktop, AMD Radeon Graphics.

## Verdicts

| # | Item | Verdict |
|---|---|---|
| 1 | Model, builder, rebuild, atlas | PASS |
| 2 | Runtime placement, visual-only, animations | **FAIL** (placement defect: keeper stands on the arrival trail; hitbox comment false) |
| 3 | Voice, glyph 35, ids and positions unchanged | PASS WITH NOTE |
| 4 | Pack allowlist rows and next export | PASS |
| 5 | Credits, 474 record numbers, focused results | PASS WITH CORRECTION |
| 6 | Perf counters and the "noise" claim | PASS WITH CORRECTION |
| 7 | Full suite on the clean tree | PASS |

**Defect found (left for the next piece; recorded in `HANDOFF.md`):** the Moss
keeper is planted in the middle of the worn arrival trail, not beside it, and
the code comment that says she is clear of the lantern's hitbox is false at the
box corner. Details in item 2.

## 1. Model, builder, rebuild, atlas — PASS

Measured with my own parser (`475-work/measure_glb.py`, independent of 474's
`glb_measure.py`), on `godot/assets/models/moss-keeper.glb` at `2c4ddc6`:

- 63,240 bytes, SHA-256 `54c3440c60c93924b8c7a17b923994f9fd8ae137bfaf6a40013b491f4b23312d`
  (matches 474 and `ASSET_CREDITS.md`).
- GLB v2, generator `Khronos glTF Blender I/O v4.5.48`, JSON 1,404 B, BIN 61,808 B;
  `extensionsUsed`/`extensionsRequired` absent, `extensions` empty, no lights.
- Nodes (2): `Body` (mesh 0), `MossKeeper` (children [0]). Scenes (1): root `MossKeeper`.
- Meshes 1, primitives 1 (mode 4 triangles), material 0; material 1
  `MossKeeper atlas`, doubleSided, metallic 0, roughness 0.72, base colour texture 0;
  textures 1, samplers 1; animations 0, skins 0, cameras 0.
- Image 0: name `MossKeeper`, `image/png`, embedded bufferView, 1,450 bytes,
  SHA-256 `0d6a3eeb647dd5727e5d6b3a2f100d31207930b482c1c969e6759a4c7dab492d`,
  128×128, 8-bit, colour type 6 (RGBA). Same bytes as the extracted
  `assets/models/moss-keeper_MossKeeper.png` and as 474's
  `474-work/atlas_src/MossKeeper.png` (all three hashes equal).
- Position vertices 1,423; indices 7,410; triangles 2,470.
- Bounds (glTF, Y up): min (-0.3751, 0.0000, -0.3428), max (0.3751, 1.1497,
  0.3428); size 0.7502 × 1.1497 × 0.6855 m (Blender axes as 474 wrote:
  x −0.375..0.375, y −0.343..0.343, z 0.000..1.150).
- Builder `godot/tools/build_moss_keeper.py`: 10,772 bytes, SHA-256
  `4b823e6dd19c203ab8c55b8b3113ff901fba9d54ad860c18dc160826e82179d2` (matches).
  It imports only `puffs_454_lib.py` helpers; the atlas is painted in code from
  a hex palette (no file, font or image is read) and every mesh part is built
  by code calls. So no third-party mesh, texture or CC0 pack piece is referenced
  by the builder (that is a statement about the script; see Not proven).
- Rebuild: copied `build_moss_keeper.py` and `puffs_454_lib.py` to a temp tree
  `C:\Users\error\freebuff\projects\audit475-tmp\godot\tools\` and ran the main
  repo's `.toolchain/blender-4.5.3-windows-x64/blender.exe -b --python ...`.
  Blender printed `MOSS474 tris=2470 verts=1430 bounds=[-0.375..0.375,
  -0.343..0.343, 0.000..1.150]`, exit 0. Output GLB 63,240 bytes, SHA-256
  `54c3440c…b23312d`; atlas 1,450 bytes, SHA-256 `0d6a3eeb…7dab492d`.
  `cmp` says both are **byte-identical** to the repository files. Claim of
  byte-identical rebuild: yes, from this tree's builder scripts with Blender
  4.5.3. (Evidence: `475-work/glb_measure_475.txt`, `475-work/rebuild_blender.log`.)

## 2. Runtime placement, visual-only, animations — FAIL (placement defect)

What is true (code read + runtime reads in `475-audit/moss-run1..3`):

- Diff vs `135c695d`: `island_runtime.gd` +18 lines (one `MOSS_KEEPER` preload
  and the `if id == "meadow"` block in `_add_zone_lantern`), `zone_lantern.gd`
  +9 lines (two fields and the idle block at the top of `tick()`). Nothing else
  in game code changed. No light, collider, ZapTarget, prompt, glyph target,
  save key, quest hook or voice trigger was added: none appears in the diff;
  `content.json`, `quests.json`, saves and `ZONE_LANTERNS` are unchanged; the
  GLB has 0 lights and no physics nodes; the runtime keeper children are
  `["MossKeeper"]` (Node3D) with one `Body` MeshInstance3D, one surface, one
  material, 2,470 tris, one textured surface; no CollisionObject3D exists under
  the keeper. It cannot be hit or block walking.
- Reduced motion: `zone_lantern.gd:237-242` reads
  `child.get("reduced_motion")` and zeroes both terms. I exercised the real
  `ZoneLantern.tick()` in a headless harness (`475-work/reduced_motion_475.gd`,
  stub child with the `reduced_motion` property, keeper home (0.7721, 0,
  -0.9214), 600 ticks at 1/60 s): normal — `rot_z` abs max 0.03500 rad,
  `position.y` span −0.01200..+0.01200 (exactly the code constants);
  after setting `reduced_motion = true` — next tick `rotation.z = 0.0`,
  `position.y = home.y`; over the next 601 ticks abs max rotation 0.00000000 and
  y drift 0.00000000; toggling back resumes motion. The explorer property
  exists (`godot/player/explorer.gd:89`) and the HUD settings write it
  (`godot/ui/hud.gd:892, 1095`).
- Lantern visual clearance: the keeper mesh's nearest vertex to the lantern's
  vertical axis is 0.831 m (foot at y 0.022). Lantern posts/rings: post radius
  0.09, base ring radius 0.30, orb radius 0.34 at y 1.72, brass top radius 0.40
  at y 1.98, halo radius 0.62 at y 1.72 — all above the keeper's top (1.15 m)
  except the post/ring, which are ≥0.37 m clear. The lit ground pool (radius
  2.4 m, flat at +0.04 m) reaches under the keeper as it already does under
  the whole area. No visible mesh clip.
- Spawn: 45.28 m from the keeper. Cameras at the fixed stands (from three
  identical probe runs): TP (-28.6362, 3.5904, -11.2234) 5.5 m away, FP
  (-25.7460, 0.3541, -10.0706) 2.49 m away, approach (-30.3941, 3.0912,
  -12.5771) and side (-29.1890, 3.5163, -7.1814) further. No camera clip.

Defect A — the keeper stands on the arrival trail (fails "does not clip the
path"):

- `godot/world/adventure/island_runtime.gd:3841`
  `keeper.position = side * 1.15 + toward_child * 0.35` uses the straight
  arch→spawn line. The worn trail is not that line: `IslandPaths.build`
  (`godot/world/adventure/island_paths.gd`) draws the Meadow route spawn
  (0, 30) → Grove portal (-30, -16) with `bow = 2.151` towards the same `side`
  vector. At the keeper's position the bowed trail centre is 0.026 m from the
  keeper's axis, and all 24 samples on a circle of radius 0.51 m around the
  keeper are inside the ribbon. I built the real ribbon with
  `IslandPaths._ribbon` on flat ground (xz is unaffected by height):
  point-in-ribbon at the keeper gives interpolated alpha **0.998** (fully
  worn trail); the lantern base gives alpha 0.057 (trail edge; that part is
  pre-existing, not 474). Evidence: `475-work/trail_check_475.txt`,
  `475-work/trail_point_475.txt`.
- Effect: the keeper is planted in the middle of the only worn trail leading
  from the Meadow spawn to the Grove arch; a child walking that trail walks
  through her model (she has no collider, so she does not block walking). The
  474 record calls her "beside the lantern post on the arrival side of the
  path"; the stills show her on/at the trail edge with the trail passing under
  the lantern post beside her.
- Suggested fix for the next piece (not applied here): place her on the other
  side of the lantern from the bowed trail (e.g. `-side * 1.15 + toward_child *
  0.35`, which is ≥2.3 m from the trail centre there) or subtract the route
  bow, then re-check the facing and the ZapTarget below.

Defect B — the "clear of the lantern's hitbox" comment is false at the corner:

- `island_runtime.gd:3833-3834` says `clear of the lantern's hitbox (1.6 x 1.9
  x 1.6)`. The lantern `ZapTarget` box is 1.6 × 1.9 × 1.6 centred at local
  (0, 1.72, 0), so x,z ∈ [−0.8, 0.8], y ∈ [0.77, 2.67]. The keeper origin is
  at local (0.772, 0, −0.921): inside the x half-extent by 0.028 m, outside z
  by 0.121 m; **12 unique keeper vertices** (the hood top around y ≈ 0.86) lie
  inside the box corner, deepest 0.082 m inside (a vertex at (0.659, 0.855,
  −0.718)). No functional harm (the keeper has no collider; the lantern still
  lights), but a zap ray aimed through that corner of the keeper's hood can
  still count as aiming at the lantern. Evidence: `475-work/geometry_475.txt`.
  Fix: either accept and correct the comment/record, or keep the whole keeper
  mesh ≥ 0.8 m + mesh radius from the lantern in x and z.
- Note: the stills and runtime read confirm the rest of 474 §3.1/§3.3
  (keeper present, bounds_size (1.018, 1.168, 1.035) at (-23.77, -1.28, -8.55);
  474 wrote 1.167 for y; the 1 mm difference is the breath phase).

## 3. Voice, glyph 35, ids and positions — PASS WITH NOTE

`git diff --name-status 135c695d..HEAD` has exactly 15 files: `CHANGELOG.md`,
`HANDOFF.md`, `MISSION_STATE.md`, `docs/qa/474-moss.md`, `godot/ASSET_CREDITS.md`,
`godot/assets/models/moss-keeper.glb` (+`.import`), `moss-keeper_MossKeeper.png`
(+`.import`), `godot/tools/build_moss_keeper.py`, `godot/tools/qa/qa_474_moss_views.gd`
(+`.uid`), `godot/tools/qa/windows/pack_allowlist.txt`,
`godot/world/adventure/island_runtime.gd`, `godot/world/adventure/zone_lantern.gd`.
There is no diff in `godot/world/adventure/content.json`, `quests.json`,
`godot/assets/adventure_voice/`, `preload.txt` or `docs/VOICE.md`. So no existing
id, position, puzzle, quest, save key or voice trigger moved; only the two
runtime files and the new asset changed.

- 12 Moss clips: 6 opening (`story-open-one` … `story-open-five`,
  `story-first-wick`) and 6 lantern lines (`moss-light-meadow`,
  `moss-leave-meadow`, `moss-light-grove`, `moss-leave-grove`,
  `moss-light-hollow`, `moss-leave-hollow`). All 12 `.ogg` files exist,
  `preload.txt` lists all 12, `docs/VOICE.md` speaker table names Moss =
  `am_fenrir` for them and lists 11 rows (it omits `moss-leave-hollow`, the
  pre-existing doc gap 474 already noted). Unchanged.
- Glyph 35 = `moss`. `grove-bramble` (Grove, puzzle at [31.6137, 0.3397,
  14.0505]) keeps choices moss/milk/mud with glyphs 35/36/37 and answer
  ["moss"]; `hollow-moon-word` (Hollow, station at [-18, -1.362, 28]) keeps
  choices moon/moth/moss with glyphs 168/169/35 and answer ["moon"]. Unchanged.
- Note (record scope, not a regression): glyph 35 is also a choice in three
  more Hollow lessons: station `hollow-lantern-pattern` ([-28, -1.009, 8]),
  puzzle `hollow-moth-word` ([-10, -0.44, -10]) and puzzle `hollow-moon`
  ([-14.9605, -1.4126, 18.285]). The 474 record names only two of the five
  uses of glyph 35; all five are unchanged.

## 4. Pack allowlist and next export — PASS

- `godot/tools/qa/windows/pack_allowlist.txt` now has 2,250 lines. New rows:
  538 `.godot/imported/moss-keeper.glb-2c186562540df93bb59683296b5e11c0.scn`,
  539 `.godot/imported/moss-keeper_MossKeeper.png-b01a95c4be074f9c7e55d1b237d00d4c.ctex`,
  1970 `assets/models/moss-keeper.glb.import`, 1971
  `assets/models/moss-keeper_MossKeeper.png.import`. `LC_ALL=C sort -c` passes
  (the file is in C-sorted order).
- The two hash suffixes equal `md5("res://assets/models/moss-keeper.glb")` =
  `2c186562540df93bb59683296b5e11c0` and
  `md5("res://assets/models/moss-keeper_MossKeeper.png")` =
  `b01a95c4be074f9c7e55d1b237d00d4c` (same scheme as `paper-boat.glb` =
  `9142120a8b1672ff371350ffb6ec9db2`), so a fresh import on another machine
  produces the same names. Both files exist in `godot/.godot/imported/` and both
  `.import` files name the same destinations in `[remap]`/`[deps]`. Only `.md5`
  sidecars exist beside them, and those are not packed (11.77 packed none).
- Decisive test: I ran `Godot_v4.7.2-stable_win64_console.exe --headless --path
  godot --export-pack "Windows Desktop" build/qa/475-work/export475.pck`
  (exit 0, 102,030,800 bytes, a standalone PCK in the ignored evidence folder; no
  EXE, no embed, no version change) and parsed its directory with the same rule
  as `check_pack.ps1` (`475-work/check_pck_475.py`): GDPC format 4 engine 4.7.2,
  entries **2,250**, allowlist 2,250, **unexpected=0 missing=0 forbidden=0
  duplicates=0**; the four keeper entries are exactly the four new rows. So the
  next export would **not** be refused for any new file. (No full EXE export was
  run for this audit.)

## 5. Credits, 474 numbers, focused results — PASS WITH CORRECTION

- `godot/ASSET_CREDITS.md` "Project-generated Moss keeper presence (piece 474)"
  matches my measurements: builder 10,772 B and SHA, GLB 63,240 B and SHA,
  2,470 tris / 1,430 source verts / 1,423 GLB position verts, 2 nodes / 1 mesh /
  1 primitive / 1 material / 1 image / 0 animations/skins/cameras/lights, atlas
  1,450 B and SHA, MIT copyright 2026 kidseib2 (`LICENSE` and
  `godot/licenses/MIT-StarlightHollow.txt`), Blender 4.5.3, no third-party mesh
  or texture in the builder. The "no Light3D is added (the lantern is paint
  only)" claim is confirmed (GLB has no lights; runtime node read has none).
- `docs/qa/474-moss.md` numbers that match my measurements: builder, GLB, atlas,
  node/mesh/material counts, triangles, vertices, bounds (Blender axes), runtime
  read (`present=true root=MossKeeper meshes=1 surfaces=1 tris=2470 materials=1
  textured_surfaces=1 children=["MossKeeper"]`), lantern (-24.54, -1.27, -7.62)
  and keeper (-23.77, -1.28, -8.55), the before-run reads in §3.2 and the
  before camera positions (from the 474 before log).
- Corrections to the 474 record:
  1. §3.2 table, neutral TP primitives: 1,121,128 in 474; my three runs all
     read **854 / 1,121,104 / 1,158** (same draws 854 and objects 1,158).
  2. §3.2 table, side view: 474 has 526 / 831,197 / 623 after and 524 /
     727,351 / 621 before; my three runs all read **525 / 729,821 / 622** at the
     identical camera (-29.1890, 3.5163, -7.1814). The 474 side number is not
     reproduced; see item 6.
  3. §3.2 interpretation of the primitives counter: see item 6 (the model's own
     delta is exactly +2,470; the counter also carries unrelated ±400 and
     ~1,300 scene variation).
  4. §2.2 placement: the keeper is on the arrival trail and not clear of the
     lantern's ZapTarget box corner (item 2); the record's "beside the ...
     path" wording is not accurate.
  5. §1/§3.4 glyph scope: glyph 35 is used in five lessons, not two (item 3).
- Focused results, my own runs on `2c4ddc6`:
  - `qa_458_flicker.gd`: 63 PASS / 0 FAIL, 0 failures, exit 0, 47 s (in my
    suite run, `475-audit/flicker.log`; 474 ran it as a windowed scenario in
    63 s; the count and result match).
  - `qa_175_story.gd` (windowed scenario, `475-audit/story/`): 20 PASS,
    21 checks, **1 failure**, exit 1 — `FAIL: the probe reached its own end (no
    script error aborted it)`, 12 s. Same as 474's before and after logs
    (`474/focused/story`, `story-old`): the voice checks pass (7 lanterns, 19
    story clips, ≤12 words, owner relight line, leaving line once); the one
    failure is the pre-existing probe-end check.
  - headless smokes (`475-work/smoke/`): `island_hours_smoke` 290 PASS / 0 FAIL
    exit 0; `quest_smoke` (`--fixed-fps 60`) 78 / 0 exit 0; `opening_smoke`
    48 / 0 exit 0. All match 474.

## 6. Perf counters and the "noise" claim — PASS WITH CORRECTION

Conditions (same as 474): AMD Radeon Graphics, D3D12 api 12_0, window
1280×720, `forward_plus`, warm 12 frames, HUD hidden, `import_dir=true`, fresh
temp save, runtime zone cache cold, one local Windows desktop, same machine.
Not measured: frame time or FPS.

My runs of `qa_474_moss_views.gd` (three runs, `475-audit/moss-run1..3/`),
identical to the digit in all three runs, camera TP (-28.6362, 3.5904,
-11.2234):

| view | my 3 runs (draws / prims / objects) |
|---|---|
| neutral TP (keeper hidden) | 854 / 1,121,104 / 1,158 |
| moss TP shown | 855 / 1,124,846 / 1,159 (+1 / +3,742 / +1) |
| moss FP | 791 / 1,090,776 / 1,084 |
| moss approach TP | 889 / 1,236,942 / 1,209 |
| moss side TP | 525 / 729,821 / 622 |

Custom interleaved probe (`475-work/perf_475.gd`, output
`475-audit/perf475/perf_475.log`), same stand and a camera that never moves
(-28.6363, 3.5902, -11.2235 in every read, `cam_moved_pairs=0`):

- 16 consecutive hidden frames: exactly 854 / 1,122,304 / 1,158 every frame
  (draws span 0, prims span 0).
- 8 hidden/shown pairs 12 frames apart: draws +1 in 7/8 pairs (one pair 0),
  objects +1 in 7/8, **primitives +2,470 in 7/8 pairs and +2,070 in one**.
- 4 hidden/shown pairs with `cast_shadow` set OFF on the Body: **+2,470
  primitives, +1 draw, +1 object in 4/4 pairs** — shadow casting does not
  change the counter.
- Across the run the hidden reads themselves moved between states: 854 /
  1,122,304 / 1,158, 854 / 1,122,376 / 1,158, and 855 / 1,122,776 / 1,159
  (+400 primitives, +1 draw, +1 object appearing and disappearing), and the
  shown reads moved 1,124,846 ↔ 1,125,246 with that same +400. Body mesh:
  one surface, `cast_shadow=1`, `lod_bias=1.0`, no visibility range, AABB size
  (0.750, 1.150, 0.686).

What this means for 474's claims:

- Reproduced exactly: TP 855 / 1,124,846 / 1,159; FP 791 / 1,090,776 / 1,084;
  approach 889 / 1,236,942 / 1,209; TP draw and object +1 for the keeper; the
  one mesh / one material node read.
- Corrected: the TP neutral primitives in the 474 probe are 1,121,104 in my
  three runs (474 wrote 1,121,128), so its neutral-to-shown +3,718 is
  **2,470 (the model) + 1,248 (a time-varying scene element)**, not all
  "noise". When hidden and shown are sampled within the same counter state, the
  keeper's primitives delta is exactly **2,470**, which is exactly the 2,470
  triangles of its single mesh. The +400 draw/object/primitive transient is also
  not the keeper.
- Corrected: the 474 side-view +103,846 (526 / 831,197 / 623 vs 525 / 729,821 /
  622 here) is not reproduced; my three runs give the lower value at the same
  camera. A single 2,470-triangle mesh cannot move primitives by ~100k — that
  jump was a scene-counter transient in that capture, not model cost, and the
  474 core point there (not model cost) stands, but its recorded side numbers
  are not stable. The before-run side 524 / 727,351 / 621 is close to my shown
  525 / 729,821 / 622 (one draw, 2,470 prims and one object difference).
- Real keeper cost at this stand: **+1 draw call, +1 object, +2,470 primitives**
  for one visible mesh / one material; the primitives counter is not pure
  noise, it is deterministic per state, but unrelated scene elements add
  +400/+1/+1 transients over time and a ~1.2k offset showed up in the 474
  probe's neutral read. No frame-time claim follows from any of these counts.

## 7. Suite — PASS

`powershell -NoProfile -ExecutionPolicy Bypass -File
godot/tools/qa/windows/qa.ps1 -Out build/qa/475-audit` on the clean committed
tree `2c4ddc6be4dff4466b146baa9dd9412bbecec76a` (tree clean, 0 changes before
and after):

- suite run 2026-12-20 09:32:55 UTC
- `commit=2c4ddc6be4dff4466b146baa9dd9412bbecec76a`
- `tree=clean`
- `entries=91`
- `pass-lines=4455`
- `fail-lines=0`
- `exit=0`
- `verdict=SUITE PASSED`
- only expected crash: `guard_fixture (expected loud crash: exit=1
  failures=2)`. `flicker` 63 checks / 0 failures. Relevant entries 0 failures:
  `island_hours`, `opening`, `quest`, `quest_campaign`, `mossy_puff`,
  `zone_puffs`, `flicker`. Matches the 91 / 4,455 baseline; no check weakened
  or re-baselined. Evidence: `godot/build/qa/475-audit/suite-summary.txt`,
  `godot/build/qa/475-suite-console.log`.

## What is not proven

- No real-time watch of the sway or breath (checked by direct `tick()` calls in
  a headless harness and code read). No human, child, controller, pad or touch
  playtest; no frame time or FPS measured.
- The trail ribbon test used the real `IslandPaths._ribbon` on flat ground
  (xz, bow, width and alpha are exact; vertex heights are not terrain heights).
- The reduced-motion harness used a stub child node with the `reduced_motion`
  property, not the HUD settings toggle in a live session (the wiring is read
  in `hud.gd`).
- The pack check used `--export-pack` to a standalone PCK in the ignored build
  folder, not an EXE export/embed/boot; no export or seal was made.
- Rebuild determinism is shown on this machine with Blender 4.5.3; no claim for
  other Blender versions. "No CC0 base / no third-party texture" is verified
  from the builder script contents (no external file is read, the atlas is
  painted in code); the author's reference material cannot be audited from the
  repo.
- Perf counters are one stand, one GPU, one resolution (1280×720), one hour
  (opening), no frame timing; no other stand/resolution/GPU was measured.
- Stills: I viewed the after stills of 474 and my own run-1 stills (TP,
  approach, side previews); I did not view `moss-fp`, the before stills, or the
  neutral-only frame in this audit.
