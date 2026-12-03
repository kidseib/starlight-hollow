# Starlight Hollow — Godot Alpha 9.1 QA Preview

Alpha 9.1 is a **Windows-only QA preview** of the opening adventure, *The
Sleeping Star Tree*. It is the first checkpoint that treats Sunbeam Meadow and
Letterleaf Grove as authored places rather than functional greyboxes: a village
greets you at the gate, the Grove reads as a forest clearing, the three
Letterling rescues look different from one another, and restoring the Star Tree
raises a visible golden star and a shaft of light above the crown.

This is still not the finished game. It is an internal checkpoint on the way to
the full Alpha 9 campaign, and the pacing and comprehension targets are design
intentions, not human playtest results.

## What changed in this pass

- **The HUD can draw its own symbols.** Hearts, stars, arrows and control hints
  were empty rectangles in every build since the HUD was introduced. The HUD
  font now falls back to DejaVu Sans for symbols the display face lacks.
- **Lesson stations are timber booths, not floating triangles.** Each station
  has a lantern, a moss ring, stepping stones and a garland; the old prism
  beacon that hovered in front of the camera is gone.
- **The Grove is a clearing again.** A terrain-following moss carpet with a
  soft edge and several hundred three-blade grass tufts covers the bare dirt
  fan, kept off the trail, the arch corridor and the letter spots.
- **The Sun Arch is dressed.** Timber plinths, climbing ivy, hanging lanterns,
  bunting and a moss crown frame the word arch without taking its answer ray.
  The three rescues each sit in their own alcove: a vine bower, a log den and a
  mushroom ring.
- **The Star Tree looks like a tree.** The three glowing boulder-clusters are
  bark limbs with layered leaf boughs. Planting the Seed adds foliage, raises a
  larger golden star with a halo above the crown, and opens a soft shaft of
  light; the boughs unfurl one after another with a ring of rising motes.
- **Honey has wings.** Two pivoted wing lobes with a smaller under-wing and a
  translucent blue membrane replace the flat white ovals, and her brows now
  carry curiosity, delight and worry at a distance.
- **The Grove Guardian introduces itself.** The intro line used to play from
  empty air on arrival and then again at the Guardian. The Guardian now speaks
  it in person beside the arch, wears a bark cloak and leaf collar so it does
  not disappear into the foliage, and records the meeting in the save.
- **The imported Grove backdrop is gone.** A translucent "pocket" shell baked
  into the puzzle GLB covered most of the right-hand view as a hard-edged green
  wedge; it is hidden with the other unused stage dressing.

## What to look at

1. Start a fresh save and play to the Grove without using the developer console.
2. Check that the hearts and the star in the HUD are drawn, not boxes.
3. Stand at the Grove spawn and look at the arch: clearing, trail, lanterns and
   the Guardian should all read at once.
4. Free all three Letterlings and watch the arch complete; then return the Seed
   to the Meadow and watch the tree restore.

## Verification in this build

- Integrated headless suite: **25 scripts, 0 failures**.
- Campaign smoke test: passing (part of the 25).
- Fresh graphical route, title → Meadow → Grove → Meadow → Falls reveal, with
  injected ordinary movement, look and use input and no progression overrides:
  **23 checks, 0 failures**.
- Exploratory graphical route (islands out of order, optional interactions,
  codex, pause, save/reload): **70 checks, 0 failures**.
- Stress graphical route (repeated travel, save, reset, long session):
  **73 checks, 0 failures**.
- Grove visual scenario (arrival, all three rescues, S–U–N, glade): **13 checks,
  0 failures**.
- Windows x64 export produced locally and its embedded pack booted under Linux
  Godot for the smoke test.

All rendering checks ran on Linux under Xvfb with llvmpipe software rendering.
The Windows executable itself was not launched; there is no Wine here. Treat
Windows behaviour as unverified until someone runs it.

## Known issues in this build

- Terrain shading still shows wide wedge bands on every island and the horizon
  has a dark seam where the imported island mesh ends. This is inherited art and
  remains the next environment task.
- Distant imported landmarks are still simple low-poly silhouettes; the Grove
  has one pale conical hill behind the arch that reads as a tent at some angles.
- Grass tufts are flat-shaded blades; at very close range they still read as
  cards.
- Narration has not been listened to by a person. Audio checks are structural
  (source, trigger, lifetime), not subjective.
- The Grove glade gate is a solid curtain until the word is finished. Walking
  around it works, but the route helper needed a sturdier sidestep.

## Known limits of the test pass

- No child playtest, no gamepad, no touch, no Windows hardware, no human
  listening.
- Playthroughs use simulated keyboard and mouse input through the engine, not a
  human at a desk, so timing-sensitive feel and the 20–30 minute pacing target
  are unmeasured.
- The screenshots in the release are captured from the commit above under
  software rendering; colours will differ slightly on real GPUs.
