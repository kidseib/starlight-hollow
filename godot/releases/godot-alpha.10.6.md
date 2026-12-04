# Alpha 10.6 · The Islands Get Weird

The Star Tree is still going out, but now the islands have opinions about it.

## Every island does something

Not a caption: geometry that reacts.

- **Grove** — three trees have faces in their bark and whisper about Honey when a
  child walks past, then shut up and pretend to be trees. A letter nearby has
  legs; it runs when approached, comes back after a while, and resents being
  asked about it.
- **Falls** — Wick's boiler stands beside the mill with a lying gauge and a
  spring that is the only thing holding the lid on. Zapping it pops the spring,
  vents steam, spins the gauge to a number that does not exist, and makes Wick
  comment.
- **Peaks** — three chime stones answer a zap with generated bell tones. Strike
  all three and a fourth note answers from far away, which is not an echo.
- **Words** — a sign rewrites itself whenever nobody is reading it, and insists
  it has always said that when zapped.
- **Cove** — the tide keeps leaving objects that have no business in an ocean:
  a bottle with no message, one warm boot facing the sea, a starfish in a hat.
  They slide ashore, can be poked, and drift out again.

Every oddity is placed clear of lesson corridors, because a zap target on the
same layer as a sign will happily eat the zap meant for the lesson behind it.
That bug was caught by `adventure_smoke`, not by looking at a screenshot.

## The mystery no longer depends on optional secrets

The clue trail used to count individual hidden treasures, which meant a child
who ignored secrets could never reach the confession. Progress is now the main
path: **three finished islands** make Honey nervous, **five** produce the
confession and the key of starlight, in any order, on any save. Hidden finds are
a bonus trail: the first find on each island still gives its own clue line, and
there is a distinct-island count, but nothing story-critical hangs on them.

`MysteryTrail` is the single owner of that rule and is gated by
`tests/mystery_trail_smoke.gd`: empty save, 2/3/4/5/6 islands, the hollow's own
star, reversed order and a save that claims the hollow first.

## The key is a thing you can touch

The key of starlight is now a zap target. Zapping it turns it, brightens it,
speeds its spin and gives it a line; Honey reacts. It is rebuilt from the save
whenever the hollow loads with five islands done, so a save that already earned
it still sees it. A save that has not earned it cannot reveal it: the reveal
checks the same rule.

## Voice

Thirteen new narrator lines (`event-whisper-*`, `event-falls-pop-*`,
`event-cove-tide-*`, `event-peaks-signal`, `event-glade-sign`, `event-key-turn`)
with their own stable ids and a narrator voice distinct from Honey (`af_sky`)
and Wick (`am_puck`). 109/109 lines baked, Vorbis 48 kHz mono, zero decode
errors. Captions match the clips exactly.

## Verified

- `adventure_smoke`: 0 failures.
- `mystery_trail_smoke`: 25 checks, 0 failures.
- Native Windows capture at 1920x1080: 9/9 checks, nine frames inspected
  (Honey, watcher near/far, Wick, the contraption, whisper trees, chimes, sign,
  tide, key).
- Full suite result for this exact tree is recorded in the iteration note.

Not verified: human listening, loudness/ducking, controller play, packaged
Windows build, child reaction.
