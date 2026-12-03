# Starlight Hollow — Godot Adventure Alpha 7

Alpha 7 is the quest and music checkpoint. Each Starberry island now has one
optional adventure with a different physical verb, and each island has its own
composed theme. The build remains a prerelease for playtesting, not the finished
game.

## What a child will notice

- **Letterleaf Grove — The Lost Letters.** Find three letterlings and carry each
  one to the Sun Arch. The arch fills with a letter and a small chime.
- **Tallybrook Falls — The Counting Wheel.** Find paddles one, two and three and
  fit them to the wheel. A skipped number is returned, never lost.
- **Pattern Peaks — The Remembering Stones.** Step the glowing stones in the
  order shown on the board. A wrong step only brings the hint back.
- **Storysong Glade — The Missing Story.** Rescue three story pages and carry
  them to the little stage. Each page lights its picture.
- **Pebblecount Cove — The Tidewreck Chest.** Use the Leafwhisk to swirl the
  buried shells free, then carry them to the chest. The chest opens as the
  shells settle.

Every quest speaks its objective and every step, Honey answers, and completion
pays sparkles once. Quests are optional: signs, Starberries and the Star Tree do
not depend on them. The new island themes are warm, short loops with a different
motif, scale and tempo for each place.

## Controls and guidance

- Pickup and placement use the same aim-and-zap path as signs, on keyboard,
  mouse, touch and gamepad.
- The cove uses the Leafwhisk: **Q**, right mouse, the touch tool button or
  gamepad **B** switches tools. The shell prompt names the whisk, and the whisk
  now actually triggers the shell.
- Pattern Peaks uses the explorer's feet. The board shows the order in pictures;
  the stones glow when they accept a step.
- HUD objectives, nearby prompts, spoken lines and Honey's reactions all move
  together. No quest requires reading.

## Verified before release

- `quest_campaign_smoke.gd` — 133 checks. It walks the normal arches, solves the
  meadow and island signs with real zaps, collects all five Starberries, then
  completes every quest with real zap rays, the real Leafwhisk switch and real
  stepping. It reloads every completion, checks rewards are not paid twice, and
  checks spoken guidance and Honey reactions.
- `quest_smoke.gd` — 58 checks, including the skipped-paddle return, hostile
  save IDs and restored quests.
- The existing suites remain green: slice 20, movement 12, collision 103, voice
  library 5, narration 6, opening 22, progression 18, art style 35, moving
  targets 6, music 9, adventure 140 and cinematic 9.
- Windows x64 exports as a native PE32+ executable with an embedded resource
  pack. Android exports as a signed arm64 APK with no internet permission.
- Thirteen 1280×720 screenshots are attached: the seven places, the ending, the
  postgame lantern and the five quest tours.
- Runtime resources exclude `tests/`, `docs/`, `tools/`, `releases/` and
  `build/`. Screenshots and credits are attached to the release separately.
- SHA-256 checksums are attached for every downloadable asset. Asset credits are
  attached as `ASSET_CREDITS.md`.
- Preview CI run `47035317587` passed the Windows and Android jobs on commit
  `cd77fe3`. It reported `Quest campaign smoke: 0 failure(s)` and
  `Quest smoke: 0 failure(s)` before export. The preview APK contained
  `world/adventure/quests.json`, `island_quest.gdc`, `quest_rules.gdc` and all
  six quest models, and contained no `docs/`, `tools/`, `tests/`, `releases/`
  or `build/` paths.

## Not tested

- No physical Windows or Android playtest.
- No child playtest.
- Android is built by the GitHub Actions `android-preview` job; this cloud
  environment has no Android SDK.
- The quest themes are synthesized project audio, not a recorded soundtrack.
- This is a prerelease. It is not the final art, animation or audio pass.
