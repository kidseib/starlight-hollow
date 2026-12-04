# Starlight Hollow · Sculpted Characters

Mossy Puff and the Grove Guardian are modelled in Blender now instead of being
assembled from spheres. Body, neck, head, ears and cheeks are one continuous
surface, so the hard crease where two spheres used to cross is gone, and every
part is tinted from the island palette at runtime. Their faces, moods, blinks
and reactions are the same rig as before, driven from the same code.

This build also fixes three things that were visible to a child:

- The Grove Guardian stood 3.07 m tall in a 1.78 m slot because its scale was
  applied twice.
- A happy mouth read as a worried frown because it was three separate boxes.
- The celebration book could not be closed with Escape or a controller, which
  also broke the release publish step; Escape now closes it, and losing window
  focus no longer dismisses it while a child is reading.

The Falls stone that still looked like pale plastic is warmed properly now, so
the plate stack beside the sign and the pale discs at the rim are island stone.

Controls follow the device you actually use: the prompt line switches between
keyboard and controller wording the moment you switch, and menus take focus
when they open so a controller can reach them. Every region was measured at
1920x1080 on integrated Radeon graphics while walking: mean frame rate is above
60 FPS everywhere, with the busiest Falls and Meadow views dipping to a 53-55
FPS one-percent low.

Extract the Windows x64 ZIP to a writable folder and run `StarlightHollow.exe`.
Controls, portable save details and asset credits are included with the
download.

## Not verified in this preview

No child playtest, human play review, physical controller or touchscreen test,
listening test or device soak is included. Frame numbers come from one
integrated GPU in a windowed 1920x1080 run. The character art is a clear step
up from stacked primitives but is still stylised and is not final art.
