# 149 — the player body for third person

Branch `third-person`, cut from `godot-development` at `024e006`. This turn is
the body only: no camera change, no game code on `godot-development`, no
animation. The Ally test build is untouched.

## What it is

A small explorer child, 1.65 m to the top of the hair tuft, built to the Hollow's shape language: one big rounded head, a short cape, a cream scarf and
hem, chunky boots. A gold star crosses the back, because the camera sees the
back most of the time.

- Silhouette from behind: round head and hair tuft, square-ish shoulders, flared
  cape with a bright hem, two straight legs, wide boots.
- From the front: large eyes with highlights, a smile, a cream scarf with a gold
  knot, a sea-teal tunic, a gold belt.
- Palette: sea teal cloth `#3A7C79`, cream `#F7EBD0`, sun gold `#F0AB45`, warm
  skin `#F6CDA6`, russet hair `#75462F`, warm leather `#8A5735`.

## Numbers

| item | value |
| --- | --- |
| triangles | 5,326 |
| vertices | 2,807 in the glb (2,865 in the Blender mesh before export) |
| bones | 20 |
| materials | 1 |
| texture | 64x64 palette, nearest, 394 B PNG |
| height | 1.65 m to the hair tuft (eye line 1.45 m) |
| ground | soles at y = 0, the origin is the ground |
| glb | `godot/assets/models/player.glb`, 185,564 B |
| sha256 | `b0443221ddf36a6e16894862b584857a4a592ec75c12dce4b5821dc43d0c5383` |

Colour is a per-face palette image, not vertex colours: this Godot imports
`COLOR_0` but leaves `vertex_color_use_as_albedo` off, so a vertex-coloured body
renders white. One palette texture keeps the model at one material and one draw
call without per-colour materials. The material stays double-sided on purpose:
the hair cap and cape edges are open shells built without a normal
recalculation, and culling them made the hair disappear and let the badge show
through the cape. At 5k triangles the saved fill is not worth face surgery.

## Rig

`root, hips, spine, chest, neck, head, shoulder.L/R, upper_arm.L/R,
forearm.L/R, hand.L/R, thigh.L/R, shin.L/R, foot.L/R` — 20 bones, `.L` on -X.
Rest pose is a relaxed A-pose. Weights are assigned from the part that owns each
vertex, with two-bone blends at the neck, waist, chest, shoulders, elbows, knees
and ankles; at most two influences per vertex; normalised.

Source: `tools/build_player.py` (Blender 4.5.3, headless, procedural only).

## Stills

`docs/qa/149-player-model/`

- `front.png` — studio orthographic front, 900x1300.
- `back.png` — studio back, the star and the hair tuft.
- `side.png` — studio side, cape depth and boot length.
- `engine-back.png` — the real Meadow at the spawn, 1280x720, third-person
  camera 4 m behind and 1.8 m up, Medium quality so sun shadows ground the feet.
  The badge follows the cape's curve to within 4 mm, so in profile it shows as a
  thin edge, not the 38 mm blade the first pass had.

The engine still is staged by `tools/qa/qa_player_body_still.gd`, a branch-only
probe. It waits out the first-view warmup (which otherwise owns the camera, and
the first attempt photographed the explorer's own camera), places the glb at the
route start `(0, ground, 28)` facing the arch, and captures. It is not game code
and is not on `godot-development`.

Probe result: 11 checks, 0 failures (glb loads, one surface, 20 bones, 1.65 m,
5,326 triangles, soles at y = 0, the staged camera owns the viewport, capture
written at 1280x720).

## What was verified, and what was not

Verified: the Blender build runs from the script; I looked at the three studio
stills and the engine still; Godot imports the glb with one surface and 20 bones;
the palette texture renders the intended colours in the engine.

Not verified: any animation or deformation (none exists yet), integration into
the game camera or controls, the model on the Ally's 7-inch screen, a real
controller, and a child's judgement. The studio stills are Cycles on this PC,
not a hardware screenshot of the game.

## If it does not read at 4 m

1. Brighten the cloth one more step or add a rim light in the third-person
   integration. In the dusk light the body is the darkest thing on the path; the
   cream hem and the star carry it.
2. Slim the shoulder spheres, which read as puffed sleeves from the front.
3. Shorten the cape by 5 cm and raise the hem, so more of the legs show when the
   camera looks down.
4. If the head reads too small on the handheld, raise it 5% and widen the hair
   tuft, not the whole body.
