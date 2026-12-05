# Alpha 10.8 · The Key Comes Home

The mystery stops being a thing Honey talks about and becomes a thing she has to
do.

## The last scene at the Star Tree

Every star is home. The tree is dim, the path is lit, and Honey has run out of
places to keep the light.

- **She brings the key herself.** The key of starlight used to appear in the
  hollow after the ending, where it was a curiosity with nothing to open. It now
  waits at the Star Tree, on a brass lock that is part of the trunk, and the
  scene that uses it is the one the whole mystery was walking toward.
- **Three beats, in her voice.** She has been walking past the tree very quickly
  for weeks. She kept one key's worth of light for her nest, and a boot, because
  it was shiny. Then the deal: you put the stars back, I put the key back. The
  lines are baked with her own voice and read in authoring order, not shuffled
  like her ambient jokes.
- **You turn it.** The key settles in front of the lock and becomes the one
  thing in the scene you can zap. Turning it opens the tree, and the tree's own
  ceremony follows: the crown blooms and the five island stars orbit. There is
  no menu and no cutscene button. The tree wakes when the narrator finishes the
  sentence about the key, not on a timer that cuts it.
- **She gets the last word.** After the narrator's ending and invitation, Honey
  says the quiet part: *"It's warm. It was always warm. I just wanted to be the
  one holding it."* She then flies back to your shoulder.

The confession she makes on the fifth island is unchanged and still arrives
wherever that star was earned. This is the restitution, not a second confession,
and a save that has already seen the tree wake rebuilds the scene dormant — the
ceremony never repeats.

## The world answers

- **Admiral Pinch gets his boot back.** After the tree wakes, his greeting at
  Pebblecount Cove is the second boot arriving with a note that says *sorry, it
  was shiny*, and a matching boot stands beside his bucket. His review of the
  pair: nine out of ten. His review of the tree: ten out of ten, because it is a
  tree.
- **Honey's postgame voice.** After the ending she stops introducing herself by
  island and starts being the bee who gave something back: the empty nest, the
  difference between a thief and a temporary collector, and a standing request
  to be told about anything shiny. For science.
- **Wick has an opinion**, which is that he invented a machine that predicted
  the tree waking. It says yes.
- **Every island's oddity answers in its own vocabulary.** The whisper trees
  stop whispering and hum; the boiler pops twice without being asked, to show
  off; the fourth note comes back in tune; the Glade's sign rewrites itself as
  THE TREE IS AWAKE. MIND THE STARS; and the Cove tide starts returning things
  instead of collecting them. Once per visit, so a second walk round is normal
  again.

## Carried fixes from 10.7

Both post-release fixes are in this build:

- the Admiral only reviews a tide when the child is near the object *and* near
  him, instead of speaking from across the cove;
- the Falls argument's save flag now waits out the last line's own playing time
  rather than being written the instant the line is released, so a conversation
  interrupted by travel is replayed instead of silently marked heard.

## Verified

- Full headless suite on the release commit, including the new
  `tests/finale_smoke.gd` (50 checks): the rule arms in any order and never in
  postgame, the staging runs its five states once, the Admiral's earshot rule,
  the argument's flag timing, and every new clip exists on disk.
- Native Windows capture at 1920x1080 (15 checks): the key floating in front
  of the lock, and the tree awake.
- The release job runs the same suite on Linux and exports the Windows build. A
  local Windows export was not re-run for this note; the job is the authority
  for the artifact.

## Note on the first release attempt

The first push of this milestone (`a745510`) was marked `[release]` before the
second audit. Its Windows job failed before any tag was created, so nothing was
published and `godot-alpha.10.8` stayed free. This build is the audited fix
commit: the failed job's cause was not visible without repository admin rights,
and the local Windows export and the local full suite both pass on this tree,
so the tag is published from here by a manual dispatch and CI remains the gate.

## What this build does not contain

- Human listening, loudness balance across the four Kokoro voices, controller
  play, touch play and child reaction: still none. The voices are checked for
  presence and identity, not for how they sound together.
- The education rework, the per-island lighting pass and the draw-call reduction
  are untouched roadmap items.
- Honey's postgame behaviour is new lines and a new ambient pool, not new
  movement: she still follows, hovers and reacts as before.
