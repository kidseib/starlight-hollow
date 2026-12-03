# Starlight Hollow — Godot Alpha 8.4 QA Preview

Alpha 8.4 is a **Windows-only QA preview**. No campaign content was rewritten.
This build makes the island quests explain themselves and gives Honey a face to
react with.

This is not the finished game. It is an internal checkpoint on the way to the
complete Alpha 8 campaign.

## What changed

- **The letter arch wants its word in order.** Letterleaf Grove now accepts S,
  U, N only in sequence. A letter that arrives early is refused and stays in
  your hands, and the socket ring pulses while it waits.
- **Quest targets show their progress.** Every puzzle target now opens with
  visible sockets or slots, lights each one as it fills, and shows what you are
  carrying. The grove raises a framed word banner when the last letter lands.
- **The counting wheel jams on a wrong number.** Tallybrook Falls' rotor stops
  and shivers instead of silently ignoring a paddle that arrives out of order,
  so a mistake is visible without any reading.
- **Honey reacts.** She greets friends, cheers a finished lesson, looks
  curious at a new quest, celebrates a solved one and curls her mouth when
  something is refused. Her mouth is now a three-piece curve instead of a bar.
- **Floating puzzle plates are gone.** Islands were showing every mechanism in
  their puzzle art file, including the ones they never use. Those loose plates
  and spirals no longer hang in the air behind stations.

## What to look at

1. Travel to Letterleaf Grove and put the letters in the arch out of order.
2. Finish the word and look at the banner above the arch.
3. At Tallybrook Falls, place a paddle that skips a number and watch the wheel.
4. Watch Honey during a lesson, a new quest and a finished quest.

## Known issues in this build

- A cluster of grey slabs still floats near the horizon on the Tallybrook
  Falls approach. It is baked into the imported island mesh, so it needs the
  scatter-generator pass, not a runtime fix.
- Island landmarks are still simple primitives; silhouette work is next.
- Honey's closeup mouth reads well, but her wings still sit like a flat bow at
  rest.
- Signboards around each island are repetitive and will be thinned.

Full detail, reproduction steps and before/after images are in `QA_REPORT.md`,
`qa-defects.json` and `godot/docs/qa/alpha84/`.

## Install

1. Download `Starlight-Hollow-godot-alpha.8.4-Windows-x64.zip`.
2. Extract it to a writable folder. Do not run it from inside the ZIP.
3. Run `StarlightHollow.exe`.
4. Read `START-HERE.txt` inside the ZIP.

## What this build was tested on

- Godot 4.7.2 stable source runs on Linux with the OpenGL Compatibility
  renderer under Mesa llvmpipe, inside Xvfb at 1280×720.
- Headless regression scripts, three graphical playthrough harnesses, the
  screenshot tour, a quest-feedback scenario and a companion closeup scenario,
  all passing.
- The exported Windows pack was smoke tested by CI with `adventure_smoke`.
- The release screenshots are captured in CI from the tagged commit by the
  QA harness and shipped with a `CAPTURE.txt` naming that commit.

**Not tested:** real Windows hardware, real GPU frame times, human listening,
a real child playtest, and the Wine run of the Windows executable. Frame times
quoted anywhere in the QA report come from software rendering and are not a
prediction of what you will see.
