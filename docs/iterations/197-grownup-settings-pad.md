# 197 — the grown-up corner with a pad alone, or a thumb

The boy plays on a handheld: a pad and a touchscreen, no mouse and no keyboard.
The grown-up corner asked for both. This piece makes every control in it usable
with the d-pad and A/B, and with a finger, and proves it with a probe.

## What was wrong

1. **The difficulty choice was an `OptionButton`.** It opens a popup menu that a
   pad cannot step, and `hud._press_focused()` refuses `OptionButton` outright,
   so a pad could not open it, let alone choose in it.
2. **The parent gate's answer box was a `LineEdit` that held the focus.** A
   `LineEdit` keeps the d-pad for its own caret, so the focus never left it: the
   keypad below (which is fully pressable with a pad) was unreachable, and the
   only way through the gate was a keyboard or the on-screen keyboard. Measured:
   the pad run stopped at "the pad keypad types the answer".
3. Everything else in the corner already worked with a pad: the toggles in
   Comfort, the sliders (the probe moves one with the d-pad: 1.00 → 1.05),
   "Import beta progress" (a `TextEdit` that is optional, and `Back`).
   There is no speech-policy control in this build: no such setting, no such
   save key. The only `line[2]` in the tree is the narration marker at
   `godot/world/meadow.gd:1129` (`_record`), which is not a settings fault and
   was left alone.

## What changed (`godot/ui/hud.gd`)

- The `OptionButton` is now four rows: Auto, Gentle, Normal, Stretch. Each is an
  ordinary `Button`, so the d-pad walks them, A chooses, a thumb taps, and the
  chosen row carries a `✓`. All four values are readable at once instead of
  behind a popup.
- The values, the save key (`save.difficulty`), the sanitising range
  (`auto / gentle / normal / stretch`) and the defaults are unchanged;
  `save.write()` is still called on every change. Nothing about how difficulty
  behaves in play was touched, and no speech line was touched.
- The gate's `gate_entry` is now `FOCUS_NONE`, and the focus goes to the keypad's
  first key (`_focus_first(gate)`) on open, on a wrong answer and on a new
  problem. The keypad covers typing completely (digits, `⌫`, `Clear`, `Check`),
  so a keyboard is no longer needed to pass the gate. A mouse can still click
  the box; it just does not hold the focus that the pad needs.

No new system was needed.

## The probe — `godot/tools/qa/qa_197_settings.gd`, suite entry `settings_pad_touch`

Opens the grown-up corner with pad input only (Start → d-pad to "Grown-ups" → A →
the gate's keypad typed with the d-pad → A on Check), walks to the Stretch row,
presses A, checks the value *and* the saved file, closes with B, opens it again,
and repeats the change with a simulated touch on the Gentle row. It fails if the
value does not stick, in memory or on disk.

Latest runs: on the desktop at 1920×1050 (`--qa-no-focus-pause`) and headless, 21
checks, all PASS, no script errors, final `difficulty=gentle`. The suite's own
entry reports `ok   settings_pad_touch (0 failures)`.

## Frame cost — 300 frames on the settings screen, paid back to back

| tree | mean | worst | over 22.2 ms |
| --- | --- | --- | --- |
| before (OptionButton) | 13.79 ms | 16.8 ms | 0 |
| after (four rows) | 13.56 ms | 15.1 ms | 0 |

Difference: −0.23 ms mean, within machine drift; nothing near the ceiling.

The before number was taken with the screen opened directly, because on the old
tree a pad cannot reach the settings screen at all — that is the fault itself.

## Left alone on purpose

- The pausing route is unchanged: B on the pause card resumes play, Start pauses
  again. The gate re-locks every time the card opens, as it always has.
- `docs/iterations/193-market-finish.md` still names the market lamp at
  `(7.4, 5.2)` where the code has `(6.9, 0.0, 4.4)`; not this piece's fault.

## What a person must check by hand

- On the handheld: open the card, walk to "Grown-ups", pass the gate with the
  d-pad only, change the help, step out with B. Repeat with a finger.
- That the focus ring is easy to see on the small screen (it is a pale outline;
  a still cannot tell you whether it reads at arm's length in daylight).
