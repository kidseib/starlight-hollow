# 11.15 W-09 — moon observatory and repeated portal arch

**Built**

- Replaced the last procedural `LandmarkArtBuilder` kind, `KINDS.moon`, with
  `lantern-moon-observatory.glb`: a carved stone base and stair, eight orbit
  piers, an eighteen-block ring with highlighted stones, paired lanterns and a
  finial. The code still owns the glow disc, seven orbiters, beam and OmniLight,
  so wonder-targeting, reduced motion and beacon state are unchanged.
- Replaced every procedural portal vault in `IslandRuntime._add_portal` with
  `island-arch.glb`: a timber arch and leaf brackets, sun-medallion keystone,
  hanging lanterns, planters and a star finial. The portal swirl, veil, lock
  thicket, destination title, travel logic and star gate stay code-owned.
- Both models are original Blender 4.5.3 work from
  `tools/blender/build_w09_setpieces.py`, joined to **six material surfaces
  each** so one model costs six draws, not one per block. Every model node and
  material join is required at runtime with an explicit fallback; a broken
  import logs and still leaves a playable landmark.
- The moon model is instantiated once far below the Meadow under the loading
  veil, and `island.landmark` is a warmup point, so the first view of Lantern
  Hollow does not compile the new material set. The arch is part of the first
  Meadow scene, so later islands reuse the compiled resource.

**Why these two**

- `KINDS.moon` was the only landmark kind still built entirely by code, and the
  moon is the centre of Lantern Hollow's frame.
- The portal arch is the most repeated authored slot in the game. It is seen at
  every island departure and arrival, so replacing the vault upgrades all seven
  frames at once without adding a new system.

**Verification**

- `w09_setpieces_smoke.gd` loads every island, checks the moon model's scene,
  six material surfaces, ring/node count and fallback path, checks every portal
  arch and a missing-model fallback, and verifies `island.landmark` is a warmup
  point. **0 failures.**
- `qa_w09_capture.gd` captured Meadow arch, Hollow moon, Hollow moon close and
  Hollow arch. Before stills come from the `a8e7f8c` worktree: **3 checks, 0
  failures, 52 s** after the base cleanup (50 s on the before tree).
- Stills: `docs/screenshots/11.15-w09/`; logs and hashes:
  `docs/qa/11.15-w09/README.md`.
- Full suite after the W-09 integration: **37 scripts, 37/37 PASS, exit 0**;
  parse gate **144 scripts, 3 shaders, 0 broken**.

**Open**

- Three W-09 placeholder targets remain (the same count as before this slice
  minus the moon and the repeated arch). Character idles and broad human,
  controller and touch review also remain.
- No real player view of the new models is claimed from these automated
  captures.
