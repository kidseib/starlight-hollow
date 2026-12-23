# Piece 552 — the Grove prompt bugs (D28, D8): diagnosis, fix, guards, hand re-walk

Branch `godot-development`. Start HEAD `33adf62` (pulled, clean). `godot/VERSION` stays
`godot-alpha.11.75`. No export, no build stamp, no new system, no change to any wording a
child reads, no change to Wick's bench, the wheel, the sound or the art. Press tolerance and
prompt hold from 545 untouched.

Commits for this piece:

| commit | what |
|---|---|
| `580adfc` | the two new guards (first cut, pill-only; kept in history) |
| `2057ca6` | the fix in `godot/world/meadow.gd` + the guards strengthened to check the HUD caption |
| (this record) | `docs/qa/552-grove-prompts.md`, 18 stills `docs/qa/552/stills/`, `HANDOFF.md`, `MISSION_STATE.md` |

## 1. What the two bugs really were

The brief's premise was checked first, on `33adf62` (the same code as the Deskop 11.92
folder), by headless diag, by a windowed third-person diag and by hand. It did not hold as
stated, and one real defect of the same class was found underneath D8.

### D28 — the prompt pill at letter U is NOT missing; the "Meadow puzzle hint" is Honey's idle quip

- **Prompt pill.** In Letterleaf Grove, at (24, 19) with the letter S carried, the pill
  `✦  Place the letter S in the Sun Arch first` shows in third person at 1.5, 2.5 and 4.0 m
  in both whisk states. The 551 record says "empty prompt band"; 551's own still
  `docs/qa/551/stills/16-near-u.png` shows the pill on screen. The record line is wrong, the
  still is right.
- **`R`.** `R` (Listen) beside U emits the Grove line
  `["", "Place the letter S in the Sun Arch first."]`; it never emits the bramble word-puzzle
  hint. What 551 heard at U after standing there is Honey's 24 s idle quip
  (`island_runtime.gd` ~811): `nearest_lesson()` from U is `grove-bramble` at 9.09 m, whose
  hint is "Mmm... oss... moss. Say it with me, then zap the stone with that word."
- **One line:** D28's missing pill does not reproduce; the "Meadow hint" was Honey's 24 s idle
  quip about the Sleepy Bramble word puzzle 9.09 m away, not `R`.

### D8 — the real defect: the Grove Listen caption never reached the HUD

`R` at the Grove letterlings emits a caption-only line with an **empty clip id** (the Listen
lines have no baked voice clip: `grove_story.gd:304,306,312`). `meadow._on_island_narrated`
drops every empty-clip line while the opening arc is active (`if parsed != null and
_opening_arc() and (parsed.clip.begins_with("honey-") or parsed.clip.is_empty()): return`).
That drop is the 382 rule made for Honey's quips, which are off the channel in the opening
arc. The Grove is always in the opening arc, so the Grove Listen line was emitted to
`island.narrated` — which is exactly what `qa_526_clarity` reads — and then thrown away
before `_record` could caption it. No caption, no card, in **either** view: it is not a
third-person display bug, it is the caption path. Proven by hand before the fix: the `R`
press at U pulsed the U cue (so `listen` ran) and left the caption band empty; the guards
below were red on `33adf62` with `caption='' card=false time=0.00` and
`lines='["", "Place the letter S in the Sun Arch first."]'`.

- **One line:** D8's silent Listen line was `meadow._on_island_narrated` dropping the Grove
  caption-only (empty-clip) Listen line in the opening arc; the prompt pill itself shows in
  third person.

## 2. The fix

`godot/world/meadow.gd`, `_on_island_narrated` only (7 lines changed, no other game code):

```gdscript
var grove_listen := parsed != null and parsed.clip.is_empty() and is_instance_valid(island) and island.id == "grove"
if parsed != null and _opening_arc() and (parsed.clip.begins_with("honey-") or (parsed.clip.is_empty() and not grove_listen)):
    return
```

The Grove Listen lines caption in the opening arc like any other line; Honey's `honey-` clips
and every other zone keep the 382 empty-clip drop. No wording, prompt text, timing, click box
or the 545 rules was touched. `qa_382_speech_order` re-run after the change: 20 checks,
0 failures.

## 3. Guards (headless)

Run from `godot/`:
`../.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path . --audio-driver Dummy --script res://tools/qa/<guard>.gd -- <out>`

"Red on `33adf62`" was taken by stashing only `world/meadow.gd` (the fix) with the final
guard text in place; "green" on the fixed tree.

| guard | what it checks | red on `33adf62` | green on fix |
|---|---|---|---|
| `qa_552_d28_grove_carry_s.gd` | Grove, S carried, U asleep, third person: pill at 1.5/2.5/4.0 m in both whisk states (old wording gone); `R` emits the Grove line and it is on the HUD caption and card (2 presses); no bramble hint; nearest lesson `grove-bramble` at 9.09 m | **26 checks / 4 failures** (exit 1) — the 4 are the HUD caption and card after `R` (2 × 2) | **26 checks / 0 failures**, 15 s, exit 0 |
| `qa_552_d8_third_person_prompt.gd` | third person, S carried: pill at 4.0 m from U in both whisk states (the D8 wording); `R` at 4.0 m shows the caption on the HUD and card; arch pill at 4.0 m in both states; whisk-out arch wording says to stow first | **11 checks / 2 failures** (exit 1) — the HUD caption and card after `R` | **11 checks / 0 failures**, 8 s, exit 0 |

Both files carry `.uid` files (tracked, like the other QA scripts).

## 4. Probes on the fixed tree

Windowed, one scenario per run, `godot/tools/qa/windows/qa.ps1 -Out build/qa/552/final/<name> -Scenario tools/qa/<name>.gd`,
logs `godot/build/qa/552/final/<name>/<name>.log` (ignored build folder):

| probe | checks / failures | notes |
|---|---|---|
| `qa_545_press_tolerance` | 32 check(s) / 0 failure(s), 23 s | |
| `qa_529_prompts` | 55 check(s) / 1 failure(s), 34 s | D16 away check, see below |
| `qa_540_prompt_order` | 24 check(s) / 0 failure(s), 23 s | |
| `qa_526_clarity` | 81 check(s) / 0 failure(s), 68 s | D8_PROMPT / D8_LISTEN correct |

`qa_529_prompts`' failure (when present) is the D16 "away from both posts" check: the probe
reads `hud.prompt_text` 2 frames after stepping away, inside the deliberate 545 0.30 s prompt
hold (`hud.set_prompt(value, hold)`). Probe timing item, not a game defect, not changed here.

## 5. Hand re-walk on the fixed repo tree

- Tree: the repo working tree at `2057ca6` (the fix), launched from source with
  `.toolchain/Godot_v4.7.2-stable_win64_console.exe --path godot --windowed --rendering-driver d3d12 --resolution 1200x690 --position 0,0`
  (debug profile `dev`, real mouse and keyboard via `mouselook.ps1` wrapped by a QA helper,
  default third-person view, dev console only `report`). Not the Desktop 11.92 folder.
- Fixture: the 523 Grove opening save (zone grove, opening arc, no quest). On load the Grove
  starts at the entrance (0, 32) with card `Find 3 letters and open the Sun Arch / Letters 0/3`
  (the `rescue-grove-letter-s` flag in the old save did not carry the quest over), so the walk
  did the whole Grove from the entrance by hand. 18 stills in `docs/qa/552/stills/`.

Each step, and whether the game told the child what to do:

| step | card / pill on screen | told? |
|---|---|---|
| arrive in the Grove | `Find 3 letters and open the Sun Arch / Letters 0/3` | yes (card) |
| letter S in the vines | pill `Click  zap the letter S free` (Leafwhisk out; `Q` toggles it); one click at the S orb frees it; card `Carry the letter S to the Sun Arch / Letters 1/3` | yes |
| walk to the Sun Arch (0, 18) | pill `Click  place the letter S in the Sun Arch`; one click places it; card back to `Find 3 letters and open the Sun Arch / Letters 1/3` + praise | yes |
| walk to letter U (24, 19), now with S in the arch | pill `↓  Step on the wooden lever: free the letter U`; stepping on the wooden treadle frees U with no further key; card `Carry the letter U to the Sun Arch / Letters 2/3` | yes |
| back to the Sun Arch with U | pill `Click  place the letter U in the Sun Arch`; the first clicks at the arch did not land while standing right under the arch / past it (the reticle was on the crossbar or off the arch); a click with the reticle low in the arch opening placed U; card `Find 3 letters and open the Sun Arch / Letters 2/3` | yes |
| letter N at the spring | pill `↑  Hop onto the spring cap: free the letter N`; one jump on the spring cap frees N; card `Carry the letter N to the Sun Arch / Letters 3/3` | yes |
| back to the Sun Arch with N | pill `Click  place the letter N in the Sun Arch`; the first click missed (facing away); with the reticle low on the arch the click placed N; word SUN in the arch; card `Find the Star Seed beyond the Sun Arch / Letters 3/3` | yes |
| glade beyond the arch, Star Seed at (0, 7.4) | pill `Click` + star (`Click  plant...`-style prompt from the star seed) ; one click took the Seed; narration `story-grove-complete` "The grove is singing again! One Starberry is yours."; `grove=complete` in `report` | yes |
| walk back out through the Grove → Meadow arch (0, 46) | travels to the Meadow at (-25.8, -13.7) | n/a |
| Meadow, walk to the Star Tree (0, 9.6) with the Star Seed | narration on arrival `meadow-arch` "Choose a glowing arch…"; under the Star Tree the pill `Click  plant the Star Seed` shows from 0.5 to 3.6 m | prompt yes, but see below |

**Stopped at the Star Tree (Meadow).** The pill `Click  plant the Star Seed` was on screen,
but the plant did not land by hand in eight real presses across positions 0.5–3.6 m from the
Star Seed at `(0, 9.6)` (south, west, east and on the spot; pitches −5° to −27°; clicks sent
as ordinary left-button presses at the cursor and as clicks at the reticle). The gold Star
Seed sits 0.7 m above the ground in front of the Star Tree trunk, behind the row of five
round learning sign boards; from the south the sign row fills the camera ray, from the sides
the trunk boulder does. Falls stays locked until the Star Seed is planted
(`_plant_star` sets `progress.stars["grove"]`, and `island_unlocked("falls")` needs it), so
**Wick's bench and the wheel were not reached by hand** — not tried, so no claim either way
about a first press there. See §6 for the defect note.

## 6. New defect and other observations

- **D29 (hand-observed, MEDIUM for a child on this route — not captured in a probe):** at the
  Star Tree in the Meadow the pill `Click  plant the Star Seed` shows, but a left click with
  the reticle on the Star Seed did not plant it in 8 real presses from 0.5–3.6 m; the row of
  five round learning signs in front of the Star Seed and the trunk beside it block the
  third-person centre ray. Not reproduced headless; the automation's click path is proven at
  the Sun Arch, so the geometry is the likely cause. No fix attempted in 552 (out of the
  piece's scope; the brief forbids touching other things).
- `qa_529_prompts` D16 away check: reads the prompt 2 frames after stepping away, inside the
  0.30 s 545 prompt hold — probe timing, not a game defect; probe not changed.
- 551's record line "empty prompt band at U" contradicts its own still
  `docs/qa/551/stills/16-near-u.png`; the still is correct.
- 551's D28 wording ("`R` gives a Meadow puzzle hint") is Honey's 24 s idle quip, see §1.

## 7. Suite on the final tree

Full suite on the clean record commit `cc8b3dd` (`godot/tools/qa/windows/qa.ps1 -Out build/qa/552-suite`, summary `godot/build/qa/552-suite/suite-summary.txt`): **SUITE PASSED, entries=98, pass-lines=4624, fail-lines=0, exit=0, tree=clean, commit=cc8b3dd8983014d22c5b2e9b22cabefeeadcd2d5**, suite run stamped `2026-12-23 10:47:40 UTC`. All 98 entries ok (one `guard_fixture` designed loud crash, exit 1, 2 failures, as in every run); no FAIL entry line. These numbers were read back in piece 553; they match what 552 reported (SUITE PASSED, exit 0, 98/98 entries ok) — 552 had only left the numbers unwritten.

## 8. Not done / not proven

- No export, no build stamp, `godot/VERSION` still `godot-alpha.11.75`.
- No hand press at Wick's bench or the wheel in Falls (Falls not reached by hand, D29).
- D29 has no probe; headless reproduction not done.
