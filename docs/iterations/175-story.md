# 175 — the first pass of the story

The game had tasks and no reason to do them. This piece puts the spine's smallest
loop into the build: a reason, one job per zone, and a reward the child can see.

## Order of work

1. Read the spine and mapped the world onto it. Seven zones already exist in
   `content.json`, and every zone's only arch leads back to the Meadow, so "the
   way to the next zone" means the Meadow's own arch for that zone. The zone
   order is the star order: meadow → grove → falls → peaks → words → cove →
   hollow.
2. Wrote the 18 loop lines and the opening's short ask, baked and levelled them
   (`docs/qa/175-story.md` has every number).
3. Built the lantern once, as `zone_lantern.gd`, and added one per zone in
   `IslandRuntime`: the chapter-2 verb (aim, hold 1.1 s), a dark/bright state, one
   story flag, one way key.
4. Gave the save a `lantern_ways` key and let `island_unlocked` honour it beside
   the star order. An older save loads the key empty, so nothing that shipped
   before changes for a child who never lights a lantern.
5. Moved the opening onto the spine: two Moss lines over black, wind and one
   star, cover lifted by the clock at 4.9 s, control at 7.0 s, the rest of the
   job spoken after handover on the same one channel.
6. Put the night's pull-back in the single owner of the environment
   (`island_hour.apply_hour`), computed from the save each time.
7. Added the Eater as one hum lane in `AdventureSound`, -26 dB while the zone's
   lantern is dark, fading to -80 when it catches.

## What was deliberately not built

- No dialogue tree, no quest framework, no menu, no text box to dismiss, no new
  input. The lantern uses the zap the child already has, and every line uses the
  existing caption/queue channel.
- No new cast member. The old cold open put Honey in the opening and joked about
  a snoring tree; that contradicted the spine and is gone, and Moss, Tally and
  the Paper Boat speak the new lines. Honey's own pools are untouched.
- The Eater is not explained, shown or named in any line.

## The one miss

The child's time to control is **17.5 s**, not the 10 s the piece asked for. The
story's part of it is 7.0 s; the other **11.3 s** is the first-view warm sweep
that shipped before this piece. Cutting the cinematic from 22.4 s to 7.0 s saved
more than half of the whole handover, but the warm-up is still the floor. Fixing
it means changing how the warm sweep is paid, which is its own piece.

## Cost

One new node class per zone (a lantern is ~40 pieces), one `OmniLight3D`, one
`ZapTarget`; one new audio player (the hum) and one (the wind bed, opening only);
one print per hour change (`STORY_NIGHT`) and one per handover (`PERF control`,
already there). No per-frame allocation was added: the lantern's tick reuses its
materials and reads the save only on the frame it pays.
