# 199 — the key screen obeys the pad, and the settings frames are measured

The audit of 197 (`docs/qa/198-audit-settings.md`) found three false sentences and
two frame numbers with no log behind them. One finding was a real fault, older
than 197: the "Change keyboard keys" screen could not be closed with a pad, and a
row waiting for a key swallowed every other press. On a handheld with no keyboard
that screen was a trap. This piece fixes it, adds a suite entry that fails if the
trap comes back, and re-measures the settings screen into saved logs.

No way the game plays changed. No speech line changed. The save keys, their values
and their defaults are untouched.

## What was wrong

- `key_window` was not in `_close_top_modal`'s list, which named only
  `comfort, options, gate, import_window`, so B did nothing on that screen.
- Only a key event or Escape left a waiting row (`hud.gd`'s capture branch in
  `_input`), so "Press a key…" was permanent for a pad player.
- `modal_open()` did not count `key_window` either, so the rest of the game did
  not know that screen was open.

## What changed — `godot/ui/hud.gd`

- `_close_top_modal()` (`hud.gd:317`) asks about `key_window` first. While a row
  waits for a key, B **cancels the capture and stays**; the next B closes the
  screen through `_close_keys()`. `_close_keys` (`hud.gd:867`) reopens Comfort and
  puts the focus back on the control that opened the key screen, which `_show_keys`
  (`hud.gd:822`) now records in `_key_return` (`hud.gd:88`). If that control is
  gone, the focus falls back to the first control in Comfort.
- `modal_open()` (`hud.gd:405`), `show_menu()` (`hud.gd:384`) and
  `hide_menu()` (`hud.gd:413`) now name `key_window` too, and both menu entries
  drop a capture that outlived its screen, so a stale capture cannot eat the next
  key press.
- The screen's own line now reads "Choose a key, then press a new one. Escape or B
  cancels, B again goes back." (`hud.gd:832`). It is a menu label, not a spoken
  line.

A real keyboard behaves exactly as before: any key binds, Escape cancels, Escape
is still checked first in `_input`.

## Why B is never bound to a key

The capture accepts `InputEventKey` only, and `remap_key` writes a single
`InputEventKey`. A joypad button is `InputEventJoypadButton`, so the B press that
cancels can never become a key binding. The probe checks this: after the cancel,
`hud.key_for_action("forward")`, the action's key list, and the settings file all
read the same as before.

A player who wants to bind a **pad** button cannot do it on this screen, by
design: this screen is a keyboard remap, and the pad's buttons are fixed in
`project.godot`'s input map with no screen that edits them. Pad rebinding needs a
second control type, a way to clear a binding, and a settings format for it —
a new system, so it is reported here and not built.

## The new suite entry — `keys_pad_b_cancel_and_close`

`godot/tools/qa/qa_199_keys.gd` (suite entry at `godot/tools/qa/run_suite.sh:78`).
Everything it presses is a real joypad event through `Input.parse_input_event`, and
the focus moves with the d-pad. It never calls the close path itself.

1. Start opens the pause card; the d-pad walks to Comfort settings; A opens it.
2. The d-pad walks to "Change keyboard keys"; A opens the key screen.
3. The d-pad reaches the Walk forward row; A puts it in its waiting state
   ("Press a key…"), which the probe reads on the row itself.
4. B: the capture stops, the screen **stays**, the row shows its old key again,
   and the key code, the action's key list and the settings file are all unchanged.
5. B: the key screen **closes**, Comfort is back, and the focus owner is the
   "Change keyboard keys" button again.
6. B: Comfort closes and the pause card is in front of the player.

Result on this tree: **23 checks, 0 failures, 4 s**, exit 0.

It fails when the fault returns. With the `key_window` branch removed from
`_close_top_modal` (the fix, and nothing else), the same probe exits **1** with
**6 failures**:

```
ERROR: FAIL: B stops the waiting row (capture forward)
ERROR: FAIL: the row shows the old key again (Press a key…)
ERROR: FAIL: B closes the key screen
ERROR: FAIL: the comfort screen is back
ERROR: FAIL: the focus is back on Change keyboard keys (Press a key…)
ERROR: FAIL: the pause card is in front of the player
```

The modified file was restored and `cmp` against the saved copy was clean.

## Frame cost — re-measured, eight runs, every log saved

The method is 197's own sample: `_sample()` in `qa_197_settings.gd`, 300
`process_frame` deltas on the settings screen, then the mean, the worst and the
count above 22.2 ms. All runs are windowed at **1920×1050** with
`STARLIGHT_QA_197_DIRECT=1`, so the screen opens directly on both trees. Logs:
`docs/qa/199-settings-frames/` (see its `README.md` for the per-run table).

| tree | mean | worst | over 22.2 ms |
| --- | --- | --- | --- |
| before, `OptionButton` (`5bb5830`'s `hud.gd`) | 13.75 / 14.07 ms | 16.3 / 16.8 ms | 0 / 0 |
| after, four rows (this tree) | 14.18 / 15.67 ms | 16.5 / 18.1 ms | 0 / 0 |

Those two pairs were made minutes apart in the same folder. Two more before runs
in a separate worktree read 13.82 and 14.31 ms, so the worktree was not the
difference.

**The difference is not inside a drift I can measure — the drift is bigger than
the difference.** Two runs of the same screen on the same tree, in one session,
read 8.61 and 8.67 ms early in the evening and 14.18 and 15.67 ms later, with no
code change between them: a 7.06 ms move between sessions, against 0.11 ms to
0.43 ms between the two screens. Adjacent runs of one screen differ by 0.06 ms,
1.49 ms, 0.32 ms and 0.49 ms. So this sample cannot price a menu change on this
machine, and no claim is made that the new screen is cheaper or dearer. What is
proven: **0 frames over 22.2 ms in all eight runs**, and the mean sits well under
the 45 fps line in every one.

These are frame times from a synthetic sample on the developer machine. They are
not hardware FPS and not a child's experience.

## The rest of the settings corner

Checked one by one for the same fault, with B:

| screen | B closes it? | how |
| --- | --- | --- |
| pause card | yes | the game resumes play on cancel (`meadow.gd:447`) |
| grown-up gate | yes | in `_close_top_modal`'s list |
| grown-up corner (`options`) | yes | in the list |
| Comfort | yes | in the list |
| Import beta progress | yes | in the list |
| Change keyboard keys | **was no — fixed here** | new branch in `_close_top_modal` |
| celebration book | yes | its own handler in `_input` |

One screen outside the corner has the same shape: the Explorer's Codex
(`toggle_codex`) is not in `_close_top_modal`, so B does not close it — C, LB or
its own Close button does. It is not a trap and it is not the settings corner, and
closing it needs `_close_codex()` (which also restarts the explorer), so it is
left alone and recorded here.

## Docs corrected

- `docs/iterations/197-grownup-settings-pad.md`: the sentence about the gate's
  answer box now says the box is display-only and the keypad is the only way to
  type. The sentence claiming the rest of the corner already worked with a pad now
  names the key screen as the one part that did not, and points here. The
  unlogged frame table is withdrawn and points to the logs above.
- The third finding — "1.00 → 1.05" against a log that "says 1.05 to 1.10" — is
  **not** a false sentence: `godot/build/qa/197-suite/settings_pad_touch.log:36`
  reads `PASS: the d-pad moves a focused slider (1.00 to 1.05)`, so 197 already
  matched its own log. No value `1.05 to 1.10` exists in any log in the tree (the
  value it starts from is the profile's saved sensitivity, which is why a later
  run reads higher). The line stays as it is, with the log path added so it can be
  checked.

## The suite run on this tree — one run, and it is red

`godot/tools/qa/windows/qa.ps1 -Out build/qa/199-suite`, once, on the code commit
`784f055`. The runner wrote its own summary (`godot/build/qa/199-suite/suite-summary.txt`):

```
suite run 2026-12-12 03:26:39 UTC
commit=784f055015cf66ba308b528a04b9057a745b7275
tree=dirty
entries=68
pass-lines=3084
fail-lines=4
exit=1
verdict=SUITE FAILED: 3 script(s)
```

The runner's own files are copied into `docs/qa/199-suite/` (the summary, this
piece's entry log and the three red logs), so every line above can be read from
the tree.

68 entries is 67 plus this piece's `keys_pad_b_cancel_and_close`. The tree was
`dirty` because this note was being written while the suite ran; the code under
test is the commit above. `fail-lines=4` counts only lines that begin `FAIL`; the
four come from `character_beats`, which prints them without the engine's `ERROR:`
prefix. The suite verdict comes from its own failure counts, not that line.

Both settings entries pass inside the suite:

```
ok   settings_pad_touch (0 failures)
ok   keys_pad_b_cancel_and_close (0 failures)
```

and `keys_pad_b_cancel_and_close.log` ends `23 check(s), 0 failure(s), 4 s`.

**The three red entries are not this piece's.** They are `wind_lift` (2
failures), `third_person` (6) and `character_beats` (12), and they fail the same
way on the tree before this piece. Measured: the same three probes run alone with
`git show f9f9c59:godot/ui/hud.gd` put back give **wind_lift 12 checks / 2
failures, third_person 45 / 6, character_beats 12 failures** — the same counts as
with this piece's `hud.gd`. The `hud.gd` was restored and `cmp` was clean. They
were green in `197-suite` on 11 December, so something outside these systems
changed on this machine since; that is open, not fixed here, and the piece was
restricted to text and the key screen.

## What a person must still check by hand

- On a real handheld with no keyboard: open the corner, pass nothing (Comfort
  needs no gate), open "Change keyboard keys", press a row, press B twice. The
  first B must leave the screen and the old key; the second must return to
  Comfort with the focus on the row.
- That the focus ring left on "Change keyboard keys" is easy to see at arm's
  length in daylight.
- That a real pad's B does not also reach the game's B action (Switch tool) while
  the menu is open. The probe presses a synthetic B only.
- That the settings file on a real profile keeps a remapped key across a restart
  — unchanged code, but nobody ran it on this build.
- The three red suite entries above (`wind_lift`, `third_person`,
  `character_beats`) are still red on this tree and were red before this piece.
  They are gameplay, not the menu, and nobody has found their cause yet.
