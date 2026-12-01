# Starlight Hollow Godot adventure alpha

## Play the adventure

Download the **Starlight-Hollow-Godot-Windows-x64** artifact from the latest successful [Godot Windows playtest run](https://github.com/kidseib/starlight-hollow/actions/workflows/godot-playtest.yml?query=branch%3Agodot-development). Sign in to GitHub, unzip it and run `StarlightHollow.exe`. To run from source, open `godot/project.godot` in the standard Godot 4.7.2 editor and press F5. Both run offline.

- Follow Pip in Sunbeam Meadow. Walk through a glowing arch, solve that island’s signs, collect the Starberry under its light beam and return through the meadow arch. Bring all five to the Star Tree.
- On desktop use WASD or arrows and mouse look, Space to hop, click or E to use the tool, Q or right click to switch tools, R for Pip’s guidance and Esc to pause. Gamepad uses the sticks, A to hop, X to use, B to switch, Y for help and Start to pause. Touch uses the left stick, right-side drag and on-screen buttons.
- Hold use with the Starbolt for the Sun Clock and Sky Writer. Hold use with the Leafwhisk near petals, dust or motes to gather a gift. Give one bundle at a time to the corresponding garden spot. When all three spots are full, six bundles light the Moon Arbor. A seventh makes a wish and opens Lantern Hollow.
- In the Godot pause menu, **Grown-ups • Import a beta save** accepts the JavaScript beta’s portable `SH1` code. It merges supported progress into the native save and reloads the game. It checks the original digest and filters IDs and counts.

## Adventure Alpha additions

Momo’s Wisp Market accepts earned sparkles through voiced 10, 20, and 50 coin payments and returns change. Look for five island shards and match them at the Star Tree’s workshop. The Sky Lantern comes from Momo. Discoveries appear on the shelf and light the hub. Returning all thirteen keepsakes opens the Moonwell Grotto.

The pause menu has a learning report, automatic or manual puzzle assistance, captions, control and motion settings, and separate dialogue and music/effects levels. The opening introduces walking and looking with Pip’s existing short voiced lines. The old desktop startup recording is no longer used. The save import panel fits inside the game screen.

Counting crossings and the Broken Span restore intermediate scenery and collision as answers are earned. The game also includes procedural music and footsteps, tool and coin cues, completion chimes, and music ducking during dialogue.

## What moved

The native branch includes seven explorable zones, 29 ordinary signs, content and rules for all 20 world challenges, 168 placed sparkles, 15 secrets and Hollow prizes, and the five-Starberry ending. These reuse the original character, terrain, painted glyph and puzzle art, plus over 500 recordings from the checksum-verified beta.48 Android release. The larger puzzle sites use their original static art in closed and open states and sampled walk surfaces where the JavaScript site defines them. The Godot port uses its own puzzle controls and timing.

GDScript owns runtime behavior. It loads one active island from a content catalog, with reusable interaction, sign, travel and pickup components. Dedicated components handle the Sun Clock, Sky Writer, and garden and Moon Arbor. Two rotating native checkpoints store progress and recover from a damaged latest save. The art and content bake under `scripts/` uses the original authored JavaScript data and offline geometry builders. To reproduce it, run `npm ci`, `npm run voice:script`, and `node scripts/export-godot-adventure.mjs /path/to/beta48.apk /path/to/@napi-rs/canvas` with `ffmpeg` and `unzip` installed. The game can run and export using the checked-in content alone.

## Verification and limits

From the repository root:

```sh
godot --headless --path godot --editor --import
godot --headless --path godot --script res://tests/slice_smoke.gd
godot --headless --fixed-fps 60 --path godot --script res://tests/adventure_smoke.gd
```

The checks cover island travel, lesson input, Starberries and the ending, puzzle state changes, Sun Clock and tracing controls, gathering and the Hollow unlock, Storykeeper pages, checkpoint recovery and beta import. A software OpenGL tour rendered all seven environments. GitHub Actions exports a Windows x64 playtest, and an Android arm64 preset is available for device builds. Physical Windows and Android play, controller hardware, accessibility and child testing, audible output, and device performance remain open.

Remaining parity work includes the legacy soundtrack and full environmental ambience, specialized animation and interaction passes, deeper progression UI and save profiles, a full phonics listening audit, and performance and usability passes on devices. Some challenges still use a shared sign interface with their original open-state scenery. Unsupported beta save fields stay in the original save.

Godot is a viable native direction. The next milestone should measure startup, frame pacing and audio on Windows and a reference Android device, then watch children play through the voiced paths. Keep the shipping JavaScript release available while measuring those outcomes. The performance, crash-rate and required-mechanic tripwires in ADR-001 remain unmeasured on devices.
