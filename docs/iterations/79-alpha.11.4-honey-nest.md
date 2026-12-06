# Iteration 79 — Alpha 11.4 first slice: Honey's Nest

**Date:** 5 December 2026
**Branch:** `godot-development`
**Code:** `35bb0da` (first slice commit); records and later checkpoint hashes are in the final report
**Tag:** none new; `godot-alpha.11.0`–`11.3` stay at `c4a263e` / `f7dbaf1` / `fea35f6` / `00a640e`

## What shipped

Alpha 11.4's first character slice is **Honey's Nest**, tucked under a Star
Tree bough in Sunbeam Meadow at `[2.8, 2.52, 5.6]`. It is present from the first
visit, before the finale, and is reached by walking the ordinary Meadow path and
zapping it with the ordinary E-key ray. It is a character prop, not a landmark:
no sixth landmark branch was added to `island_runtime.gd` and the rotor seam is
unchanged.

The first zap earns **one Codex Story page** rather than a treasure or trophy.
`AdventureSave` now owns a separate, allow-listed `story_pages` dictionary
(`honey-nest`), and the Codex counts `pages + story_pages` under **Story pages**
while Treasures stays exactly where it was. Re-zapping replays the caption but
never pays a second page. The page and the `honey-nest` story flag are written
through the normal checkpoint and survive a real rebuild and a disk reload.

Honey's exact line is baked, not runtime TTS:

- id `story-honey-nest`, voice `af_sky`, speed 1.05
- **4,325 ms**, **34,131 bytes**, SHA-256
  `3adddc5247a5bb155ff6167c75c5ba5f28f8a0d92053838f437a1147391f3b42`
- caption: “That's my nest. I built it out of warm things. Do not make it
  weird.”

Earning the page changes the world: a warm halo and light come on, a small
cream story page rises out of the woven bowl, and ten warm motes drift from the
nest. Honey performs her `warm` face and flies to the nest for the line. Reduced
motion holds the light and page still and stops the motes. The prop is built
from the existing `Scenery` primitives and one `ZapTarget`; the voice, caption,
Codex and save paths are the existing ones.

The nest is visually authored as a woven bowl rather than a smooth hoop: three
shrinking twig courses, thirteen radial twigs, seven protruding ends, a mossy
bough, a dark cushion, and a small blue keepsake. The page is a cream card with
its own glow, only visible after discovery.

## Why this is not a sixth landmark or trophy

The roadmap's next milestone is **11.4 Honey and the Others**, not another
11.3 landmark replacement. The five authored landmarks already end in a
trophy-style return reason; a sixth would copy that pattern and would not
advance character relationships. This slice deliberately avoids the
`landmark_art.gd` `KINDS` registry, which belongs to the authored landmark
replacement pass. Instead it uses the existing character seams: `Scenery`
primitives, one ordinary `ZapTarget`, the ordinary E-key ray, the existing
voice/caption queue, the existing Codex, and the existing save writer. It adds
no landmark branch to `island_runtime.gd`; the rotor seam and the landmark
registry are untouched. The player-visible payoff is a character page and a
warm, persistent nest, not another collectible.

## Verification

### Full gate

- `godot/build/qa/alpha11.4-honeynest-suite2/`: **SUITE PASSED — 32 scripts,
  0 failures**, measured **199 s** between the first (17:43:39) and last
  (17:46:58) test log.
- Native `qa_complete_campaign` in
  `godot/build/qa/alpha11.4-honeynest-campaign3/`: **CAMPAIGN PASSED — 108
  checks, 0 failures, 362 s**, exit 0, real Meadow → Grove → Falls → Peaks →
  Words → Cove → Hollow route with both optional discoveries, all five stars,
  the postgame lantern and reload. **505 turn / 49 pitch injections, 0 look /
  1 move fallback**; the fallback re-asserted the ordinary forward action
  after a lost injected key and is recorded rather than hidden.
- Gate total **576 s** from the first suite log (17:43:39) to campaign exit
  (17:53:15), measured by the shell's start/end markers.

### Focused evidence

- `godot/build/qa/honeynest-island-hours5.log`: **212 checks, 0 failures,
  exit 0**. Adds the nest's existence, the Meadow hub visibility owner, the
  16-twig one-batch MultiMesh, layer-2 target, non-colliding body, aim ray,
  baked clip and exact caption, initial dark/unread/page-hidden state, the
  one-page story ledger without a treasure, warm lit world change, reduced
  motion hold on the light and page, rebuild-safe story flag and page, and the
  no-double-pay replay. `adventure_smoke` also adds the edited-save and
  old-save (`story_pages` absent) coverage.
- `godot/build/qa/alpha11.4-honeynest-capture5/`: **24 checks, 0 failures in
  45 s**, native, one world. Walked the Meadow path to the nest, proved the ray
  target, used the real E-key ray, checked the exact voice and caption, the
  Codex **Story pages 1**, hid the nest on the Grove rebuild, returned and
  checked the warm rebuilt nest, a disk reload, and a second walk back. The
  four PNGs were opened and inspected: the nest before discovery, the exact
  line with Honey at the tree, the Codex ledger, and the persistent warm nest
  after reload.
- `godot/build/qa/honeynest-island-hours5.log` and the capture both keep
  `Treasures 0 / 23`: this slice is deliberately outside the trophy ledger.
- Measured at **1920×1010** with VSync off in that capture: **287.0 mean /
  287 max draw calls, 5.51 ms mean / 6.81 ms p95**, hidden-nest baseline
  **274.0**, delta **13.0 calls**. The first pass was 28 calls before the twig
  batch; the final MultiMesh is the 13-call figure.

### Lineage

- Code commit: `35bb0da` (Honey's nest, the baked clip, the save field and the
  capture).
- Records/evidence commit: this records checkpoint. The final docs-only
  pointer is HEAD and its exact hash plus real elapsed wall clock are reported
  in the final report.

## Audits

The first independent audit of the actual diff and evidence is pending; its
findings and the re-audit will be recorded here.

## Still open

- The absolute Pebblecount Cove draw-call reduction remains open W-13 work.
  This slice does not touch the Cove scene: previous measurements were **688.0
  calls against a 681.0 baseline**, far above the 450-call target.
- Human listening, child-paced play, controller, touch and a human visual
  review are still unproven.
- The rest of 11.4 remains: a character beat on every island, two hauntings,
  and postgame relationship evolution.
