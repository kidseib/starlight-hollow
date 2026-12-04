# Alpha 10.6 · The Islands Get Weird

## The clue trail is now the main path

The previous cut counted individual hidden treasures against a 4/7 threshold.
That made the confession and the key reachable only by children who collected
optional secrets, and made "seven clues" mean seven finds rather than seven
islands. Both were wrong for a five-year-old.

`godot/world/adventure/mystery_trail.gd` is now the single owner:

- **Stage 0** (fewer than three finished islands): the tree is dim.
- **Stage 1** (three): Honey gets nervous (`clue_half`).
- **Stage 2** (five): the confession (`clue_all`) and the key of starlight.

The rule reads `save.stars`, ignores the hollow's own star, and is monotonic in
any order. `tests/mystery_trail_smoke.gd` covers the empty save, 2/3/4/5/6
islands, the hollow claimed first, reverse order and non-boolean star values:
25 checks, 0 failures.

Hidden finds still pay: the first find on an island triggers that island's own
`clue_<island>` line, and `MysteryTrail.clue_islands` counts distinct islands
rather than treasures. They are flavour, never a gate.

Honey's commentary queue also became a real queue (`pending_quips`). The single
slot meant the island clue was overwritten by a story beat scheduled in the same
frame, and only one of the confession's three lines could ever play.

## Island events (10.6)

New `godot/world/adventure/island_oddities.gd`, built only where it has
something to do:

| Island | Event | Reaction |
|---|---|---|
| Grove | Three faced trees | Whisper about Honey within 6 m, then shut up; 16 s cooldown |
| Grove | A letter with legs | Flees when approached, returns after 9 s, zappable |
| Falls | Wick's boiler | Zap pops the spring, vents steam, spins the gauge, Wick comments |
| Peaks | Three chime stones | Generated bell tones per stone; all three summon a distant fourth |
| Words | A self-rewriting sign | Changes text while unobserved, changes when zapped |
| Cove | Tide objects | Bottle, boot and hat-wearing starfish slide ashore, zappable, drift out |

All audio is generated (sine bells) or baked (narrator lines). Nothing added
here touches the network.

### The bug the screenshots would not have caught

Placing the chimes near the centre put their `ZapTarget` bodies (collision layer
2) in the lesson approach corridors. `adventure_smoke` failed at
`peaks-memory3`; the zap aimed at a sign hit a chime stone instead. Every oddity
is now placed through `_spot()`, which pushes it outward until it is clear of
every station and puzzle, and the same test passes. This is why the event work
came with the suite, not after it.

## The key

`reveal_star_key()` now checks `MysteryTrail.key_earned` itself, so no caller can
create the payoff early, and it is rebuilt on every hollow load for a save that
earned it. The key is a zap target: zapping turns it, brightens its light,
doubles its spin and plays `event-key-turn`; Honey celebrates. It remains
session-visual only, so no save keys changed and no ending was rewritten.

## Voice

Thirteen narrator lines with stable ids in `godot/tools/voice/extra_lines.json`,
voice `af_heart`, distinct from Honey (`af_sky`) and Wick (`am_puck`). The bake
reads `extra_lines.json` already, so these are incremental: 109/109 available,
zero decode errors, Vorbis 48 kHz mono.

## Verified

- `adventure_smoke`: 0 failures (after the zap-collision fix).
- `mystery_trail_smoke`: 25 checks, 0 failures.
- `honey_personality`: PASS; 109/109 clips available.
- Native Windows capture, 1920x1080: 9/9 checks; nine frames inspected. The
  first pass exposed a plain trunk with a slit instead of a face, chime stones
  too small to notice and a bottle that read as a bollard; all three were fixed
  and re-shot.
- Full suite: recorded below by the release run.

## Not verified

Human listening, loudness/ducking, controller play, packaged Windows export,
child reaction. The humour is a design decision until a child says otherwise.
