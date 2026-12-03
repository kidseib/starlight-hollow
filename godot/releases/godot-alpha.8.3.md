# Starlight Hollow — Godot Alpha 8.3 QA Preview

Alpha 8.3 is a **Windows-only QA preview**. No campaign content was rewritten.
This build continues the Alpha 8.3 foundational art work and makes the first
minute of every island readable.

This is not the finished game. It is an internal checkpoint on the way to the
complete Alpha 8 campaign.

## What changed

- **Sunbeam Meadow has grass again.** The meadow's grass used an imported model
  authored a thousand times too small, so every tuft was about 2 cm tall and
  the meadow floor rendered as a bare plane. The meadow now grows 16 000
  procedural grass clumps, denser toward the middle of the playable area, with
  matching metre-scale flowers.
- **Repainted meadow ground.** The ground map is now baked from the meadow's own
  path and pond data: organic grass tone, soft path shoulders, worn tread, and
  a two-scale detail texture so the ground has close-up texture instead of flat
  colour.
- **Every island has trails.** A worn earth ribbon runs from where you arrive,
  past the island landmark, and out to every learning station and portal. It
  follows the terrain and stops short of trees and props.
- **Finer island grass.** Island ground cover is denser and finer, so it reads
  as turf rather than spiky plants, and the island terrain has gentle colour
  variation instead of one flat green.

## What to look at

1. Start a new game and look at the meadow floor around you.
2. Travel to each island and follow the trail to the landmark.
3. Walk from the landmark out to each learning station.
4. Look at the ground close up while walking: it should have texture, not a
   flat wash.

## Known issues in this build

- A cluster of grey slabs floats above the horizon on the Tallybrook Falls
  approach. It is imported scenery geometry and is not fixed yet.
- Island landmarks are still simple primitives and do not read strongly from
  the arrival point; silhouette work is next.
- Signboards around each island are repetitive and will be thinned.
- The far horizon is layered but still subtle.

Full detail, reproduction steps and before/after images are in `QA_REPORT.md`
and `qa-defects.json` in the repository.

## Install

1. Download `Starlight-Hollow-godot-alpha.8.3-Windows-x64.zip`.
2. Extract it to a writable folder. Do not run it from inside the ZIP.
3. Run `StarlightHollow.exe`.
4. Read `START-HERE.txt` inside the ZIP.

## What this build was tested on

- Godot 4.7.2 stable source runs on Linux with the OpenGL Compatibility
  renderer under Mesa llvmpipe, inside Xvfb at 1280×720.
- 25 headless regression scripts, three graphical playthrough harnesses and a
  screenshot tour, all passing.
- The exported Windows pack was smoke tested by CI with `adventure_smoke`.

**Not tested:** real Windows hardware, real GPU frame times, human listening,
a real child playtest, and the Wine run of the Windows executable. Frame times
quoted anywhere in the QA report come from software rendering and are not a
prediction of what you will see.
