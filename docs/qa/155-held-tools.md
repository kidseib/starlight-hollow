# 155 — the child holds the tool, in both views

## The tools the child can hold

Two, and only two. `explorer.gd` owns both and the HUD names both:

| tool | model | first-person view model | held prop |
|---|---|---|---|
| Starbolt (blaster) | `assets/models/blaster.glb` | `$Camera/Blaster`, scale 0.64 | `HeldBlaster`, scale 0.62 |
| Leafwhisk (leaf gun) | `assets/models/leafwhisk.glb` | `$Camera/Whisk`, scale 1.0 | `HeldWhisk`, scale 0.52 |

Nothing else is a held tool. The basket, the codex and the pause screen are
screens, not props; the keepsakes are carried in the save, not in a hand.

## How the props are held

`_build_held_blaster()` makes one `BoneAttachment3D` on `hand.R` and parents both
props to it. `_seat_held_tools()` writes the seat once, in the bone's own space,
on the first animation frame (the bone pose is not final before that):

- the seat is 0.30 m out, 0.86 m up and 0.34 m forward of the body origin, so the
  barrel clears the cape and the thigh;
- the aim is the body's yaw with a 14° downward pitch, so the muzzle points where
  the child faces and a little at the ground;
- the blaster is 0.47 m long and the whisk 0.52, both sized to a 1.65 m child.

Because the seat is constant in bone space, every clip carries the tool with no
hand animation: idle, run, jump, fall, land, glide, grab and pull-up.

## Both views

`_apply_view()` is the only switch:

- third person: body visible, the tool in hand visible, the first-person view
  model hidden;
- first person: body hidden, both held props hidden, the view model visible.

A whisk session shows the held whisk and hides the held blaster, so there is
never a double tool.

## Evidence

`godot/tools/qa/qa_held_tool.gd`: **24 checks, 0 failures** (`build/qa/155-held4`).
It asserts the prop exists, rides `hand.R`, sits within 0.40 m of the hand bone,
shows in third person, hides in first person, and that the view model is hidden
in third person and shown in first. It drives the run, jump, glide and land clips
and captures each. It also swaps to the Leafwhisk and back: the held whisk shows,
the held blaster hides, the first-person whisk stays hidden, and the swap back
leaves exactly one tool in hand.

Stills in `docs/qa/155-held-tools/`:

| file | what it shows |
|---|---|
| `blaster-chase-idle.png` | chase view, idle, blaster in the right hand |
| `blaster-chase-run.png` | chase view, mid-run |
| `blaster-jump.png` | the jump clip |
| `blaster-glide.png` | the glide clip |
| `blaster-grip-close.png` | close view of the grip |
| `first-person-no-double.png` | first person: view model only, no body, no held prop |
| `whisk-chase-idle.png` | chase view with the Leafwhisk out, held in the same hand |

Clips checked: idle, run, jump, glide, land, grab (the grab pose is set directly,
because a real grab needs a ledge).

## Cost

`godot/tools/qa/qa_held_cost.gd`, 120 frames, twice, prop shown and hidden:

| stand | shown | hidden | difference |
|---|---|---|---|
| meadow | 69.9 fps (14.31 ms) | 69.6 fps (14.37 ms) | -0.3 fps |
| falls | 64.7 fps (15.47 ms) | 64.4 fps (15.53 ms) | -0.3 fps |

The prop costs nothing measurable. It is 8 mesh primitives in 3 materials, so it
is not one draw call; the frame time does not move.

## The stamped build

`godot/build/windows-11.38-tools/`, built with
`godot/tools/qa/windows/build.ps1 -Out godot/build/windows-11.38-tools` from the
export preset `Windows Desktop` (resource pack embedded), stamped `STAMP.md`, and
zipped flat into `godot/build/StarlightHollow-ally-test.zip` with the same eight
entries as the 11.37 zip.

| what | bytes | SHA-256 |
|---|---|---|
| `StarlightHollow.exe` | 198,237,496 | `5fff61e65c3cd27b62b21093a413ba604eb1733a601988650f214237d5a27976` |
| `StarlightHollow-ally-test.zip` | 121,935,770 | `5c16aa8eb8c93b253bd42c7eb5faac4855d9df74b42bd91f976a1807935246e6` |

Version `godot-alpha.11.22`; built from commit `ee52691`. The 11.37 folder and
its zip hash record are untouched.

## Not proven

- The Leafwhisk has one chase still and a swap check, but no run, jump or grip
  still of its own.
- The grip is placed by eye from stills, not by a hand-authored grip pose.
- No human, child or controller review.
