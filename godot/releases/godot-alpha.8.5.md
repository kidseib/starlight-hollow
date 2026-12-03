# Starlight Hollow — Godot Alpha 8.5 QA Preview

Alpha 8.5 is a **Windows-only QA preview** and a repair checkpoint. No campaign
content was rewritten. The main reason to install this build is that the
previous preview could not be finished.

This is not the finished game. It is an internal checkpoint on the way to the
complete Alpha 8 campaign.

## The campaign blocker is gone

Alpha 8.4 stopped on island two. Freeing the letterlings in Letterleaf Grove
never produced the grove Starberry, the arch to Tallybrook Falls stayed asleep,
and the run ended there with no message.

The cause was a signal handler. `GroveStory` connected `_on_word_complete()` to
`IslandQuest.completed(quest)` while the handler took no arguments. Godot aborts
an emit chain when a bound handler has the wrong signature, so the quest never
finished. The handler now takes the quest. The full campaign smoke test runs
143 checks with 0 failures, up from 4 failures that all pointed at this one
signal.

## What else changed

- **The storybook in Letterleaf Grove is solid.** It had no collider, so the
  camera could enter the book and the screen went blank. It also sat on the
  approach line to a lesson station, which stopped the station's aim ray. It
  now has a box collider and stands at `(14, 0, -2)`, clear of every station
  approach.
- **Honey stays out of your face.** She hovered about 2.2 m in front of the
  camera and covered a third of the frame. Her follow offset moved back and out,
  and she now keeps a 3.1 m clearance from the camera.
- **The lost letters ask for the right thing.** Their prompt was the shell
  rescue wording; they now ask you to tickle the sleepy letter free.
- **The carried glyph is smaller.** It shrank to 0.22 m so it no longer sits on
  top of the narration panel.

## What to look at

1. Finish Letterleaf Grove and keep playing. The falls arch should wake.
2. Walk up to the storybook. The camera should not go blank.
3. Watch where Honey sits while you walk and read.

## Verification in this build

- Campaign smoke test: 143 checks, 0 failures.
- Automated suite: 25 scripts, 0 failures.
- Graphical grove scenario: 13 checks, 0 failures.
- Fresh-player playthrough (walking, jumping, zapping, arch travel): 12 checks.
- Exploratory playthrough (islands out of order, every optional interaction):
  70 checks.
- Stress playthrough (repeated travel, save, reload, quest reset): 73 checks.

All of the above ran on Linux under Xvfb with software rendering. The Windows
executable itself was not launched; there is no Wine in the build environment.
Treat Windows behaviour as unverified until someone runs it.

## Known issues in this build

- A cluster of grey slabs still floats near the horizon on the Tallybrook Falls
  approach. It is baked into the imported island mesh, so it needs the
  scatter-generator pass, not a runtime fix.
- Ground shading still shows wide wedge bands on every island, and the horizon
  has a dark seam where the island mesh ends. This is the next art task.
- Island landmarks are still simple primitives; silhouette work is next.
- Narration has not been listened to by a person. Audio checks are structural
  (source, trigger, lifetime), not subjective.

## Known limits of the test pass

- No child playtest, no gamepad, no touch, no Windows hardware.
- Playthroughs use simulated keyboard and mouse input through the engine, not a
  human at a desk, so timing-sensitive feel is unmeasured.
