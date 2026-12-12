# 200 — the suite goes green again, and what was really red

From `cc91883`, branch `godot-development`. No game code changed in this piece:
`git diff --name-only cc91883 HEAD` is four probe files.

## What the red was

`build/qa/199-suite` on this machine: `entries=68`, `fail-lines=4`, `exit=1`,
`verdict=SUITE FAILED: 3 script(s)`. Three entries that were green in
`build/qa/197-suite` at 18:49 were red: `wind_lift`, `third_person`,
`character_beats`.

## 1. The environment, before any game code was read

- `Get-Process` for Godot: **no process**. Nothing held the project.
- `\Processor(_Total)\% Processor Time`, three 1 s samples:
  **10.31, 10.23, 7.99 %**. The machine was idle.

## 2. The same tree, three runs each

`--headless --audio-driver Dummy --qa-no-focus-pause`, untouched `cc91883`:

| entry | run 1 | run 2 | run 3 |
| --- | --- | --- | --- |
| `wind_lift` | 12 checks, 2 fail | 12 checks, 2 fail | 12 checks, 2 fail |
| `third_person` | 45 checks, 6 fail | 45 checks, 6 fail | 45 checks, 6 fail |
| `character_beats` | 12 fail | 12 fail | 12 fail |

The failures did not move and did not vanish. `third_person` ended every run at
the same position to six decimals — `(2.486115, 2.650052, 23.36609)`, 15 dodges,
5.5 m short of its walk target — and `character_beats` printed
`mouse look moves=319` every time. This is not a machine wobble: it is one
deterministic wrong path, hit the same way on every run.

`wind_lift` bailed after 12 of its 25 checks because the island was rebuilt
mid-ride (`OPENING_LAMP build id=meadow` appears in the middle of the exit leg,
then `Nonexistent function 'get_meta' in base 'Nil'` on the freed perch).

## 3. The cause: a saved comfort value, and a probe that assumed it away

The three have one thing in common: every one of them aims by injecting mouse
motion and converting the wanted heading into pixels with a **hard-coded
`0.0027` rad per pixel**, the project's mouse step at a comfort sensitivity of
`1.0`. The live gain is that step times the saved sensitivity.

The saved settings file on this machine is
`starlight-hollow-adventure-dev-settings.cfg`, mtime **11 Dec 19:25** — the
minute the 199 suite finished — and it holds `sensitivity=1.2`. The 197 entry
(`settings_pad_touch`) runs in the default data root, so the comfort slider it
presses with the d-pad **writes the player's real settings file**, and one press
took the look sensitivity from 1.00 to 1.20. Every later probe that steered by
aim then over-shot by that factor.

Measured, not assumed (`tools/qa/qa_p200_gain.gd`, deleted after the run):

```
P200 sensitivity=1.2000
P200 injected=200px yaw_delta=0.9024 rad per_px=0.004512
P200 expected at 0.0027=0.5400 rad
P200 look_path wanted=0.5 rad got=0.5000
```

So one injected pixel turned her **0.004512 rad**, not the 0.0027 the probes
divide by — 1.67x. The game's own `_look()` path is exact (0.5 rad asked, 0.5
rad turned).

Control run, **same tree, same command, only `sensitivity` set to 1.0**:

| entry | result |
| --- | --- |
| `wind_lift` | **25 checks, 0 failures**, 17 s |
| `third_person` | **45 checks, 0 failures**, 28 s |
| `character_beats` | **0 failures, mouse look moves=208** |

208 is the exact number the green `197-suite` log holds, so 18:49 passed on a
gain of 1.0 and nothing in 197 touched the Falls, the ledge or the beats. The
only game file changed since `5bb5830` is `godot/ui/hud.gd`, and 199 already
re-ran with that file put back and got the same counts.

## 4. What was changed

Nobody raised a bar, and no bound was moved. The gain is no longer assumed:

- `godot/tools/qa/qa_base.gd`: new `look_gain`, measured once at boot by
  `_measure_look_gain()` (one 200 px injection, the yaw change read when it
  arrives, the exact heading and camera lead put back). `_turn_to()` and
  `_pitch_to()` convert with the measured number, and their `_look()`
  fallbacks divide by the live `sensitivity` so a saved look speed cannot turn
  one correction into an over-shoot. It prints
  `LOOK_GAIN per_px=0.004512 sensitivity=1.20` on every run.
- `godot/tests/character_beats_smoke.gd`: the same measurement through its own
  `root.push_input` path, and the two exact corrections divide by `sensitivity`.
- `godot/tools/qa/qa_197_settings.gd`: the slider it presses with the d-pad is
  put back to the value it found, so the entry can no longer leave the player's
  look speed changed. Still **21 checks, 0 failures**, and the file read back
  after the run still says `sensitivity=1.2` (`SETTINGS197 slider=... restored=1.20`).

`wind_lift` had a second, separate fault of its own. Its exit leg turned toward
the perch **before** the first forward frame. The cap stands 0.37 m above the
perch top, which is 0.45 s of sink, and that is the whole margin: the turn spent
it, she re-entered the column and came down on the Falls floor
(`releases=2`, `end_y=0.55`). Forward is now pressed on the first frame out of
the column and the heading is steered once per airborne frame, which is what a
player does and keeps the exit one leave:

```
WIND_EXIT third released at=(11.0, 6.754023, 23.99055) vy=1.25 flat_speed=0.57 to_perch=3.00
WIND third exit released=true releases=1 end_y=6.65 perch_top=6.62 on_perch=true
```

## 5. After the fix, with the poisoned file still in place

Nothing was reset for this proof: the saved file still reads `sensitivity=1.2`.

| entry | run 1 | run 2 | run 3 |
| --- | --- | --- | --- |
| `wind_lift` | 25 / **0 fail** | 25 / **0 fail** | 25 / **0 fail** |
| `third_person` | 45 / **0 fail** | 45 / **0 fail** | 45 / **0 fail** |
| `character_beats` | **0 fail** (232 moves) | **0 fail** (232 moves) | **0 fail** (232 moves) |

Every run measured the same gain (`LOOK_GAIN per_px=0.004512 sensitivity=1.20`)
and `wind_lift` landed on the perch in all three.

## 6. Left alone

- **No game code.** No movement constant, no wind value, no ledge, no beat, no
  save key, no speech line, no menu, no key screen.
- **`godot/world/qa_first_five.gd`** still divides by `0.0027` in its own
  two look helpers. It has no `run_suite.sh` entry and is not in the red set, so
  it was not touched; it carries the same fault and will over-shoot on this
  machine if someone runs it.
- **`godot/tools/qa/qa_182_mats.gd`** keeps `RADS_PER_PX := 0.0027` as the
  number it *measures* the look path against. Also not in the suite.
- **The settings file itself** is left as it was found (`sensitivity=1.2`) and
  reported, not silently rewritten.

## 7. Not proven

- Nobody has played the wind column or the Falls ledge with a person's hands
  since this change; the proof is the probe, not a play-through.
- The exact reason the live gain is 1.67x rather than the 1.20x the saved
  setting alone explains (window content scale at 1280x720) was not chased: the
  probes measure the gain, so they do not depend on the explanation.
