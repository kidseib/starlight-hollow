# 290 — two stills reframed: the Falls wide and the bridge lantern

Version stays `godot-alpha.11.57`. `godot/VERSION` was not touched, no build was
cut, no game value, child camera or world geometry was changed, and
`godot/build/windows-11.57-final/` and the zip were not written to. `HEAD` was
`ce549c6` at the start.

Only two stands changed, both inside `godot/world/qa_170_build.gd` — the still
cameras. The other seven stills keep their stands and were re-shot in the same
run so the set stays consistent.

## 1. `170-03-falls-wide`

**Old stand (289):** free camera at **(-4.0, +9.0, 20.0) fov 74**, aimed at
(8.0, +1.4, 23.0), child at (3.0, 27.6), turned toward the shelf. 289 described
the result itself: the hour stand and the perch were two pale masses across the
middle, and the child was a small figure at the right edge.

**New stand:** the mill wheel and its pool are the Falls, so the picture is built
around them.

| | |
| --- | --- |
| Child | **(-3.6, ground + 0.12, 19.8)**, turned toward (-7.6, 16.6) |
| Camera | **(-0.2, ground + 2.1, 21.9)**, free `Camera3D` |
| Lens | **fov 66**, `far` 310 |
| Aim | **(-7.6, ground + 0.9, 16.6)** — the mill pool |
| Distance to her | **3.9 m**, so her 1.5 m body is **0.30 of the frame height** |

The camera is north-east of her and looks north-west, so the WindPerch tower at
(14, 24) is **behind the camera** and the wheel is at the frame's right edge
instead of the middle. The run prints the stand it used:

```
BUILD170_WIDE_VIEW child=(-4.0, 0.0, 20.0) cam=(0.0, 3.0, 22.0) fov=66
```

**What the frame shows, opened and looked at**
(`godot/build/qa/290/stills/170-03-falls-wide.png`, 686,479 B, 1280x720):

- The child stands left of centre, **whole** — boots, coat, both arms, her back
  to the lens — on the worn green ground, about **a quarter to a third of the
  frame's height** (head at y≈437, feet at y≈617 of 720 px; the log's own
  arithmetic says 0.30).
- The **mill wheel** is the largest thing in the picture at the right third,
  its wooden frame and gold-ringed wheel, and it is **cut by the right edge**.
- The **mill pool** is the blue shape just behind and right of her, in the middle
  of the frame, with the small wooden counting bench standing in it.
- The strawberry arch is at the upper left, the counting stand with its dials
  (`5`, `10`, `0`, `5`) at the upper middle with the bee beside it, a blue friend
  statue to her right, trees and the pale horizon behind.
- **No two pale structures sit in the middle.** The pale things are the arch at
  the upper left, the cream apron blocks at the lower left edge and the mill's
  own cream frame at the right; the middle is green ground, water and the child.
- **The tower is not a subject** — it is out of the picture, behind the camera.

**Still weak:** the wheel is cut by the right edge. One step further left or a
few degrees more yaw would hold the whole wheel, but then the wheel fills the
middle and the child moves to the left edge — the same fault the other way. To
have both whole, the **world** would have to move: the mill house is 6 m south of
the pool and its wheel is 5 m across, so a lens that holds the whole wheel and a
0.3-frame child needs the child to stand at about (-6, 15) — inside the pool's
own bank — or the wheel to come south. Neither was done; the brief said camera
only.

## 2. `170-09-bridge-lantern-lit`

**Old stand (246, kept by 289):** child 3.2 m short of the gate on the walked
line, free camera 6.6 m from the gate at **2.4 m over her feet**, fov 70, aimed
at the gate's lantern height (+2.6 m). 289 described the result: the big lamp cut
at the top, the child's head and shoulders only, at the bottom edge.

**New stand:** the child's stand is **unchanged** — the fault was the lens, not
her place on the way.

| | |
| --- | --- |
| Child | gate + 3.2 m toward the deck (unchanged), feet at ground + 0.12 |
| Camera | gate + **6.6 m** toward the deck (unchanged distance), **3.6 m over her feet** |
| Lens | **fov 76** (was 70), `far` 310 |
| Aim | the gate's own foot, **+0.6 m** over its ground (was +2.6 m) |

```
BUILD170_LANTERN at=(-19.0, -2.0, 5.0) globe=(-19.0, -1.0, 5.0) gate=(-18.0, -1.0, 2.0) stand=(-16.0, -1.0, 4.0) cam=(-14.0, 2.0, 7.0)
```

**What the frame shows, opened and looked at**
(`godot/build/qa/290/stills/170-09-bridge-lantern-lit.png`, 620,623 B, 1280x720):

- **The lit lantern is fully in frame.** The far-bank lantern post stands at the
  left third with its white cube head and its warm glow on, the whole post from
  the rail to the head inside the frame, not cut.
- **The gate reads:** two cream posts, each with a pale ball lamp on its head, the
  wide crossbar across them, the brown banner hanging under the bar, and the
  ring-with-a-white-ball on its own short pole in the middle, through the gate's
  mouth. The tall cream beacon post rises above the gate and **is cut by the top
  edge**.
- **The bridge reads:** both timber rails run out from the bottom corners, the
  pale stone walkway between them, the pond on the left, the leaf hedge on the
  right, the far bank ahead.
- **The child is still cut.** Only her head and the top of her chest are in the
  frame, at the bottom centre (y≈375–440 of 720). Her legs and feet are behind
  the bottom edge and behind the pale stone way.

**Still weak, and why this is a world problem, not a lens problem.** Her stand is
on the **risen stone way** that leads off the deck, and that way stands about a
metre above the bridge planks between the lens and her legs: from 3.6 m up, and
from 2.4 m up in 289, and from the 9.4 m deck stand tried in this piece, the way
and the hedge beside it cover her body. Raising the lens (2.4 → 3.6 m) and
lowering the aim (+2.6 → +0.6 m) is what moved the frame this far, and it is not
enough. **What would have to move in the world:** her approach stand would have
to come off the risen way onto the deck planks about **1.2 m to the side**
(`toward_deck.cross(UP)`, the deck is 1.68 m half-width, so it fits), or the way's
lip would have to be lowered, or the leaf hedge at that corner cut back. That is
a world change and the brief said cameras only, so it was not forced.

## 3. Candidates tried and rejected

Temporary probes `qa_290_try.gd`, `qa_290_try2.gd` and `qa_290_try3.gd` shot nine
candidate frames; all three are **deleted** and no trial still is in the tree.
Their evidence is kept in `godot/build/qa/290/try`, `try2` and `try3`
(gitignored).

- **Falls:** `try-03-e` and `try-03-f` (child facing the mill, lens close behind
  her) lost her — the mill house hid her — and `try-03-g` is the stand that was
  adopted, moved 0.9 m nearer. `try-03-a`, `b`, `c`, `d` were looked at and are
  weaker: the wheel cut and the middle busy, or the child small.
- **Lantern:** `try-09-d` and `try-09-f` are solid colour — the lens was **inside
  the bridge's stone walkway** at 1.7 m and 1.5 m over the deck. `try-09-e`, from
  9.4 m at 2.6 m over the deck, shows the bridge and the gate well but the child
  is hidden by the same way (0.16 frame height, not seen at all). `try-09-a` and
  `try-09-b` (from the far bank) are a wall of hedge with her head behind it.

## 4. The run: window, checks, stills, ERROR lines

`powershell -File godot/tools/qa/windows/qa.ps1 -Out build/qa/290/stills -Scenario
tools/qa/qa_289_stills.gd` — the driver 289 wrote is reused as it stands, so no
new probe was added for this run.

- **Window (1280, 720)** — the scenario runner's resolution, the same window 289's
  stills were shot in, so the set is comparable frame for frame. Not the 1920-wide
  window the sealed EXE's own 170 run uses.
- **2 probe checks + 38 checks from the build script = 40 checks, 0 failures,
  58 s**, exit 0.
- **Nine stills**, the same nine names, 1280x720:
  `170-01` 641,824 B, `170-02` 618,913 B, **`170-03` 686,479 B**,
  `170-04` 661,414 B, `170-05` 656,435 B, `170-06` 843,212 B,
  `170-07` 675,046 B, `170-08` 409,260 B, **`170-09` 620,623 B**.
- **0 `ERROR` lines. 12 `SCRIPT ERROR` lines**, every one
  `surface_get_format` on a mesh in `world/meadow.gd:725`
  (`_warm_hidden_views` → `qa_draw_groups.gd:79`). They are the known draw-group
  warm-up noise 285 and 289 already recorded in the suite logs; none of them is a
  `FAIL` and the run exits 0.
- `BUILD170_EXPORT engine=4.7.2-stable (official) version=godot-alpha.11.57
  renderer=gl_compatibility adapter=AMD Radeon Graphics window=(1280, 720)`,
  `falls_build_ms=1074`.

`qa_third_person` was **not run**: no aim code and no camera the aim ray reads was
changed. Its check count is not one number (53 in 285, 55 in 287, both 0
failures) and its aim gap moves with the look pitch (0.20096 rad at
`view_pitch=1.1457`, 0.21794 rad at 1.0939). Neither is "the gap".

## 5. The seal

Read only, never written to: `godot/build/windows-11.57-final/` still holds its
20 files and `sha256sum -c SHA256SUMS` in place is 18 of 18 OK; the EXE
`a3641032…`, the zip `4e1a20e8…` and `SHA256SUMS` `e3ca8f39…` are unchanged by
hash. The zip was not re-packed.

## Not proved

- **Nobody played it.** Every frame is a windowed frame of this tree with injected
  input at the tested stand: no child, no pad, no hand on the machine.
- **These are not the sealed build's stills.** They are this tree's frames at
  `godot-alpha.11.57`, 1280x720; the pack's own frames are 1920 wide and still
  carry the 11.57 stands.
- **03 still cuts the mill wheel** at the right edge.
- **09 still cuts the child** at the bottom edge. The camera was moved three ways
  and the world is what stops it (see §2).
- **The other seven stills are unchanged in stand**, so 04 and 05's pale column
  and 08's close lantern globe keep the faults 289 named.
