# Iteration 77 — Alpha 11.3 fourth slice: The Lighthouse Keeper's Mail

**Date:** 5 December 2026
**Branch:** `godot-development`
**Code:** `c7cf985` (initial slice `0b87c89`; source cleanup `ac8e64f`)
**Tag:** none new; `godot-alpha.11.3` remains at `00a640e`

## What shipped

Pebblecount Cove's procedural lighthouse is now a hand-authored Blender
landmark, `cove-lighthouse.glb`, built through the existing
`landmark_art.gd` `KINDS` registry. It keeps the old footprint, height, beacon
lens and ray role, but replaces the flat tower with a whitewashed lower and
upper shaft, coral tide-bands, a blue door with a brass knob, two lit windows,
a stone gallery with brass railings and a copper vent. The runtime still owns
placement, the wonder target, the warm/cold beacon switch and the island hour;
`island_runtime.gd` gained no lighthouse branch.

The new **Tide Mail** is a low-tide-only message in a bottle at
`[-3.4, 0.35, 10.9]`. Walking into it through the ordinary proximity path
plays `secret-cove-bottle`, captions the exact authored line, removes the
bottle, raises the Codex treasure count to **22**, and survives a real island
rebuild and a reload. The bottle has its own small green-glass/cork/scroll
trophy rather than falling through to a generic orb.

The rotor seam was tightened first. `rotor_rest()` now returns the explicit
`ROTOR_REST_MISSING` sentinel instead of `0.0`; `configure_rotor()` is the one
builder guard, leaves a rotor pose untouched and returns false when the
registry has no authored angle. The wheel builder exposes no rotor when that
guard fails. `island_hours_smoke` drives the guard with a dummy rotor, checks
that a missing declaration cannot produce a working zero-angle rotor, and
checks that the real wheel still uses its authored **0.18**.

## Verification

### Full gate

`godot/build/qa/alpha11.3-cove-gate2/`:

- **SUITE PASSED: 32 scripts, 0 failures**, suite **189 s** from the first
  suite log (`15:11:27`) to the last (`15:14:36`).
- **CAMPAIGN PASSED: 108 checks, 0 failures, 359 s**, native route, exit 0.
- **504 turn / 49 pitch injections, 0 look / 0 move fallbacks**.
- Gate total **552 s** from first suite log to campaign exit.

The campaign drove the real Meadow → Grove → Falls → Peaks → Words → Cove →
Hollow route, including the Cove beacon, both optional discoveries, all five
stars, the postgame lantern and reload. The new optional Tide Mail is not
forced into the campaign; the capture owns that proof.

### Focused evidence

- `godot/build/qa/alpha11.3-cove-focus2/island_hours.log`: **176 checks,
  0 failures, exit 0**. Adds the authored lighthouse, seven meshes, three
  named collision bodies, a capsule sweep that cannot cross the tower, the
  forward ray target, the low-tide window, hiding outside low tide, walk-in
  discovery, reload and ledger, as well as the rotor guard regression.
- `godot/build/qa/alpha11.3-cove-capture5/`: **34 checks, 0 failures in
  56 s**, native, one world. Walked in from the Cove arrival path to the
  lighthouse, zapped the wonder through the normal ray, walked continuously
  from that path to the Tide Mail (no staging teleport), took the still from
  the reached approach, discovered it, checked the voice and exact caption,
  the Codex `1 / 22`, a real rebuild with no respawn/double pay, and reload.
  The five PNGs were opened and inspected: low-tide tower, night tower, the
  bottle on the path, the found caption, and the `1 / 22` ledger.
- `qa_cove_lighthouse_capture` measured at actual **1920×1010**, VSync off:
  day **693.6 mean / 697 max draw calls**, **5.58 ms mean / 6.84 ms p95**,
  hidden-lighthouse baseline **690.0**, authored delta **3.6 calls**. The
  absolute count is above the 11.7 **450-call** target because Pebblecount
  Cove's existing market already draws about 690 calls at this angle. That
  budget miss is recorded as an open scene-wide performance item; this slice
  gates its own bounded delta and the 60 fps frame time.

### Artifact

- `godot/assets/models/cove-lighthouse.glb`: **7 MeshInstance3D nodes, 7
  material surfaces, 8,112 triangles, 4,150 Blender source vertices,
  516,320 bytes**, SHA-256
  `af579ff7b416a7ec617a5a2cfae7dc5b0b14be4f053279db54d49327a367b9b5`.
- Source: `godot/tools/build_cove_lighthouse.py`.
- Voice: **169 current clips**; `secret-cove-bottle.ogg` is 47,936 bytes and
  6,050 ms. The line is baked, not runtime TTS.
- Credits: `godot/ASSET_CREDITS.md` records the original source, hash, size and
  licence position.

## Audits

The first independent audit of the actual diff and evidence found three
material gaps: the bottle was staged by a teleport rather than reached from
the arrival path; the lower collision cylinder (1.0 m) was narrower than the
authored 1.34 m tower; and the rotor regression probed the helper but not the
builder guard. All three were fixed:

- the capture now walks from the lighthouse path to the bottle and takes the
  still at the reached approach;
- `LighthouseShaft` is now 1.30 m and the ray target moved forward to
  `z=1.80`, with a capsule sweep asserting the tower is solid;
- `configure_rotor()` is exercised with a missing entry and a dummy rotor:
  the pose stays at 0.7, no `rest_z` is written, and the function returns
  false; the real wheel configures 0.18.

The first audit also found no performance sample. The capture now measures the
lighthouse view against a hidden-lighthouse baseline; the absolute Cove scene
miss is explicit above rather than hidden.

## Open

- Human listening/loudness, child-paced play, controller, touch and a human
  visual review remain unproven.
- The scene-wide **450-call** target is not met in Pebblecount Cove (693.6
  measured, 690.0 baseline). The authored lighthouse's own delta is 3.6
  calls, so this is existing scene density, not the new landmark; it belongs
  to W-13 / 11.7.
- The night still shows the lighthouse as a blue-white silhouette with lit
  windows; the beacon lens only warms after the regional ending, matching the
  existing beacon state. No human playtest has judged whether that reads
  clearly enough at night.
- The focus-loss fallback is exercised only by the simulated dropped-input
  capture from the previous slice; this campaign ran with zero fallbacks.

## Lineage and cycle

Started **2026-12-05 14:42:36 -0800** on the first inspection.

- `0b87c89` — authored lighthouse, Tide Mail, voice, capture and rotor guard.
- `c7cf985` — widened collision, continuous bottle route, builder-guard
  regression, attributable frame sample.
- `ac8e64f` — source cleanup in the Blender builder.
- The records commit is the commit that adds this file; its hash and timestamp
  are the authoritative final HEAD on `godot-development`.

The cycle started **14:42:36**. The records commit is the commit containing
this file; `git show -s --format=%cI HEAD` is the authoritative end timestamp,
and the final handoff reports the exact elapsed time and HEAD hash. No
post-record commit is needed.
