# Alpha 10.2 · Honey has a personality (and a face that is not angry)

## The report

Children said the game felt like a baby game; one said Honey looked angry. Both
were true in the geometry. Her resting face was two near-black brows moulded
straight across the eyes, wide dark pupils and a three-box mouth whose default
tilt was already a scowl. Nothing about her could change expression except a
handful of quest-driven emotes, and her only lines were praise.

## What changed

**Face rig.** Brows are thinner, warm brown and flat at rest; the tilt is driven
per expression. Chitin eyelids drop over the eyes so half-lidded is available,
pupils scale and the cheeks are smaller. The mouth is now one procedural ribbon
(an 18-point quad strip rebuilt each frame) instead of rotated boxes, because
overlapping boxes always showed their corners and read as a moustache.

**Ten faces.** `casual`, `warm`, `cool`, `smug`, `mischief`, `suspicious`,
`spooked`, `deadpan`, `curious`, `wobble`. Each is a point in the same
five-feature space (lid, pupil, eye, brow, tilt/asymmetry, mouth curve/open/
smirk), and `_pose_face()` slides between them, so expression changes are
animated rather than snapped. `perform(name, seconds)` holds one; the face falls
back to `casual` on its own.

**A writing bank.** `world/adventure/honey_lines.gd` holds original lines per
region and per event (`discovery`, `secret`, `mistake`, `spooky`, `prank`,
`idle`, `farewell`), each paired with the face it should wear. Unseen lines are
served before repeats. Her ambient observation fires every 26–46 s and is about
something strange one time in four.

**Where it is wired.** Honey is created by `island_runtime.gd`, which now sets
her region and routes a failed attempt to a `mistake` line, so a wrong answer
gets a joke instead of a prompt. She never uses these lines for guidance:
objectives still arrive through `say()`/`encourage()`.

## Why the narrative is not rewritten in this pass

Every narration clip is content-addressed: `audio.clip(text)` resolves to
`assets/adventure_voice/<slug>-<hash>.ogg`, and the 605 shipped clips were baked
with kokoro-js on a machine that had the model weights. No TTS model is present
in this workspace, so editing a voiced line would silently remove its audio and
break the rule that a nonreader can finish the game by listening. Honey's lines
are captioned chirps and need no clip, which is why the new tone arrives through
her. A full script rewrite needs a re-bake pass with the voice pipeline.

## Verified

- `qa_honey_faces.gd` (new) renders all ten faces to `build/qa/honey/*.png` at
  1920×1080 and was inspected: casual is a soft smile, smug drops the lids and
  lifts one brow, spooked opens the eyes and pulls the mouth down.
- Headless suite: `SUITE PASSED`, exit 0 (via `qa.ps1`).
- Simulation only: no child playtest, no human review, no audio listening test.
  The claim "8-year-olds find it funnier" is explicitly **not** made.

## Known gaps

- Story text is unchanged; the comedy is Honey's commentary plus her reactions.
- No new world characters or ambient props this pass.
- Only the Meadow was inspected in motion; the Grove/Hollow inherit the same rig.
