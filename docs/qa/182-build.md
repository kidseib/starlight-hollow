# Build 11.47 and the close-out of the turn fix

Build 11.47 carries the 182 fix unchanged, and the proof that it works.

## The folder

`godot/build/windows-11.47-turn/`, eight flat files, no subfolders — the same set
as `windows-11.46-story/`:

```
ASSET_CREDITS.md  BUILD.txt  LICENSE-DejaVu.txt  OFL-Fredoka.txt
OFL-Nunito.txt  SHA256SUMS  STAMP.md  StarlightHollow.exe
```

| Thing | Size | SHA-256 |
| --- | --- | --- |
| `StarlightHollow.exe` | 208,377,088 B | `8be560623b5e433f9e182729b54ade353e39a96cd600170ba2b7140d2b57c59b` |
| `StarlightHollow-ally-11.47.zip` | 132,287,946 B | `f9bd4a155990a6ee73c183bb2541fc9abb181ff15550abf7f62340442174411b` |
| `windows-11.46-story/StarlightHollow.exe` (untouched) | 208,375,856 B | `989538c9f4b7212c94a86e53e80c88e5e472c90adda49d84e74f32efe2d293da` |

- `sha256sum -c SHA256SUMS` in the folder: **7 of 7 OK**.
- The ally zip holds the same **8 flat entries**, no folder.
- `sha256sum -c SHA256SUMS` inside the unzipped copy: **7 of 7 OK**.
- The EXE is **1,232 bytes larger** than 11.46.
- `BUILD.txt` reads `godot-alpha.11.47`; the binary reads the same version back.

The EXE comes from commit `e9558b8`, tree clean at the export.

## Version copies

| Copy | Value |
| --- | --- |
| `godot/VERSION` | `godot-alpha.11.47` |
| `godot/project.godot` → `application/config/version` | `godot-alpha.11.47` |
| `BUILD.txt` and `STAMP.md` in the folder | `godot-alpha.11.47` |

## Boot

Both runs are the **exported EXE**, with a throwaway data root, so no player save
is touched.

| Boot | Command tail | Result |
| --- | --- | --- |
| Headless | `--headless --qa-build-170` | **exit 0**, `ok=true checks=35 failures=0`, `version=godot-alpha.11.47` |
| Window | `--qa-build-170 --resolution 1920x1080 --audio-driver Dummy --qa-no-focus-pause` | **exit 0**, `ok=true checks=36 failures=0`, four stills, adapter `AMD Radeon Graphics`, window 1920x1050 |

The 36th window check is the dress bed, which a headless run cannot read.

## Stills

`docs/qa/182-build/`, 1920x1080, from this tree, HUD left on because the child
sees it. `qa_183_stills` ends **9 checks, 0 failures**.

| File | Bytes | What it shows |
| --- | --- | --- |
| `183-01-before-control.png` | 7,282 | the cover: mean luminance 0.0005, 35 of 57,600 sampled pixels above 0.25 (the HUD legend bar), no sprite over it |
| `183-02-first-frame.png` | 656,593 | the first controllable frame: the child on the glowing spawn pad, the market arch, lantern posts with their soft halos, nothing floating in front of the camera |
| `183-03-after-walk.png` | 613,776 | 6.7 m later under the arch: the same scene, halos round and attached, no stray card |

The first controllable frame with the sprite warm and with it switched off
(`STARLIGHT_QA_NO_SPRITE_WARM=1`) differs in **0.73% of 921,600 pixels**, mean
difference **0.00098**, worst single channel **0.83** — grass sway and particles,
not a billboard.

## What 11.47 has that 11.46 does not

- **The half-second freeze on the first camera turn is gone.** The first turned
  frame was 446.6 / 449.0 / 470.0 ms in three runs of 11.46; it is 18.8 / 18.2 /
  18.2 ms worst over 300 frames in three runs of this build's tree, with no frame
  over the 45 fps budget.
- **The cover draws the twenty billboard sprites once** (976 ms of the cover on a
  quiet machine), so the turn no longer pays for them. On a busy machine the
  stage is skipped, because the freeze did not appear there.
- **The three cold-start events are timed**, three runs each: first view change
  12.4–13.9 ms worst, first pad bounce 14.0–21.3 ms, first lantern zap
  10.3–10.6 ms, no frame over budget in any run.
- Nothing else changed: no movement, jump, glide, pad, camera, save or content
  value was touched in 182 or 183.

## Still not proven

- **Nobody has played this build.** No hands, no child, no pad, no touch screen.
- **One window run**, on this desktop's AMD adapter. Not the ROG Ally.
- **The loaded three runs are 182's numbers** on the same code; the loaded path
  skips the new stage, so they were not re-measured here.
- **No frame timing on this EXE.** The 300-frame numbers are the editor-side
  probe on this tree, not the shipped binary.
- Control sits at 7.7–7.9 s idle against an 8.0 s bar: about 0.1–0.3 s of margin.
