# 152 — the pond rim finished, the look measured, and a second reason to return

## What changed

1. **The pond rim has stone.** The 22 rim colliders around `(-16, 8)` were
   invisible posts since W-09 row 4 was recorded. The shore now carries a kerb of
   `Rock_1.glb` instances at the same spots, with the bridge gap kept, as one
   `MultiMeshInstance3D` (`PondRimStones`): one draw call, no new collider. From
   the real chase camera 13.0 m from the pond centre, 56 of 2,304 frame samples
   (2.4 %) change when the ring is hidden, and the pond band mean reads
   0.277 with stones against 0.270 without.
2. **A play-distance look probe exists.** `qa_look_play.gd` measures the still a
   child actually sees: the arrival stand of each zone, the chase camera, the
   zone's opening lamp as the aim. Cove leads at structure 0.142; **Tallybrook
   Falls is weakest at 0.101 with 72 colours**.
3. **Three second-run finds.** `grove-tin-kettle`, `words-paper-boat` and
   `cove-brass-button` are built only when the zone's star is saved, so a first
   walk is unchanged and a return has one new find. Each pays 10 once and leaves
   the world. `qa_second_run.gd` proves absence before the star, presence after
   it, reach by walking (2.8–4.1 m, 0.3–0.5 s), the caption, and no return after
   a reload.

## What was tried and withdrawn

The falls look pass did not land. Three changes were measured with the same
probe — a wider grass size range with a deeper low tone, a near tuft ring around
the island centre, and a wider falls ground palette — and the falls structure
read 0.103, 0.103 and 0.101 against a 0.102 start. All three were reverted
because none of them earned its change. The flat band is the terrain surface at
that stand, so the lever is a terrain-material pass, not scatter or a palette
nudge. That pass is the next look item.

## Evidence

- `qa_look_play.gd`: 7 checks, 0 failures; stills in `docs/qa/152-pond-rim/`.
- `qa_second_run.gd`: **24 checks, 0 failures, 231 s** (the audit ran it to completion).
- Full suite: **SUITE PASSED — 59 of 59 scripts, 0 failures**, exit 0
  (`build/qa/152-suite-green2`); pad **30 checks, 0 failures**
  (`build/qa/152-pad-final`).
- The look numbers and the withdrawal table are in
  `docs/qa/152-pond-rim-and-second-run.md`.
- The two capture probes that hard-coded the Codex total (`/ 22`, `/ 23`) now
  read `treasure_totals().total`, because the authored total is 26 on this tree.

## Open

- The falls look pass (§2) is measured but not improved.
- A find touched while another line speaks still loses its own line; older than
  this pass, recorded in the QA note, not fixed.
- The three new finds have caption text and no baked voice clip.
- No human, child or controller review.
