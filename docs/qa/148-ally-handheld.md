# 148 — the Ally handheld pass (pad, touch, presets, package)

Target: a child plays on a ROG Ally at 15:00. Built-in pad and touch, weaker
hardware than this PC. Everything here was measured on this PC, Windows 11,
Godot 4.7.2, GL Compatibility renderer.

## Pad

`project.godot` already mapped the buttons; the work was making the menus take
them and making the prompts speak them.

- A on the pause card used to resume the game straight away: `start` is bound to
  joypad A, and `Meadow._unhandled_input` resumed on `start` after entry. That
  swallowed A before any button could see it, so no menu on the card could be
  pressed with a pad. It now only shortcuts the title; after entry Start/`pause`
  resumes, and A belongs to the focused button.
- Godot 4.7's GUI did not forward a joypad accept to the focused control here
  (`T after joyA comfort=null` with A, while Enter worked). `HUD._input` now
  presses the focused button on the real A event and marks it handled.
- Buttons use press mode, so they answer on the press, not the release.
- The title card hands focus to Play at boot.
- B (`ui_cancel` or joypad B) closes the top panel and leaves the pause card.
- World prompts swap key words for pad words while a pad is the active device:
  `Q  Leafwhisk …` becomes `B  Leafwhisk …`.
- LB opens and closes the codex. The ending book takes focus and A closes it.

Map: left stick move, right stick look, A jump, B cancel/tool, X zap/interact,
Y replay, LB codex, Start pause, d-pad/left stick in every menu.

## Touch

Existing on-screen thumb pad, look drag, zap/tool/jump/replay/pause/codex
buttons, kept. A tap that misses every control now advances the line that is up
(`Explorer.advance_requested` → `HUD.advance_caption`); the explorer ignores it
when inactive, so no phantom jump.

## Quality presets

Reachable in Comfort settings from the pause card, one A press each, saved as
`video/quality` and `video/fullscreen`.

| level | shadows | MSAA | camera far | window size |
| --- | --- | --- | --- | --- |
| Low (default) | off | off | 150 m | 1280x720 |
| Medium | on, 58 m | 2x | 260 m | 1600x900 |
| High | on, 68 m | 4x | 420 m | 1920x1080 |

There is no separate 3D resolution scale in the GL Compatibility backend, so
the resolution knob is the window render size; in fullscreen the screen sets it.

Measured with `qa_route_perf.gd`, 60 s route after 3 s warm-up, window
1920x1080, vsync off, logical canvas 1152x648:

| level | frames | mean fps | low fps | frames < 45 | slow seconds | p95 ms |
| --- | --- | --- | --- | --- | --- | --- |
| Low | 5288 | 88.1 | 4.0 | 10 | 0 of 60 | 15.5 |
| Medium | 3677 | 61.3 | 3.6 | 55 | 3 of 60 | 20.7 |
| High | 3693 | 61.5 | 4.6 | 132 | 0 of 60 | 21.7 |

Low is the default because it is the only level with a clean 60 s at the 45 fps
floor and the most headroom. These are this PC's numbers. The Ally is unproven
until the boy plays it.

## Probes

`qa_pad_arc.gd` (in the suite): 22 checks, 0 failures — title focus, A starts,
opening hands over, pad legend, pad prompt, Start pause, d-pad to Comfort, A
opens, d-pad to Video quality, A changes the level and the camera receives it,
d-pad to Back, A closes, Start resumes, LB opens/closes the codex, ending book
focus and A close, B cancels settings, B leaves the pause card. Stick feel,
deadzone and drift need the physical pad.

`qa_touch_arc.gd` (in the suite): 13 checks, 0 failures — tap Play, taps through
the opening, pause button, Comfort button, quality button, Back, Keep exploring,
drag turns the camera, no finger left down, tap advances a caption.

Full suite on the committed code: 58 entries, 0 failures, SUITE PASSED
(`/tmp/suite148b`).

## Package

`godot/build/ally-test/`: `StarlightHollow.exe` (197,988,912 B, sha256
`b5e6b9f5…`), `BUILD.txt`, `ASSET_CREDITS.md`, `LICENSE-DejaVu.txt`,
`OFL-Fredoka.txt`, `OFL-Nunito.txt`.

`godot/build/StarlightHollow-ally-test.zip` — 121,701,330 B, sha256
`03177af6f79c0c6784251286281058fec5702e307ca125f057cdc9edfdccc260`.

Title `Starlight Hollow`, project icon, window 1280x720 on first run. Headless
boot of the exported exe: exit 0, engine banner and world init, no script errors.

## Only the Ally can prove

Frame rate at its 1080p screen and its power profile, the real pad's sticks and
deadzone, its touch digitiser against the same taps, and whether the boy finds
the pause and settings without being told.
