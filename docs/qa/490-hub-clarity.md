# Piece 490 — Hub load-in clarity: the arches were hidden, not gone

Tester report (kidseib2): *"player say where u load in is viusually messy confusing has no idea where to go the arches to the other lands are gone? they stuck in the huib area wiuth the tree and everything is just a mess and confusing"*.

## What was wrong (proven, not guessed)

1. **The six land arches were set invisible at load-in.**
   `godot/world/meadow.gd` `_set_opening_visibility()` did:

   ```gdscript
   var open := progress.opening_ready()      # sunbeam_count() >= 3
   ...
   for portal in island.portals:
       portal.visible = open
   ```

   On a fresh save `opening_ready()` is false, so the portal **root** of all six arches was hidden (art, name plate, thicket, everything). They were never deleted, culled, batched or hidden by shadow. That is why the tester saw "the arches are gone".

   Before-fix probe log (`godot/build/qa/490/hub-views/qa_490_hub_views.log`, 360° stills + scene tree at the real spawn):

   ```
   V490_SPAWN at=(0.000,-0.750,30.000) yaw_deg=29.2 pitch=0 third_person=true ground=0.730
   V490_TREE at=(0.000,4.895,4.000) dist_from_spawn=26.00
   V490_ARCH dest=grove  dist=54.92 bearing=+33.1  locked=true visible=false art=TitlePlate meshes_visible=0/15 thicket=yes
   V490_ARCH dest=falls  dist=72.00 bearing= 0.0   locked=true visible=false art=TitlePlate meshes_visible=0/15 thicket=yes
   V490_ARCH dest=peaks  dist=54.92 bearing=-33.1  locked=true visible=false art=TitlePlate meshes_visible=0/15 thicket=yes
   V490_ARCH dest=words  dist=43.08 bearing=-68.2  locked=true visible=false art=TitlePlate meshes_visible=0/15 thicket=yes
   V490_ARCH dest=cove   dist=43.08 bearing=+68.2  locked=true visible=false art=TitlePlate meshes_visible=0/15 thicket=yes
   V490_ARCH dest=hollow dist=67.68 bearing=-19.0  locked=true visible=false art=TitlePlate meshes_visible=0/15 thicket=yes
   ```

   The 360° stills (12 × 30°, third person and first person, plus one from 4 m behind the spawn) show a crowded hub with signboards, benches, glowing orbs, benches, bee, stalls, Sun Gate and the Star Tree — and **no arch at any bearing**: `godot/build/qa/490/hub-views/490-tp-000.png … 490-tp-330.png`, `490-fp-000.png … 490-fp-330.png`, `490-back-tp.png`.

2. **Even once visible, the load-in did not read as a ring of ways.**
   - `_frame_opening_destination()` turned the child to the opening lantern: initial yaw **29.2°** off the hub axis, so the right half of the arch ring (Storysong Glade, and Pattern Peaks) started outside the frame.
   - Storysong Glade and Pebblecount Cove stood at (±40, 14): bearing **±68.2°** from the spawn, out of view until a big turn.
   - Two rocks of the Grove gate's seven-stone ring, at (-27.3, -12.6) and (-31.0, -11.8), sat across the straight line from spawn eye to the Grove arch: ray **HIT at 49.7 m** of 54.9 m.
   - A decorative birch at (24, 20.5) sat on the line to Storysong Glade: ray **HIT at 25.4 m** of 43.1 m.

3. **The 483 static merge and the 486 merge filter are ruled out.**
   The arches are built by `IslandRuntime._add_portal()` as children of the island runtime, with swirl, veil, glow, thicket and `Label3D` name plate; they are not children of `MeadowWorld` and never enter `_batch_static_art()`. `STARLIGHT_QA_NO_MERGE=1` skips only that batching. The guard run with the static merge **on** and **off** gives identical numbers for every arch (visible, 15/15 meshes, ray clear, same bearing):

   `godot/build/qa/490/hub-after/guard-nomerge.txt` (with `STARLIGHT_QA_NO_MERGE=1`): `Hub clarity guard: 33 check(s), 0 failure(s)`.
   In the merged state (`godot/build/qa/490/hub-after/qa_490_hub_views.log`): all six `visible=true meshes_visible=15/15 ray_hit=clear`.
   The root cause in both states is the `portal.visible = open` line above.

## What changed

| File | Change |
|---|---|
| `godot/world/meadow.gd` | `_set_opening_visibility()`: hub portals stay `visible = true` (locked arches keep their thicket, grey name plate and lock rule — only the hiding is removed). `_frame_opening_destination()`: in Meadow the load-in gaze now faces the hub axis (Star Tree at (0, 4)), yaw 0.0°, instead of 29.2° at the lantern. The other zones keep the lantern framing. |
| `godot/world/adventure/content.json` | Storysong Glade arch (40, 14) → **(26, 2)**, yaw -94.4°; Pebblecount Cove arch (-40, 14) → **(-26, 2)**, yaw +94.4°. Titles, colours, `needs` and lock rules are unchanged. |
| `godot/world/meadow_world.gd` | `PATHS[6]` (Words) and `PATHS[7]` (Cove) redrawn from the village arms to the new arches: `(13,20)→(18,17)→(22,13)→(25,8)→(26,4)→(26,2)` and the mirror on the west. Trees moved aside: birch (24, 20.5) → (32, 24) and pine (28.5, 5.5) → (34, 6) (Words sightline/path); pine (-27, 7) → (-32, 10) (Cove path). Grove gate stone ring: stones 1 and 5 (the approach mouth, on the sightline) are skipped; 5 stones remain framing the gate. Clutter cut in `_build_ground_relief()` (flat patches 8→3, dark band 9→4, tufts 10→4, pebbles 4→2), `_build_village_dressing()` (flower barrels 4→2, woodpile rows 3→2, honey-nook petals 5→3) and `_build_meadow_read_370()` (sun daisies 16→10). No station, stall, lantern, pickup, find, path to a station, or story object was removed. |
| `godot/world/adventure/island_runtime.gd` | One far-band boulder in the Words dress moved off the Grove sightline corridor: (-27, -12) → (-36, -10) (it was not the ray blocker; the gate-ring stones were). |
| `godot/tools/qa/qa_490_hub_guard.gd` | New headless suite guard (below), plus `.uid`. |
| `godot/tools/qa/run_suite.sh` | Adds `"hub_clarity||tools/qa/qa_490_hub_guard.gd"` before the flicker entries (93 entries total: 89 + 3 slow + 489's window entry + this one). |
| `godot/tools/qa/qa_490_hub_views.gd` | Evidence probe (not in the suite): 360° stills in TP and FP at the real spawn, one 4 m step-back still, scene-tree dump of portals and clutter counts. |

The Star Tree is untouched at (0, 4) and stays the centre of the hub. All existing activities, story beats and lanterns are reachable as before (same stations, paths, portal triggers and unlock rules; only the Words and Cove arch positions and their approach paving moved).

## After: what the load-in now shows

`godot/build/qa/490/hub-after/` (same probe, same spawn). First frame (third person, `490-tp-000.png`, and first person, `490-fp-000.png`) shows the Star Tree through the Sun Gate with **all six name plates on screen**: Pebblecount Cove, Letterleaf Grove, Tallybrook Falls, Lantern Hollow, Pattern Peaks, Storysong Glade. `490-tp-030.png` / `490-tp-330.png` show the gate-ring stones opened toward the approach and the near arches (Storysong Glade, Pebblecount Cove) standing on paved lanes inside the meadow. Viewed as downscaled previews: `godot/build/qa/490/preview-after/490-tp-000.jpg`, `490-fp-000.jpg`, `490-tp-030.jpg`, `490-tp-330.jpg` (before previews in `godot/build/qa/490/preview/`).

After-fix probe measurements (`godot/build/qa/490/hub-after/qa_490_hub_views.log`):

```
V490_SPAWN at=(0.000,-0.750,30.000) yaw_deg=0.0 pitch=0.0 third_person=true ground=0.730 cam=(0.850,2.500,34.000)
V490_TREE at=(0.000,4.895,4.000) dist_from_spawn=26.00
V490_ARCH dest=grove  at=(-30.00,-1.02,-16.00) dist=54.92 bearing=+33.1 visible=true meshes_visible=15/15 locked=true thicket=yes ray=clear(54.9) title_ray=clear(55.3)
V490_ARCH dest=falls  at=(  0.00,-0.47,-42.00) dist=72.00 bearing=  0.0 visible=true meshes_visible=15/15 locked=true thicket=yes ray=clear(72.0) title_ray=clear(72.3)
V490_ARCH dest=peaks  at=( 30.00,-0.70,-16.00) dist=54.92 bearing=-33.1 visible=true meshes_visible=15/15 locked=true thicket=yes ray=clear(54.9) title_ray=clear(55.3)
V490_ARCH dest=words  at=( 26.00,-0.85,  2.00) dist=38.21 bearing=-42.9 visible=true meshes_visible=15/15 locked=true thicket=yes ray=clear(38.2) title_ray=clear(38.7)
V490_ARCH dest=cove   at=(-26.00,-1.50,  2.00) dist=38.21 bearing=+42.9 visible=true meshes_visible=15/15 locked=true thicket=yes ray=clear(38.2) title_ray=clear(38.6)
V490_ARCH dest=hollow at=( 22.00,-0.13,-34.00) dist=67.68 bearing=-19.0 visible=true meshes_visible=15/15 locked=true thicket=yes ray=clear(67.7) title_ray=clear(68.1)
```

Every arch keeps its authored look (arch model 15/15 meshes, thicket, TitlePlate name plate at 66 px ink / 15 px outline, warm label modulate 0.839, 0.812, 0.749). Locked means a thicket across the opening and a grey name until its lantern opens it, exactly as before.

## The guard and its measured numbers

`godot/tools/qa/qa_490_hub_guard.gd` (headless, in the suite as `hub_clarity`). With a fresh save it boots into Sunbeam Meadow, stands at the real load-in position, reads the real gaze, then per arch checks:

- arch node in the tree and `is_visible_in_tree()`;
- its `MeshInstance3D` art count visible = total;
- its name plate text matches the expected land name and the label is visible in tree;
- ray from eye (spawn + 1.15 m) to the arch centre (arch + 1.9 m), collision mask 1: no hit before target except the arch's own subtree;
- bearing from the load-in gaze within 55° (inside the first frame);
- six arches exist and the load-in gaze faces the hub axis (|yaw| ≤ 6°).

Output on the fixed tree:

```
HUBGUARD spawn=(0.0, -1.0, 30.0) eye=(0.0, 0.0, 30.0) yaw_deg=0.0 fps_ok=true
HUBGUARD ARCH to=grove  at=(-30.00,-1.02,-16.00) dist=54.92 bearing_deg=33.1  visible=true meshes=15/15 title='Letterleaf Grove' label_visible=true ray=clear
HUBGUARD ARCH to=falls  at=(0.00,-0.47,-42.00)  dist=72.00 bearing_deg=-0.0  visible=true meshes=15/15 title='Tallybrook Falls' label_visible=true ray=clear
HUBGUARD ARCH to=peaks  at=(30.00,-0.70,-16.00) dist=54.92 bearing_deg=-33.1 visible=true meshes=15/15 title='Pattern Peaks' label_visible=true ray=clear
HUBGUARD ARCH to=words  at=(26.00,-0.85,2.00)   dist=38.21 bearing_deg=-42.9 visible=true meshes=15/15 title='Storysong Glade' label_visible=true ray=clear
HUBGUARD ARCH to=cove   at=(-26.00,-1.50,2.00)  dist=38.21 bearing_deg=42.9  visible=true meshes=15/15 title='Pebblecount Cove' label_visible=true ray=clear
HUBGUARD ARCH to=hollow at=(22.00,-0.13,-34.00) dist=67.68 bearing_deg=-19.0 visible=true meshes=15/15 title='Lantern Hollow' label_visible=true ray=clear
Hub clarity guard: 33 check(s), 0 failure(s)
```

It fails on the old tree: before the fixes, the same guard reported 33 checks / 9 failures (6 × "name plate shows" because the label was not visible in tree; Grove and Words rays hit; Storysong Glade and Pebblecount Cove outside 55°), and with only the visibility line restored but the old arch positions, the two cone checks and the Grove ray still fail. It also fails if an arch node is removed (six-arch count, existence, art and ray checks).

## Hub clutter, before → after

Same probe, same merge state, at the spawn (`V490_CLUTTER`):

| Measure | Before | After |
|---|---|---|
| world MeshInstance3D visible | 397 | 396 |
| world source nodes hidden by the static merge | 606 | 540 |
| merged batch / source nodes | 102 | 102 |
| loose visible nodes | 295 | 294 |
| loose visible within 8 m of spawn | 15 | 15 |
| loose visible within 15 m of spawn | 34 | 34 |
| loose visible in the forward 45° cone | 208 | 207 |
| multimesh nodes | 13 | 13 |

Honest reading: the drawn-node counts barely move because the decorative art cut here is merged into a fixed number of StaticBatch nodes, so the reduction shows in the **source art nodes: 606 → 540 (−66 nodes)** rather than in drawn `MeshInstance3D` count. Cut at the source: 5 flat ground patches, 5 dark-band discs, 6 tufts, 2 pebbles, 2 flower barrels (each barrel was 4 meshes plus 12 flower parts), 4 woodpile logs, 2 honey-nook petals, 6 sun-daisy instances. The clutter that reads loudest in the first frame (signboards on posts, glowing orbs, Sun Gate posts, market pennants) was **not** removed because existing checks name those props; thinning more there is a follow-up (see below).

## Suite result

Full gate on the fixed tree, fresh output dir `godot/build/qa/490-suite-clean` (93 entries, commit `6491e2b` + this worktree, `tree=dirty`):

```
suite run 2026-12-20 20:52:29 UTC
commit=6491e2b28565dea4d2f9bd8361ea5b7f0a763e41
tree=dirty
entries=93
pass-lines=4466
fail-lines=0
exit=1
verdict=SUITE FAILED: 1 script(s)
```

The one failing script is `look_flicker` (`tools/qa/qa_489_look_flicker.gd`, added by piece 489, windowed): 15 checks, 4 failures (`meadow/grove/falls/arch turn: the view keeps step with the mouse`, max deviation 0.085–0.093 rad, 2–5 jumps out of 390 frames). **It is not caused by piece 490:** the same probe fails the same four checks on clean HEAD `6491e2b` with my five tracked files temporarily checked out (`godot/build/qa/490/look_flicker_clean.log`: 15 checks, 4 failures, meadow 0.0926 / grove 0.0904 / falls 0.0904 / arch 0.1145 rad, 2/3/2/6 jumps), and the jump counts change from run to run (same tree: 4/3/2/5, then 2/3/2/6, arch 6; fixed tree alone: 4/3/2/5 and 2/3/2/4), so it reads as host timing noise on this machine rather than a fixed regression. It needs its own look on the machine/desktop where 489 was created; I did not weaken or change that probe.

Everything else is green: 92 of 93 entries ok, `fail-lines=0`. The two numbers the brief names:

- **flicker** (`qa_458_flicker`): `QA qa_458_flicker: 63 check(s), 0 failure(s), 59 s`.
- **hub_clarity** (new guard): `Hub clarity guard: 33 check(s), 0 failure(s)` (`godot/build/qa/490-suite-clean/hub_clarity.log`).

Pass-line total 4,466 against the 4,455 baseline: the delta is the new guard (33 PASS lines) and 489's `look_flicker` (11 PASS lines this run) minus entries whose line count on a fresh tree differs from the 11.79 baseline; no FAIL line was produced by any entry. I did not re-baseline the total.

## What is not proven

- **No live play.** Nothing was played on the Ally or the Desktop; all evidence is the headless guard plus the windowed probe stills at the spawn (12 × 30° in TP and FP and one 4 m step-back), before and after. Walking from spawn to each arch with real input was not re-run in this piece (the suite still walks the Meadow route and the adventure/opening smoke tests, see the suite section).
- **Still review:** of the after set I looked at `490-tp-000`, `490-fp-000`, `490-tp-030`, `490-tp-330` only. The other after stills exist in `godot/build/qa/490/hub-after/` but were not reviewed.
- **Overlap:** in the first frame the Pebblecount Cove plate overlaps the Letterleaf Grove plate on the left, and Pattern Peaks overlaps Storysong Glade on the right. All six names are legible in the stills, but a human should look at `490-tp-000.jpg` / `490-fp-000.jpg` and judge whether the pair overlap reads cleanly at 1280×720; if not, the next step is a small plate offset or a tighter arch radius for the ±43° pair.
- **Readability of the first frame:** the guard proves the arches are visible, drawn, named, unblocked and inside ±55° of the gaze. It does not measure "a child understands within a few seconds"; that needs a human look.
- **FOV assumption:** "within 55° of the gaze" assumes the horizontal half-FOV is at least 55° at 16:9; this was not measured at other aspect ratios.
- **Unmerged stills:** the unmerged state was run through the guard headless only (`STARLIGHT_QA_NO_MERGE=1`, 33/0, identical numbers), not as a windowed still set.
- **Portal y for the two moved arches** uses the meadow terrain height minus 0.07 m (the Grove arch's sink), so their feet sit on the ground; not checked to the millimetre against the art bounds.
- **Existing locked-arch look:** locked arches still show a thicket and a dimmed grey name; only the hiding and placement changed. That is by design (the lantern opens the way), not re-argued here.
