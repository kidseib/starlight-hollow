# Build 11.49 — the checks

## The folder

`godot/build/windows-11.49-turn/`, cut from commit `63d24b4` with the version bump
already in the tree, so the binary reports `godot-alpha.11.49` (the headless run's
own line says `version=godot-alpha.11.49`).

```
StarlightHollow.exe  SHA256SUMS  BUILD.txt  ASSET_CREDITS.md
LICENSE-DejaVu.txt  OFL-Fredoka.txt  OFL-Nunito.txt
logs/headless.log  logs/window.log
stills/170-01-meadow-pads-sign.png … stills/170-09-bridge-lantern-lit.png   (nine)
```

| Thing | Value |
|---|---|
| `StarlightHollow.exe` | **208,417,768 B**, sha256 `6f449baacf2041e9f25a85086e893aeeaa2c8e5610733c5cc98a73087a1daed5` |
| `SHA256SUMS` | 1,451 B, covers **16 files**, `sha256sum -c` gives **16 of 16 OK** |
| `StarlightHollow-ally-11.49.zip` | **142,412,722 B**, sha256 `409aa77fe1c91affb8817205ac2b9e8faa42d60525720569a838a17e4939a58f` |
| Unzipped copy, `sha256sum -c SHA256SUMS` | **16 of 16 OK**; the temporary copy was deleted |

## The two boots of the shipped EXE

| Run | Command tail | Result |
|---|---|---|
| Headless | `--headless --qa-build-170` | exit **0**, `ok=true checks=37 failures=0`, `falls_build_ms=775` (the headless figure; the window run logs 866) |
| Windowed 1920x1050 | `--audio-driver Dummy --qa-no-focus-pause --qa-build-170 --resolution 1920x1050` | exit **0**, `ok=true checks=38 failures=0`, nine stills, each **1920x1050** |

The windowed run has one more check than the headless run because the still
capture is skipped in headless and the lantern check runs in both.

## The stills in `docs/qa/194-build/`

| File | What is in it |
|---|---|
| `194-01-north-pad.png` | the north shelf pad from beside it, child in front |
| `194-02-pad-ride.png` | the child in the air over the south pad, mid-ride |
| `194-03-falls-wide.png` | the Falls from a fixed wide camera: dress, both pads, shelf, column, perch |
| `194-04-words-dusk.png` | the Words glade down the worn way at dusk |
| `194-05-words-night.png` | the same stand at night, warm lantern pools under the cool fill |
| `194-06-meadow-arrival.png` | the Meadow at the arrival stand, facing the centre |
| `194-07-market-12m.png` | the market square from the path: red, ochre and blue awnings with their counters, the tree at the left edge |
| `194-08-market-5m.png` | the square at 5 m: counters, goods, the flag line, warm lanterns |
| `194-09-far-bank-lantern-lit.png` | the far bank from the bridge: the paper lantern lit on its post over the pond |

## The suite

`godot/build/qa/194-suite`: **SUITE PASSED**, **66 entries**, exit **0**. No suite
entry was added or changed in this piece.

## Left as found

- `docs/iterations/193-market-finish.md` says the market pool light is at
  `(7.4, 5.2)`; the code and the shipped build say `(6.9, 0.0, 4.4)`. The note is
  wrong, the light is not.
