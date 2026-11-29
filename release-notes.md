# Starlight Hollow 0.1.5-beta.28

**A quieter screen, hand-drawn signs, and a lighter world.**

- The play screen keeps four things in view: where to go, your sparkles, your
  treasures and your tool. The rest waits in the pause screen.
- Treasures show as little buds that grow and glow as you find them, instead of
  a number to read.
- Every answer sign now sits on a painted stone slab, and market cards use the
  same hand-drawn pictures as the world.
- The hub draws far fewer little pieces, so the world stays smooth on a phone.

## Downloads

_Assets are attached to this release by the pipeline._

## How this build was made

- Channel: **prerelease** (test builds; a stable release is promoted deliberately)
- Built and published automatically by `.github/workflows/release.yml` on a green main.
- Checks run before publishing: the full `node --test` suite, the production web build,
  the bundle budget, a headless boot-and-play smoke test, the Windows package, and the Android APK build.

## Not checked by this pipeline

- No physical Windows machine: the portable EXE and installer are packaged and inspected, not run.
- No physical Android device: the APK is built and its manifest inspected, not launched.
- No child playtest. Speech was not heard (the runner has no audio device).
- Windows packages are unsigned, so SmartScreen warns. The Android APK is debug-signed and installs
  beside the published app as `com.starlighthollow.game.test`.

See `docs/PLAYTEST.md` for the device pass these builds still need.
