# Alpha 10.7 · Somebody With Opinions

Two people who had no reason to meet now do.

## Admiral Pinch

The Cove has a harbourmaster. He is a hermit crab in a brass bucket, he wears a
tricorn on one eyestalk and a monocle on the other, and he reviews whatever the
tide drags in. He is not a sign and not a lesson: he is a neighbour.

- The tide's bottle, boot and starfish are no longer just objects. When one
  slides ashore, the Admiral turns his head, waits for it to settle, and reviews
  it out loud with his own voice and his own opinion.
- Zapping him is a second opinion about the same object. After every review has
  been heard once, he falls back to permanent judgements ("I have reviewed the
  whole ocean. It is mostly wet."), so poking him never goes silent and never
  loops the same joke at a child.
- His pennant, bucket bands and monocle are all primitives in the same style as
  the rest of the world. Nothing was imported and nothing was downloaded.

## Wick and Honey finally argue

Beside the boiler, once the child has actually made it pop, Honey and Wick have
the conversation they have been avoiding. Wick is literal, Honey deflects, and
the last line is hers:

> "Do not tell the tree I noticed."

Five lines, two baked voices alternating (`am_puck` and `af_sky`), released one
at a time by each clip's real length so the exchange keeps its rhythm even if
the child zaps a sign in the middle of it. Lines that belong to a conversation
wait their turn in the narrator's queue; everything else still interrupts,
because a deliberate zap should answer immediately.

The argument is remembered per save (`story["wick-honey"]`), which meant adding
that key to the save loader's whitelist. A story flag that is not whitelisted is
silently dropped on reload, and the child would hear the whole thing again on
every visit to the mill. `tests/story_flags_smoke.gd` now proves both that the
flag survives a reload and that a damaged save file still cannot invent flags.

## Fixes found while building it

- **Wick no longer talks over the narrator.** He used to play his own positional
  clip and hand the HUD a caption-only line, which could cut a narrator's
  sentence in half. He now hands his clip id to the one speaking channel, so his
  line queues and his caption cannot outlive the audio.
- **No dead quip slots.** Honey's replaced `pending_quip`/`pending_quip_at`
  fields are gone.
- **No unread state.** `IslandOddities` no longer stores an `AdventureContent` it
  never read, and it now uses the save it was already given.
- **`globals_position_far`** is now `_far_answer_position`, which is what it is.

## Verified

- `adventure_smoke`: 0 failures.
- `mystery_trail_smoke`: 25 checks, 0 failures.
- `story_flags_smoke`: save round-trip and hostile-file checks.
- Full headless suite via `tools/qa/windows/qa.ps1`: recorded in the iteration
  note for this tree.
- Native Windows capture at 1920x1080, 13 checks: the E key press pops the
  boiler for real, the harness then steps the explorer beside the pair and
  asserts the argument started and the save flag was written, and the Admiral is
  shot at the Cove. The aim had to stand beyond the boiler: from the mill side
  the sluice is in the line of sight and takes the zap, which a child would hit
  too.

Not verified: human listening, loudness balance between three character voices,
controller play, packaged Windows build, child reaction.
