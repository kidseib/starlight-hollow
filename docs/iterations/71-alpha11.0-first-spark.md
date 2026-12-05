# Iteration 71 — Alpha 11.0: the First Spark, the cold open and the full opening

**Date:** 5 December 2026
**Milestone:** 11.0 The First Fifteen Minutes — implementation complete in the tree; **not released**
**Code checkpoints:** `e203db5` (First Spark), `a86ae75` (audit fixes), `4e5d415` (timed route and stale-line purge), `1d31013` (cold open, cinematic captions, post-Cove route fix, full capture scenario), `9dcbf93` (cold-open timing and first clip-fit assertion), `2d3748a` (per-line fit/non-overlap assertion), `9147692` (explicit-duration fallback and its regression)
**Published:** `godot-alpha.10.9` at `24a808c` remains the only published tag. 11.0 has no tag, no release notes and no publication.

## Why this slice

The opening already had three mandatory discoveries before the Grove gate: the
tangled Mossy Puff, the floating sunbeam and the golden bud, plus the optional
starling behind the tree. What it did not have was a guided, on-path optional
find that rewards looking up, a piece of character comedy before the first
control, and an honest end-to-end capture of the first fifteen minutes. This
iteration adds all three without changing the sunbeam count, the gate or the
island order.

## What changed — the First Spark

- A young sapling stands at `(-6.5, 24.5)`, beside the path from the spawn to
  the first sunbeam. A little spark is caught in its top branches at 3.55 m,
  above the child's eye line, with a gold glow, a halo and drifting motes. The
  trunk is solid; the spark is the only part that moves.
- Walking within 6.5 m makes Honey say: *"Ooh! Something is sparkling in that
  little tree. Look up!"* The line is spoken and captioned, and goes through the
  existing FIFO queue.
- Zapping the spark frees it. It sneezes loose and zips toward the Star Tree
  while Honey says: *"A little spark sneezed itself loose! It zipped up to the
  Star Tree. I think it likes you."*
- The discovery id is `meadow-first-spark`, stored in the existing
  `discoveries` dictionary. `AdventureSave` whitelists it, old saves load, and a
  hostile save cannot invent it. The spark is optional and never gates the arch.

The stale-opening purge keeps `opening-spark-found` when the gate opens and
drops superseded sunbeam progress and the spark hint. The route's aim uses
injected mouse motion, not a direct rotation setter.

## What changed — the cold open

The cold open is actual pre-first-control content. `world/adventure/cold_open.gd`
is a pure timeline model with stable line ids, authored times, cues and a
`complete()` path for headless runs. The Meadow creates it from
`content.json` → `meadow.opening.cold_open`; `IntroCinematic` owns the display
production and the headless `meadow._enter()` calls the same model before
`_begin_play()`.

- `opening-cold-open-ahem` — *"Ahem. ... Tree? Did you just snore at me?"*
- `opening-cold-open-sunbeams` — *"Right. Sunbeams first. Manners later."*
- At +0.25 s the tree snores: the glow pulses, a large `z z z` appears over the
  crown, Honey recoils, and the existing sneeze effect plays.
- At +3.4 s a bright leaf falls from the crown and the existing rustle plays.
- Both lines are Kokoro clips (`af_sky`, speed 1.05) in the manifest, now
  **154 current clips**. The bake was incremental: 2 baked, 152 cached.
- The beat is 8.6 s long. The second line starts at 4.8 s and its clip is
  3.075 s, so the old 7.0 s duration cut “Manners later.” The headless
  assertion now checks every line's absolute start plus clip length against the
  beat end and checks that consecutive lines do not overlap; it fails on 7.0 s
  (49 pass / 1 failure) and passes at 50/50. The model's member default is 0.0;
  `setup()` requires or derives the duration. An omitted duration now uses the
  last authored time plus 6.0 s, not the old +2.0 s that ended at 6.8 s and cut
  the 3.075 s line. A separate regression seeds no `duration` and proves the
  last clip fits; the old fallback fails it (49/1).
- The HUD previously hid captions whenever the explorer was inactive, so the
  three cinematic lines and the cold-open lines were spoken but invisible. A
  `force_captions` flag keeps the caption card readable while the cinematic owns
  the screen and is cleared in `finish()`. This is asserted by
  `cinematic_smoke`.
- `ColdOpen.setup` rejects malformed line/cue shapes, rejects non-numeric times,
  drops empty text, and sorts valid lines and cues by time with stable source
  order for ties. The headless regression seeds a one-element line and a
  string-time cue, then asserts both are dropped and the remaining lines are
  sorted.

The cold-open state is session-only; it does not add a save key or change the
sunbeam progression. The headless hook is deliberately the same content model,
not a test-only copy.

## Post-Cove: what the workaround masked

The old `qa_complete_campaign` post-Cove block did three things after the return
arch: a second `game._travel("meadow")`, `hud.hide_menu()` plus
`explorer.set_active(true)`, and a rotation reset. The last two duplicated the
normal HUD/avatar state; the second travel was the load-bearing part.

With the workaround removed, the probe printed the real arrival state:

```text
post-Cove arrival: island=meadow active=true modal=false book=false
start=false queue=0 voice=true travel=false yaw=-1.23
```

There was no leaked modal, celebration book, start card, queued line or travel.
The only non-idle state was the expected chapter voice line, which does not
block walking. The first run then failed at:

```text
walk_to (0, 0, 9.2) stopped 9.4 m short after 47 dodge(s)
```

The Cove return arch lands at Meadow's **south-west** portal (`(-40, 14)` plus a
4.8 m inward offset), not at the central spawn. The harness walked a straight
line to the Star Tree and crossed the garden. The old second travel did not fix
a Cove state: it reloaded Meadow and put the explorer back at the central spawn,
which is why the old walk passed.

The fix is a path-aware walk through the existing junctions: `(-30, 14)` →
`(-18, 18.5)` → `(-8, 21.5)` → the tree at `(0, 9.2)`. There is no second
island load, no manual HUD/avatar reset and no rotation reset. The native
scenario is the path that broke without the workaround; any headless variant of
the same scenario would break at the same `walk_to` for the same geometry
reason. The final native rerun is recorded below.

## Audit history

- The first audit found the spark bob overwriting the release tween, the hint
  and payoff sharing `queued_recording`, and the walk-through sapling. All three
  were fixed: `spark_released` stops the bob, both lines use the FIFO queue, and
  a slim `StaticBody3D` makes the trunk solid. The payoff now says “spark”, not
  “star”, so it cannot be mistaken for a sixth Starberry.
- The second audit found the missing timed route and stale facts; the route was
  built and the records corrected.
- The third audit found that the route used a direct rotation setter and that
  the purge kept the spark hint. `_real_zap_at` now turns and pitches with
  injected mouse motion; the purge keeps only the payoff.
- The full-opening work found a fourth real issue: cinematic captions were
  hidden while the explorer was inactive. `HUD.force_captions` fixes it.

## Verification

- `opening_smoke`: **50 checks, 0 failures**. Includes the cold-open fired state,
  exact line ids, snore/leaf cues, every shipped recording, every line fitting
  and non-overlap, the omitted-duration fallback, the malformed and
  out-of-order guards, the First Spark, the stale-line purge and reload.
- Vacuity proof: with `_play_cold_open_headless()` temporarily disabled, the
  three cold-open state assertions fail (**47 pass / 3 failures, exit 1**); with
  the old 7.0 s duration, the all-line fit assertion fails **49/1, exit 1**; with
  the old +2.0 s omitted-duration fallback, the new fallback check fails
  **49/1, exit 1**. The independent malformed/out-of-order guards pass in all
  runs. Restored, the test is 50/0.
- `cinematic_smoke`: **13 checks, 0 failures**, including the cold-open beat,
  both lines and the caption override.
- Full headless suite (`build/qa/alpha11.0-final4`): **31 scripts, 0 failures**,
  including `opening` at 50/50. `quest_campaign` 207/0 is the separate quest
  campaign smoke.
- Continuous native opening capture
  (`build/qa/first-fifteen-full-final4/`): **25 checks, 0 failures, 76 s**.
  `full-opening-start` shows the cinematic caption; `full-cold-open-snore`
  shows the `z z z`; `full-cold-open-line` shows the “Ahem” line and Honey's
  recoil; `full-cold-open-sunbeams` shows “Right. Sunbeams first. Manners
  later.”; the First Spark and the open gate are captured after the same run's
  **19/19 route at 33 s**, with real keys and real mouse aim. The 33 s is a
  scripted route with perfect input and three capture waits, not a child's pace.
- Native `qa_complete_campaign` after the waypoint fix:
  **103 checks, 0 failures, 358 s** in `build/qa/post-cove-final/`; clean
  arrival, both optional discoveries and all five stars, with a real “walks
  from the meadow arch to the Star Tree” PASS. The pre-fix probe was 103 checks
  with 1 failure at that tree walk.
- Native `qa_first_fifteen` standalone:
  **19 checks, 0 failures, 32 s route** in `build/qa/first-fifteen-final/`
  (53 s including boot and capture); real keys and mouse aim, First Spark true,
  3/3 sunbeams, open gate.
- Voice: **154/154** available; `--check` clean. The two cold-open clips are
  2.975 s and 3.075 s.
- Current-tree Windows export `build/windows-alpha11.0-current2`: **PASS —
  192,614,408 bytes**, version `godot-alpha.10.9`; packaged smoke exit 0, 116.4
  FPS mean / 8.33 ms p95, 629 mean draw calls. This proves the current tree
  boots and runs on the packaged surface, but it is not an 11.0 release
  artifact and created no tag.
- Visual inspection: the final opening frames were inspected at 900×473 on the
  development GPU. This is not a child, controller, touch, listening or
  hardware playtest.

## What is next

11.0 is implementation-complete and **not released**. The open evidence is
human/child (listening to the two cold-open lines, a child-paced first fifteen,
and controller/touch play of the spark and cold open). A current-tree Windows
export and packaged smoke pass, but the artifact remains versioned 10.9; no 11.0
release artifact or tag was created. The next milestone is 11.1 Every Island
Has an Hour, followed by 11.2 Secrets Worth Telling. Any 11.0 release decision
is a separate owner-facing step; no tag was created here.
