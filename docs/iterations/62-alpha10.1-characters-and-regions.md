# Alpha 10.1 — characters, input and per-region performance

Version `godot-alpha.10.1`. This pass is the first one where the creatures are
modelled rather than assembled from spheres, and the first with a repeatable
frame-time benchmark that covers every region while the player walks.

## Characters

Mossy Puff and the Grove Guardian are now Blender sculpts
(`tools/blender/creature_kit.py` -> `assets/models/{mossy,guardian}_alpha10.glb`).

The silhouette rule that mattered: **body, neck, head, ears and cheeks are
boolean-unioned into one mesh.** The old creatures were stacked spheres, and
every place two spheres crossed left a hard crease that read as a seam between
two balls. One continuous surface gives a single clean outline from every angle.

The rig still builds the face itself — eyes, brows, mouth, cheeks, blush — and
drives it from moods, so all the existing expression work survives. The sculpt
exposes `Body`, `Belly`, `ArmL/ArmR`, `FootL/FootR`, `Tuft`, `Moss` and `Bark`,
and every part is tinted from the island palette at runtime. Nothing is textured.

Three rig bugs surfaced while integrating it, all fixed and recorded in
`qa-defects.json`:

| Bug | Effect | Cause |
|---|---|---|
| QA-041 | Guardian stood **3.07 m** tall in a 1.78 m slot | `_process` applied `scale_factor` while `setup()` had already applied it to every radius and offset |
| QA-041 | Every sculpt rendered as flat white authoring clay | the sculpt's `Body` node never received a material override |
| — | A "happy" mouth read as a frown | three fixed boxes; replaced with five segments on one arc whose ends lift with the mood |

The guardian's cloak, leaf ring and second staff were removed from
`grove_story.gd`: the sculpt has a robe, hood, bark pauldrons and a leaf collar
now. The hand-built twisted staff with its lit lantern stays — the sculpt
deliberately has no staff, because two staffs read as an error.

## Environments

The Falls stone that survived Alpha 10.0 was not geometry: it was imported
material. Warm-passing near-white, desaturated stone by 24 % left it at 70 %
brightness under sun, so a ring of pale discs and a plate stack still read as
grey plastic at a child's eye height. Pale desaturated albedo is now pulled 62 %
toward the island's stone and darkened 18 %; coloured props keep the gentle pass.

## Input and UI

- The HUD legend now follows the device the child **just used**, not "is a pad
  connected". Handhelds have a controller permanently attached, so the old test
  showed stick prompts to a child using the keyboard.
- Every modal takes focus when it opens (title/pause card, comfort, options,
  codex), so a controller can actually reach the buttons.
- QA-040: the celebration book could not be closed with Escape or a controller
  at all — it pauses the explorer, and the explorer is what forwarded the pause
  action. Escape now closes it, focus loss no longer dismisses a modal, and the
  screenshot helper no longer hides the modal it is photographing. This was the
  step that failed Alpha 10.0's release job.

## Performance — all seven regions, walking, 1920×1080

Run on the AMD Radeon integrated GPU, real window at true 1920×1080, isolated
save root, injected walking input. 17/17 checks, no region unreached. This is
the console engine over the project's loose resources, **not** the exported
.pck: the only true packaged measurement in this pass is the 12 s smoke on
`StarlightHollow.exe` (71.0 FPS mean, p95 15.4 ms, 695 draw calls).

| Region | Walking | Crowded | Draws (max) | p99 ms | VRAM |
|---|---|---|---|---|---|
| Meadow | 84.7 | 67.7 | 547 | 18.0 | 131 MB |
| Grove | 72.1 | 70.6 | 795 | 17.2 | 145 MB |
| Falls | 88.8 | 70.0 | **890** | 18.8 | 158 MB |
| Peaks | 90.6 | 85.4 | 398 | 13.7 | 154 MB |
| Words | 89.9 | 84.0 | 482 | 14.9 | 166 MB |
| Cove | 93.4 | 72.9 | 685 | 16.3 | 161 MB |
| Hollow | 90.8 | 78.4 | 760 | 16.3 | 164 MB |
| Hollow finale | — | 80.9 | 329 | 15.0 | 164 MB |

Worst mean **67.7 FPS**, worst p99 **18.8 ms**, process working set 720–747 MB
after fourteen island loads; 720p runs 84–115 FPS.

Read that honestly: **mean** frame rate clears 60 FPS in every region and pass,
but the p99 misses the 16.7 ms 60 Hz budget in Falls crowded (18.8 ms) and
Meadow crowded (18.0 ms), where the 1 % low also dips to 53.2 and 55.5 FPS.
Those two views hit 60 FPS on average, not at their worst frames.

Two honest caveats:

- **Falls is draw-call bound**, not fill bound: 890 draws at both resolutions,
  and 720p only buys ~15 %. Reducing it means merging static landmark meshes,
  which is the next performance task, not a settings slider.
- Grove's first visit still compiles a shader: one 152–162 ms frame appears in
  every run that crosses into the Grove for the first time. It is a hitch, not
  a sustained cost, and it needs a warm-up pass or a precompiled shader to fix.

## Tooling added

- `tools/qa/qa_region_tour.gd` — the per-region benchmark above.
- `tools/qa/qa_character_studio.gd` — isolated portraits with the real eyeballs,
  used to judge the sculpt apart from gameplay lighting.
- `tools/qa/qa_probe_plates.gd` — lists thin plates with size and albedo.
- `tools/qa/qa_alpha10_input.gd` — simulates key/pad/mouse events and asserts the
  legend switches and modals take focus.
- `qa.ps1` no longer reports a fake failure when Godot writes a warning to
  stderr (QA-042).

## Not verified

No human play, child test, physical controller, touchscreen or listening test
was performed. Controller support was checked by simulating events in-engine;
deadzone feel, stick drift and handheld ergonomics are unmeasured. Character art
is a clear step up from stacked primitives but is still stylised and would
benefit from a dedicated sculpting pass on faces and hands.
