# 241 — the two route holes audit 239 found

Work toward 11.55. Not a build cut: the version stays `godot-alpha.11.54`, no zip
and no `SHA256SUMS` were touched, and `godot/build/windows-11.54-final/` was not
opened. No new content, no save key, no perf bar, no version bump.

Start: `HEAD = origin = ca759a9f5e6753814da86befac5af048ed14d3dd`, branch
`godot-development`, tree clean.

**Corrections.** Audit 242 (`docs/qa/242-audit-241.md`) found three wrong lines in
this note; they are corrected where they stand and marked, and piece 243
(`docs/qa/243-ramp-and-lip.md`) fixed the ramp the last line was about. Nothing
else in the note moved.

## 1. Hole 1 — the Falls sluice gate

The gate is drawn inside a 3.48 m frame, but its blocker was a 1.45 m panel under
it. A jump cleared the panel's top by **0.54 m** and the sail then carried the
child to `z = 4`, **5.8 m past the gate's own exit** at `(6.8, 0.2, 9.8)`, so the
whole sluice beat could be skipped.

**What was there, and where it came from.** `falls_sluice.gd` drew the frame with
plain numbers and then made the blocker from different ones:

| Thing | Drawn (deck-local) | Old blocker |
| --- | --- | --- |
| Width | 2.05 m plank span, posts at ±1.19 (2.19 m clear) | 2.05 m |
| Height | posts `1.72 ± 3.48/2` → −0.02 … 3.46; crossbar `3.40 ± 0.16/2` → 3.32 … **3.48** | **1.45 m**, centred 0.69 over the deck (`gate.position.y` 0.12 + 0.69) → 0.085 … 1.535 |
| Depth | 0.30 m crossbar, 0.23 m posts | 0.18 m |
| Placement | `gate_z = span × 0.43` = 2.494 m along the deck, world `z ≈ 15.2` | same plane |

**The fix.** The frame's numbers are now named constants (`GATE_POST_H`,
`GATE_BAR_Y`, `GATE_BAR_H`, `GATE_PLANK_W`) and **the drawing uses them too**, so
the block and the picture cannot drift apart again. The blocker's height is the
crossbar's own top, `GATE_BAR_Y + GATE_BAR_H / 2 = 3.48`, its width is the plank
span 2.05, its depth is unchanged at 0.18, and it runs from the deck (y 0) to that
top instead of starting 0.085 up. The frame is drawn exactly as before: the same
posts, brass balls, crossbar, five spindles and two rails.

**Correction (audit 242).** 3.48 m is the highest *collidable* point, not the
highest point drawn: the two brass balls reach **3.68 m** over the deck, 0.20 m
above the crossbar. They are 0.12 m decor with no collider on either side of the
blocker, so nothing can stand on them and no route goes over them; the blocker's
height is right, but the sentence that called the crossbar the highest thing on
the gate was false.

**Measured, before and after, from the stand at `(7, 0, 18)`.** The stand is the
one 239 flew, on the entry side; `top` is the blocker's highest point in world
space.

| | Old | New |
| --- | --- | --- |
| Blocker size | 2.05 × 1.45 × 0.18 | **2.05 × 3.48 × 0.18** |
| Top over the stand | 1.58 m | **3.57 m** (`top = 3.889` world) |
| Jump: crosses the plane? | yes, 0.54 m above the top | **no** |
| Jump: clearance to the top | **+0.54 m** | **−1.91 m** |
| Glide: crosses the plane? | yes, landed 5.8 m past the exit | **no** |
| Glide: clearance to the top | positive | **−1.91 m** |

Clearance is the blocker's top minus the child's highest feet while within 1 m of
the gate's plane, so a negative number is the margin she is short by. Both
flights stop her at `z = 16.0`, 0.8 m before the plane; the script logs are
`docs/qa/241/probe.log` (`S241_GATE`, `S241_GATEFAIL`).

**Open.** Through the game's own path — `quest.complete = true`, then `_pull()` —
the gate opens, the blocker's layer goes to 0 exactly as before, and a walk
passes at **0.80 m left of centre, at the centre, and 0.80 m right of centre**,
each in 22 frames. The clear gap between the posts is 2.19 m, so those three
walks span the full width the gate opens.

**Correction (audit 242) and the fix (243).** This note said the approach has a
"0.22 m terrain step at z = 17". That was false. The ground there is flat
(0.211–0.216 for three metres); what stopped her is the sluice ramp's own foot,
**0.66 m** above the terrain. The foot's height came from `_on_ground`, a
layer-1 ray, which caught the top of a **village stall** standing beside the path
(0.878 m), so the ramp began 0.66 m up and sloped *down* to the deck. A plain walk
stopped 2.13 m short. Piece 243 put the foot on the terrain layer and rebuilt the
slab so its walked surface runs from the ground (0.19 m) to the deck's top
(0.48 m); the same walk now reaches the deck, 0.43 m from the shut gate, and
crosses it when open. Details in `docs/qa/243-ramp-and-lip.md`.

## 2. Hole 2 — the Falls lip and the Cove lip

239 flew both lips: a jump and a sail left the walkable mesh, and the leash
(`radius × 0.982` = **56.96 m**, or `y < −18`) snapped her 59 m back to the
spawn. **What the Words already had** is not a rock or a hedge: it is
`_build_rim_wall`, a closed ribbon of the walkable mesh's own outline, **6 m tall,
96 headings, invisible** (`MeshInstance3D.visible = false`,
`create_trimesh_collision`, one-sided trimesh fixed with
`backface_collision = true`).

**Correction (audit 242).** There is **no inset**: the ribbon is built on the lip
points themselves, and the constant `RIM_INSET := 0.45` was declared and never
read. It is not true that it sits 0.45 m inside the lip. It has no inset, which
is the good part — it takes no ground from the child — but the description was
wrong. 243 deleted the dead constant. The strip was **1 m** below the sampled lip
height and 5 m above it; 243 kept the 5 m above and deepened the skirt to 6 m,
measured against the ground under all 24 headings of both rings. It draws nothing and has no light. Falls and Cove
now use the same builder (`RIM_WALL_ZONES := ["words", "falls", "cove"]`).

| Zone | Ring points | Shape owners | East lip | North lip |
| --- | --- | --- | --- | --- |
| Falls | 96 | 1 | `(50, 0)` | `(0, −47)` |
| Cove | 96 | 1 | `(48, 0)` | `(0, −47)` |
| Words (already) | 96 | 1 | — | — |

Each test stands 3 m inside the lip on the ground and jumps or glides straight at
it. `far_r` is the furthest she gets from the island centre, `lip_r` the lip's own
radius, `leash_r` 56.96.

| Zone | Heading | Jump far_r | Glide far_r | lip_r | Lowest y | Leash fired |
| --- | --- | --- | --- | --- | --- | --- |
| Falls | east | 49.66 | 49.66 | 50.00 | −1.83 | **no** |
| Falls | north | 46.67 | 46.67 | 47.00 | −0.22 | **no** |
| Cove | east | 47.67 | 47.67 | 48.00 | 0.00 | **no** |
| Cove | north | 46.67 | 46.68 | 47.00 | −0.23 | **no** |

She never passes the lip, never falls off the mesh (the lowest point is the lip
shelf itself, 2 m under the Falls stand), and never teleports: the probe fails a
run on any single-frame step over 5 m, and none occurred. The final position is
inside the lip ring by ray casting against the ring itself, not by eye.

### The paths behind the lips, walked after the wall went in

- **The wind shell on the Falls ledge `(24, 36.2)`.** The wall does not cut the
  glide: from the perch rim she still lands on the ledge at **y 5.39 against a
  top of 5.37**, 2.07 m from its centre, and the shell offers
  `✦  Hold to look`.
- **The Cove sea glass at `(14, 6)`.** A stand 1.9 m from it, on the ground, on
  the walkable mesh, still offers `✦  Hold to look`.

The wall is the walk frame's own outline, so it cannot cut a path that stays on
the walkable mesh. The one place it could have is the ledge, which is off the
mesh — the glide proved it does not.

## 3. The stills, looked at

Two frames from the window run, one per lip, taken 7 m inside the lip aimed at
it: `docs/qa/241/241-lip-falls.png`, `docs/qa/241/241-lip-cove.png` (900 px
copies beside them). Both show the same frame the zones shipped with.
`rim_wall_visible=false` and `mesh=true` in the log: the ribbon exists and is
never drawn.

- **Falls:** open grass running to the edge, trees behind, the plateau's lip
  reading as the end of the ground. **It reads as scenery — there is no wall in
  the frame.**
- **Cove:** the sand and grass shore with the rock shelf at the right. **It reads
  as scenery — no wall in the frame.**

Nothing was reshaped, because nothing is drawn.

## 4. Route and cached returns

**Route** `qa_215_words_route.gd`, editor, window 1920×1080, 60.0 s:
**4,752 frames, slow seconds 0 of 60, `ms_max` 136.9**, p95 16.5, p99 19.1, mean
79.2 fps, 8 frames under 45 fps, moved 356.1 m. (The route probe is a tool script
and cannot run inside a pack, so this number is the editor's, as in 240.)

**Cached returns, six zones on the new EXE**, 1 run × 3 rounds per zone
(`docs/qa/241/entry/`). Round 1 is the zone's build; rounds 2 and 3 are the
returns:

| Zone | Round 1 build / worst frame | Round 2 worst | Round 3 worst | Frames over 45 in rounds 2–3 |
| --- | --- | --- | --- | --- |
| Meadow | 32.7 / 34.5 ms | 6.9 | 6.9 | 0 |
| Falls | 773.4 / 133.3 ms | 6.9 | 6.9 | 0 |
| Words | 725.9 / 137.9 ms | 6.9 | 6.9 | 0 |
| Grove | 694.6 / 133.3 ms | 6.9 | 6.9 | 0 |
| Peaks | 692.4 / 133.3 ms | 6.9 | 6.9 | 0 |
| Cove | 911.8 / 136.1 ms | 7.3 | 6.9 | 0 |

Round 1 carries 2 frames over 100 ms in each non-Meadow zone — the first build's
draw, unchanged from 11.54, and the Falls 116.3 ms question from 239 is not
settled by this pass. Every cached return has `over45=0`, `over100=0`.

## 5. The suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/241-suite`, run **on the working
tree of this piece** (so its summary says `commit=ca759a9` `tree=dirty`):

| Field | Value |
| --- | --- |
| Wedge | `2026-12-13 10:39:33 UTC` |
| Entries | **71** |
| Pass-lines | **3,245** |
| Fail-lines | **0** |
| Exit | **0** |
| Verdict | **SUITE PASSED** |

No bar was moved, no entry changed and no check weakened. `qa_241_route_holes.gd`
is a standalone probe of **64 checks** and is **not** a suite entry, so the entry
count is still 71.

## 6. The export

`godot/build/windows-11.55-turn/`, from `build.ps1 -Out build/windows-11.55-turn`:
**EXE 208,500,848 B**, version `godot-alpha.11.54`. This is a working turn, not a
sealed pack: no zip, no `SHA256SUMS`, no `BUILD.txt`.

Both colliders are proved **inside the pack**, not in the editor:

- `RIM_WALL island=falls … walls=1` in the 170 boot's own log.
- `rim241 walls=1 lip=96` for falls, cove and words in the entry probe's
  `STATE221` lines; `walls=0 lip=0` for meadow, grove and peaks, which have no
  wall.
- `gate241 size=(2.05, 3.48, 0.18) top=3.889 open=false layer=1` in the Falls
  entry run — the blocker as the pack builds it, on a fresh save.

**Boots.** Headless 170: **rc 0, `ok=true checks=37 failures=0`, 0 `ERROR`, 107
lines**, ending `BUILD170_EXPORT ok=true`. Window 1920×1050: **rc 0, 38/0, 0
`ERROR`, 122 lines, nine stills**, adapter AMD Radeon Graphics. **Close test** is
the same 170 travel path (Falls → Words → Meadow → quit): it is the tail of both
runs and exits 0 with two zones cached, `CACHE234 drop cached=2`.

## 7. What is not proved

- **Nobody played it.** Every input in the probe is injected.
- **One machine, one adapter** (AMD Radeon Graphics), one window run.
- **The probe cannot run in a pack.** The 64 checks are the editor's; the pack
  shows the colliders by its own build logs and state lines, not by those checks.
- **The 0.22 m approach step to the sluice deck** is old ground geometry. It
  stops a plain walk there; one jump clears it. Not fixed here.
- **The first-entry cost is unchanged** (133–138 ms worst frame, 2 frames over
  100 ms per zone). No perf work was done.
- **The rim wall is one-sided plumbing.** It has `backface_collision` and 96
  headings on these three zones; a zone whose mesh outline differs by more than
  the sample would need its own check. The Falls ledge glide is the only
  off-mesh path and it passes.
