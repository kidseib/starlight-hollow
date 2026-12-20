# Piece 466 — Tally counting wheel rebuild, and eight 465 audit corrections

Branch `godot-development`. Start HEAD = origin = `18631d5` (piece 465 audit),
tree clean. No export was made. All numbers below are measured in this piece;
no frame-time or FPS claim is made.

Tooling: evidence-only `godot/tools/qa/qa_466_wheel_views.gd` (fixed-stand
stills and draws/prims/objects, not in the suite), evidence-only
`godot/tools/qa/qa_466_puff_probe.gd` (correction 8, not in the suite),
`godot/tools/qa/qa_falls_wheel_capture.gd` (the wheel probe),
`godot/tools/qa/qa_458_flicker.gd` (guard), `godot/tools/qa/dump_458_geometry.gd`
+ `godot/tools/zfight_scan_458.py`. Evidence is under the git-ignored
`godot/build/qa/466-work/` (`before/`, `after/`, `wheelprobe/`,
`flicker/`, `puff_probe.log`, `focused.log`, `island_hours.log`,
`quest_smoke.log`, `dump.log`, `dump/`, `scan.log`, `scan.txt`,
`glb_measure.py`) and the full suite is in `godot/build/qa/466`. The
`18631d5` probe and guard run logs are not kept in `466-work/`; the 469 audit
reproduced the old-tree probe runs in `godot/build/qa/469/`.

## 1. What the wheel did before (start HEAD `18631d5`)

Read first: `godot/world/adventure/counting_wheel.gd`,
`godot/world/adventure/island_quest.gd`, `godot/world/adventure/quests.json`,
`godot/world/adventure/landmark_art.gd`, `godot/tools/build_falls_wheel.py`, the
GLB `godot/assets/models/falls-wheel.glb`, and
`godot/tools/qa/qa_falls_wheel_capture.gd`.

The Falls quest is `falls-wheel-repair` ("The Counting Wheel", `kind: "wheel"`).
There is no free-turning dial: the child's interaction is **find and fit three
numbered paddles in order**. Paddles `falls-paddle-one` / `-two` / `-three`
(label 1/2/3, glyph 54/53/55) lie around the Falls. The child zaps a paddle to
carry it and zaps the stand's `ZapTarget` (a `ZapTarget` on `QuestTarget` at
(0, 0, 18), size 2.2 × 2.2 × 1.3, at y 1.15) to fit it. `QuestRules.accepts`
requires `order == placed.size() + 1`; a skipped number returns the paddle,
plays the hint line and the fumble reaction, sets `jam = 0.9` and calls
`wheel.show_progress(placed, true)`. Placing all three completes the quest:
channel water shows, the stand rotor spins, the landmark mill wheel turns, the
sluice can open, 6 sparkles are paid and `cue.emit("win")` fires. Placing a
paddle fires `cue.emit("place")`. There is no wheel-specific sound clip; the
only audio is those existing quest cues and the hint line. Target, prompt
("Find paddle N" / "Fit paddle N to the wheel"), objective text, save keys,
sluice, reward and spawn positions are unchanged by this piece.

What the stand (`counting_wheel.gd`) built before:

- A procedural frame (no GLB, no colliders in this file): slate plinth
  2.96×0.19×1.28 and mortar top, two slate piers at x ±1.23, oak columns with
  endgrain braces and brass orbs, oak top beam; `RenderStyle.blob_shadow`.
- A rotor at (0, 1.45, 0.10): two oak rings (r 0.86), a brass ring (r 0.67) and
  a brass hub orb, eight spokes with oak heads and brass studs, and three paddle
  mounts at `PI + TAU·i/3` with brass brackets. `fit_paddle` adds the paddle GLB
  to mount `order - 1` at scale 0.54.
- A slate row 1.76×0.46×0.18 at y 0.51 with three plaques 0.39×0.34×0.07 at
  x −0.52/0/0.52. The plaque **itself** changes colour: waiting `#8da4a2`,
  next `#ffdc83` (glow 0.2), placed `#7ce0c5` (glow 0.16), refused `#ff9876`
  (glow 0.26). The number is the untinted glyph at width 0.30 (cream fill with
  a navy outline): cream on pale grey-teal or on the gold/green fills is low
  contrast at the child's stand (see `before/wheel-fp.png`).
- No pointer or notch, no tick or cross, no ease, no settle, no stop alignment.
  `tick` only adds `delta * 0.94` rad/s to the rotor angle once `complete` and
  not calm (starting immediately), and adds `sin(time*34)·0.075` rad wobble
  while refused. So fitting a paddle does not move the rotor at all; the wheel
  only turns after the repair; the wrong cue is the orange plaque plus the
  wobble; the right cue is the green plaque; reduced motion holds the rotor.

The landmark mill wheel `falls-wheel.glb` (behind the stand, built by
`build_falls_wheel.py` in Blender 4.5.3): 11 meshes (7 static + 4 rotor),
12 nodes, 28,168 triangles, 45,116 GLB position vertices, 7 materials,
1,624,508 bytes, SHA-256
`1db02e577f9b557da2813a41093e2f072453de8313f27b67e9d8925f2d45374a`.
Its rotor rest angle is 0.18 rad and it turns only after the repair. It had no
numbers, tally marks or pointer. Two checks pinned 11 meshes:
`tools/qa/qa_falls_wheel_capture.gd:21` and `tests/island_hours_smoke.gd:343`.

## 2. What changed

### 2.1 `godot/world/adventure/counting_wheel.gd` (stand)

- **Readable stops.** The row is now 2.02×0.66×0.20 at y 0.60 (was 1.76×0.46×
  0.18 at y 0.51); the bottom stays seated on the base at y 0.27. Each stop has
  a state-coloured plaque frame 0.56×0.50×0.08 at z 0.12 (same four colours and
  glow values as before, buried 20 mm into the board) and a **cream face** card
  0.46×0.40×0.045 at z 0.155 (`#fff3d4`). The numeral is the same glyph at
  width 0.30 → **0.48** at z 0.181, tinted dark ink `#2b2d48` via
  `Sprite3D.modulate`, so every numeral is dark on light in all four states.
  The glyph target and its `catalog.glyph(...)` source are unchanged.
- **Pointer / notch.** An oak rail 1.46×0.08×0.14 sits on the row top
  (local y 0.30, z 0.05) and carries a brass-gold diamond notch
  0.15×0.15×0.06 (rotated 45°) with a cream knob, at row local
  (x of chosen stop, 0.345, 0.145). It slides to the chosen stop's x with a
  0.24 s cubic ease in/out. Chosen stop = `clamp(placed_count, 0, 2)`.
- **Right cue.** A green tick mark (two bars, `#3fbf7f`, glow 0.35) appears on
  the top-right of each placed plaque and stays. The green plaque frame stays
  as before. Text/voice and `cue.emit("place")` are unchanged.
- **Wrong cue.** An orange cross (two 0.24 m bars, `#ff7a4d`, glow 0.42) shows
  over the chosen plaque while `refused` is true (the existing 0.9 s jam). The
  orange frame and wobble stay as before. Hint line and fumble reaction are
  unchanged.
- **Turning well.** Each fit turns the rotor **one stop** (for three stops,
  −120°) so the next empty mount comes to the bottom in front of the row:
  cubic ease in/out over `TURN_TIME = 0.34 s`, then a settle oscillation
  `−0.05 rad · sin(2πt)·(1−t)·e^(−2.5t)` over `SETTLE_TIME = 0.30 s` that ends
  at exactly the stop angle. Rest angle is `−TAU·stop/3`; the first
  `show_progress` (load / restored save) snaps to the stop, and `tick` under
  reduced motion snaps non-complete motion to the stop (no animation). After
  the third paddle the rotor is already on stop 2; `complete` then ramps spin
  speed from 0 to 0.94 rad/s over `SPIN_RAMP = 0.40 s` instead of jumping to
  speed. Reduced motion still holds the restored rotor (`quest_smoke` check
  passes). No audio was added; the existing quest cues stay in step with the
  fit (tick + green frame + turn start) and completion (spin + channel + "win").
- Unchanged: frame footprint, base, piers, columns, beam, rings, spokes, mount
  brackets, paddle fit position, channel geometry and `channel.visible`, the
  `show_progress(placed_count, refused := false)` signature, `plaques`,
  `mounts`, `rotor`, `channel` members, `fit_paddle`, and all of
  `island_quest.gd` (colliders, target, prompt, objective, rules, counts, win
  condition, interaction). Gamepad, touch and first/third-person input all use
  the same unchanged `ZapTarget` zap path.

### 2.2 `godot/tools/build_falls_wheel.py` → `falls-wheel.glb` (mill wheel)

The authored landmark wheel gains a tally dial on its near face:
a cream torus (major 0.735, minor 0.062, material `Tally cream`) between the
brass inner band and the oak near rim, twelve bold ink bars (one per bucket,
material `Tally ink`), and a fixed dark notch `TallyPointer` + brass mount
hanging from the head beam down to the dial. The dial and marks merge into
`WheelRotor` (so they turn with the wheel); the notch is static. Old and new:

| | old `18631d5` | new |
|---|---:|---:|
| meshes (mesh nodes) | 11 (7 static, 4 rotor) | **14** (8 static, 6 rotor) |
| nodes | 12 | 15 |
| triangles | 28,168 | **31,568** (+3,400) |
| GLB position vertices | 45,116 | **50,933** (+5,817) |
| materials | 7 | 9 (+`Tally cream`, `Tally ink`) |
| animations / skins / cameras | 0 / 0 / 0 | 0 / 0 / 0 |
| bytes | 1,624,508 | **1,819,212** (+194,704) |
| SHA-256 | `1db02e57…5f2d45374a` | `af3249bb990c97cc2eac43269716d11ddfc1a13d108f83390ee8bac5ce95efde` |

Measured with a GLB JSON/accessor parse (`glb_measure.py`, both files).
The old file is recovered from `git show 18631d5:godot/assets/models/falls-wheel.glb`.

### 2.3 Re-baselined pins

- `godot/tools/qa/qa_falls_wheel_capture.gd:21`: `wheel_meshes == 11` →
  `== 14`, message "merged to 14 meshes". Old number 11, new number 14.
- `godot/tests/island_hours_smoke.gd:343`: the same 11-mesh pin for the same
  landmark wheel in the suite → 14, same message. Both checks still require an
  exact equality; no check was weakened. (The brief named the probe pin; this
  is the other copy of the same pin and would otherwise fail the suite.)

## 3. Evidence

### 3.1 Stills (fixed camera, child's stand)

`qa_466_wheel_views.gd` run via `qa.ps1 -Scenario`, windowed, AMD Radeon
Graphics, D3D12 API 12_0, 1280×720, forward_plus, warm = 12 frames per read,
HUD hidden, engine capture. Before = detached worktree `.worktrees/466-old` at
`18631d5` with the same probe copied in; after = this tree. Same stand:
(0.00, 1.39, 22.40), aim (0.00, 1.38, 18.00); third-person camera
(0.8500, 5.8027, 25.6303), first-person camera (0.0000, 2.8053, 22.4000),
identical in every before and after read (printed `V466_STILL`). 10 stills
each in `466-work/before/` and `466-work/after/`: `wheel-tp`, `wheel-fp`,
`wheel-tp-fit1`, `wheel-fp-fit1`, `wheel-tp-refused`, `wheel-fp-refused`,
`wheel-tp-fit2`, `wheel-tp-complete`, `wheel-fp-complete`, `mill-tp`.

- The probe drives the quest through its own handlers
  (`quest._on_item_zapped(id)` then `quest._on_target_zapped()`), the same
  path the ray uses; the wrong-fit stills use paddle 3 while 2 is next.
- The refusal stills **extend the jam to 4.0 s** (`quest.jam = 4.0`) because
  the engine capture waits 0.5 s; play keeps the 0.9 s jam. This is printed in
  the log (`V466_NOTE`).
- I viewed downscaled and cropped copies of `wheel-fp` and `wheel-tp` (before
  and after), `wheel-fp-fit1`, `wheel-fp-refused`, `wheel-fp-complete`,
  `wheel-tp-fit2`, `wheel-tp-complete`, `wheel-tp-refused` (before) and
  `mill-tp` (before and after). Not viewed: `wheel-tp-fit1` (after),
  `wheel-fp-fit1`/`wheel-fp-refused`/`wheel-fp-complete` (before),
  `wheel-tp-complete` (before). In the viewed stills the before plaques show
  pale glyphs on grey/gold/teal plates that are hard to read; the after plates
  are cream with dark 1/2/3, the gold diamond notch sits over the chosen plate,
  the placed plate shows a green tick, the refused plate an orange cross with
  the notch, and the completed row all green with ticks and the channel water.
  The mill wheel shows the cream dial ring with dark marks behind the stand.
  A single frame cannot show the turn, ease or settle; those are proven only by
  the script checks (`quest_smoke`) and the code path, not watched in motion.

### 3.2 Draws / primitives / objects at the fixed stand

Same run and camera as §3.1; read from
`RenderingServer.get_rendering_info` after each capture. GPU AMD Radeon
Graphics, D3D12 API 12_0, 1280×720, forward_plus, HUD hidden. Cache: the main
tree uses its warm `.godot` import cache (`import_dir=true`), the old worktree
was imported fresh at the start of its run; runtime zone cache is cold per run
(fresh save per process). Runs are separate processes, so the ±1–2 draw spread
of earlier pieces can apply.

| read | before draws / prims / objects | after draws / prims / objects | delta |
|---|---:|---:|---:|
| third person, neutral | 569 / 826,790 / 700 | 576 / 830,538 / 709 | +7 / +3,748 / +9 |
| first person, neutral | 535 / 817,669 / 663 | 542 / 821,417 / 672 | +7 / +3,748 / +9 |
| third person, one fitted | 570 / 827,018 / 704 | 579 / 830,790 / 715 | +9 / +3,772 / +11 |
| third person, refused | 572 / 827,930 / 707 | 581 / 831,390 / 719 | +9 / +3,460 / +12 |
| third person, two fitted | 569 / 827,102 / 709 | 578 / 830,898 / 722 | +9 / +3,796 / +13 |
| third person, complete | 574 / 827,764 / 720 | 583 / 831,584 / 735 | +9 / +3,820 / +15 |
| mill wheel view (third person) | 576 / 829,447 / 721 | 586 / 833,603 / 737 | +10 / +4,156 / +16 |

Live `CountingWheel` mesh instances: neutral 57 → 71, one fitted 62 → 76, two
fitted 67 → 81, complete 72 → 86 (the 3 paddles add 5 meshes each); sprites
3 → 3. The +14 meshes at neutral are the 3 cream faces, 6 tick bars, rail,
notch, pointer knob and 2 cross bars. Draws and objects repeat between the two
after captures; primitives move by up to about 2 k between runs as scenes
settle (the first after capture read 832,630 prims at the neutral TP stand,
the final one 830,538), so the primitive delta has a run spread of that size.
The extra draws/primitives are real and small; no frame-time was measured.

### 3.3 Wheel probe and flicker guard (my tree and `18631d5`)

`qa_falls_wheel_capture.gd` via `qa.ps1 -Scenario` (windowed, same GPU):

| tree | probe file | result |
|---|---|---|
| this tree | updated (14-mesh pin) | 54 check(s), 3 failure(s), exit 1, 36 s |
| `18631d5` worktree | own (11-mesh pin) | 54 check(s), 3 failure(s), exit 1, 35 s |
| `18631d5` worktree | updated (14-mesh pin) | 54 check(s), 4 failure(s), exit 1, 35 s |

The three failures are the same on both trees and pre-exist this piece:
"Wick's bench line plays on the voice channel with its exact caption",
"The Last Drop found line is captioned" and "the probe reached its own end"
(the caption/voice checks do not pass under the windowed dummy-audio scenario
run). The updated probe **fails** on `18631d5` with
"the authored wheel is merged to 14 meshes (got 11)" and **passes** on this
tree with "(got 14)". Every wheel-path check passes on this tree: the authored
wheel is 14 meshes, the ordinary ray collects and fits paddles 1–3, the
counting wheel repairs through normal interaction, the repaired mill wheel
turns, reduced motion stills it, and the Last Drop/ledger/reload checks pass.

`qa_458_flicker.gd` (63 checks, including the CountingWheel child-mesh pair
check at 25 cm² floor and the rotor oak/paddle check) via
`qa.ps1 -Scenario`:

| tree | result |
|---|---|
| this tree | **63 check(s), 0 failure(s)**, exit 0, 61 s (`466-work/flicker/`) |
| `18631d5` worktree (current guard copied in) | **63 check(s), 0 failure(s)**, exit 0, 122 s |

The guard passes on both trees: `18631d5` already contains the 464 fixes, and
the rebuilt stand and GLB add no failure. Note the guard's rotor check covers
only `Rotor_Mill_oak` vs `Rotor_Sawn_paddle`; the new `Tally cream`/`Tally ink`
surfaces are not named by a guard check.

Focused headless checks on this tree: `island_hours_smoke.gd` 290 PASS / 0
FAIL, exit 0 (`island_hours.log`); `quest_smoke.gd` 78 PASS / 0 FAIL, exit 0
(`quest_smoke.log`), including "Refusal marks the next numbered plaque",
"Numbered paddles repair the counting wheel", "Reduced motion keeps the
restored wheel still", "The restored wheel visibly turns" and "Returning
reconstructs the restored wheel and channel".

Geometry scan after the rebuild (`dump_458_geometry.gd` +
`zfight_scan_458.py`, `466-work/scan.txt`): see §5.

## 4. Part B: eight corrections from `docs/qa/465-audit.md` §9

Text only except `godot/ASSET_CREDITS.md` (correction 2), which must change.

1. `docs/qa/464-residual-flicker.md` tooling: names
   `godot/tools/qa/qa_464_closeups.gd.uid` beside the `.gd`.
2. `godot/ASSET_CREDITS.md`: `falls-wheel.glb` now gives the rebuilt file
   (14 meshes, 31,568 triangles, 50,933 GLB position vertices, 1,819,212 B,
   SHA-256 `af3249bb…ce95efde`) with the 462/464/466 modifications;
   `storysong-stage.glb` gives 701,300 B, 12,112 triangles (not 14,804),
   19,255 GLB position vertices and SHA-256 `2b4d5c54…731dfe4973`; adds
   `peaks-puzzles.glb` (831,236 B, 169 meshes, 8,974 tris, SHA-256
   `4e8182cc…2cda5864d555`) and `quest/story_page.glb` (160,684 B, 12 meshes,
   2,580 tris, SHA-256 `acebe712…86cd69a98`). Sizes and counts measured by GLB
   parse in this piece.
3. 464 record §2 fixed-rows table: grove `QuestTarget` after is now
   "5.00 mm, 1,019.99 cm², 4" (was "no row").
4. 464 record §3: the falls `falls-puzzles` 0.00 mm bullet is rewritten: no
   falls row ≤0.05 mm after; those rows were generated runtime slabs vs
   authored puzzle art, moved +4.000 mm by `SLAB_LIFT` to 4.00 mm.
5. 464 record §3: words `Puzzle4Closed` vs `StaticBatch4` is 4.75 mm (not
   0.75); grove `Puzzle1Closed` vs `StaticBatch1` 0.34 → 3.66 mm; peaks
   `Puzzle1Closed` vs `StaticBatch1` [peaks-lift] 8.63 → 12.63 mm; same
   `SLAB_LIFT` +4.000 mm cause.
6. 464 record §1 blanket sentence is replaced with the measured truth:
   visible faces move by at most 4–10 mm on hidden/foot edges, the Grove sign
   board bottom edge +5 mm, LedgeShelf upright 2 +4 mm in x (width stays 0.58);
   colliders, interaction points and play positions unchanged. §9 limits
   repeated.
7. 464 record §6 and §9: `words-storypage` close-up is partly blocked by a
   foreground plant and rock, so it does not count as a full look.
8. 464 record §3 and §4: the guard-only `PagePuffStory` 37.71 cm² pair is
   re-measured with `qa_466_puff_probe.gd` (0.5 mm tolerance, same triangle
   test, no overlap floor): two 0.00 mm pairs of **38.61 cm² each**,
   `@MeshInstance3D@3083` vs `@3084` at (18.91, 1.55, 28.56) and `@3083` vs
   `@3085` at (20.09, 1.55, 28.64); both under the guard's 40 cm² floor and
   left unfixed. (Also folded in: the 465 audit's WindColumn old-tree area
   spread 4,130.53 vs 4,402.01 cm² is noted in §4.)

## 5. Scan after the rebuild (`466-work/dump/`, `466-work/scan.txt`)

`dump_458_geometry.gd` (headless): 1 check, 0 failure, exit 0 (27 s) on this
tree after all edits. `zfight_scan_458.py` on that dump: falls 810 visible
triangle surfaces (801 → 810), 263,926 tris (260,178 → 263,926, +3,748 =
GLB +3,400 plus the new CountingWheel parts), duplicate pairs 111, coplanar
pairs 268 (first read of the same dump: 266; 465 audit read 265), crossing
node pairs 222 (first read: 223; 465 audit 218), shadow rows 15. The repeated
reads of the same dump differ by 2 rows — the scanner is not deterministic on
dynamic actor positions. No row in the falls zone names a `Tally` mesh, and no
`CountingWheel` node appears in any coplanar row (only the pre-existing
duplicate-rig line at 270.0 mm). The lowest falls rows are the pre-existing
`falls-puzzles/Puzzle5Closed` vs `falls-cairn` 1.13 mm at 19,670.92 cm² and
`BouncePad_pad-shelf-south` vs `IslandHour/Hourglass` 0.21 mm at 7,068.87 cm².
The first build of this piece put the new `TallyPointer` front face in the same
plane as its brass mount (0.00 mm, 114.02 cm², 3 tris, `Frame_Brass_fittings`
vs `Frame_Tally_ink` at (0.04, 3.60, 14.55)); the pointer was moved 5 mm
forward in `build_falls_wheel.py`, the GLB rebuilt (hash `af3249bb…ce95efde`,
same size and counts), and the row is gone.

## 6. Full Windows suite

Run once on the committed tree (commit `e6d6997`, tree clean before and after)
with `qa.ps1 -Out build/qa/466` into a fresh output folder. Log:
`godot/build/qa/466-suite.log`; summary: `godot/build/qa/466/suite-summary.txt`.

The run starts by printing `Unable to open Android 'build-tools' directory.`
(the project's Android environment probe; no export is made).

- **Verdict: SUITE PASSED**, exit 0.
- `suite-summary.txt`: `commit=e6d6997e677f52c875b19bf75ceb3ddcaf606ae4`,
  `tree=clean`, `entries=91`, `pass-lines=4455`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`.
- Entries: 91, all `ok`; every one with `(0 failures)` except `voice_library`
  and `honey_personality` (printed without a count, no failures).
- Fail lines: 0. The only expected non-zero entry is `guard_fixture`
  (`expected loud crash: exit=1 failures=2`, the deliberate fixture that
  proves the guard fails loud).
- Wheel-relevant entries: `island_hours (0 failures)` (contains the 14-mesh
  pin), `flicker (0 failures)` (`godot/build/qa/466/flicker.log`: 63 checks,
  0 failure, 42 s), `adventure (0 failures)`, `quest (0 failures)`,
  `quest_campaign (0 failures)`, `quest_pad_body (0 failures)`,
  `puzzle_variety (0 failures)`.
- The suite printed commit `e6d6997e677f52c875b19bf75ceb3ddcaf606ae4`, which was
  HEAD at the run and before the record-only follow-up commit; the tree was
  clean then and the only later change is this §6/§7 text.

## 7. Quick reference of the measured numbers

- GLB: 11 → 14 meshes (8 static + 6 rotor), 12 → 15 nodes, 28,168 → 31,568
  tris, 45,116 → 50,933 position verts, 7 → 9 materials, 1,624,508 → 1,819,212
  B, old SHA-256 `1db02e57…5f2d45374a` → new
  `af3249bb990c97cc2eac43269716d11ddfc1a13d108f83390ee8bac5ce95efde`
  (the first 466 build was `da200223…`; the pointer moved 5 mm after the scan).
- Pins: 11 → 14 (`qa_falls_wheel_capture.gd:21`, `island_hours_smoke.gd:343`).
- Fixed stand draws/objects: +7 to +10 draws and +9 to +16 objects, +3,460 to
  +4,156 prims (see §3.2 for the per-read table and run spread).
- Probe: this tree 54 checks / 3 pre-existing failures / exit 1; `18631d5`
  with the same probe 54 / 4 (adds "merged to 14 meshes (got 11)") / exit 1;
  `18631d5` with its own probe 54 / 3 / exit 1.
- Guard `qa_458_flicker`: 63 checks / 0 failures / exit 0 on this tree (61 s)
  and on `18631d5` (122 s).
- `island_hours_smoke.gd`: 290 PASS / 0 FAIL, exit 0;
  `quest_smoke.gd`: 78 PASS / 0 FAIL, exit 0 (headless, this tree).
- Geometry scan: falls 810 surfaces, 263,926 tris, coplanar pairs 266/268 on
  repeated reads of the same dump, no `Tally` or `CountingWheel` row; the one
  new 0.00 mm row (pointer vs mount, 114.02 cm²) was fixed in the builder.
- PagePuffStory re-measure: two 0.00 mm pairs of 38.61 cm² (guard floor 40).
- Suite: 91 entries, 4,455 pass lines, 0 fail lines, exit 0, SUITE PASSED,
  commit `e6d6997e677f52c875b19bf75ceb3ddcaf606ae4`, tree clean.

## 8. Not proven / limits

- No frame-time, FPS or feel measurement: the ease/settle constants are
  authored, checked by script and shown only in single stills; the wheel was
  not watched in real-time motion, on a Windows build or with a controller,
  touch or child.
- The 3 pre-existing failures of `qa_falls_wheel_capture.gd` are unchanged on
  both trees (voice/caption checks under the dummy-audio windowed scenario);
  this piece did not investigate them.
- The mill-wheel tally dial and notch are new authored art; only one still was
  viewed, and no separate guard/scanner check names the new `Tally cream` and
  `Tally ink` surfaces.
- Before/after draws are two separate processes with warm/fresh import
  caches; the ±1–2 draw spread of earlier pieces can apply.
- No Windows export or packaged-build check was made; evidence folders under
  `godot/build/` are git-ignored and local.
- The stand has no collision body (unchanged from before); the mill wheel
  colliders, target and prompts are untouched.

## 9. Handoff

The counting wheel stand now reads as three cream numerals with a notch
pointer, ticks and a cross, and indexes one stop per fit with an eased turn and
settle; the mill wheel carries a twelve-mark tally dial and fixed notch. Rules,
counts, target, prompt, colliders, reward and sluice are unchanged. A live
Windows flicker/feel retest is still needed.
