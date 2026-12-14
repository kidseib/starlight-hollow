# 311 — the first open: measured, prototyped, **not shipped**

**Nothing changed in the game.** The tree is at `9ac04ff` with no edit under
`godot/`. This piece measured where the first-open wait actually goes, built a
working cover, measured it against the old boot on the same build, and then pulled
it out — because the cover cost time to play and could not be made to show over
the game's own opening beat in the time available. §7 names the fix for the next
piece.

## 1. Where the 18 s actually goes (this is new)

Cold, measured on the dev tree with the engine's own clock, `BOOT311` stamps at
the top, middle and end of `meadow._ready` (the stamps are not in the tree now;
they were added for this measurement and removed with it):

```text
BOOT311 begin ms=9708      # meadow._ready is only called at 9.7 s
BOOT311 world ms=1954      # MeadowWorld built
BOOT311 island ms=5529     # island loaded
BOOT311 end  ms=5554
START294 ready_ms=15263    # scene ready
START294 frame=1 ms=16804  # first script frame
START294 first_frame_ms=20463
```

**9.7 of the 20.5 s pass before `meadow._ready` is even called** (engine start plus
loading the main scene and its preloaded resources, on the main thread), and
**5.5 s inside it**. Not one frame can be presented during either part, so:

- the engine's boot splash (a still PNG) is the only thing on screen, and
- **no node inside the world can move during the wait**, because the world is
  built in one blocking call.

That is why the wait has never been visible, and why a mark added to the existing
veil could not have fixed it: the veil is created *after* the build.

## 2. What I built (removed again)

- `world/boot_cover.tscn` + `ui/boot_cover.gd`: a cover Control as
  `run/main_scene`, drawing the same `assets/start_picture.png` the splash already
  uses, nine drifting honey specks (circles, no texture, no shader) and two short
  lines in the game's voice and font — then loading `meadow.tscn` on a worker
  thread and handing over, freeing itself after the world's first drawn frame.
- Switch `STARLIGHT_QA_NO_BOOT_COVER=1` put the old boot path back; `--qa-cover-hold=<ms>`
  held the cover open for a still.

## 3. What it measured — same build, same switch, same clock, warm dev tree

| reading | old boot path | with the cover |
|---|---|---|
| first picture on screen | **6,940 ms** (world's first frame) | **714 ms** (cover), drawing 65 frames during the load |
| cover / load done | — | 2,141 ms |
| `meadow._ready` starts | 2,416 ms | 2,886 ms |
| scene ready (`ready_ms`) | **5,435 ms** | **5,892 ms** |
| world's first drawn frame | **6,940 ms** | **7,257 ms** |
| launch to control | **11,706 ms** | **12,286 ms** |
| `SCRIPT ERROR` lines | 44 | 44 (unchanged, all `qa_draw_groups.gd:79`, a QA probe) |

**So the player gets a moving picture 6.2 s earlier — and pays 580 ms more to
reach control.** With no frame cap the cover cost 653 ms; capping it to 30 fps
brought that to 580 ms. It is a real cost, and the brief says the start must not
slow.

## 4. Why it was pulled out

1. **It slows the start by 0.58 s to control** (§3). The cover's frames compete
   with the loader threads, and forcing the whole dependency graph to load before
   the build serialises what used to interleave.
2. **The cover does not stay visible.** The held still, taken from the cover's own
   viewport at 7,771 ms, came out **black with one star** — the game's own opening
   cinematic draws above a plain root-viewport Control. To sit over it the cover
   needs its own high `CanvasLayer`, and the handover then has to be timed against
   the cinematic's own start, which is more than this box had left.
3. The still is therefore **not a picture of the cover**, and this piece has **no
   acceptable still**. It is recorded as evidence of the failure, not as a pass.

## 5. What is proven

- **The 9.7 s before `_ready` and 5.5 s inside it**, cold, on this machine (§1).
- A cover-first boot **does** animate during the load: 65–273 cover frames drawn
  before the world is added, first picture at **714–765 ms** instead of a still
  splash to ~6,900 ms.
- It costs **+0.42 to +0.65 s** to the world and **+0.58 to +0.65 s** to control.
- The game's opening cinematic draws **over** a root-viewport Control.

## 6. What is not proven

- Nothing about a **cold** run with the cover: the cover runs were warm dev-tree
  runs. Cold with the cover is unmeasured.
- Nothing on the **packed EXE**: no export was made (this piece does not cut one).
- **No still of the cover.** The one attempt is black (§4.2).
- **No check has been run on this piece**, because it changes nothing in the tree.

## 7. The next piece should do this

**Load before building, and let the load move while the cover is up, without
serialising the build:**

1. Keep the cover, but put it in a `CanvasLayer` above the game (fixes §4.2), and
   hand over when the cinematic's own first frame is drawn.
2. Recover the 0.58 s: do **not** pre-load the whole dependency graph. Load only
   what the world needs to *build* (its scene and scripts) threaded, and let the
   per-prop resources load as they do today — the current path interleaves them
   with the build, and that interleaving is the time the cover was costing.
3. Photograph it **cold**, from outside the engine, with the screen-capture tool
   already in `tools/qa/windows/qa_295_capture.ps1`.

**Alternative worth pricing first:** split `meadow._ready`'s 5.5 s at its natural
subsystem boundaries (world, island, market, garden, quests) with a frame between
them, and put the starlight drift on the existing veil. The picture would advance
about 1.5 times a second, which suits a slow drift better than a pulse — but it
changes the world's build order and every probe that assumes the world is ready
when `_ready` returns, so it is a piece on its own.

## 8. Files

- Measurements and logs: `$TEMP/311/` — `cold-boot.log` (cold stamps),
  `base.log` (old boot path), `on.log`, `off.log`, `hold.log`, `still/cover.png`
  (the black still).
- **No file under `godot/` was changed. Nothing was exported, sealed or bumped.**
