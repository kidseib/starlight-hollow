# Starlight Hollow · Honey Has Opinions

Honey is a character now. The old build gave her one mood, two black eyebrows
moulded straight across her eyes, and a mouth made of little boxes; at rest she
looked cross, and she only ever said well done. She has ten faces, a chitin
eyelid that can drop, a mouth that curves properly, and things to say.

- She reacts to the island she is on, to failed attempts and to nothing in
  particular. About one observation in five is about something strange going on
  in the trees; one in ten is a small harmless prank.
- She never tells you where to go. Goals still come from the narrator.
- She stays quiet while the celebration book, settings or the grown-up gate are
  open, and her jokes wait for the help line to finish instead of talking over
  it.
- Her lines are chirped and captioned, which is why there are a lot of them.

This build fixes the caption path itself: commentary has no recorded clip, and
the narration code used to assume every line had one. A caption-only line now
stops the voice cleanly, holds for a reading length, shows, and then lets the
queue continue. A smoke test in the gate speaks a real line against the real
meadow, so the suite can no longer be green over a companion who cannot talk.

Nothing about the campaign, the seven islands, both endings, the postgame or
your saves has changed. Narration clips are unchanged, so every recorded line is
the same recording it was before.

Extract the Windows x64 ZIP to a writable folder and run `StarlightHollow.exe`.
Controls, portable save details and asset credits are included with the
download.

## Not verified in this preview

No child playtest, human review or listening test is included: the tone is a
design decision here, not a tested result. Story text is unchanged and still
needs a recorded rewrite pass. Frame numbers come from one integrated GPU.
