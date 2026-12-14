# 293 — the Apache-2.0 text, and the `170-09` stand

**Both jobs closed. No version bump, no build, no export, and the 11.58 seal and
zip were not opened for writing.** Branch `godot-development`, start HEAD
`dc4c1c3`.

## Job 1 — the Apache-2.0 text ships

The Kokoro clips are Apache-2.0 and no Apache-2.0 text shipped with the game.
Fixed with one file, one notice block and one export line.

| what | value |
|---|---|
| file | `godot/licenses/Apache-2.0.txt` |
| fetched from | <https://www.apache.org/licenses/LICENSE-2.0.txt> (the Apache Software Foundation's canonical file), 14 December 2026 |
| size | **11,358 bytes** |
| sha256 | `cfc7749b96f63bd31c3c42b5c471bf756814053e847c10f3eb003417bc523d30` |
| copied to the export as | `licenses/Apache-2.0.txt`, through `include_filter` in **both** presets (`Windows Desktop`, `Android`) |

The text is the download byte for byte. Nothing was retyped.

**The notice** is a new block in `godot/ASSET_CREDITS.md`, under Voice synthesis
("Kokoro-82M clips — notice"). It says what the clips are (853 Ogg Vorbis mono
48 kHz files in `godot/assets/adventure_voice/`), where they came from
(Kokoro-82M by Hexgrad, through the ONNX build
`onnx-community/Kokoro-82M-v1.0-ONNX`, revision
`1939ad2a8e416c0acfeecc08a694d14ef25f2231`, q8 on CPU by `kokoro-js` 1.2.1 from
`scripts/bake-godot-voice.mjs`), the licence name, the path to the full text, and
the changes we made to the audio.

**Quoted as written** from the two model cards: "**Kokoro** is an open-weight TTS
model with 82 million parameters." with licence metadata `license: apache-2.0`,
and the ONNX card's `base_model:` — `- hexgrad/Kokoro-82M`.

**The true edits to the audio,** from the bake script and no further: the model
returns 24 kHz audio; the script resamples it to 48 kHz mono and encodes it to
Ogg Vorbis (`libvorbis -q:a 4`). It does not trim, splice or re-order a clip, and
no word is added or removed. I looked for a trim or a loudness pass in
`scripts/`, `tools/voice/` and `.github/workflows/`; there is none to report.
`docs/VOICE.md` §Assets still asks for trim and a −16 LUFS target, and that is a
target from the 11.22 job, not a step in the current bake.

**The shipped set** is now listed in `godot/ASSET_CREDITS.md` ("Licence texts
shipped with the game"): `OFL-Fredoka.txt`, `OFL-Nunito.txt`,
`LICENSE-DejaVu.txt` and `licenses/Apache-2.0.txt`, all four named in both
presets' `include_filter`. `docs/licence-audit.md` carries the same fix in one
paragraph. **11.58 was not re-cut**, so the sealed EXE still has no Apache text in
it; the next cut will.

## Job 2 — the `170-09` stand, measured before it was committed to

Bridge frame: centre `(-13.00, -1.36, 7.50)`, walk axis `(0.625, 0.781)`, deck
half length **4.10 m**, deck half width **1.68 m**, deck top **-1.36**. The gate
(`arch_point()`) is **7.50 m** from the centre on the walk axis, at
`(-17.69, -1.36, 1.64)`.

| | old stand (11.58) | new stand (293) |
|---|---|---|
| world | **(-15.69, -1.305, 4.14)** | **(-15.484, -1.330, 5.516)** |
| along the walk axis from the deck centre | 4.30 m → **0.20 m past the deck end** | **3.10 m → 1.00 m inside the planks** |
| across from the centre line | 0.00 m | **−0.70 m** (toward the pond) |
| on the deck (`DECK_HALF` / `DECK_HALF_WIDTH`) | **no** | **yes**, 0.98 m of planks left beside her |
| surface under her feet | stone way top −1.330 | deck top −1.350 |
| terrain under that spot | −2.07 | −2.333 (the deck floats over it) |

The move is **1.20 m along the walk onto the planks** plus **0.70 m across toward
the pond**: 1.39 m in all. Nothing else moved — not the lantern, the gate, the
hedge, the walkway, the deck or any play collider. The 1.20 m is the brief's
distance and it is what puts her on the planks; the 0.70 m across is what gets
the walkway post and the hedge off her body, and it stays inside the 1.68 m half
width.

**How the spot was checked.** The probe `tools/qa/qa_293_stand.gd` measured six
stands in one run: her surface from a downward ray (her own body excluded, so a
spot can be re-measured where the last candidate stood), `along_of` and
`across_of` against the deck numbers, her five body points against the lens
(in the frustum, and clear of every collider on the sightline), her own box test
against every mesh that has no collider, and the lit lantern's and the gate's
screen positions. It also shot every candidate, and her own chase camera from
the same spot.

| stand | along | across | lens | what the frame shows |
|---|---|---|---|---|
| a-old | 4.30 | 0.00 | 3.60 up, fov 76 | her head and shoulder over the pale way; the walkway post crosses her body; her feet are out of the bottom |
| b-deck | 3.10 | 0.00 | 3.60 up, fov 76 | bigger, but the post still crosses her and the hedge takes her right side |
| c-deck-left | 3.10 | −0.70 | 3.60 up, fov 76 | **whole, head to feet**, clear of the post |
| d-deck-right | 3.10 | +0.70 | 3.60 up, fov 76 | **head only**; the hedge and a lily pad take the rest |
| e-deck-left-low | 3.10 | −0.70 | 2.90 up, fov 72 | **whole, the largest of the six** — chosen |
| f-deck-right-low | 3.10 | +0.70 | 2.90 up, fov 72 | **head only** |

The two right-hand stands are the one more try the brief asks for; the hedge
stands there, so the frame is not fixed from that side. The left-hand side is
what works, and the deck has room for it.

### The retaken still

`godot/build/qa/293/still/170-09-bridge-lantern-lit.png`, **573,178 bytes**,
**1280x720**. Shot by `tools/qa/qa_293_still.gd` (4 checks, 0 failures, 34 s),
not by the sealed EXE. Stand **(-15.484, -1.330, 5.516)**; camera
**(-12.813, 1.570, 7.734)**, fov 72, **4.52 m** from her feet, aimed 1.10 m up the
gate. The lens is 3.40 m behind her and 2.90 m over her feet.

**What I see in it, having opened it:** she stands on the planks at the left of
the deck centre line, **whole from head to feet** — dark hair, teal cape with the
gold star, legs and boots on the wood. The lit paper lantern is whole on its pale
post at the **left third** (its globe at 0.31 of the width). The gate reads: two
pale posts, the brown crossbar, the hoop over the walkway, the lanterns either
side. **Both rails** show, with their posts; the pond is at the left, the dark
hedge at the right, a purple flower at the bottom right. Her body is against the
bright stone way, so her legs are the least contrasty part of her, but they read.

The camera change is small and it is the camera's: 3.40 m behind her as in 290,
2.90 m over her feet instead of 3.60, fov 72 instead of 76, aimed 1.10 m up the
gate instead of 0.60. From the planks the lens no longer has to look over the
way's lip.

### What play sees from that spot

Her own chase camera, same run, same stand: **(-12.815, 2.118, 8.491)**, 5.28 m
from her feet, **1.45 m over the deck**, looking along her heading of 0.517 rad.
The frame `293-09-play-from-the-stand.png` shows her back at the centre with the
gate and the lit lantern ahead of her, both rails and the planks in view. She is
whole there too. **The still stand is a play stand, not a photo perch**: a child
who walks to that spot on the planks gets a clean view of her, the gate and the
lantern. This is a stand 1.00 m inside the deck end; it is not the only place she
can stand, and nothing about play changed to make it work.

## Smoke check

`tests/slice_smoke.gd`, headless, the same engine the suite uses:

```
./.toolchain/Godot_v4.7.2-stable_win64_console.exe --headless --path godot \
  --audio-driver Dummy --script res://tests/slice_smoke.gd
```

**20 `PASS` lines, 0 `FAIL` lines, 0 `ERROR` lines, `Slice smoke: 0 failure(s)`,
exit 0.** Log `godot/build/qa/293/smoke/slice_headless.log`. The only line that
is not a pass is the engine's own `WARNING: 2 ObjectDB instances were leaked at
exit`, which the suite's logs carry as well.

**The same script through the windowed runner does not pass, and it is not this
change:** `qa.ps1 -Scenario tests/slice_smoke.gd` gave **23 checks, 11
failures, exit 1** (`godot/build/qa/293/smoke/slice_smoke.log`). Ten of the eleven
are gameplay input checks that the headless run passes — "Enter starts and plays
the recorded tutorial", "Keyboard walks over imported terrain", "Imported
terrain has functioning floor collision", "Approach plays the shape lesson",
the two miss checks, "Touch can move and zap concurrently", "Solved state is
reflected in the HUD", "Touch drag turns the camera", "Escape resumes" and
"Fall recovery preserves progress". `slice_smoke` is a headless test in the
suite's list, and running it in a window changes what it can do. **The headless
run is the smoke this piece reports; the windowed one is a harness limit, not a
game result.**

The still run also prints the known `surface_get_format` `SCRIPT ERROR` lines
from `_warm_hidden_views`; no 11.58 log carries them and they are not from this
change.

## The files this piece touched

- `godot/licenses/Apache-2.0.txt` (new)
- `godot/ASSET_CREDITS.md` (notice block + the shipped-set list)
- `godot/export_presets.cfg` (`include_filter` in both presets)
- `godot/world/qa_170_build.gd` (09's stand and lens, for the next cut)
- `godot/tools/qa/qa_293_stand.gd`, `godot/tools/qa/qa_293_still.gd` (probes)
- `docs/licence-audit.md` (the fix, one paragraph)
- this note, `MISSION_STATE.md`

Not touched: `godot/VERSION`, `godot/project.godot`, the game code, the world
layout, `godot/build/windows-11.58-final/`, `godot/build/StarlightHollow-ally-11.58.zip`.

## Seal hygiene — the one thing this piece disturbed, and put back

Every QA runner starts with `--import`, and that import walked into the 11.58
seal: the sealed folder read **29 files with 9 `stills/*.png.import` sidecars**
after my runs, not the sealed 20. The nine sidecars are moved to
`godot/build/qa/293-import-sidecars-1158/stills/`, and the seal is back to
**20 files, 0 `.import` sidecars, `sha256sum -c SHA256SUMS` 19 of 19 OK**. The
zip is unchanged: **142,297,572 bytes**, sha256
`a64efb9e6a6623c623e7a7b1140a83f8f88d6c397e8640f47f3b411940ad2c1c`, the same
value 291 and 292 recorded. No sealed file was written, and no sidecar is named
by the manifest.


## Not proved

- **The sealed 11.58 EXE still has no Apache-2.0 text in it.** The fix is in the
  tree and in both presets, and only the next cut ships it.
- **The licence text inside a built pack was not read.** `include_filter` naming
  a file is not the same as the file being in the pack; that is checked at the
  next cut.
- **The retaken `170-09` is not in the 11.58 seal.** The sealed EXE cannot be
  re-exported, so the retake was shot from source at 1280x720, not at the sealed
  1920x1050.
- **`qa_170_build.gd`'s new 09 numbers were compiled and parsed but not run**:
  running it would re-shoot all nine stills, and the brief asked for one. The
  probe and the retake use the same numbers.
- **The mesh-box sightline test is a box test, not a pixel test.** It names the
  hedge and the lily pads, and it agreed with what the six frames show, but the
  frames are the evidence.
- **Nothing was played by a person.** No spoken line, no pad, no touch.
