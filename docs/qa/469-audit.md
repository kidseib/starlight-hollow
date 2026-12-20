# Piece 469 — independent audit of piece 466 (Tally counting wheel rebuild)

Branch `godot-development`. Start HEAD = origin = `1931a17` (tree clean). Piece
466 is three commits: `e6d6997` (code, GLB, docs), `c2ff6d6` and `1931a17`
(record text only). All numbers below were measured by this audit; nothing was
taken from the record or from chat. Evidence: `godot/build/qa/469/`
(`wheelprobe/`, `wheelprobe-old-own/`, `wheelprobe-old-new/`, `flicker/`, own
full suite), `godot/build/qa/469-work/` (GLB parsers `glb_audit.py`,
`glb_geo.py`, `probe_parts.py`, old `falls-wheel.glb` from `git show`, focused
logs, draft) and `godot/build/qa/469-suite.log`. Detached worktree
`.worktrees/469-old` at `18631d5` was used for the old-tree probe runs and
removed afterwards. No export was made. No game code, GLB, test or pin was
changed by this audit.

## Verdict

**PASS WITH CORRECTIONS.** The rebuild is real, the pins are honest, the wheel
rules and interaction are untouched, the flicker guard and both suites pass,
and the record's tables match the logs it cites. Two statements in the 466
record are false and are fixed here: the pointer rail is called brass but is
oak (line 85), and the evidence list names four paths that do not exist on disk
(lines 13–15). Three claims could not be checked from retained evidence (the
"first read" scan counts 266/223, the 832,630 prim "first after capture", and
the old-tree guard's 122 s) and are listed in §9. Two new `.uid` files are
changed by 466 and never named in the record.

## 1. Diff `18631d5..1931a17` against the record

`git diff --name-status 18631d5 1931a17` = 12 files, +1,041 / −46:

- M `docs/qa/464-residual-flicker.md` (corrections 1, 3–8)
- A `docs/qa/466-tally-wheel.md`
- M `godot/ASSET_CREDITS.md` (correction 2)
- M `godot/assets/models/falls-wheel.glb`
- M `godot/tests/island_hours_smoke.gd` (pin 11 → 14)
- M `godot/tools/build_falls_wheel.py` (+20 lines only)
- A `godot/tools/qa/qa_466_puff_probe.gd`, A `.uid`
- A `godot/tools/qa/qa_466_wheel_views.gd`, A `.uid`
- M `godot/tools/qa/qa_falls_wheel_capture.gd` (pin 11 → 14)
- M `godot/world/adventure/counting_wheel.gd`

`e6d6997` contains all 12. `c2ff6d6` (+48/−6) and `1931a17` (+3/−3) touch only
`docs/qa/466-tally-wheel.md`. `git diff --name-status e6d6997 1931a17` = M
`docs/qa/466-tally-wheel.md` only.

The record describes each changed file in §2 or §4 except the two new `.uid`
files `qa_466_puff_probe.gd.uid` and `qa_466_wheel_views.gd.uid` (not named
anywhere in the record; compare correction 1 of 465, where the 464 record was
required to name its new `.uid`). `godot/world/adventure/island_quest.gd`,
`quests.json`, `landmark_art.gd`, `run_suite.sh` and `qa_458_flicker.gd` have a
0-byte diff.

## 2. Rebuilt `falls-wheel.glb` (own GLB parse)

Old = `git show 18631d5:godot/assets/models/falls-wheel.glb`; new = working
tree file. JSON + BIN accessors, node TRS applied.

| | old | new | record | match |
|---|---:|---:|---:|---|
| bytes | 1,624,508 | 1,819,212 | 1,819,212 | yes |
| SHA-256 | `1db02e57…5f2d45374a` | `af3249bb…ce95efde` | same | yes |
| nodes | 12 | 15 | 15 | yes |
| mesh nodes | 11 (7 static, 4 rotor) | 14 (8 static, 6 rotor) | 14 (8+6) | yes |
| triangles | 28,168 | 31,568 | 31,568 | yes |
| GLB position vertices | 45,116 | 50,933 | 50,933 | yes |
| materials | 7 | 9 (+`Tally cream`, `Tally ink`) | 9 | yes |
| animations / skins / cameras | 0/0/0 | 0/0/0 | 0/0/0 | yes |

New file node list: `WheelRotor` with 6 children (`Rotor_Brass_fittings`,
`Rotor_Mill_oak`, `Rotor_Sawn_paddle`, `Rotor_Tally_cream`, `Rotor_Tally_ink`,
`Rotor_Wet_iron`) and 8 static `Frame_*` nodes (one new: `Frame_Tally_ink`,
the pointer merged into the brass frame as `Frame_Brass_fittings` geometry).

- **Cream dial in the mesh.** `Rotor_Tally_cream` (mesh 3, material `Tally
  cream`): 441 vertices, 768 triangles, 48×8 torus in the wheel plane (XY)
  centred on the axle (0, 1.380), world bbox x ±0.797, y 0.583..2.177,
  z 0.228..0.352 -> outer radius 0.797 = 0.735 + 0.062, i.e. the authored
  major 0.735 / minor 0.062. It is a child of `WheelRotor`, so it turns.
- **Twelve ink marks in the mesh.** `Rotor_Tally_ink` (mesh 4, material
  `Tally ink`): 4,608 vertices, 2,256 triangles = 12 × (384 verts, 188 tris,
  one bevelled box). Vertices binned by angle around (0, 1.380) give 384 in
  each of 12 equal bins (sum 4,608). Radius 0.735, z depth 0.048, also under
  `WheelRotor`.
- **Pointer and mount are separate surfaces 5 mm apart.** The pointer is the
  whole of mesh node `Frame_Tally_ink` (material `Tally ink`, 384 verts, 188
  tris, one bevelled box), world x ±0.080, y 2.140..2.580, z 0.315..0.415;
  its flat z faces are at z = 0.3150 and z = 0.4150 (565.76 cm² each). The
  brass mount is the 384-vertex box in `Frame_Brass_fittings` at x ±0.120,
  y 2.510..2.610, z 0.270..0.410; its flat front face is at z = 0.4100 (164.16
  cm²). Front-face separation = 0.4150 − 0.4100 = 0.0050 m = **5 mm**. Both are
  static (`Frame_*`, not under `WheelRotor`). The builder comment
  (`build_falls_wheel.py:150–151`) says 5 mm and the mesh agrees.

## 3. Pins

- `godot/tools/qa/qa_falls_wheel_capture.gd:21`: `wheel_meshes == 11` -> `== 14`,
  message "merged to 14 meshes". `git diff 18631d5 1931a17` for this file is
  one hunk, two lines (the `_check` line only): no check added, changed or
  removed; the other 53 checks are byte-identical. Count on both trees is 54
  checks.
- `godot/tests/island_hours_smoke.gd:343`: the same one-line change, 11 -> 14,
  exact equality kept. Its own run passes: `PASS: The authored wheel is merged
  to 14 meshes (got 14)`.
- Live count 14: the wheel probe passes "The authored wheel is merged to 14
  meshes (got 14)" on `1931a17` (own run) and fails it on `18631d5` (got 11).
  No other file in the suite or probes pins the wheel mesh count (`qa_366`,
  `qa_367`, `qa_369` dumps only print it; `qa_362`/`qa_storysong_stage_capture`
  pin the stage, untouched). No threshold was lowered.

## 4. Wheel probe (own runs, windowed, AMD Radeon Graphics, D3D12)

`qa.ps1 -Scenario tools/qa/qa_falls_wheel_capture.gd`:

| tree | probe | checks | failures | exit | time | log |
|---|---|---:|---:|---:|---:|---|
| `1931a17` | `1931a17` (14) | 54 | 3 | 1 | 33 s | `469/wheelprobe/` |
| `18631d5` | `18631d5` (11) | 54 | 3 | 1 | 36 s | `469/wheelprobe-old-own/` |
| `18631d5` | `1931a17` (14) | 54 | 4 | 1 | 35 s | `469/wheelprobe-old-new/` |

The 3 failures are identical on both trees with their own probe: "Wick's bench
line plays on the voice channel with its exact caption", "The Last Drop found
line is captioned", "the probe reached its own end (no script error aborted
it)". They pre-exist piece 466; no new failure. On `18631d5` the updated probe
adds exactly one: "The authored wheel is merged to 14 meshes (got 11)". On
`1931a17` all wheel-path checks pass, including "The interaction ray collects
paddle 1/2/3", "The counting wheel accepts paddle 1/2/3", "The counting wheel
is repaired through normal interaction", "The repaired mill wheel turns",
"Reduced motion stills the mill wheel", "The Last Drop ..." and the ledger /
reload checks (51 PASS lines).

## 5. Flicker guard and geometry scan

Own run on `1931a17`: `qa.ps1 -Scenario tools/qa/qa_458_flicker.gd`,
`QA qa_458_flicker: 63 check(s), 0 failure(s), 63 s`, exit 0, 63 PASS lines
(`469/flicker/`). PASS lines include "zone falls CountingWheel planks and
plaques clear of each other" and "zone words PagePuffStory faces clear of each
other". The guard source names no `Tally*` mesh and its rotor check names only
`Rotor_Mill_oak` vs `Rotor_Sawn_paddle` (`qa_458_flicker.gd:670–674`); the
record says so plainly.

Scan evidence of 466 (`466-work/scan.txt`, `scan.log`; same dump read twice is
not retained, only the final read and log): falls 810 surfaces, 263,926 tris,
duplicate pairs 111, coplanar pairs 268, crossing node pairs 222, shadow rows
15 — all match the record. `grep` over the falls section: no row names a
`Tally` mesh; the only `CountingWheel` line is the pre-existing duplicate-rig
row at 270.0 mm (line 350), none in the coplanar list. Lowest falls coplanar
rows are 1.13 mm at 19,670.92 cm² (`falls-puzzles/Puzzle5Closed` vs
`falls-cairn`) and 0.21 mm at 7,068.87 cm² (`BouncePad_pad-shelf-south` vs
`IslandHour/Hourglass`), as the record states. PagePuffStory: `466-work/
puff_probe.log` has two pairs at 0.00 mm, 38.61 cm² each, at (18.91, 1.55,
28.56) and (20.09, 1.55, 28.64), `@MeshInstance3D@3083` vs `@3084` and `@3085`,
under the guard's 40 cm² floor; the record's §4 item 8 and the 464 record
(§3 lines 196–200, §4 line 223) agree. The Falls scan before (465 audit:
260,178 tris, 801 surfaces, 265 coplanar / 218 crossing) and after (263,926,
810, 268 / 222) agree with the record's deltas; +3,748 tris = GLB +3,400 +
CountingWheel +348.

## 6. Gameplay claim

`git diff 18631d5 1931a17 -- godot/world/adventure/island_quest.gd
godot/world/adventure/quests.json godot/world/adventure/landmark_art.gd` is
empty (0 bytes). So rules, order check, answer labels/glyphs, spawn positions,
ZapTarget size/place, prompt/objective strings, sluice, sparkle reward, save
keys and win condition are unchanged. In `counting_wheel.gd` the signatures
`build(catalog, items)`, `fit_paddle(index, paddle)`,
`show_progress(placed_count, refused := false)` and
`tick(delta, complete, refused, calm)` and the members `rotor`, `mounts`,
`plaques`, `channel` are unchanged; the file adds no `StaticBody3D`, `Area3D`
or collider (it had none before either). The only behaviour changes are
visual: row/plaque/numeral dimensions and colours, pointer/tick/cross, the
rotor indexing one stop per fit with ease/settle, and the completed spin ramp
(0 → 0.94 rad/s over 0.40 s instead of jumping to speed). The stand's front
faces move about 3 cm toward the player (cross/knob at z ≈ 0.795–0.81 against
old numeral z ≈ 0.78), with no collision body on the stand. Rotor rest is now
`−TAU·stop/3`, so the saved/rebuilt wheel sits at a different visual angle for
0–2 paddles; nothing reads the rotor angle for play.

Own focused runs on `1931a17` (headless): `island_hours_smoke.gd` 290 PASS /
0 FAIL, exit 0 (`469-work/island_hours.log`); `quest_smoke.gd` 78 PASS / 0 FAIL,
exit 0 (`469-work/quest_smoke.log`), with "Refusal marks the next numbered
plaque", "Numbered paddles repair the counting wheel", "Reduced motion keeps
the restored wheel still", "The restored wheel visibly turns", "Returning
reconstructs the restored wheel and channel" all PASS.

## 7. Stand numbers

Re-read against `466-work/before/qa_466_wheel_views.log` and
`after/qa_466_wheel_views.log` (`V466_STILL` lines): all 7 rows of the §3.2
table match (third person neutral 569/826,790/700 -> 576/830,538/709; first
person 535/817,669/663 -> 542/821,417/672; one fitted 570/827,018/704 ->
579/830,790/715; refused 572/827,930/707 -> 581/831,390/719; two fitted
569/827,102/709 -> 578/830,898/722; complete 574/827,764/720 ->
583/831,584/735; mill view 576/829,447/721 -> 586/833,603/737), and every
delta column is arithmetic-correct. Live `CountingWheel` instances from the
cited logs' `V466_WHEEL_RUNTIME` lines: meshes 57/62/67/72 -> 71/76/81/86,
sprites 3 -> 3, also matching. These are draw, primitive and object counts at
one fixed camera (AMD Radeon Graphics, D3D12, 1280×720, forward_plus), **not
frame time**; no frame-time or FPS figure is claimed or implied by this audit.
Not in the cited logs: "the first after capture read 832,630 prims" (only the
final 830,538 is printed), so that spread example is claimed, not checkable.

## 8. Eight 465 audit corrections

All 8 are present in the files.

1. `docs/qa/464-residual-flicker.md:10–12` names `qa_464_closeups.gd.uid`.
2. `godot/ASSET_CREDITS.md:532–539` (falls-wheel), `:561–567`
   (storysong-stage), `:570–579` (peaks-puzzles, story_page). Own GLB parse and
   `sha256sum`: falls-wheel 1,819,212 B, 14 meshes, 31,568 tris, 50,933 verts,
   9 mats, `af3249bb…efde`; storysong-stage 701,300 B, 12,112 tris, 19,255
   pos verts, `2b4d5c54…731dfe4973`; peaks-puzzles 831,236 B, 211 nodes,
   169 meshes, 8,974 tris, 147 materials, `4e8182cc…2cda5864d555`;
   quest/story_page 160,684 B, 12 nodes, 12 meshes, 2,580 tris, 3 materials,
   `acebe712…86cd69a98`. No stale `0e269378` / `93158af0` / `14,804` remains.
3. `464:129` grove `QuestTarget` after cell "5.00 mm, 1,019.99 cm², 4".
4. `464:172–181` falls `falls-puzzles` 0.00 mm bullet rewritten to "no row
   ≤0.05 mm", `SLAB_LIFT` +4.000 mm -> 4.00 mm.
5. `464:182–188` `Puzzle4Closed` vs `StaticBatch4` **4.75 mm**, grove
   `Puzzle1Closed` vs `StaticBatch1` 0.34 -> **3.66 mm**, peaks
   `Puzzle1Closed` vs `StaticBatch1` 8.63 -> **12.63 mm**, peaks rows
   3.03 -> 7.03 and 9.0 -> 13.0 mm.
6. `464:20–29` blanket sentence replaced: Grove sign board bottom edge +5 mm,
   Falls `LedgeShelf` upright 2 +4 mm in x, visible faces move ≤4–10 mm on
   hidden/foot edges, colliders and play positions unchanged.
7. `464:280–285` and `464:354–356`: `words-storypage` partly blocked, not a
   full look.
8. `464:192–201`, `464:222–223` and limits: two `PagePuffStory` 0.00 mm pairs
   of 38.61 cm² each, under the guard's 40 cm² floor; WindColumn spread
   4,130.53 vs 4,402.01 cm² at `464:233–235`.

## 9. Full suite

466 suite (`godot/build/qa/466`, log `godot/build/qa/466-suite.log`):
`suite-summary.txt` prints `commit=e6d6997e677f52c875b19bf75ceb3ddcaf606ae4`,
`tree=clean`, `entries=91`, `pass-lines=4455`, `fail-lines=0`, `exit=0`,
`verdict=SUITE PASSED`; 91 `ok` entries, 4,455 PASS / 0 FAIL in the logs.
Because `e6d6997..1931a17` changes only `docs/qa/466-tally-wheel.md` (proved in
§1), the suite result stands for `1931a17`.

This audit also ran its own full suite on the clean tree at `1931a17`:
`qa.ps1 -Out build/qa/469`, log `godot/build/qa/469-suite.log`:
- `suite-summary.txt`: run 2026-12-20 04:16:01 UTC,
  `commit=1931a1792c2625d77bb93fc6464e2ffaab695974`, `tree=clean`,
  `entries=91`, `pass-lines=4455`, `fail-lines=0`, `exit=0`,
  `verdict=SUITE PASSED`. Own count: 91 `ok` entries (only `voice_library`
  and `honey_personality` print without a failure count; `guard_fixture` is
  the expected loud crash `exit=1 failures=2`), 4,455 `^PASS` and 0 `^FAIL`
  lines over the logs; the suite's `flicker.log` entry 63 checks / 0
  failures (50 s); `version_stamp.log` 0 failures.

## 10. Risk judgement

- Collision, target, prompt, glyph target, play position, rules, reward and
  sluice: unchanged (`island_quest.gd`, `quests.json`, `landmark_art.gd` 0-byte
  diff; the stand still has no collision body). No play value changed.
- Thresholds, budgets, pins: none weakened. Both wheel pins keep exact
  equality 14; no guard/scan tolerance or allowance changed; the guard and
  run_suite are untouched. The two new `.uid` files are Godot companions.
- Player-visible change of note: the stand is about 3 cm deeper toward the
  child, and the rotor now rests at −120° per placed paddle instead of 0; both
  are visual only.
- Record honesty: §8 limits are candid (no frame time, no real-time motion,
  no controller/touch/child, 3 pre-existing probe failures, Tally not named by
  a guard check, warm/fresh cache caveat, no export). Two statements were
  wrong and are fixed (below); three cited values are not checkable from the
  retained evidence (below).

## 11. Corrections made

1. `docs/qa/466-tally-wheel.md:85–86`: "A brass rail … (oak, local y 0.30, z
   0.05)" was self-contradictory. The rail uses the `oak` material
   (`counting_wheel.gd:101`), not brass. Changed to "An oak rail … (local y
   0.30, z 0.05)".
2. `docs/qa/466-tally-wheel.md:13–15`: the evidence list named
   `wheelprobe-old/`, `wheelprobe-new/`, `flicker-old/` and `old_checks.log`,
   which do not exist in `godot/build/qa/466-work/` (present: `before/`,
   `after/`, `wheelprobe/`, `flicker/`, `puff_probe.log`, `focused.log`,
   `island_hours.log`, `quest_smoke.log`, `dump.log`, `dump/`, `scan.log`,
   `scan.txt`, `glb_measure.py`). The
   list now names only what is on disk and says the old-tree probe/guard logs
   are not kept there (this audit reproduced the old-tree probe in
   `godot/build/qa/469/`).

Corrections noted but not applied (not false statements, or no evidence to
judge them): the record never names the two new `.uid` files; the "first read
of the same dump 266 / 223" counts, the 832,630-prim "first after capture"
value and the old-tree guard's 122 s are not in any retained log; the 466
suite's windowed view logs and old-tree probe logs are no longer on disk.

## 12. Not proven / limits of this audit

- No live human/child/pad/touch or real-time motion check; stills and script
  checks only. No frame time or FPS measured. One GPU (AMD Radeon Graphics).
- The 465-suite guard run on `18631d5` was not repeated; only the `1931a17`
  guard run was made (63/0).
- The 466 scan was not re-dumped by this audit; its numbers are read from the
  466 dump output in `466-work/`.
- No export or packaged-build check.
