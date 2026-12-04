# Starlight Hollow · The Borrowed Light, properly

Alpha 10.4 was tagged from a commit whose smoke test was red, so it is superseded
by this build rather than trusted. Everything below is verified on this tree.

## The mystery

The Star Tree is fading because something has been taking its light. Every
island's first hidden find is a clue: a warm speck, a tree whispering a name, a
tune with the wrong note. Honey comments on each one and badly pretends not to
recognise the pattern.

- Four clues and she gets nervous.
- Seven and she confesses: she has been gathering starlight to build a warm nest,
  which is why the tree is going out, and the key she made appears over the
  hollow.
- The count comes from real island secrets only, so the sunstone and light beams
  cannot run the beats early, and nothing new is saved.
- A save that already has seven clues still sees the key: it is rebuilt from the
  save whenever the hollow loads.

## Wick

The Falls has an inventor: goggles too large for his face, a spanner he never
puts down, a coat that flares at the hem, and a machine that was supposed to
grind clouds. He has his own voice and speaks once per approach, not on a timer.

## Fixed since 10.3

- Honey's captioned commentary no longer stops the narrator: it waits in the
  story queue instead of cutting a spoken objective mid-sentence.
- Watchers are larger, both eyes clear the moss, and they still sink away when a
  child comes close.
- `honey_personality` requires three lines per pool and now passes; 96 lines
  baked and decoded; full suite green.

## Verified

Full headless suite PASSED on this tree; 96/96 spoken lines baked (Vorbis,
48 kHz mono) with zero decode errors; native Windows capture 5/5 checks with five
1920x1080 frames inspected (Honey's face, a watcher near and far, Wick, the key).

Not verified: human listening, loudness/ducking measurement, controller play,
packaged build, child reaction.
