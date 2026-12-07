# 11.15 W-09 — moon observatory and repeated portal arch

**Built**

- Replaced the last procedural `LandmarkArtBuilder` kind, `KINDS.moon`, with
  `lantern-moon-observatory.glb` (**bonus**, outside W-09's recorded ten): an
  authored glowing moon face with shallow craters, a carved stone base and stair,
  eight orbit piers, an eighteen-block ring with highlighted stones, paired
  lanterns and a finial. The code still owns the glow disc, seven orbiters, beam and OmniLight,
  so wonder-targeting, reduced motion and beacon state are unchanged.
- Replaced every procedural portal vault in `IslandRuntime._add_portal` with
  `island-arch.glb` (**counted W-09 target**): a timber arch and leaf brackets, sun-medallion keystone,
  hanging lanterns, planters and a star finial. The portal swirl, veil, lock
  thicket, destination title, travel logic and star gate stay code-owned.
- Both models are original Blender 4.5.3 work from
  `tools/blender/build_w09_setpieces.py`, joined to **seven material surfaces
  for the moon face and six for the arch** so one model costs a
  handful of draws, not one per block. Every model node and material join is
  required at runtime with an explicit fallback; a broken
  import logs and still leaves a playable landmark.
- The moon model is instantiated once far below the Meadow under the loading
  veil, and `island.landmark` is a warmup point, so the first view of Lantern
  Hollow does not compile the new material set. The arch is part of the first
  Meadow scene, so later islands reuse the compiled resource.

**Why these two**

- `KINDS.moon` was the only landmark kind still built entirely by code, and the
  moon is the centre of Lantern Hollow's frame. It is a sixth landmark kind, not
  one of W-09's recorded ten, so it is a visual bonus and is not counted.
- The portal arch is the most repeated authored slot in the game and one of the
  recorded repeated props. It is seen at every island departure and arrival, so
  replacing the vault upgrades all seven frames at once without a new system.

**Verification**

- `w09_setpieces_smoke.gd` loads every island, checks the moon model's scene and
  exact seven material surfaces, checks the base collision and the warmup point,
  checks every portal arch and its six material surfaces, and verifies the
  missing-model helper returns null and the authored moon preview builds.
  **0 failures.** It does not force a live missing-import path.
- `qa_w09_capture.gd` captured Meadow arch, Hollow moon, Hollow moon close and
  Hollow arch. Before stills come from the `a8e7f8c` worktree: **3 checks, 0
  failures, 51 s** after the authored moon face (50 s on the before tree).
- Stills: `docs/screenshots/11.15-w09/`; logs and hashes:
  `docs/qa/11.15-w09/README.md`.
- Full suite after the W-09 integration: **37 scripts, 37/37 PASS, exit 0**;
  parse gate **144 scripts, 3 shaders, 0 broken**.

**Open**

- Four recorded W-09 placeholder targets remain (the same count as before this slice
  minus the repeated arch); the moon is not counted. Character idles and broad human,
  controller and touch review also remain.
- No real player view of the new models is claimed from these automated
  captures.
