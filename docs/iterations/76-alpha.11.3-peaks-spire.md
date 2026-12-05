# Iteration 76 — Alpha 11.3: The Pattern Tower

**Date:** 5 December 2026
**Milestone:** 11.3 Faces and Places — third slice, shipped on `godot-development`
**Code checkpoint:** `df37f31` (the first implementation was `30f497e`; the seam repair was `39e7c0b`)
**Records:** `6d3412f`; final measured record `7268e4e` at 14:38:08
**Cycle:** started 12:45:52; **109 min 47 s** to records commit `6d3412f`, **112 min 16 s** to final measured record `7268e4e`; later docs-only corrections follow
**Tags:** no new tag. `godot-alpha.11.3` remains the first-slice tag at `00a640e`
(tag object `df94d11`); 11.0, 11.1 and 11.2 are unchanged.

## What is playable

Pattern Peaks now has an authored **pattern tower** where the primitive spire
used to be: a tapered slate shaft on a stone plinth, copper bands and cap, a
copper needle, two red banners, Sun/Star/Leaf medallions, a glass belfry with a
warm lamp and a weather-vane cross that turns in the wind. The ordinary walk
from the meadow arrival reaches the tower and its ray target without stepping
around a sign or a collider; the capture now proves that exact arrival-path ray.

The capture walks in from the Peaks spawn to the central approach before it
zaps the tower through the normal `E`/trigger ray; the wonder is still the
landmark's ordinary response. The vane is a generic landmark wind part: it turns in ordinary play and
holds its current angle when reduced motion is on, without snapping to a rest
pose.

At dusk and night a **Cloud Button** sits at `[3.2, -0.3507194519042969, 10.6]`:

> A Cloud Button! The mountain sneezed and lost it. I am not going to press it.
> ... I pressed it.

The button is a four-hole wooden button with a cross-stitched thread, not a
smiley. Walking into it through the ordinary proximity path captions and voices
`secret-peaks-cloudbutton`, removes it, raises the Codex treasure ledger to
**21**, and the find survives a real save reload. It is hidden at other hours.

## The structure and the seam repairs

The spire is built through `landmark_art.gd`'s `KINDS` registry; no spire art or
spire-specific animation branch was added to `_add_landmark()` or
`island_runtime.gd`. The cycle also repaired the seams the audits named:

- `Parts` is a declared type with `water`, `leaves`, `wind`, `rotor`, `lens`,
  `beam` and `light`. The runtime consumes fields, not magic string keys.
- `Target` is a declared value with `size` and `at`; `target(kind)` returns it
  instead of an untyped dictionary.
- Wind motion lives in `LandmarkArtBuilder.tick_wind(parts, time,
  reduced_motion)`. The runtime calls that generic function; the vane loop is no
  longer runtime landmark logic.
- A rotor kind must declare its authored rest angle in `KINDS`
  (`wheel.rotor_rest = 0.18`). `rotor_rest(kind)` reports a missing declaration
  loudly instead of silently inheriting a zero angle.
- The spire's collision bodies are `SpirePlinth`, `SpireShaft` and `SpireHead`;
  the test checks every body's name and that each belongs to the landmark.
- Reduced motion now holds the vane's current angle; the earlier rest-angle
  snap was removed from the runtime, the island test, the campaign and the
  capture.

## The art

`godot/tools/build_peaks_spire.py` builds the model from scratch in Blender
4.5.3. The static forms merge by material; the vane is one multi-material mesh
under a single `SpireVane` pivot. The finished GLB is **12 MeshInstance3D nodes**
(11 static material groups plus the vane), **11 materials**, **20,376 triangles**,
**10,396 Blender source vertices / 28,789 GLB position vertices**, **1,058,440
bytes**, SHA-256
`e755216a93d18d21181b3f2c8159c5dfab5d1d704dfffd0e54eab3ec4da3cd43`.
The material merge removed three near-duplicate stone/slate/banner materials,
taking the first build from 17 meshes to 12. The source, hash, size, licence
and modifications are in `godot/ASSET_CREDITS.md`.

The tower is placed at the existing landmark point, so the route, the lesson
approach and the old plinth footprint are unchanged. The ray target sits at
local `[0, 3.35, 1.65]`, with size `[2.0, 4.0, 0.9]`; it is the tower's own
layer-2 `ZapTarget`, not a proxy that writes narration state.

## Verification

All final-code numbers are from `df37f31`:

- Full gate `godot/build/qa/alpha11.3-spire-gate5/`: **SUITE PASSED then
  CAMPAIGN PASSED — 32 scripts / 0 failures and 108 campaign checks / 0
  failures**, exit 0. The suite portion was **195 s**
  (14:21:28.81 → 14:24:43.90); the campaign itself reports **451 s**
  (14:24:43.90 → 14:32:17.73), with **505 turn / 49 pitch injections and 0/0
  look/move fallbacks**. The first suite log to campaign exit is **649 s**.
- The campaign's route-level Peaks assertions pass:
  `The campaign arrives at the authored Peaks spire`,
  `The spire vane turns on the campaign route`, and
  `Calm mode holds the campaign spire vane at its current angle` (log lines
  104–106).
- `island_hours_smoke`: **158 PASS / 0 FAIL**, including the authored spire,
  measured 12 meshes, three owned collision bodies, the arrival-path ray target,
  the spoken wonder, the turning vane, reduced-motion hold, the Cloud Button's
  dusk/night window and shipped clip, walk-in discovery, removal, reload and
  the ledger increment.
- Native `qa_peaks_spire_capture` (`godot/build/qa/alpha11.3-spire13/`):
  **37 checks / 0 failures in 54 s**. It walks in from the Peaks spawn to the
  central approach, proves the ray collider is the landmark target, zaps the
  wonder, checks the voice channel and the exact caption, exercises the vane and reduced-motion hold,
  checks the Cloud Button is absent by day and present at dusk, walks into it,
  checks voice/caption/removal, opens the Codex at `1 / 21`, rebuilds the island
  to prove it does not respawn or pay twice, and reloads the save.
- Measured performance in the same capture, VSync disabled, at the actual
  output size **1920×1010** (the requested 1280×720 is not what the native
  window produced):
  - day: `draw_mean=412.0`, `draw_max=412`, `frame_mean_ms=5.61`,
    `frame_p95_ms=6.64`; hidden-spire baseline `398.0`; delta **14.0 calls**.
  - night: `draw_mean=421.8`, `draw_max=422`, `frame_mean_ms=6.01`,
    `frame_p95_ms=7.24`; hidden-spire baseline `408.0`; delta **13.8 calls**.
  The gate checks now fail above **450 mean calls** or **16.6 ms p95**, and the
  baseline hides the spire from the same camera and lights so the delta is
  attributable. The raw capture log is saved beside the stills as
  `qa_peaks_spire_capture.log`.
- Stills inspected: `peaks-spire-day.png`, `peaks-spire-night.png`,
  `peaks-cloudbutton.png`, `peaks-cloudbutton-found.png` and
  `peaks-cloudbutton-ledger.png`. The day/night silhouette, copper needle,
  banners, lamp, X-stitched button, found caption and `1 / 21` ledger were
  checked; this is an automated visual inspection, not a human review.
- Voice: **168** current clips in the manifest; `secret-peaks-cloudbutton` is
  5,725 ms / 45,657 bytes.
- Simulated dropped-input capture (`godot/build/qa/alpha11.3-spire12/`):
  **37 checks / 0 failures in 57 s**, with the raw look and W events dropped;
  `LOOK_FALLBACKS=1`, `MOVE_FALLBACKS=4`; the whole spire/Cloud Button/ledger/
  reload path still runs through the normal action and `_look` chains.

## Audits and repairs

Three independent audit passes were run on the real diff and evidence. The first
found that the capture proved a side approach rather than the ordinary arrival
path, that the performance claim was a total-scene sample with a 900-call
threshold, that the vane loop still lived in the runtime, that the target was
untyped, and that the 17-node art was not the promised handful. All were fixed:

- the capture now stands on the central arrival path and asserts the ray hits
  `landmark_target`; it passes;
- wind motion moved to `LandmarkArtBuilder.tick_wind`, `Target` became typed and
  rotor rest moved into `KINDS` with a loud missing-entry path;
- the art dropped to 12 nodes / 11 materials, and the capture measures the
  spire's 14-call delta against a hidden-spire baseline with 450 / 16.6 ms
  assertions;
- stale “approach from the west” and “returns to rest” comments were removed;
- the capture log is persisted and the actual 1920×1010 size is recorded.

The second audit confirmed those fixes and asked for the final gate on the
repaired commit and the records. The third audit then found stale historical
numbers (`139/0`, `38/0`, `56 s`, and seven remaining after the second slice),
two stale comments, and that the spire interaction still began from a direct
placement. All were fixed: the records now say **140/0**, **39/0 in 55 s** and
**eight** remaining after the second slice, the comments match the hold-current
behaviour, and the capture now walks in from the Peaks spawn (`37/0 in 54 s`).
The gate was rerun on the final code after that change. That rerun (gate3)
exposed a separate harness defect: when the native window began unfocused,
the injected mouse motion was dropped and the first walk sat at yaw 0 for
18.6 s (16 checks, 3 failures). The first fix re-asserted look, but a final
audit showed movement keys could be dropped too, leaving `vel=0`. The completed
fix re-asserts both look (through `_look`) and movement (through the ordinary
`forward` action), counts each recovery, and leaves the raw events as the
primary path. A simulated-drop capture (`alpha11.3-spire12`, raw look and W
events deliberately dropped) passed **37/0 in 57 s** with `LOOK_FALLBACKS=1`
and `MOVE_FALLBACKS=4`; normal gate5 passed with **0/0** fallbacks, so the
focused path stayed authoritative.

## What this cycle did not do

- Seven of W-09's ten placeholder targets remain: the Words stage, the Cove
  lighthouse and the repeated island props, plus the character-idle pass.
- No human listening, loudness, child-paced, controller, touch or human visual
  review was done. The capture is scripted native evidence.
- No new tag and no Windows export were made; the branch is the delivery.
- Draw-call measurements are total-scene native editor-runtime counters at
  1920×1010, not packaged-EXE numbers; the hidden-spire delta is the landmark
  attribution.
- The campaign's Peaks assertions prove route arrival, existence and vane
  behaviour; the Cloud Button's full discovery is proven by the native capture,
  not by the campaign, which does not set an hour to force the find.

## Next

Continue 11.3 with the next W-09 target (Words stage or Cove lighthouse),
keeping authored source, material-merged GLB, a measured draw/frame sample and
one return-reason content beat per landmark. Then the character-idle pass.
