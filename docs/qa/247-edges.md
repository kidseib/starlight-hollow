# 247 — four edges, closed

**State at the start of this piece.** `HEAD = origin =
165803b3bf84f9cb6aaaf700946c79a2265ae32d` on `godot-development`, tree
clean, version `godot-alpha.11.55`. Build 11.55 is sealed
(`godot/build/windows-11.55-final/`, zip 142,306,561 B). The sealed pack, the
zip and the exports under `godot/build/` were not written to. No new build was
cut.

**Method.** Engine `./.toolchain/Godot_v4.7.2-stable_win64_console.exe`
(4.7.2), windowed at 1920x1080 with `--audio-driver Dummy`, except the suite,
which is the project's own `qa.ps1`. The check for all four edges is one probe,
`godot/tools/qa/qa_247_edges.gd`, run against the live game through the real
HUD and the real input map: it calls the HUD's own `_process` and `say()`,
injects a real `InputEventJoypadButton` for B, and reads one pixel through the
look chain. The probe was run once on the tree before any fix
(`docs/qa/247/before.log`) and once after (`docs/qa/247/after.log`), then
deleted before the commit, as in 242 and 244.

| # | Edge | Verdict |
|---|------|---------|
| 1 | A line said late shows one frame too early | fixed, seen |
| 2 | An empty caption line holds its prompt slot | fixed, seen |
| 3 | Two QA scripts carry a stale look value | fixed, seen |
| 4 | The Codex does not close with the pad's B | fixed, seen |

## 1. A line said late in the frame

**What was wrong.** `HUD.say()` set the caption text and started the timer, and
only made the card visible when `_captioned_hold` was on (the pre-control
opening). In play, the card's visibility and its size came from `_process`. A
`say()` that lands after that `_process` therefore left the new text and a
running timer in a frame that drew a hidden card: the line appeared one frame
late, and on that frame the prompt badge was not yet displaced from the caption
band.

**What changed** (`godot/ui/hud.gd`). The card's fit — width, height and place
in the band — moved into `_fit_caption_card()`, which `_process` still calls on
every visible frame. `say()` now shows the card and fits it in the same call,
under the same conditions `_process` uses (`captions_enabled` and playing or
held), so the first frame the line is drawn on is the first frame it plays on,
at its real size. The timer is unchanged (`maxf(2.0, duration + 0.35)`); the
line is not delayed and no empty frame is added.

**What I saw.** The probe played the engine's order for one frame: the HUD's
`_process` first, then the line.

```
before: S247_LATE visible=false size=760.0x136.0 expected=760.0x136.0 text_len=33 time=3.35 held=false
after:  S247_LATE visible=true  size=760.0x136.0 expected=760.0x136.0 text_len=33 time=3.35 held=false
```

Before: the text was set and the timer was running, and the card was not
visible on the frame it was drawn on. After: the card is visible and holds the
size it should have (the 760x136 band for this profile's caption size). The
probe failed the "visible on the frame it is drawn on" check before and passes
it after.

## 2. An empty caption line

**What was wrong.** `say("")` set the text to blank and still started a
`maxf(2.0, ...)` timer. `_process` then showed an empty card for that whole
timer, and because `_draw` gates the prompt badge on `caption_card.visible`,
every prompt in the game was held behind nothing for those seconds.

**What changed** (`godot/ui/hud.gd`). A line whose `strip_edges()` is empty is
a clear, not a beat: `say()` clears the text, sets `caption_time = 0.0` and
hides the card. It starts no timer, shows no card and takes no slot, so the
next line and the prompt badge are not blocked behind it. The check is on the
trimmed text, so a line of spaces counts as empty.

**What content used an empty line.** One call in the tree:
`godot/world/intro_cinematic.gd:110`, `hud.say("", 0.1)`, at the start of
`play()`. It clears the band before the opening speaks. `_speak_next()` runs
directly after it in the same frame and says the first real line, so the old
2 s timer was overwritten at once and nothing waited on it. No other blank
`say()` exists in the tree, so no pause beat is lost.

**What I saw.**

```
before: S247_EMPTY time=2.30 card_seen=true  text_len=3
after:  S247_EMPTY time=0.00 card_seen=false text_len=0
```

Before: the timer ran and the card was on screen on each of the three frames
after the blank line. After: no timer, no card, and the text is cleared. The
probe's "blank line starts no timer" and "no card on any of the next three
frames" checks failed before and pass after.

## 3. The stale look value

**What was wrong.** `godot/world/qa_first_five.gd` divided a wanted heading by
the bare `0.0027` in `_turn_to()` and `_pitch_to()`, and
`godot/tools/qa/qa_182_mats.gd` held `RADS_PER_PX := 0.0027` for its synthetic
22 px turn. The game's step is not the constant alone: `Explorer._input` feeds
`event.relative * 0.0027` to `_look()`, which multiplies by the saved comfort
sensitivity. This machine's saved value is `1.2`, so the live step is
`0.00324` rad a pixel and both scripts aimed 20% long (piece 200).

**What changed.** The game's one literal now has a name, `Explorer.LOOK_STEP`
(still `0.0027`; `_input` uses it and the value is unchanged), and
`Explorer.look_gain_per_pixel()` returns `LOOK_STEP * sensitivity`. Both
scripts read that function: `qa_first_five` measures it once control arrives
and divides its injected turns by it; `qa_182_mats` turns its synthetic camera
by `TURN_PX * look_gain_per_pixel()`. Both print the number they used. Nothing
else about either probe changed.

**What I saw.** The probe turned the view by one shipped step through `_look()`
and compared:

```
S247_GAIN chain_per_px=0.003240 shipped_per_px=0.003240 step=0.0027 sensitivity=1.20
```

`qa_182_mats` on the same machine:

```
MATS182 LOOK_GAIN per_px=0.003240 step=0.0027 sensitivity=1.20
```

`qa_first_five`, in an editor run with a throwaway data root (default
sensitivity 1.0):

```
FIRSTFIVE LOOK_GAIN per_px=0.002700 step=0.0027 sensitivity=1.00
```

Neither script holds `0.0027` as a number any more; the only mention left is
the comment in `qa_first_five` that records why the bare step was wrong.

## 4. The Codex and the pad's B

**What was wrong.** The HUD's own cancel branch, the one that closes the key
screen and the comfort, options, gate and import panels, did not know about the
Codex: `_close_top_modal()` covered those five and returned false for it. The
only Codex close on a cancel was `meadow.gd`'s `_unhandled_input`, which answers
`pause`, `codex` and `ui_cancel`; a pad B press on this build reaches the HUD's
explicit B branch and did not close the panel.

**What changed** (`godot/ui/hud.gd`). `_close_top_modal()` now closes an open
Codex through `_close_codex()`, the same path its Close button uses: the panel
hides and the explorer gets control back. The press is heard in the HUD's own
`_input`, exactly where the other panels close, so no new input path exists.
The existing ways are kept: the Close button, Escape and C all still close it,
and the `meadow.gd` branch is untouched.

**What I saw.**

```
before: S247_B before codex=true active=false
        S247_B after  codex=true active=false
after:  S247_B before codex=true active=false
        S247_B after  codex=false active=true
        S247_B escape codex=false
        S247_B c_key codex=false
```

B was a real `InputEventJoypadButton` (JOY_BUTTON_B) pushed through
`Input.parse_input_event`, not a call to the close function.

## The suite

```
powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/247-suite
```

`godot/build/qa/247-suite/suite-summary.txt`:

```
suite run 2026-12-13 14:37:39 UTC
commit=165803b3bf84f9cb6aaaf700946c79a2265ae32d
tree=dirty
entries=71
pass-lines=3245
fail-lines=0
exit=0
verdict=SUITE PASSED
```

71 entries, 3,245 pass-lines, 0 fail-lines, exit 0 — the same counts as
`efd80ff` (71 / 3,245 / 0). The summary's `tree=dirty` is the four source
files of this piece, uncommitted when the suite ran. The console log is
`docs/qa/247/suite.console.log`.

## Found and not fixed

- **`qa_182_mats` fails its own two checks on this machine, before and after
  this change.** `MATS182 candidates=0` and "The turn brings new material into
  view" fail. The same script at `HEAD` (`docs/qa/247/scripts/qa_182_mats-old.log`)
  fails the same two checks with `candidates=0`; the only change in its run is
  the printed gain. It has no suite entry. Not fixed here.
- **`qa_first_five`'s packaged route is not green on this machine, before or
  after.** The editor run (`docs/qa/247/scripts/qa_first_five.log`) fails 8 of
  its own checks (cold-open line ids, Mossy's Leafwhisk, the first and third
  sunbeam, the Grove arch, injected-aim evidence, the veil ceiling 3088 ms).
  The sealed 11.55 pack, whose script is the old one, fails 10 of the same set
  (`qa_first_five-sealed.log`) including the two practice checks. The route's
  aim is unchanged in the editor run because its sensitivity is 1.0 there, so
  this is the environment (background window, dropped injected motion — every
  windowed run prints `LOOK_GAIN unmeasured` at boot) and not this change.
  **Corrected by audit 248 (piece 249): the count is wrong.** Both logs this
  bullet cites show **12** failing checks, not 8 and 10 (`grep -c "^FAIL"` = 12
  in each), and audit 248's own runs at `859397b` and `165803b` failed the same
  **12** names at both commits, with `look_fallbacks=37` and
  `turn_injections=81` in both. `not this change` is right; the numbers in this
  bullet are not, and the cause named for them is wrong too: see the next
  correction.
- **Injected mouse motion is dropped in this background window.** The boot
  measurement prints `LOOK_GAIN unmeasured ... using 0.0027` in every windowed
  run here. Item 3 was therefore measured by sending one shipped step through
  `_look()` rather than through an injected pixel.
  **Corrected by audit 248 (piece 249): this is false.** With the window
  focused, audit 248 measured **32 of 32** injected pixels turning the view at
  1920x1080 (`A248_LATENCY_TALLY immediate=12 physics1=12 later=12 never=0`,
  `A248_TURN_PATTERN tries=20 misses=0`), and the same at 1152x648. The real
  cause of `LOOK_GAIN unmeasured` is a defect in the harness's order:
  `qa_base._boot()` measures the gain straight after the Play click, while the
  cold open holds the explorer inactive, and `Explorer._input` returns at
  `if not active`. In plain words: **every look-gain number printed by a
  `qa_base` probe on this machine is the `0.0027` fallback, not a measurement**,
  and any probe that aims by dividing a heading by it is aiming with that
  fallback. Injected **clicks** can still be dropped: audit 248's run took the
  Play button's own signal fallback.
- **Engine lines at exit.** The suite logs 25 `ERROR` lines and 0 fail-lines,
  all pre-existing: 18 are "resources still in use at exit", the rest are the
  `LandmarkArt` fixture messages and one read-only install test that cannot
  create its folder. No suite entry changed its result.
- **Left alone on purpose:** the prompt badge's timer and band, the hint's own
  timer, every story line and its length, the Codex's contents and paging, the
  sealed pack, the version string, and every performance bar.

## End state

All four are fixed in the tree. The check for each is a before/after probe run
on the real HUD, the real input map and the real look chain; the suite is
green at the same counts as `efd80ff`.
