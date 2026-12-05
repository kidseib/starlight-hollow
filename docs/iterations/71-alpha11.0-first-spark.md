# Iteration 71 — Alpha 11.0: the First Spark

**Date:** 5 December 2026
**Milestone:** 11.0 The First Fifteen Minutes (first slice; not the whole milestone)
**Code checkpoints:** `e203db5` (slice), `a86ae75` (audit fixes), `5289cae` (timed route and stale-line purge)

## Why this slice

The opening already had three mandatory discoveries before the Grove gate: the
tangled Mossy Puff, the floating sunbeam and the golden bud, plus the optional
starling behind the tree. What it did not have was a guided, on-path optional
find in the first two minutes that rewards looking up and makes the Star Tree
feel like a place with a secret. The First Spark is that find. It does not change
the sunbeam count, the gate, or the island order.

## What changed

- A young sapling stands at `(-6.5, 24.5)`, beside the path from the spawn to
  the first sunbeam. A little spark is caught in its top branches at 3.55 m,
  above the child's eye line, with a gold glow, a halo and drifting motes. The
  trunk is solid; the spark is the only part that moves.
- Walking within 6.5 m makes Honey say: *"Ooh! Something is sparkling in that
  little tree. Look up!"* The line is spoken and captioned, and it is queued
  behind any line already playing rather than cutting it off.
- Zapping the spark frees it. It sneezes loose and zips toward the Star Tree
  while Honey says: *"A little spark sneezed itself loose! It zipped up to the
  Star Tree. I think it likes you."* The sapling remains.
- The discovery id is `meadow-first-spark`, stored in the existing
  `discoveries` dictionary. `AdventureSave` now whitelists it beside the
  opening sunbeams and the starling, so old saves load and a hostile save
  cannot invent it. Reload rebuilds the sapling without the star.
- The first spark is optional and never gates the Grove arch; the three sunbeam
  discoveries, the HUD count and the gate order are unchanged. The spark is a
  piece of the Star Tree's glow, not a sixth Starberry; the found line says so
  and the HUD star count stays at five.

## Voice

Two new Kokoro clips (`opening-spark-hint`, `opening-spark-found`) bring the
manifest to **152 current clips**. The bake is incremental and `--check` reports
0 missing; the hint is 3.475 s and the payoff 5.475 s. Both are imported `.ogg`
assets referenced by stable ids in `content.json`.

## Audit fixes

The first independent audit found three real issues, all fixed in `a86ae75`:

- The per-frame bob reset `spark.position.y`, so the release tween's vertical
  path was overwritten. `spark_released` now stops the bob before the tween;
  `opening_smoke` asserts the spark's global Y rises.
- The hint and payoff shared `queued_recording`, so a hint queued behind the
  intro could be overwritten by the payoff. Both now go through the existing
  FIFO `line_queue` via `_queue_or_record`; the test accepts a queued or spoken
  hint and rejects a dropped one.
- The sapling was walk-through. A slim `StaticBody3D` cylinder now makes the
  trunk solid; the test checks `TrunkBody` exists.

The payoff line was also changed from “tiny star” to “little spark” so it cannot
be mistaken for a sixth Starberry; the clip was rebaked at the new hash.

The timed route then exposed the other edge of that FIFO: a queued “Two
sunbeams!” line could still play after the gate was already open.
`_drop_stale_opening_lines` now drops superseded `opening-*` progress when the
opening completes, while keeping the optional `opening-spark-*` payoff;
`opening_smoke` seeds a stale line, the optional spark payoff and a normal
quip, then asserts only the stale line is dropped.

## Verification

- `opening_smoke`: **37 checks, 0 failures**. It asserts the spark exists before
  the gate, sits above eye level, has both shipped recordings, triggers the hint
  on approach, queues or speaks the hint rather than dropping it, saves the
  discovery on zap, checks the sapling's collider, verifies the freed spark's Y
  actually rises, leaves `sunbeam_count()` at zero, survives a reload, and drops
  stale sunbeam progress when the gate opens.
- `qa_first_fifteen`: **18 checks, 0 failures** in `build/qa/first-fifteen5/`.
  A fresh save, normal input and no teleporting: 31 s from the first control to
  the open Grove arch, with the First Spark (`spark=true`) and all three
  sunbeams. The route's spawn, spark, first-beam and gate captures were
  inspected at 800×450.
- Full headless suite (`build/qa/alpha11.0-d`): **31 scripts, 0 failures**.
- Native captures (`build/qa/first-spark4/` and `build/qa/first-fifteen5/`):
  `first-spark.png` and `first-spark-freed.png` show the spark inside the sapling
  and the freed spark off its old aim point; the gate frame shows the open arch,
  Honey and 3/3 sunbeams with no stale caption. This is a visual inspection on
  the development GPU, not a child playtest.
- Not verified: a human listener for the two clips, a controller/touch zap of
  the small target, a child's discovery of the sapling without the hint, and a
  child-paced first fifteen (31 s is a scripted route with perfect input). Those
  remain open for the milestone's completion.

## What is next in 11.0

1. Reproduce the post-Cove state that forced the campaign6 clean re-entry and
   remove that QA workaround.
2. Add the cold-open humour beat, then capture the full first fifteen minutes
   with a child's pacing in mind.

The milestone is not complete: the full-opening capture and the child-paced check
are still owed.
