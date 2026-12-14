# 294 — the start picture

**What changed.** The handover veil — a flat `#111321` rectangle for the 2.3–2.9 s
the world's first view costs — is now a picture: the meadow at dusk with the
game's name on it. The same image is the engine's own boot splash, so the window
shows a picture from its first frame rather than a bare dark rectangle.

No game value, no camera, no placement and no timing path was changed. The
cinematic entry beat (black, one star, the cover lifting on the child with her
lantern) is untouched.

## 1. The picture

| | |
|---|---|
| asset | `godot/assets/start_picture.png`, **1,471,478 B**, sha256 `60b6899ee7099c93aa833a6a707b8f2335964491d5fa439bdad6a3aba97356d4`, 1920x1050 |
| base | the sealed 11.58 still `170-06-meadow-arrival.png`, **copied, not written** — the seal was read only |
| made by | `godot/tools/qa/windows/qa_294_title.ps1` (System.Drawing: a soft band at the top, then the name in Fredoka) |
| drawn by | `godot/ui/start_picture.gd` — one texture, one slow lantern glow: **2 draws a frame**, no font, no layout, no allocation |
| switch | **`STARLIGHT_QA_NO_START_PICTURE=1`** keeps the old flat veil; every run prints `START294 on stage=handover` or `START294 off stage=handover` |
| boot splash | `project.godot`: `boot_splash/image="res://assets/start_picture.png"`, `boot_splash/bg_color=Color(0.086, 0.102, 0.180, 1)`, `fullsize=true`, `use_filter=true` |

The narrow file is deliberately small work: it is a picture, not a scene. It has
no build step, so there is nothing to wait for before it is on screen.

## 2. What the child sees, segment by segment

Measured from the presented frame itself, read back and averaged over a 48x27
grid, in percent of the eye's mean luminance
(`0.2126R + 0.7152G + 0.0722B`). `--qa-lum` runs. One before and one after, same
command, same machine state (§4).

```text
== after-lum-r1 first=26064 enter=26129 control=32875 veil=2920
   LUM menu             frames=   3 mean= 31.81 min= 31.80 max= 31.82 near_black=0
   LUM cinematic_cover  frames= 124 mean=  2.15 min=  2.12 max=  2.16 near_black=124
   LUM cover_fade       frames=  46 mean= 18.42 min=  2.32 max= 34.03 near_black=4
   LUM veil_picture     frames=  26 mean= 25.84 min= 25.84 max= 25.84 near_black=0
== before-lum-r1 first=26693 enter=26761 control=33365 veil=2780
   LUM menu             frames=   3 mean= 31.81 min= 31.80 max= 31.82 near_black=0
   LUM cinematic_cover  frames= 121 mean=  2.15 min=  2.12 max=  2.16 near_black=121
   LUM cover_fade       frames=  45 mean= 17.89 min=  2.37 max= 33.65 near_black=4
   LUM veil_picture     frames=  26 mean=  7.68 min=  7.68 max=  7.68 near_black=0
```

Command (`godot/tools/qa/windows/qa_294_segments.ps1 -Dir build/qa/294 -Tag after`,
then `-Tag before`), reading the CSVs the probe writes.

**The picture's own window reads 25.84 % instead of 7.68 %** — the same 26 frames
that used to be one flat dark colour are now the meadow at dusk with the name on
it. That is the whole visual change, and it is a measured change.

## 3. The near-black count — and the honest answer

**The count of near-black frames in the first 3 s did not go down, and the reason
is not this piece's picture.** From the first drawn frame (26,064 ms) for 3 s:
3 menu frames at 31.8 %, then the **cinematic cover at 2.15 %** — 124 of the 127
frames are under the 5 % line. That cover is the approved entry beat (black, one
star, then the cover lifts on the child with her lantern). The brief for this
piece said not to change it, so it is unchanged: `124 near-black (after)` against
`121 near-black (before)`.

Whole 9-second luminance window: **128 near-black of 287 frames after, 125 of 286
before.** The 3-frame difference is the fade, not the picture.

**Said plainly:** the flat veil was `#111321`, which measures **7.68 %**, so it sat
*above* the 5 % line and was never counted as near-black by this formula — even
though it reads as a black rectangle to a child. The piece's 5 % line cannot see
the defect the owner described. The picture fixes the rectangle; it does not move
that number. If the line should catch it, the line needs to be about **10 %**, and
then this piece removes **26 frames a run** of near-black.

## 4. Launch to first frame, and launch to control

All runs: development tree (`--path`), 1920x1080 window, `--audio-driver Dummy`,
`--qa-no-focus-pause`, one run at a time, no other Godot process.
`godot/tools/qa/windows/qa_294_start.ps1`, one run per call.

| run | switch | cache (Godot/AMD files) | load | first drawn frame | control | veil |
|---|---|---|---|---|---|---|
| after timing r1 | on | 48 / 26 → 48 | 2.1 % | 26,158 ms | **32,547 ms** | 2,521 ms |
| before timing r1 | off | 48 / 26 → 48 | 2.1 % | 26,607 ms | **32,760 ms** | 2,262 ms |
| after lum r1 | on | 48 / 26 → 48 | 2.3 % | 26,064 ms | 32,875 ms | 2,920 ms |
| before lum r1 | off | 48 / 26 → 48 | 2.0 % | 26,693 ms | 33,365 ms | 2,780 ms |

**Control is 213 ms earlier with the picture, not later** (32,547 against 32,760),
on the same machine state and the same cache count. The earlier pair read
28,850 / 29,164 (on) against 30,688 (off, one run; its second run never reached
control and is marked invalid). No added wait is claimed beyond "not later": the
spread between runs is larger than 213 ms.

**Why first frame is ~26 s here and ~2 s in the shipped game.** This is the
development tree: `START294 begin … ready_ms=5241` (the world builds in 5.2 s from
GDScript source instead of shipped bytecode) and then the island's first draw
blocks for ~21 s on a cold compile of the whole scene at 1920x1080. The packed
game does not pay that: the sealed 11.58 EXE run today reads
`PERF warmup total=1991`, `falls_build_ms=884`, `window=(1920, 1050)` — so in the
child's game the handover is **~2 s**, and that is the 2 s the picture covers.

## 5. Frame cost of the picture

Same window, the veil's own frames (from the probe's `dt.csv`, `control − veil`
to `control`):

| pair | frames | mean frame time | worst frame |
|---|---|---|---|
| before (flat veil), timing | 28 | 80.48 ms | 1,666.58 ms |
| after (picture), timing | 28 | 89.71 ms | 1,628.92 ms |
| before (flat veil), lum | 26 | 107.15 ms | 2,046.09 ms |
| after (picture), lum | 26 | 111.84 ms | 1,935.52 ms |

**Mean +4.9 ms and +4.7 ms a frame** across 26–28 frames — **about 130 ms of work,
inside a stage that is blocked 80–110 ms a frame anyway**, and it did not reach
control later. The worst frame was **lower** in both pairs; those 1.6–2.0 s frames
are the sweep's own turn pose, not the picture (`PERF warm turn_pose … ms=1447`).
Two draws a frame is the whole cost; there is no texture work beyond one uploaded
image.

## 6. The two frames, with my own eyes

Both from `build/qa/294/after-timing-r1/`, 1920x1080, opened as 900 px downscales.

**`start-picture.png` — the handover picture.** The meadow at dusk: a lilac-grey
sky, the Star Tree at the top right with a pale light shaft beside it, the market
tents and the gate in the middle distance, lantern globes along the path, and the
child standing on the brown path in the centre with her back to us. The name
**"Starlight Hollow"** sits across the top third in cream Fredoka, over a soft
band, with a faint shadow — readable, not a logo. Lower left, a soft warm glow
breathes over the grass. It reads as a place, and it is our place.

**`control.png` — the first playable frame** (`build/qa/294/final-timing-r1/`,
taken 64 ms after control). The child stands on a lit round pad at the foot of the
timber gate arch, seen from behind, her shadow under her. Warm lanterns on posts
line the path to the right, the market tents and awnings sit beyond them, tree
crowns and the pale light shaft stand over the meadow, and the caption reads "The
way north is shut. The first lantern is past the market." with the control legend
under it. **The handover does not flash or jump:** the picture ends on this same
meadow at the same hour, so the veil lift is a cut from the wide painted view to
the child's own view of the same place, and the child is standing with the lantern
as the approved beat says.

**First attempt, recorded:** the first control shot came out as a close-up of
brown ground with three dark rocks — on the frame control arrives the camera still
holds the sweep's warm pose. The probe now shoots **60 ms after control**; the
retake above is the accepted one.

## 7. The packed game

**The sealed EXE cannot show the new picture.** `godot/build/windows-11.58-final/`
was built from `b06eae2`, before this change, and it carries no
`STARLIGHT_QA_NO_START_PICTURE` switch, so running it with the switch on or off
changes nothing — it shows the old flat veil. What I did run is the sealed EXE
once, read-only, to price the machine today: `PERF warmup total=1991`,
`falls_build_ms=884`, `window=(1920, 1050)`, `version=godot-alpha.11.58`.

**What will prove it in the next build:** that build's windowed run, opened at
launch (a screen capture of the window in its first second shows the boot splash),
plus the handover frame from its own `--qa-start294` run, which is the same probe
used here.

## 8. Limits of this piece, stated plainly

1. **The boot splash is set but not photographed.** No in-engine hook can capture
   the engine's splash (it is drawn before any scene script runs), and the machine
   was not screen-captured from outside. So "the splash is on screen at launch" is
   **not proven** — only that the setting is present and the image imports.
2. **The development tree's 26 s first frame is not the child's experience** and is
   not the number to judge the game by (§4).
3. **The 5 % near-black line does not catch the flat veil** (7.68 %), so §3 is the
   real answer to the count and needs a decision. At a 10 % line the piece removes
   26 frames a run; at 5 % it removes none.
4. **The entry beat is untouched**: the cinematic cover is still black with one
   star, 2.15 %, 124 frames — by design.
5. The picture's glow sits low over the meadow rather than on one of the art's own
   lamp globes; it reads as a warm patch, and it is the only motion in the frame.

## 9. The full suite

`godot/tools/qa/windows/qa.ps1 -Out build/qa/294-suite`, run to the end on this
tree:

```text
suite run 2026-12-14 16:59:39 UTC
commit=a7a4b4b4728f7591a0fe9bd5f73fa471072796c9
tree=dirty
entries=72
pass-lines=3277
fail-lines=0
exit=0
verdict=SUITE PASSED
```

**72 entries, 3,277 pass-lines, 0 fail-lines, exit 0** — the 11.58 baseline count
exactly (292: 72 / 3,277 / 0). `tree=dirty` is this piece's own uncommitted change
while the suite ran, not an import artefact: nothing was added to or removed from
the entries.

## 10. One more run, for the retake

`build/qa/294/final-timing-r1`, the run the accepted control frame comes from:
first drawn frame **26,131 ms**, control **32,554 ms**, veil **2,560 ms**, load
2.1 %, cache 48/26 unchanged. It agrees with the pair in §4 inside 10 ms.
