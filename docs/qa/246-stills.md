# 246 — the two weak release stills: two names and one retake

Piece 246, 13 December 2026. Branch `godot-development`, start
`HEAD = origin = ddfbe95525d2acea204e7a1e64dd5875911c4e4a`, `git status --short`
empty. Build 11.55 is sealed from that tree (`godot/build/windows-11.55-final/`,
`StarlightHollow-ally-11.55.zip` **142,306,561 B**); **the pack and the zip were
read, never written, and nothing was exported again.**

**No game code changed.** The only file touched outside `docs/` is
`godot/world/qa_170_build.gd` — the build-proof probe that writes the nine
release stills and says what to call them. It is QA tooling, packed with the game
but not part of it: no collider, save key, look, bar or measurement moved, and the
suite was not run for this piece.

## 1. Where the two frames could come from, said plainly

`170-09` **could not be retaken from the sealed EXE.** A packed build cannot run a
tool script (proved in 236), and the nine camera stops are compiled into the
exported probe, so a new stand needs a rebuilt pack. The brief forbids that. So
the retaken frame is an **engine capture of the same tree** — the same deviation
240 declared for the sail and the finds and 245 recorded for six frames (§6
there). It is the same code commit, not the same process, and the next pack is
the one that will carry it.

The two renames needed no capture at all: 01 and 02 are the pack's own pixels,
copied byte for byte under their new names.

## 2. The two names

| Old name | New name | What the frame shows |
| --- | --- | --- |
| `170-01-north-pad.png` | **`170-01-meadow-pads-sign.png`** | the child on open grass between two pale-green leaf pads, under the floating **"Sunbeam Meadow"** sign, the numbered white stone in front of her |
| `170-02-pad-ride.png` | **`170-02-meadow-sun-wheel-air.png`** | the child **in the air**, legs apart, over the leaf pad, with the golden sun-wheel plinth behind her |

The style is the one the folder already uses (`170-03-falls-wide`,
`170-04-words-dusk`, `170-07-market-path`, `170-08-market-close`): the number, the
place, then the thing. The old names said "north pad" and "pad ride" — 236's audit
already judged them misleading, because nothing in either frame is a north pad and
01 is the Meadow, not the Falls.

Both files in `docs/qa/246/` are the **pack's own bytes**, renamed and nothing
else:

| File | Bytes | sha256 |
| --- | --- | --- |
| `170-01-meadow-pads-sign.png` | 961,963 | `97bb4d8424689429135858b08acf9c8ee734b9c16e8d9cc1edb244bf54acf846` |
| `170-02-meadow-sun-wheel-air.png` | 1,153,975 | `aa3f63d1cbe591ea8d128cde8d05395110eb0d904668de9b0ef23d4c8435be08` |

Those are the same hashes as `stills/170-01-north-pad.png` and
`stills/170-02-pad-ride.png` inside the sealed pack (`sha256sum`, both pairs).
The probe now writes the new names, so the 11.56 pack will carry them.

## 3. The retake of `170-09`

**What the old frame was.** The child was stood 4.1 m from the **lantern post**
(the globe at `(-19, -1, 5)`) and faced it, so the gate — which stands 3.7 m away
in another direction — sat at the frame's right edge, and the chase camera's
sphere cast lifted it against the parapet. Her back filled the middle, a pale
stone parapet took the right third, and the gate's board and lintel were a corner
of the picture. 239, 240 and 245 all named it weak and none retook it.

**What the frame is now.** She stands on the walked line **3.2 m short of the
gate** and faces it, and the camera is **6.6 m from the gate**, **2.4 m over her
feet**, aimed at the gate's own lantern height. The gate's two posts, its crossbar,
the ochre banner, the lit lantern hung under the bar and the ring-topped beacon
behind it all fall inside the middle third of the frame, with the gate's head
above hers.

**Why a free camera.** The chase camera is 1.8 m up and 4 m back, but its sphere
cast rises when ground or deck stands in those 4 m. Behind her on this bridge it
rose to **2.9 m** and looked down about **25°**, which puts anything level with it
on the top edge — that is a capture fault, not the place. The frame is therefore a
free `Camera3D` at **fov 70** (`far` 310), the same lens as every frame in the set
and the same lens 170-03's free camera uses. The height is 2.4 m, not the chase
camera's 1.8 m: at 1.8 m she vanished against the bright stone way, and 2.4 m is
inside the set's own range (170-03 stands 7.5 m up for its wide frame).

**What it prints, from the build itself** (`docs/qa/246/stills-170.log`):

```
BUILD170_LANTERN at=(-19.0, -2.0, 5.0) globe=(-19.0, -1.0, 5.0) gate=(-18.0, -1.0, 2.0) stand=(-16.0, -1.0, 4.0) cam=(-14.0, 1.0, 7.0)
BUILD170_STILL name=170-09-bridge-lantern-lit size=1920x1050 bytes=894360
BUILD170_EXPORT ok=true checks=38 failures=0
```

The gate point is `MeadowWorld.arch_point()`, the one owner the world and the
probes share, so the stand cannot drift from the gate.

**The run.** The same windowed 170 probe the pack's own stills come from:
`--path godot --audio-driver Dummy --resolution 1920x1050 --qa-no-focus-pause
--qa-build-170 --qa-out=<temp> --data-root=<temp>`. **rc 0, `checks=38
failures=0`, 147 log lines, zero `ERROR` lines, nine stills at 1920×1050.** The
HUD is hidden by the probe, so no caption band covers the gate.

**Stands tried and rejected**, all photographed and looked at before this one was
picked: 8.5 m and 9.5 m back (the gate small, the bounce pads filling the lower
left), 6.2 m at 1.6 m up (the camera inside a paving slab), 7.0 m with the child
1.5 m to the side (she stood behind a bush), and 6.6 m at 1.8 m up (she
disappeared into the bright stone way). The four that were tried in one window
went through a temporary trial probe, which is **deleted**: no trial script or
trial still is in the tree.

## 4. What each frame shows, looked at one by one

| File | What I saw |
| --- | --- |
| `170-01-meadow-pads-sign.png` | The child stands on grass between the two pale-green leaf pads; the floating sign reads **"Sunbeam Meadow"** at the top left; a pale wall on the left, a timber frame on the right, market booths and a floating island behind; a white stone painted **5** in front of her. The name now matches: Meadow, pads, sign. |
| `170-02-meadow-sun-wheel-air.png` | She is **in the air**, legs apart, above the green leaf pad she left; the stone plinth with the **golden sun-wheel** disc stands behind her to the right of centre, a market stall with a gold sun disc further back, the pond at the right, a honeybee at the top left. The name now matches: Meadow, sun-wheel, air. |
| `170-09-bridge-lantern-lit.png` | **It reads as a gate now.** From the deck's end: two pale posts, each with a pale ball lamp, joined by a pale crossbar; the ochre banner hangs under the bar; the lit lantern hangs below the banner at the gate's throat; behind it the cream ring-topped post stands up through the gate's opening; pond at the left, bank and hedges round it. The child stands with her back to the camera, **under the gate**, her head below the banner — she covers the walk between the posts, not the posts, the crossbar, the banner or the lantern. |

One honest limit on 09: the child is close to the camera and fills the lower
middle, so the **path under the gate** is behind her head. What makes it a gate is
clear; the doorway beyond her shoulders is not.

## 5. References changed

Every prose note in `docs/` now gives the new names. **26 references in 12
notes**, plus the two new rows in the 245 note's paragraph about this piece:

| Note | References |
| --- | --- |
| `docs/qa/170-build.md` | 2 |
| `docs/qa/190-build.md` | 2 |
| `docs/qa/194-build.md` | 1 |
| `docs/qa/201-build.md` | 2 |
| `docs/qa/205-build.md` | 1 |
| `docs/qa/217-build-11-52.md` | 3 |
| `docs/qa/218-audit-11-52.md` | 3 |
| `docs/qa/233-build-11-53.md` | 1 |
| `docs/qa/235-build-11-53.md` | 3 |
| `docs/qa/236-audit-11-53.md` | 4 |
| `docs/qa/240-build-11-54.md` | 2 |
| `docs/qa/245-build-11.55.md` | 2 (table rows) |

The 245 note also gains one paragraph under its nine-frame table saying that this
piece renamed the two frames and retook 09, and that **the sealed 11.55 pack still
carries the old names and the old 09 frame** — it was not touched, so a reader is
not told those files exist inside it.

**No image link is broken**: `grep -rn "](.*170-0" docs/` finds none, in this
piece or before it. Notes name files in tables, they do not embed them.

**Old names that stay, on purpose: 44 lines in 19 captured run logs** — the
`BUILD170_STILL` and still-list lines of the 236, 239, 240, 242, 243, 244 and 245
runs (`docs/qa/236/`, `239/`, `240/`, `242/`, `243/boot/`, `244/`, `245/boot/`).
A log is the record of the run that printed it; editing one to match a later
rename would make it evidence of nothing. They are named here instead. One more
place keeps the old names outside `docs/`: `godot/build/windows-11.48-turn/
BUILD-NOTES.md`, inside a sealed pack, which was not touched.

## 6. What is not proved

- **09 is not a shot of a shipped EXE.** It is the same tree and the same probe,
  not the sealed pack (§1). Until 11.56 is cut, the pack's own `stills/` folder
  still holds the weak frame.
- **Nobody has looked at these frames on another machine.** One adapter (AMD
  Radeon Graphics), one window, 1920×1050.
- **The child's body is a real limit on 09**, not a bug: at 3.2 m from the gate on
  a third-person stand she fills the lower middle. A still with no child in it
  would show the doorway; the brief asks for her in the frame.
- **The trial probe and its stills are gone**, so the eight rejected stands cannot
  be re-examined; only what this note says about them stands.
- **No suite was run.** The probe is not game code, and the suite runs the same
  probe under a different entry; this piece changed no behaviour it covers.
