# Iteration 79 — Alpha 11.4 first slice: Honey's Nest

**Date:** 5 December 2026
**Branch:** `godot-development`
**Code:** `ed5695d` (final target/test cleanup; feature checkpoint `4e8c0d4`).
The records checkpoint is `10a2766`; the final evidence pointer is the docs
HEAD reported with its exact hash in the final report.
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
shrinking twig courses, nine radial twigs and seven protruding ends (sixteen
twig meshes in one MultiMesh), a mossy bough, a dark cushion, and a small blue
keepsake. The page is a cream card with its own glow, only visible after
discovery.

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

- `godot/build/qa/alpha11.4-honeynest-final/suite/`: **SUITE PASSED — 32
  scripts, 0 failures**, measured **193 s** between the first (18:27:42) and
  last (18:30:55) test log on the corrected code.
- Native `qa_complete_campaign` in
  `godot/build/qa/alpha11.4-honeynest-final/campaign/`: **CAMPAIGN PASSED —
  108 checks, 0 failures, 360 s**, exit 0, real Meadow → Grove → Falls → Peaks →
  Words → Cove → Hollow route with both optional discoveries, all five stars,
  the postgame lantern and reload. **505 turn / 49 pitch injections, 0 look /
  0 move fallback**.
- Gate total **557 s** from the first suite log (18:27:42) to campaign exit
  (18:36:59), measured by the shell's start/end markers.

### Focused evidence

- `godot/build/qa/alpha11.4-honeynest-final/suite/island_hours.log`: **212
  checks, 0 failures, exit 0** on the corrected code. Adds the nest's existence, the Meadow hub visibility owner, the
  16-twig one-batch MultiMesh, layer-2 target, non-colliding body, aim ray,
  baked clip and exact caption, initial dark/unread/page-hidden state, the
  one-page story ledger without a treasure, warm lit world change, reduced
  motion hold on the light and page, rebuild-safe story flag and page, and the
  no-double-pay replay. `adventure_smoke` also adds the edited-save and
  old-save (`story_pages` absent) coverage.
- `godot/build/qa/alpha11.4-honeynest-capture8/`: **29 checks, 0 failures in
  79 s**, native, one world. Walked the Meadow path to the nest, proved the ray
  target, used the real E-key ray, checked the exact voice and caption, the
  Codex **Story pages 1**, hid the nest on the Grove rebuild, returned and
  checked the warm rebuilt nest, then **shut the game down and booted it again
  from the save file** before checking the page, the warm nest and a second
  walk back. The five PNGs were opened and inspected: the clean empty nest
  before discovery, the exact line with Honey at the tree, the Codex ledger,
  the rebuilt nest, and the fresh-boot reload with no unrelated caption.
- The focused test asserts the story page does not pay a treasure; the native
  capture shows the Codex still at `Treasures 0 / 23`. This slice is
  deliberately outside the trophy ledger.
- Measured at **1920×1010** with VSync off in that capture: **287.0 mean /
  287 max draw calls, 6.11 ms mean / 7.69 ms p95**, hidden-nest baseline
  **274.0**, delta **13.0 calls**. The first pass was 28 calls before the twig
  batch; the final MultiMesh is the 13-call figure.

### Lineage

- Final code checkpoint: `ed5695d` (named target and clean legacy test boot).
  Feature checkpoint `4e8c0d4` carries the nest, clip, save-field fix and
  capture; its parent `35bb0da` is the original slice commit. Records checkpoint
  is `10a2766`.
- Records/evidence commit: this records checkpoint. The final docs-only
  pointer is HEAD and its exact hash plus real elapsed wall clock are reported
  in the final report.

## Audits

### Independent audit 1 — `fff6ea1`

The first audit examined the diff and evidence rather than the record alone and
reran `island_hours` itself (212/0). It scored spec 6/10, design 5/10,
correctness 6/10 and quality 6/10. Its actionable findings and resolutions:

1. **Story-only save dead end (correctness, fixed).** A save with
   `story["honey-nest"]` but no `story_pages` showed a lit nest and
   `Story pages 0`; zapping only replayed the line. `story_pages` is now the
   single owner. `AdventureSave` migrates the narrative flag after `story`
   loads and derives the flag back from the page, so both shapes agree. A new
   world-level test in `adventure_smoke` writes a story-only legacy checkpoint,
   boots the real Meadow, checks the lit nest and migrated page, and zaps it;
   `adventure_smoke` passes with 0 failures. The first version of that test
   exposed that the migration ran before `story` loaded; the order was fixed,
   not the assertion. The migrated page is derived again on every load until an
   ordinary write persists it; no page is lost, and the test covers the boot.
2. **Reload was only in-memory (evidence, fixed).** The capture now shuts down
   the game, boots a new process from the save, checks exactly one page and the
   warm rebuilt nest, and captures the fresh-boot still. The 29-check capture
   passes in 79 s.
3. **Unrelated hint in the “before” still (evidence, fixed).** The capture now
   waits for the caption queue to clear before the empty-nest still; it also
   waits before the rebuilt and fresh-boot stills. The final five stills were
   opened and inspected and have no unrelated caption.
4. **Twig description was false (record, fixed).** The model is nine radial
   twigs plus seven protruding ends, sixteen in one MultiMesh; the iteration
   now says that.
5. **Split page id/state and an unused append (quality, partly fixed).** The
   page id is a single `AdventureSave.STORY_PAGE_HONEY_NEST` constant used by
   the save and Meadow, and the ledger is derived from the same dictionary;
   `meadow_extras.append(honey_nest)` was removed.
   The nest hold timer now releases only its own target, so a later festival or
   finale hold cannot be cleared by the four-second nest timer.

Accepted, not reworked in this slice: the character prop is deliberately not a
`landmark_art.gd` `KINDS` item (the design rationale above; building it there
would create the sixth trophy the roadmap forbids); the Codex page is a counted
story entry without a separate reader screen (MVP ledger, not a new UI); the
line/caption still has an authored copy in `extra_lines.json` for the bake and
a runtime copy in `meadow.gd`; and the prop remains in `meadow.gd` rather than a
new class. Those are recorded quality debt, not hidden claims. No Windows export
was attempted because this is a first slice with no new tag, not a release gate.

### Independent audit 2 — `10a2766`

The second audit reran `island_hours` (212/0) and `adventure_smoke` (0), opened
all five stills and confirmed the final suite, campaign and capture. It scored
spec 6/10, design 5/10, correctness 7/10 and quality 5/10. Findings and fixes:

1. **“Fresh-process” overclaim (correctness, fixed).** `_shutdown()`/`_boot()`
   create a new game instance in the same Godot process. Every record now says
   **fresh game boot** and the iteration says explicitly that it proves a
   disk-backed reload, not a new OS process.
2. **Stale focused path and unsupported ledger line (evidence, fixed).** The
   iteration now cites `docs/.../alpha11.4-honeynest-final/suite/island_hours.log`
   (18:27, final code), and says only that the test asserts no treasure while
   the capture shows `Treasures 0 / 23`.
3. **Migration derived on every load (record, fixed).** The record now states
   that a migrated legacy page is derived again on each load until an ordinary
   write persists it; no page is lost and the world test covers the boot.
4. **Unnamed target and test leak (quality, fixed).** The target is now
   `HoneyNestTarget`, the focused assertion checks that name, the legacy world
   test stops the explorer/audio before freeing its game, and the final exact
   suite/campaign were rerun on `ed5695d`.
5. **Contract exception and page depth (record, fixed).** `ROADMAP.md` and
   `MISSION_STATE.md` now name the deliberate character-seam exception and the
   page as a counted ledger entry; the iteration already records the accepted
   quality debt.

### Independent audit 3 — pending

Run against the final `ed5695d` code, final gate and these records; its result
is recorded with the final pointer.

## Still open

- The absolute Pebblecount Cove draw-call reduction remains open W-13 work.
  This slice does not touch the Cove scene: previous measurements were **688.0
  calls against a 681.0 baseline**, far above the 450-call target.
- Human listening, child-paced play, controller, touch and a human visual
  review are still unproven.
- The rest of 11.4 remains: a character beat on every island, two hauntings,
  and postgame relationship evolution.
