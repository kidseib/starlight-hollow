# 197 — stills: the grown-up corner with a pad and with a finger

All three at 1920×1050, from the passing `settings_pad_touch` run
(`STARLIGHT_QA_TAG=after`).

- `197-settings-pad-focus.png` — the settings screen reached with the pad only.
  **What the eye should notice:** a pale outline sits on the "✓ Auto" row, and the
  other three values are readable underneath it without opening anything.
- `197-settings-list-after.png` — the difficulty list mid-step, focus on "Stretch"
  before A is pressed.
  **What the eye should notice:** the outline moves row by row and the tick stays
  on Auto until A commits.
- `197-settings-touch-after.png` — after a simulated finger tapped "Gentle".
  **What the eye should notice:** the tick moved to Gentle, so the row a finger
  touched reads the same as the row A committed.

Probe: `godot/tools/qa/qa_197_settings.gd`, suite entry `settings_pad_touch`
(21 checks, all PASS: pad opens the gate and the screen, changes the value,
the save file holds it, B closes, and a touch does the same).
