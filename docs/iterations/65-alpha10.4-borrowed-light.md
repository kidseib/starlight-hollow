# Alpha 10.4 · The Borrowed Light

## The clue trail

The Star Tree is fading because something has been taking its light. Each
island's *first hidden find* is now a clue, and Honey reacts to it in her own
voice (`clue_<island>` pools), badly pretending not to recognise the pattern.

- 4 clues → `clue_half`, she gets nervous.
- 7 clues → `clue_all`, the confession: she has been gathering starlight for a
  nest, which is why the tree is dim, and she asks for help putting it back.
- `island_runtime.reveal_star_key()` then builds a key of starlight beside the
  hollow landmark (not at its centre — the moon is solid and hid the first
  placement), spinning and bobbing.

The count is read from `progress.discoveries`, which the save already stores, so
there is **no new save key and no migration**: an old save arrives with its clues
already found, and the beats replay once per session.

## Wick, the Falls inventor

`inventor.gd` builds a lanky, goggled tinkerer from world primitives (flared
coat, two arms, oversized goggles with rims, wild hair, moustache) with an idle
rock, a twitching spanner and a spark every few seconds. He has his own Kokoro
voice (`am_puck`), five authored lines with stable ids, speaks once per approach
and never repeats until the pool is exhausted.

## Native capture

`tools/qa/qa_hollow_capture.gd` boots the real meadow scene on the local GPU at
1920x1080, walks the islands and writes `meadow-honey`, `grove-watcher`,
`grove-watcher-close`, `falls-inventor`, `hollow-key`. No Xvfb, no synthetic
input beyond the existing QA teleport helpers.

First captures showed the real problems and were fixed: Honey was shot from
behind, the watcher's eyes were hidden by its own moss cap and by the meadow
grass (scaled 1.8x, eyes raised), and Wick read as a blue post until the coat got
a flared hem, two arms and a visible goggle profile.

## Verified

- Suite green on the final tree.
- 87 lines available and baked; import reports zero decode errors.
- Capture scenario 5/5 checks, five images inspected at 1920x1080.
- Not verified: human listening, loudness/ducking measurement, child reaction.

## Next

The remaining islands still need their own *events* rather than clues: the
whispering trees, the musical signals, the objects washing up in the cove. The
voice pipeline and the capture harness make those cheap to add and prove.
