# 198 — audit of 197 (the grown-up corner with a pad and a thumb)

Independent check of commit `08eaa73` against what piece 197 said it did.
I read the code, re-ran the one probe, broke it on purpose, and opened every
still. I changed no game file.

## The tree I checked

| Check | Result |
| --- | --- |
| `git log --oneline -3` | `08eaa73` 197, `5bb5830` 196, `ee3e7d2` 195 |
| `git status --short` | empty |
| `git rev-parse HEAD` | `08eaa73ddbb9c1c8bd4d4e54791c60f3acfe3242` |
| `git rev-parse origin/godot-development` | `08eaa73ddbb9c1c8bd4d4e54791c60f3acfe3242` |
| `git diff 5bb5830..08eaa73 --stat` | 10 files: `hud.gd` (+43/−17), the probe and its `.uid`, one suite entry, `MISSION_STATE.md`, two notes, three stills |

## Claim, measurement, verdict

| # | Claim | What I measured | Verdict |
| --- | --- | --- | --- |
| 1 | Four rows (Auto, Gentle, Normal, Stretch) replace the `OptionButton`; d-pad walks, A chooses, a thumb taps, a tick on the chosen one | `hud.gd:933` `const DIFFICULTY_MODES := ["auto", "gentle", "normal", "stretch"]`; `hud.gd:966-974` builds one `_button` per mode in a `VBoxContainer`; `hud.gd:944-949` writes `"✓  "` on the chosen row; probe logs `visible focus (✓  Auto)`, `A sets the puzzle help to stretch (value stretch)` | PROVEN |
| 2 | Save key `save.difficulty`, the four ids and `save.write()` are unchanged | old `5bb5830:godot/ui/hud.gd:940` `var modes := ["auto", "gentle", "normal", "stretch"]`, `:945` `save.difficulty = modes[index]`, `:946` `save.write()`; new `hud.gd:933`, `:938`, `:939` — same ids in the same order; the sanitiser (`adventure_save.gd:189`) is untouched: `git diff 5bb5830..08eaa73 -- godot/world/adventure/adventure_save.gd` is empty | PROVEN |
| 3 | No speech line was touched | The only game file in the diff is `hud.gd`. `git diff 5bb5830..08eaa73 --stat -- godot/world/adventure/adventure_content.gd godot/world/adventure/cold_open.gd godot/audio godot/world/meadow.gd` is empty. The added strings are menu labels (`"Puzzle help"`, mode names, `"✓  "`) and comments; the diff adds no `voice`/`speak` call | PROVEN |
| 4 | The old dropdown code is gone, not hidden | `grep -rn OptionButton godot --include=*.gd` gives two hits only: the guard `hud.gd:327` `if button.disabled or button is OptionButton:` and the explanatory comment at `hud.gd:960`. There is no `OptionButton.new()` and no `add_item`/`item_selected` anywhere | PROVEN |
| 5 | A mouse click on a row still works | A row is a plain `Button` (`hud.gd:1169-1176`, `_button`), which handles mouse by default. No code disables it. Not executed: this probe uses pad and touch only | PROVEN by reading, NOT executed |
| 6 | Focus cannot leave the four rows and get stuck | No explicit focus neighbours or trap exist in `hud.gd`: `grep focus_neighbor\|focus_next\|focus_previous` finds nothing, and the only `focus_mode` uses are `hud.gd:362` and `:664`. The list is walked by Godot's default geometric traversal, so the focus **can** leave the rows (to Import or Back) — it cannot get stuck, because every row acts on A and B closes the panel (`hud.gd:286-289`, probe `B closes the settings screen`) | FOCUS CAN LEAVE; NO STUCK STATE FOUND |
| 7 | The gate entry is `FOCUS_NONE`; the keypad takes the focus on open, on a wrong answer and on a new problem | `hud.gd:664` `gate_entry.focus_mode = Control.FOCUS_NONE`; `hud.gd:682` `_focus_first(gate)`; `hud.gd:725` in `_new_gate`; `hud.gd:751` after a wrong answer. `_focus_first` (`:353-366`) skips `FOCUS_NONE`, so it lands on the keypad's `1`, the first hit of `gate.find_children(...)`. `_gate_key` no longer grabs focus (`hud.gd:736-737`) | PROVEN |
| 8 | The probe FAILS if the value does not stick | Break: deleted `save.write()` from `_choose_difficulty` (`hud.gd:939`), re-ran, `git checkout -- godot/ui/hud.gd`. Result: exit 1, 21 checks, **2 failures** — `ERROR: FAIL: the save file holds stretch (file auto)` and `ERROR: FAIL: the save file holds the touched value (file auto)`. Unbroken run on the same machine: exit 0, 21 checks, 0 failures | PROVEN |
| 9 | 21 checks, all pass, headless and desktop 1920×1050 | Headless: `197-suite/settings_pad_touch.log` ends `21 check(s), 0 failure(s), 9 s`; my re-run ends `21 check(s), 0 failure(s), 8 s`. There is **no desktop log in the repo**: the only `SETTINGS197_FRAMES` line in `godot/build/qa` is the headless one (`mean=6.86`), and the stills' mtime (18:11) predates the suite (18:35–18:49) | HEADLESS PROVEN, DESKTOP RUN NOT IN THE TREE |
| 10 | Frame cost: before 13.79 ms mean / 16.8 worst / 0 over 22.2; after 13.56 / 15.1 / 0; −0.23 ms, inside drift | The method is in the note and in `_sample()` (`qa_197_settings.gd:317-336`, 300 `process_frame` deltas, >22.2 counted). The note **does** state why the before number needed the direct-open shortcut, and `STARLIGHT_QA_197_DIRECT` exists for it (`qa_197_settings.gd:30-37`). But `grep -rn "13.79\|13.56" docs godot/build/qa` finds the note only: no log holds these four numbers, so I could not reproduce them | METHOD STATED, NUMBERS UNVERIFIABLE |
| 11 | "−0.23 ms, within machine drift" | The note gives no drift figure, no repeat run and no variance: the words "within machine drift" are the whole argument | ASSERTED, NOT REASONED |
| 12 | Suite summary: `commit=5bb5830…`, `tree=dirty`, `entries=67`, `pass-lines=3070`, `fail-lines=0`, `exit=0`, `SUITE PASSED` | `godot/build/qa/197-suite/suite-summary.txt` holds exactly those eight lines. The fields are written by the runner (`run_suite.sh:143-160`; the Windows runner `qa.ps1` writes the same eight with `Set-Content`, which explains the CRLF in the file). Measured from the 67 logs beside it: 67 logs, **3070** `^PASS` lines, **0** `^FAIL` lines. The script list is 64 entries + 3 slow = 67 (`run_suite.sh:17-80`). Timestamp 02:49:21 UTC = 18:49 local; the commit is 18:51:24 | RUNNER-WRITTEN, COUNTS MATCH |
| 13 | The three stills show what the note says | All three exist, 1920×1050, 946–948 KB. See below | PROVEN |
| 13b | The tap path in the probe | The log prints `SETTINGS197_TOUCH at=(32.0, 26.94444) landed=gentle`: the row's centre in a headless window of a few dozen pixels, not a point on a 1920×1050 screen. The probe tries the screen-transformed point first and the raw viewport point second; the log does not say which one landed | SYNTHETIC TOUCH ONLY |
| 14 | There is no speech-policy control in this build | `grep -rni "speech_policy\|speech policy\|speech_mode\|narration_mode\|captions_only"` over `godot/*.gd` finds nothing. `line[2]` occurs once: `godot/world/meadow.gd:1129` `var marker = line[2] if line.size() > 2 else null`, the per-line marker (`true` = queue, `"must"` = take the channel). The only speech-related controls a player has are the Captions toggle and the Dialogue volume slider (`hud.gd:758`, `:765`) | CONFIRMED, with that nuance |
| 15 | An old save with a value outside the four ids still loads and lands on a valid row | `adventure_save.gd:189` `if latest.get("difficulty") in ["auto", "gentle", "normal", "stretch"]:` then `:190` assigns; any other value leaves the declared default `:59 var difficulty := "auto"`. The tick then lands on Auto. Proven by reading; I did not execute it (`old_save_smoke.gd` uses `"auto"` only) | PROVEN by reading, NOT executed |

## What the three stills show

- `197-settings-pad-focus.png` — the panel reached with the pad. A pale outline sits
  on the `✓ Auto` row; Gentle, Normal and Stretch are all readable under it
  without opening anything. **Matches the note.**
- `197-settings-list-after.png` — the outline has stepped down to `Stretch`, the
  tick is still on `Auto`. **Matches the note.**
- `197-settings-touch-after.png` — the tick is on `Gentle`, and the Gentle row also
  carries the filled focus highlight a touch leaves. **Matches the note.**

## Size at the handheld

- Row minimum height is `34` canvas units (`hud.gd:972`,
  `row.custom_minimum_size.y = 34`); there is no font size override on a row, so
  the text is the engine default 16, against the `17` headings beside it.
- In `197-settings-pad-focus.png` the focus outline box measures about **62 px**
  tall at 1920×1050 (outline rows at y=140 and y=171 in a half-scale copy).
- The canvas is 1152×648 stretched into the window (`project.godot:12-17`), so
  16 canvas units = about 27 screen px at 1920 wide.
- I did not measure this on the handheld and I cannot say it is legible at arm's
  length. It is not smaller than the rest of the menu, which is the only floor the
  project has.

## The suite run against the shipped tree

`suite-summary.txt` honestly records `commit=5bb5830` and `tree=dirty`: the suite
ran on the working files two minutes before they were committed. That is
acceptable evidence that the code in the tree passed, but **not** proof that the
tree it ran on is byte-identical to `08eaa73`, because nothing stored the dirty
diff. Not covered by that run:

- the desktop 1920×1050 stills and the four frame numbers (made at 18:11, with
  no log kept);
- the three docs and the commit message;
- any hand on a real pad, a real finger or the handheld (197 says so itself).

---

PASS

## PROVEN

- The four rows exist, the d-pad walks them, A chooses, a thumb taps, the tick
  follows — `hud.gd:933-974`; probe `A sets the puzzle help to stretch (value stretch)`.
- The save key, the four ids and `save.write()` are identical to `5bb5830` —
  `5bb5830:godot/ui/hud.gd:940,945,946` against `hud.gd:933,938,939`;
  `adventure_save.gd` has no diff.
- No speech line changed — the only game file in the diff is `hud.gd`, and every
  added string is a menu label.
- The old `OptionButton` code is gone — no `OptionButton.new()`, `add_item` or
  `item_selected` left in the tree.
- The probe can fail — with `save.write()` removed it exited 1 with
  `FAIL: the save file holds stretch (file auto)` and
  `FAIL: the save file holds the touched value (file auto)`; it passes 21/21 on
  the unbroken tree, both in the committed log and in my run.
- The suite summary is the runner's own file and its counts match its 67 logs
  (3070 pass lines, 0 fail lines).
- The three stills show exactly what the note asks the eye to notice.
- The gate keypad takes the focus on open, on a wrong answer and on a new
  problem; the entry is `FOCUS_NONE`.
- There is no speech-policy setting or save key; the only `line[2]` is the
  narration marker at `meadow.gd:1129`.
- An unknown difficulty value is dropped by `adventure_save.gd:189` and the save
  loads on `auto`.

## CLAIMED BUT NOT PROVEN

- The desktop 1920×1050 probe run: no such log is in the tree, and the stills
  predate the suite.
- The four frame numbers 13.79 / 16.8 and 13.56 / 15.1: no log holds them, so I
  could not reproduce or contradict them.
- "−0.23 ms, within machine drift": no drift figure, repeat or variance is given.
- "A mouse click on a row still works": true by inheritance from `Button`, but
  this probe never sends a mouse click to a row.
- "A thumb taps": proven with a synthetic `InputEventScreenTouch` at the row's
  centre as the probe measured it in a tiny headless window (32, 27). That is not
  a point on a 1920×1050 screen and not the real finger-to-mouse path, so a
  finger on glass is untested.
- The probe's `session` claim from `08eaa73` and the exact tree it ran on: the
  summary says `tree=dirty` and nothing stored the diff.

## FALSE

1. **"A mouse can still click the box; it just does not hold the focus that the
   pad needs"** (`docs/iterations/197-grownup-settings-pad.md`, "What changed",
   third bullet). A `LineEdit` with `focus_mode = FOCUS_NONE` (`hud.gd:664`)
   cannot take focus — `grab_focus()` is refused — and a `LineEdit` only gets key
   events while focused, so the box can never receive typed text and its
   `text_submitted` handler (`hud.gd:665`) can never fire. A click on it does
   nothing. The truth: the box is display-only; the keypad is the only way to
   type. **Cheapest fix:** rewrite that sentence (one line, no code). A grown-up
   with a keyboard can no longer type the answer; they must click the keypad.

2. **"Everything else in the corner already worked with a pad"** (same note,
   "What was wrong", third point). The Comfort screen's "Change keyboard keys"
   button (`hud.gd:791`) opens `key_window`, which is not in `_close_top_modal`'s
   list (`hud.gd:310` names only `comfort, options, gate, import_window`), and
   pressing a key row sets `button.text = "Press a key…"` (`hud.gd:859`) in a
   capture state that only a key event or Escape leaves (`hud.gd:270-273`). So a
   pad cannot remap a key, cannot cancel a capture, and B does not close that
   screen. **Cheapest fix:** add `key_window` to the list at `hud.gd:310` and
   clear `_capture_action` when B arrives — about three lines. This fault is
   older than 197; 197's sentence about it is what is false.

3. **"the sliders (the probe moves one with the d-pad: 1.00 → 1.05)"** (same
   note, third point). The committed log says `1.05 to 1.10`
   (`197-suite/settings_pad_touch.log`), and my run said `1.10 to 1.15`: the
   value persists from the previous run in `user://`. **Cheapest fix:** drop the
   two numbers, or say "the value moves".

## What I did not check

- I did not run the full suite (it is not in question and takes about 16 minutes).
- I did not run a windowed 1920×1050 probe, so the four frame numbers stay
  unverified.
- I did not use a real pad, a real finger or the handheld.
- I did not test an out-of-range difficulty by execution, only by reading the
  sanitiser.
