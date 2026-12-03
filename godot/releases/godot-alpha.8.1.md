# Starlight Hollow — Godot Alpha 8.1 Developer Preview

Alpha 8.1 is a **Windows-only developer preview** for testing the portable save
folder, the hidden developer console, the hub lifecycle fixes, the opening-first
meadow and the first authored Alpha 8 character and landmark models.

This is not the finished game. It is an internal checkpoint on the way to the
complete Alpha 8 campaign.

## What is new to test

- **Portable Windows data.** Saves, settings, logs, screenshots and cache live
  beside `StarlightHollow.exe` in `data/`. Two extracted folders are independent;
  moving the whole folder keeps progress. A read-only folder produces a visible
  warning instead of a silent shared save.
- **Hidden developer console.** Launch with `--dev` or create
  `data/developer.enabled`, then press **F10** or the backtick key. It has its
  own `dev` save. See `DEVELOPER-CONSOLE.md` for the full command reference.
- **Explicit legacy import.** Alpha 7 saves are not auto-imported. The developer
  command `legacyimport` copies a compatible old save into the normal profile
  only when the target slot is empty. See `PORTABLE-SAVES.md`.
- **Opening-first hub.** The shape station, market, workshop, garden, Sun Clock
  and grove trail stay hidden until the three meadow sunbeams are gathered.
  Meadow lessons still teach before the hub opens.
- **Hub lifecycle.** Hidden hub objects now disable their collision layers,
  `Area3D` monitoring, processing and audio players together. Returning to the
  meadow restores the saved collision layers, including `ZapTarget` layer 2.
- **Authored models.** Mossy Puff and the Star Tree have new project-authored
  GLB shapes. The Star Tree keeps its glow, rune ring, canopy lights, save
  sockets and the existing ending path.
- **Collision fix.** Scaled trees and rocks now create correctly sized colliders,
  so the meadow jump and ordinary walking routes work again.

## Install

1. Download `Starlight-Hollow-godot-alpha.8.1-Windows-x64.zip`.
2. Extract it to a writable folder. Do not run it from inside the ZIP.
3. Run `StarlightHollow.exe`.
4. Read `START-HERE.txt` inside the ZIP.

The executable is unsigned; Windows SmartScreen may warn. The game makes no
network calls during play.

## Verification performed before publishing

- The full headless Godot smoke suite runs from the release commit, including
  slice, movement, collision, voice library, narration, opening, progression,
  adventure, quest, quest campaign, hub lifecycle, narration lifecycle,
  developer console, portable storage and parent gate.
- The Windows x64 release export is a native PE32+ executable with an embedded
  resource pack. The release job checks the `GDPC` footer and runs the adventure
  smoke test against the exported pack.
- The release ZIP contains the executable and the three plain-text/Markdown
  guides. A separate screenshots ZIP contains three 1152×648 captures from the
  current build.
- `SHA256SUMS.txt` covers every downloadable asset. The workflow re-downloads
  the release and verifies every checksum, the tag target and the archive
  contents before declaring success.

## Screenshots

Three current screenshots are attached:

- `title.png` — the opening meadow and the title card.
- `lesson.png` — a meadow lesson in the opening flow.
- `solved.png` — a completed lesson state.

They are software-rendered cloud captures, not proof of Windows frame rate or
final composition.

## Known limitations

- No physical Windows run, gamepad test, touch test, child test or listening
  test has been performed for this preview.
- The meadow title composition still lets the card cover part of the Star Tree
  at some window sizes.
- Some ground areas still read flat; the turquoise stripe/ripple cause is not
  fully isolated.
- Blender 4.3.2 segfaults headless in this environment. The new GLBs are
  committed assets; live mesh iteration needs a working Blender 4.5+ toolchain.
- Android and Linux are not part of this release. Their presets and code remain
  in the repository and the Android CI job is available on manual dispatch.
- This is a prerelease. It is not the final art, animation, audio or campaign
  pass.

## Please report

For each defect, include the zone, approximate coordinates, what you expected,
what happened, the console `report` file if available, and a screenshot. The
developer console is the intended way to capture exact collider, trigger and
audio evidence.
