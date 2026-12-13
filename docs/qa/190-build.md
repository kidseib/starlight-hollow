# Build 11.48 and the cool fill in the shipped pack

Build 11.48 is the first build with the cool fill light, and with the Falls and
Words look passes that landed after 11.47.

## The folder

`godot/build/windows-11.48-turn/`. Unlike 11.47 this folder also carries its own
evidence, because the build-verification checklist asks for the notes, the logs
and the stills inside the stamped folder:

```
StarlightHollow.exe  BUILD.txt  STAMP.md  SHA256SUMS  BUILD-NOTES.md
ASSET_CREDITS.md  LICENSE-DejaVu.txt  OFL-Fredoka.txt  OFL-Nunito.txt
logs/headless.log  logs/window.log
stills/words-before.png  stills/words-after.png
stills/falls-before.png  stills/falls-after.png
```

| File | Size (B) | SHA-256 |
| --- | --- | --- |
| `StarlightHollow.exe` | **208,384,176** | `6004a55d16458aa0a7c8dda5c275f93b96818450a49f27146afa92cbd4f9e516` |
| `BUILD.txt` | 75 | `deb043798e5a95730ac90c43eb8ba26dfc92792d81b55819652c0939c0a6edb8` |
| `ASSET_CREDITS.md` | 14,604 | in the folder's `SHA256SUMS` |
| `LICENSE-DejaVu.txt` | 8,816 | in the folder's `SHA256SUMS` |
| `OFL-Fredoka.txt` | 4,388 | in the folder's `SHA256SUMS` |
| `OFL-Nunito.txt` | 4,385 | in the folder's `SHA256SUMS` |
| `STAMP.md`, `BUILD-NOTES.md`, `logs/*.log`, `stills/*.png` | — | in the folder's `SHA256SUMS` |
| `SHA256SUMS` | 1,173 | — (it holds the hashes of the other fourteen files) |

- `sha256sum -c SHA256SUMS` in the folder: **14 of 14 OK**, covering the EXE,
  the six credit and licence and stamp files, the notes, both run logs and the
  four stills.
- The EXE is **7,088 bytes larger** than 11.47 (208,377,088 B).
- `BUILD.txt` reads `godot-alpha.11.48`, and the binary reads the same back.
- `windows-11.47-turn/` was re-checked after the export: its own
  `sha256sum -c SHA256SUMS` is still **7 of 7 OK**, so 11.47 is untouched.

**Provenance, stated exactly.** The EXE was exported at commit `8d8c7ef` with one
**untracked** folder in the tree (`docs/qa/190-build/`, this piece's stills); no
tracked file was modified at the export. The first export in this piece was taken
before the version bump was committed and was thrown away; the folder was
recreated and the binary rebuilt from `8d8c7ef`, and only that rebuilt hash
`6004a55d…` is recorded anywhere. The green suite (64 entries, exit 0) was run on
`997d66b`, the commit before this piece: `8d8c7ef` changes only the two version
strings, `CHANGELOG.md` and the still blocks of `godot/world/qa_170_build.gd`, so
the shipped binary and the suite-proven tree differ in those three things and
nothing else.

## The Ally zip

| Thing | Value |
| --- | --- |
| `godot/build/StarlightHollow-ally-11.48.zip` | **137,164,467 B** |
| SHA-256 | `fa4a5e1ea95e8116897f6bea29ad75879d1d3a1d4cc207fbb861241a2c43da90` |
| Entries | the same folder: four top-level files, `logs/` and `stills/` (11.47: 132,287,946 B, flat) |
| `sha256sum -c SHA256SUMS` inside the unzipped copy | **14 of 14 OK** |

The zip is **4.9 MB larger** than 11.47 because it now carries the notes, both
logs and the four stills inside the folder.

## Boots, from the exported EXE

Both runs use a throwaway `--data-root`, so no player save is read or written.

| Boot | Command tail | Result |
| --- | --- | --- |
| Headless | `--headless --qa-build-170 --data-root=… --qa-out=…` | **exit 0**, `ok=true checks=36 failures=0`, `version=godot-alpha.11.48`, Falls built in **767 ms** |
| Window | `--qa-build-170 --resolution 1920x1080 --audio-driver Dummy --qa-no-focus-pause` | **exit 0**, `ok=true checks=37 failures=0`, adapter **AMD Radeon Graphics**, window **1920x1050**, **six stills**, Falls built in **959 ms** |

Both logs are in the folder as `logs/headless.log` and `logs/window.log`.

The window run has one more check than 11.47 (36 -> 37) because the harness now
also returns to the Meadow and proves it arrives there; the headless run is one
more too (35 -> 36) for the same reason.

## What this build has that 11.47 does not

In plain words, for a player:

- **The evening has two colours in its light.** The sun's side stays warm. The
  sides away from the sun now take a soft cool blue-green instead of muddy
  brown. The cream stone, the lantern glow and the pink sky keep their warmth.
  More of the picture reads as separate colours: the Words glade shows seven more
  in the same frame, the Falls eleven more, the Peaks nine.
- **The way into the Falls is paved.** A landing of worn flagstones lies either
  side of the worn way, and it is solid to walk on.
- **The stone shelf is re-stoned**, and its band of rocks sits outside the shelf's
  own footprint.
- **The Words glade has its blooms and hue stones back**, so the field is less
  one colour than it was.

Measured on the look probe before and after the light change (structure /
colours / mean):

| Zone | Before | After |
| --- | --- | --- |
| grove | 0.144 / 87 / 0.447 | 0.143 / 89 / 0.459 |
| falls | 0.141 / 110 / 0.456 | 0.143 / 121 / 0.471 |
| peaks | 0.142 / 90 / 0.371 | 0.139 / 99 / 0.386 |
| words | 0.137 / 81 / 0.305 | 0.126 / 88 / 0.331 |
| cove | 0.143 / 85 / 0.585 | 0.147 / 82 / 0.595 |

Frame cost of the fill, 300 frames per zone with it hidden and shown: means
differ by **-0.36 to +0.41 ms** and the sign changes between zones, so there is
no measurable cost. Grove is the only zone near the floor either way, at about
20 ms a frame.

## Stills from the shipped build

`docs/qa/190-build/`, 1920x1050, captured by the exported EXE through the game's
own viewport. The HUD is hidden in these frames by the harness, so the light is
seen without the caption band.

| File | Bytes | What it shows |
| --- | --- | --- |
| `170-01-meadow-pads-sign.png` | 958,271 | the leaf pad by the stone shelf, from the chase camera |
| `170-02-meadow-sun-wheel-air.png` | 1,153,104 | the child in the air over that pad, on the bounce |
| `170-03-falls-wide.png` | 1,310,951 | the Falls from above: cream flagstone walk in, the shelf, the wheel, teal water, grass cool on the shaded side |
| `170-04-words.png` | 1,171,640 | the Words glade at dusk: pink sky, warm worn way, warm lanterns, greens beside the way |
| `170-05-words-night.png` | 1,116,633 | the same glade at night: the shaded grass reads blue-green, the lantern pools stay honey-warm, the way stays brown — the fill, not a filter |
| `170-06-meadow-arrival.png` | 1,463,296 | the Meadow arrival stand: the child on the brown way, tall grass either side, the tree and the fairground props |

One line to look for: in `170-05-words-night.png`, the grass away from the lamps
is blue-green and everything the lamps touch is still gold.

Before and after, inside the folder: `stills/words-before.png` and
`stills/falls-before.png` are the editor-side look probe's frames of the same two
stands at the same hour before the fill (piece 189), and `stills/words-after.png`
and `stills/falls-after.png` are the shipped build's frames after it. They are not
the same camera, so compare the colour of the shaded ground, not the framing.

## Audit

An independent audit ran **after** the first stamp and before this commit. It
found four false or unproven claims, all corrected here: the two build times,
the words "tree clean at the export", and an unverifiable sentence comparing the
shipped hash with the thrown-away one. It also asked for the notes, logs and a
before-and-after pair inside the folder, which is why they are there now.

## Still not proven

- **Nobody has played this build.** No hands, no child, no pad, no touch screen.
- **One window run** on this desktop's AMD adapter, not the ROG Ally.
- **No frame timing on this EXE.** The 300-frame numbers are the editor-side
  probe on the same tree, not the shipped binary.
- **The Meadow arrival still** is where the harness put the child after travel
  (35, 1, 12), not the first frame of a fresh start, so the opening cover and
  the spawn pad are not in it.
- **Cove loses 3 colours** (85 to 82) with the fill, and Words gives up contrast
  (0.137 to 0.126), so it is still the weakest zone by structure. Both are
  recorded in `docs/iterations/189-warm-key-cool-fill.md`.
- The colour count moves by about +-3 between runs of the same tree, so the
  single-digit changes are close to the noise floor.

## How to open it

Unzip `StarlightHollow-ally-11.48.zip` anywhere and run `StarlightHollow.exe`;
the game writes its save into a `data/` folder beside the EXE. Walk north from
the spawn to the Meadow arch, then to any island, and look at the shaded side of
the ground.
