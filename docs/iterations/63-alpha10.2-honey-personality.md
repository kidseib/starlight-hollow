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

**The narration contract.** Quips emit `["", caption]`. Every other line in the
game is `[clip id, caption]` and `meadow._speak` used to dereference the clip
unconditionally, so the first version of this feature would have crashed on its
first joke. `_speak` now has an explicit caption-only branch that stops the
voice, shows the caption for a reading-length duration and logs the event as
`captioned`. A fumble joke is queued through `quip_later()` rather than fired
immediately, so it cannot cut across the retry help the child is already
hearing; the queue only skips the cooldown, never the help. `quip_enabled` is
driven from `hud.modal_open()`, so nothing talks over the celebration book,
settings or the grown-up gate.

**Cadence.** One ambient observation every 62–112 s: about one in five is about
something strange and one in ten is a harmless prank. Region pools hold 3–6
lines, so a long visit will hear a repeat; the pools are the limit, not the
timer.

**A joke after the help.** A fumble emits the retry clip and then the fumble
signal, which used to mean the joke lost a race against the eight-second
cooldown and was never spoken. `quip_later()` holds the line and speaks it once
the retry clip has finished. The meadow drives `quip_enabled` from
`hud.modal_open()`, the flag the celebration book and settings already use, so
nothing is said over a child reading.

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
  lifts one brow, spooked opens the eyes and pulls the mouth down, suspicious
  raises one brow over narrowed eyes.
- `tests/honey_personality_smoke.gd` (new, in `run_suite.sh`) asserts the bank's
  shape, that every face name exists, that a pool serves all of its lines before
  repeating, that no line is praise boilerplate, and that a live `quip()` emits
  exactly one `["", caption]` line and changes her face.
- Headless suite: `SUITE PASSED`, exit 0 (via `qa.ps1`).
- Simulation only: no child playtest, no human review, no audio listening test.
  The claim "8-year-olds find it funnier" is explicitly **not** made.

## Known gaps

- Story text is unchanged; the comedy is Honey's commentary plus her reactions.
- No new world characters or ambient props this pass.
- The `discovery`, `secret` and `farewell` pools have no caller yet; those
  moments already play a recorded line and a quip would talk over it, so they
  need a queue rather than a second emitter.
- Only the Meadow was inspected in motion; the Grove/Hollow inherit the same rig.
