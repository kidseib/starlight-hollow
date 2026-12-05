# Alpha 10.7 · Somebody With Opinions

## Why this shape

10.6 gave every island an event. An event is a thing that happens *to* a child:
they walk up, it reacts, they leave. The next thing a five-to-ten-year-old needs
is someone who keeps having opinions after the first meeting, and two characters
who are not only ever talking to the player.

So this pass added one character built around an existing event, and one scene
between two characters who already existed.

## Admiral Pinch (`world/adventure/beachcomber.gd`)

A hermit crab in a brass bucket at Pebblecount Cove. Rank: self-appointed
Admiral. House: the bucket. Voice: `bm_george`, deliberately British and
pompous, the fourth distinct Kokoro speaker in the game after `af_heart`,
`af_sky` and `am_puck`.

The design rule was that he must not be a dialogue box with a hat. Two things
keep him attached to the world:

1. **His reviews are keyed to the tide.** The cove already produced three
   objects. `IslandOddities.tide_arrived(kind, at)` now fires when one slides
   ashore, and the Admiral turns to look at it, waits 2.3 s and reviews *that*
   object. The bottle review cannot play for a boot.
2. **He speaks without being zapped.** A child crossing the beach hears him
   judging something they can see. Zapping him is a second opinion, not the only
   way to meet him.

Each pool is exhausted before repeating, and when a pool is empty he falls back
to permanent judgements rather than going silent. The flag around that is
`_say_from(pool, allow_repeat)`: `false` means "this visit has heard it", which
is right for a five-second joke and wrong for a greeting a child might want
twice.

Geometry is all `Scenery` primitives: tapered brass bucket, rope-handle hoop,
pennant, six angled legs over the rim, two eyestalks, a monocle on a chain and a
tricorn that has more rank than the crab does. He is placed with
`oddities.clear_spot()`, the public door onto the same `_spot()` rule that keeps
every zap target out of a lesson corridor.

## The Falls two-hander

`IslandOddities` owns it because the boiler owns the motivation: the conversation
only arms after `pop_count > 0`, so it is a reaction to something the child did.
It plays once per save and sets `story["wick-honey"]`.

Five lines, alternating `am_puck` and `af_sky`:

```
Wick   Your bee keeps counting my rivets. She says it is for science.
Honey  It is for me. Rivets stay where you put them.
Wick   Everything stays where you bolt it. Stars do not bolt.
Honey  No. They do not.
Honey  Do not tell the tree I noticed.
```

The last line is the point. It is the second independent hint that Honey has
been doing something with starlight, and it agrees with the grove's whisper
trees ("The little bee knows more than she says") without repeating them.

### Sequencing

All five lines are emitted into a single speaking channel, so they cannot all
play at once. Two mechanisms:

- `_tick_duet` releases one line at a time, `clip.get_length() + 0.35 s` apart,
  so the exchange has a rhythm rather than a burst.
- Conversation lines carry a third element (`[id, text, true]`) that makes
  `_record` put them in the narrator's queue behind whatever is playing.
  Everything else still interrupts. This is deliberately narrow: making *all*
  narration queue would delay a zap's answer behind a long story line, which is
  worse for a child than a cut sentence.

## Save safety

`story` is filtered through a whitelist on load. A flag that is not in
`story_ids` is dropped, so the argument would have replayed on every visit.
`wick-honey` is whitelisted, and `tests/story_flags_smoke.gd` covers the
round-trip plus a damaged save that tries to invent a flag.

No save schema version changed. No new file was added to the save. A save from
10.6 loads unchanged and simply has not heard the argument yet.

## Bugs fixed on the way

| Bug | Cause | Fix |
| --- | --- | --- |
| Wick talks over the narrator | He played his own positional clip *and* emitted a caption-only line | He emits `[id, text]` to the one channel; the duplicate player is gone |
| `pending_quip`, `pending_quip_at` | Left behind by the 10.6 queue rewrite | Removed |
| `catalog` stored, never read | Constructor symmetry | Removed; the build signature takes only what it uses |
| `save` stored, never read | Same | Now used by the duet |
| `globals_position_far` | Named for a mistake | `_far_answer_position` |

## Verification

- Parse check on every changed script (`--check-only --script`).
- `adventure_smoke` 0 failures; `mystery_trail_smoke` 25/0;
  `story_flags_smoke` clean; `honey_personality` PASS.
- Native capture, 13 checks: the E key press pops the boiler with real input,
  the harness then steps the explorer beside the pair and asserts `pop_count >
  0`, `duet_done` and the save flag. Two things it taught:
  - From the mill side the sluice's zap target intercepts the aim, so the
    capture stands beyond the boiler. A child aiming past the mill finds the
    same thing; this is the `_spot()` lesson again, for the player's ray.
  - `_press_play` asserted on one frame and had been passing by luck; it now
    waits for the card to disappear, without changing what is asserted.
- Voice: 121/121 lines available after an incremental bake of 12 new clips.

Still open: human listening, the loudness relationship between `bm_george` and
the other three voices, controller play, packaged build, child reaction.

## Second audit and what it changed

An independent audit of the milestone found two user-facing defects in the new
work, both fixed in `0e4b571`:

1. **The Admiral spoke from nowhere.** `witness()` had no distance check, so a
   tide landing while the child was at the far side of the cove produced a
   review in their ears with a caption and nothing in sight. He now reviews only
   when the child is within 14 m of both him and the object; `last_tide` is
   still recorded, so a zap later retrieves the same opinion. Roughly three
   quarters of the tide ring is inside that range, so he is not silenced in
   normal play.
2. **An interrupted argument was marked as heard.** The save flag was written at
   trigger, so travelling mid-scene cleared the narrator's queue and left the
   save claiming a conversation whose last line never played. The flag is now
   written when the final line is released; the capture waits for it and asserts
   it. Residual window: leaving inside the last line's ~2.5 s still records it.

### Carried forward (not done here)

- The Falls two-hander lives in `island_oddities.gd`, whose charter is "things
  that are a little wrong". It should be its own beat node, with the oddities
  keeping only `contraption_popped`.
- `inventor.gd` and `beachcomber.gd` each parse `honey_lines.json` and hand-roll
  unseen-pool selection. One `NpcLines` helper should own both.
- No test drives the Admiral's in-range review, and no test replays an
  interrupted duet across travel. The capture only covers the far case and the
  completed case.
- `10.7` ships from `6903af3`; these fixes are on the branch after it and must be
  carried by the next cut (stated in the release note).
