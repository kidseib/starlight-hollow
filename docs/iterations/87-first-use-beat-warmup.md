# Iteration 87 — The four first-use beats stop stalling

**Date:** 6 December 2026 · **Version:** `godot-alpha.11.4` · **Code:** `cc72e14`
**Stamp:** `builds/2026-12-06_1800_cc72e14/`

## The report that started it

The previous stamp shipped with three clean packaged runs and one honest
exception: a later run of the same EXE on a loaded host hit **141.78 ms at
`golden_bud`**, and editor runs repeated **32–55 ms** frames at the golden bud,
Grove arch, lesson arrival and lesson solve. The gate allowed it, but it was
recorded open rather than argued away.

## What was actually first-use

Each beat paid for something on its own frame:

1. **Opening collects** called `_burst()`, which allocated a new
   `CPUParticles3D`, a `SphereMesh` and a fresh emissive material every time.
2. **The third sunbeam** also built a second throwaway emitter for the gate
   bloom, freed the thicket, revealed the grove trail and decoded a voice line.
3. **Lesson feedback** synthesized a new `AudioStreamWAV` per pickup, deposit,
   step and miss through `_play_tone`.
4. **Lesson arrival** decoded its prompt on the frame the child came close.
5. The warmup rendered hidden props from 5.2 m rings, but never the close-up
   view of the bud, arch or lesson board, and never emitted the one-shot
   particles.

Voice decode measured **1–2 ms** per clip, so audio was a contributor but not
the 141 ms story; allocation + first emission + first close-up draw were the
repeatable part.

## The change

- `OpeningQuest` builds one `SunbeamBurst` in `_ready` and restarts it at each
  collect; the gate bloom in `Meadow` is likewise persistent.
- `LessonStation` builds one `AnswerSparkle` at `_ready`, caches every feedback
  tone by `(frequency, length, noise)` and generates the used variants at load.
- `AdventureContent` now decodes every voice id referenced by the Meadow zone
  and the shared line table at boot, not the manifest alone.
- The product warmup adds exact close-up passes: under the bud looking up, in
  front of each arch, and in front of each lesson board, while the veil is up.
- Nothing about the beats' timing, copy, models or effect parameters changed.

## Evidence

Four consecutive packaged runs, 1920×1080, `-NoPrewarm`:

| Run | 46 checks | Max | p95 | >12 | >15 | >22.2 | Golden bud | Lesson arrival |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 1 | 46/0 | 18.42 | 13.73 | 407 | 199 | **0** | — | 18.42 |
| 2 | 46/0 | 16.04 | 12.50 | 461 | 9 | **0** | 16.04 | — |
| 3 | 46/0 | 15.64 | 11.90 | 290 | 1 | **0** | — | — |
| 4 | 46/0 | 14.77 | 11.67 | 239 | 0 | **0** | — | — |

Mean fps 122.5–132.6; p95 11.67–13.73 ms; no stored run has any frame over
22.2 ms at any stage, so the four named beats are clear. The slowest frames
moved to the **second-pass walk back over the bud** (14.8–18.4 ms, 1,100–1,200
draw calls after the reload), which is ordinary traversal cost.

The route now walks back over the bud and starts a **second practice round**
after the disk reload, so a cost that only moved to the second visit cannot
hide in the first pass. All runs report
`second_pass: {bud_visited: true, ring_visited: true, practice_started: true}`.

## Suite

`voice_preload_smoke` correctly caught the preload contract change: it asserted
the boot cache total equalled the 118-entry manifest, and the cache now also
holds the Meadow lines (149). The test was updated to assert the real contract
— every manifest id is already in `recordings` — and the full suite was rerun:
34 scripts, 2,470 PASS lines, no failing script, exit 0
(`godot/build/qa/alpha11.6-suite2/`; 32 logs print `0 failure(s)`, two pass
without a count).

## Open

- Human/child/controller/touch review remains unproven.
- The second-pass walk's 14.8–18.4 ms frames with ~1,150 draws are the next
  performance surface (draw-call budget, not first-use).
- The 141.78 ms outlier did not reproduce in four runs; that is consistent with
  the allocation/decode removal but not proof against an arbitrary loaded host.
