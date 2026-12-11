# Build 11.46 and the fill-in hunt

## 1. The first 300 frames

Probe `qa_180_fill` (new): vsync off, max_fps 0, the child holds forward and the
camera turns 22 units every 30 frames; every frame over 22.2 ms is printed with
its camera position and the caption on screen.

**Idle, three runs:**

| Run | fps mean | ms mean | worst | frame | over 22.2 ms |
| --- | --- | --- | --- | --- | --- |
| 1 | 74.7 | 13.39 | **446.6** | 30 | 0.7% |
| 2 | 70.1 | 14.26 | **449.0** | 30 | 1.0% |
| 3 | 69.5 | 14.40 | **470.0** | 30 | 1.0% |

Every run's worst frame is frame 30 — the frame the **first mouse-look turn**
lands on — and every one is followed by a second frame at 32 of 86-95 ms. The
same three runs before this piece's fix had 540.9 / 543.9 / 545.7 ms at frame 30.
Everything else over budget is 22-34 ms and lands in a different place each run
(frames 100-120, 104, 117, 136), so it is one-off.

**Loaded (8 of 12 cores busy), three runs:** worst 32.7 / 35.0 / 39.7 ms, with
7.7% / 4.7% / 8.3% of frames over 22.2 ms, at frames 74, 88, 89, 90 — never at
frame 30 and never at the same frame twice.

**What the frame-30 hitch is.** Two runs name it:

- with `STARLIGHT_QA_DROP_LOOK=1` (no camera turn at all) the worst frame is
  **27.1 ms** and there is no spike;
- with one zero-length mouse move sent first, the spike stays at **524.1 ms**, so
  it is not the first input event; it is the first *turned view* drawing geometry
  the opening shot never had.

Warming the turned view in the sweep (two frames at ±35° yaw, at the child's own
eye height and field of view) did **not** remove it: 446.6 / 449.0 / 470.0 ms
after the warm, against 540.9 / 543.9 / 545.7 before. It cut about 90 ms and no
more. My best explanation, which I did not get to prove, is that the explorer's
camera snaps back to the default view each frame, so the warm frames did not
actually draw the turned view. **The hitch is still there, still repeatable, and
still on the first turn.**

## 2. The three cold-start events

Probe `qa_180_firsts` (new) times the first change of view, the first pad bounce
and the first lantern zap from a cold start. Not run: the wrap arrived while the
first-turn hitch was still being isolated. This is the piece's largest gap.

## 3. Build 11.46

| Item | Value |
| --- | --- |
| Folder | `godot/build/windows-11.46-story/` (8 flat files) |
| `StarlightHollow.exe` | 208,375,856 bytes |
| EXE sha256 | `989538c9f4b7212c94a86e53e80c88e5e472c90adda49d84e74f32efe2d293da` |
| `sha256sum -c SHA256SUMS` | **7 of 7 OK** |
| Headless boot | exit **0**, `checks=35 failures=0`, engine reads `godot-alpha.11.46` |
| Windowed boot | exit **0**, `checks=36 failures=0`, four stills |
| Ally zip | `godot/build/StarlightHollow-ally-11.46.zip`, 132286783 bytes |
| Zip sha256 | `bd5cce9240bbde62fbbb1d85e1d709d1acda126f85cb208617887fca498efd95` |
| Zip entries | 8, all flat |
| `sha256sum -c` inside the unzipped copy | **7 of 7 OK** |

Stills in `docs/qa/180-build/`: first control, the Meadow after walking, the dark
lantern, the lantern with its pool settled, the lit Meadow, and the Grove with its
lantern still dark.

## 4. The font, licence and credits check

- `godot/assets/fonts/` holds exactly three families: `Fredoka.ttf` (159,184 B),
  `Nunito.ttf` (276,932 B), `DejaVuSans.ttf` (5,252 B).
- `OFL-Fredoka.txt` header: "Copyright 2016 The Fredoka Project Authors". The font
  it accompanies is Fredoka. Match.
- `OFL-Nunito.txt` header: "Copyright 2014 The Nunito Project Authors". Match.
- `LICENSE-DejaVu.txt` header: "Fonts are (c) Bitstream ... DejaVu changes are in
  public domain". Match.
- `ASSET_CREDITS.md` lists Fredoka (OFL 1.1), Nunito (OFL 1.1), DejaVu (Bitstream
  Vera), Kokoro-82M (Apache 2.0), Godot 4.7.2 (MIT) and Quaternius (CC0).
- **One error found and fixed:** the credits said "The font files are distributed
  under the SIL Open Font License", which is wrong for DejaVu. It now says Fredoka
  and Nunito ship under the OFL and DejaVu under the Bitstream Vera licence, and
  records that this check was made.
- `BUILD.txt` in the folder reads `godot-alpha.11.46`, and the headless boot reads
  the same version back from the pack, so the stamp, the file and the binary agree.

## 5. What 11.46 has that 11.45 does not

- Control arrives about 0.9 s sooner on a quiet machine and about 1.3 s sooner on
  a busy one, because the opening hands over control before the first draw.
- The first camera turn is warmed behind the cover; it cut the first-turn frame
  from 541-546 ms to 447-470 ms, and it is still too long.
- The `wishing-lights` theme now synthesizes when that zone is reached instead of
  at boot, which pays about 0.6 s on that travel.

## Still not proven

- The 447-470 ms first-turn hitch is still there and still repeatable. It was not
  fixed.
- The first view change, first pad bounce and first lantern zap were not timed.
- The suite was not re-run for this tree; the last green run is `build/qa/179-suite1`
  on `041225e`, and this piece changed `meadow.gd` after it.
- Loaded control sits at 9.0-10.1 s across runs; one of three loaded runs went over
  10 s.
- No Ally hardware run, and nobody played the build.
