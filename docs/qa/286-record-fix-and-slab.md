# 286 — the 11.57 record corrected, the seal cleaned, the cream slab named

**No game code, no game value, no version string and no build was changed.**
`godot/VERSION` still reads `godot-alpha.11.57`, `HEAD` was `b78f62d` at the start,
and the packed EXE, the zip and the sealed `SHA256SUMS` are byte-identical at the
end (hashes in §4). The only files touched in the sealed folder are nine
`.png.import` sidecars, and they were **moved out**, not edited.

Three jobs: correct four numbers audit 285 found wrong, take the nine sidecars
out of the sealed folder, and say what the blank cream slab in six stills is.

## 1. The record

Each claim was measured on this tree before it was written down. The wrong text
is corrected in place and marked `286`, so a reader of the old note sees the
correction and not a silent edit.

| # | the record said | measured here | where it is fixed |
|---|---|---|---|
| 1 | windowed run **1920x1080** | **1920x1050**. `logs/window.log`: `window=(1920, 1050)` and `START_WINDOW skipped=runner sized it window=1920x1050 project=(1280, 720)`. The run asked for 1080; the runner sizes the window and the desktop work area clips it. The nine stills are 1050 tall. | 284 §2, §3 |
| 2 | `qa_third_person` **55 pass / 0 fail** | **53 checks / 0 failures**, run twice (285 measured 53 both times, 23 s). 283's own entry count of 55 was never true of this tree. | 284 §0, §5; `MISSION_STATE` 283 and 284 lines; `HANDOFF` 283 and 284 entries |
| 3 | aim ray gap **0.21794 rad** | **not one number.** The gap is the angle between the view and the ray, and the view stops where the injected look stops: 283 read **0.21794 rad** at `view_pitch=1.0939`; 285's two runs on this tree read **0.20096 rad** at `view_pitch=1.1457`. Same code, same ray. The 0.50 rad guard holds in both: `PASS: the aim ray stays within the chase offset of the view (0.2010 rad)`, 0 failures. | 284 §0 (rewritten), §5 |
| 4 | the sealed folder holds **19 files** (read as "ten entries") | **20 files** at seal: the zip's 19 (the 18 in `SHA256SUMS` plus `SHA256SUMS` itself) **plus `BUILD.txt`**, which the zip does not carry. It read **29** from 04:19 because of the nine sidecars. Ten is the count of *top-level directory entries* (8 files + `logs/` + `stills/`), not files. | 284 §2 (new row), `MISSION_STATE` 286 line, `HANDOFF` 286 entry |

Checked, not changed: `BUILD.txt` reads `godot-alpha.11.57`, `StarlightHollow.exe`,
`208533352 bytes`, `2026-12-14 12:12 UTC`. **No wrong number is in it**, so it was
not rewritten.

## 2. The seal

Nine `stills/*.png.import` files stood in `godot/build/windows-11.57-final/stills/`,
written 04:19:14–04:19:18 PST — after the 04:18:15 seal — because the editor
imports anything new inside `godot/`. They are in neither `SHA256SUMS` nor the
zip.

**Moved out**, not deleted, to `godot/build/qa/286-import-sidecars/` (36 KB, and
`godot/build/` is gitignored, so no new file enters the repository). The names
are the nine stills with `.import` appended:

```
170-01-meadow-pads-sign.png.import       170-06-meadow-arrival.png.import
170-02-meadow-sun-wheel-air.png.import   170-07-market-path.png.import
170-03-falls-wide.png.import             170-08-market-close.png.import
170-04-words-dusk.png.import             170-09-bridge-lantern-lit.png.import
170-05-words-night.png.import
```

After the move the sealed folder holds **20 files** (was 29):

```
ASSET_CREDITS.md  BUILD.txt  LICENSE  LICENSE-DejaVu.txt  OFL-Fredoka.txt
OFL-Nunito.txt  SHA256SUMS  StarlightHollow.exe
logs/headless.log  logs/suite-summary.txt  logs/window.log
stills/170-01…170-09 .png   (nine)
```

`sha256sum -c SHA256SUMS` in the folder: **18 of 18 OK**. The zip was not
re-packed and the EXE was not touched.

## 3. The cream slab

Six of the nine stills show it: a blank cream surface at a frame edge in 01, 02
and 03, and a cream column through the sky in 04, 05 and 06. **It is two real,
authored props. It is not a rig, not a staging object, not a light helper and not
a mesh that lost its material.**

### How it was measured, not guessed

`godot/tools/qa/qa_286_slab.gd` (temporary, deleted before the commit) boots the
real game, puts a camera where each still's camera stood (the log's own positions
in `logs/window.log`), and casts a ray through the pixels where the cream shows.
Each ray is built from the still's own 1920x1050 aspect and the camera's fov,
because a headless viewport is not the still's shape. The first surface is found
**by triangle** (`Geometry3D.ray_intersects_triangle` on every visible mesh), not
by bounding box — the world is merged into `sky-static*` batches whose boxes cover
the whole frame and could answer anything. `STARLIGHT_QA_NO_MERGE=1` turns the
286 batching off so an owned node keeps its own name. Raw output:
`docs/qa/286/probe.log`; the four regions enlarged: `crop01.png`, `crop03.png`,
`crop04.png`, `crop06.png` here.

### A. The Falls: the wind perch — stills 01, 02, 03

The first surface on every cream pixel:

```
S286 HIT tag=01 px=(200, 400) rank=0 d=6.89 node=…/IslandHour/@MeshInstance3D@5016 at=(13, 2, 22)
S286 HIT tag=01 px=(200, 400) rank=1 d=7.60 node=…/WindPerch/@MeshInstance3D@4904 at=(13, 2, 22)
S286 HIT tag=01 px=(120, 620) rank=0 d=8.11 node=…/WindPerch/@MeshInstance3D@4904 at=(14, 1, 22)
S286 HIT tag=01 px=(350, 200) rank=1 d=8.23 node=…/WindColumn/@MeshInstance3D@4909 at=(12, 3, 23)
S286 HIT tag=02 px=(1850, 400) rank=1 d=6.47 node=…/WindPerch/@MeshInstance3D@4904 at=(12, 3, 23)
S286 HIT tag=03 px=(1150, 450) rank=1 d=18.90 node=…/WindPerch/@MeshInstance3D@4904 at=(12, 6, 24)
S286 BOX tag=fall node=…/WindPerch/@MeshInstance3D@4904 at=(14, 3, 24) size=(4, 6, 4)
S286 BOX tag=fall node=…/WindPerch/@MeshInstance3D@4906 at=(14, 7, 24) size=(3, 0, 3)   (cap)
S286 BOX tag=fall node=…/WindPerch/@MeshInstance3D@4905 at=(14, 7, 24) size=(4, 0, 4)   (lip)
```

- **Node:** `<island>/WindPerch`, mesh at `@MeshInstance3D@4904`; dress under
  `<island>/PerchDress` (`PerchCorbels`, `PerchLandingDisc`, `PerchBeacon`).
- **Position:** **(14, 0, 24)** in the Falls; the column's box is centred
  **(14, 3, 24)**, its cap at **(14, 7, 24)**.
- **Size:** **4 x 6 x 4 m** (a 12-sided stone column about 2 m across, 6.4 m to
  the lip), plus a 4 m lip and 16 corbels.
- **Code:** `island_runtime.gd` — `wind = WindColumnScript…build(Vector3(11, 0, 24)…)`
  and `_add_wind_perch(perch_at)` at **(14, 0, 24)**; the corbels, disc and beacon
  pole are `_add_perch_dress()` (`HEIGHT := 6.4`, `PERCH_DRESS corbels=16 disc=1
  beacon=1` in the log). Its colour is the zone palette's `edge` **#E4CF98**, a
  cream stone; that is why it reads as a blank slab with no texture at 7 m.
- **In 01 it fills the left of the frame** because the still camera is the game's
  own chase camera standing **7.6 m** from it (the pad approach at the Falls): a
  6.4 m cream column at 7 m is a wall of cream. In 03 the whole tower is in view
  with its lamp on top and the wind column's rings around it.

**Two translucent things stand between the camera and the tower**, and neither is
the slab:

- the `IslandHour` fog card, a **13 x 3.8 m** `QuadMesh` under the hour stand
  (`island_hour._build_fog_cards`), a soft radial gradient at **alpha 0.06** — the
  first surface on some rays, only because it is 0.7 m in front of the tower. Its
  soft edge and 3.4:1 shape do not match the slab's hard, tall edge;
- the `WindColumn` at **(11, 0.24, 24)**, a 7.6 m air cylinder at **alpha 0.13**.

What shows as a solid cream wall is the perch behind both.

### B. The Words and the Meadow: the Starlight Lantern — stills 04, 05, 06

```
S286 HIT tag=04 px=(700, 60) d=82.83 node=StarlightLantern/StarlightLanternSky/@MeshInstance3D@1978 at=(-38, 15, -36)
S286 HIT tag=04 px=(740, 90) d=83.28 node=StarlightLantern/StarlightLanternSky/@MeshInstance3D@1978 at=(-36, 13, -38)
S286 HIT tag=06 px=(1400, 20) d=91.52 node=StarlightLantern/StarlightLanternSky/@MeshInstance3D@1978 at=(-36, 19, -37)
S286 LANTERN tag=04 part=beacon      at=(-38, 21, -38) size=(5, 42, 5)
S286 LANTERN tag=04 part=beam        at=(-38, 16, -38) size=(3, 36, 3)
S286 LANTERN tag=04 part=upper_beam  at=(-38, 45, -38) size=(2, 15, 2)
S286 LANTERN tag=04 part=body        at=(-38, 34, -38) size=(9, 12, 9)
```

- **Node:** `<game>/StarlightLantern/StarlightLanternSky` — the `beacon` cone
  (`@MeshInstance3D@1978`) and the `beam` column (`…1979`).
- **Position:** the sky node stands at `SKY = (-38.0, 34.0, -38.0)`; the beacon
  spans **y 0 to 42** there, the beam **y -2 to 34**.
- **Size:** beacon **5 x 42 x 5 m** (cone, radii 1.0 and 2.7, 42 m tall);
  beam **3 x 36 x 3 m**; `upper_beam` 2 x 15 x 2 m.
- **Code:** `starlight_lantern.gd`, `_build_sky()`. Its colour is **#ffd58e** —
  "the waiting light", the deliverable the child can see from the first frame.
- It is seen at **82.8 m** (Words) and **91.5 m** (Meadow) from the still
  cameras, both of which are the game's own chase cameras on the route stands, so
  a child sees the same pale column. In 04/05 it is the column over the glade
  arch; in 06 it is the blade at the top right of the arrival frame.

### Can a child see them from the normal chase camera on the route?

Yes, both — measured from the chase camera itself, not from a test rig: the perch
is the nearest surface 6.9–8.2 m from the Falls pad stand (still 01's camera), and
the lantern is hit at 91.5 m from the Meadow arrival stand (still 06's camera). The
lantern is *meant* to be seen from anywhere (it is the game's destination); the
perch is the Falls' climb trophy.

**Not changed:** the slab was not removed, recoloured or fixed. That was not this
piece's job.

## 4. What this piece did not touch

| file | before | after |
|---|---|---|
| `StarlightHollow.exe` | `a3641032…bc6b4a`, 208,533,352 B | same |
| `StarlightHollow-ally-11.57.zip` | `4e1a20e8…d17bc8`, 142,603,537 B | same |
| `windows-11.57-final/SHA256SUMS` | `e3ca8f39c9eaadc6b9e138e328cb59a292f9a494454ce686b79ec5e3d479a561` | same |
| `windows-11.57-final/BUILD.txt` | `0ee173bb…c161797` | same |

`sha256sum -c SHA256SUMS` in the sealed folder: **18 of 18 OK** after the cleanup.

## 5. Not proven

- **The slab is named by measurement, not by a live picture.** No windowed frame
  was read in this piece: the rays are cast on the game tree at the still cameras'
  own transforms, so the naming is as good as the camera match (the repro cameras
  land within 0.5 m of the log's positions). The stills themselves were opened and
  enlarged (`crop*.png`), and the shapes match the named props.
- **The perch's cream colour** comes from the palette `edge` value and the
  material build, not from a sampled pixel: the mesh has a `material_override`
  that the probe did not print.
- **Whether a child finds the cream slab ugly** is a judgement nobody has made;
  this piece only says what it is.
- **The 29-file window** (04:19 to 04:31 today) cannot be proven from git: the
  sealed folder sits in a gitignored path, so only the file times and the audit's
  count record it.
- **No game behaviour, no frame time and no suite** was run for this piece; none
  was needed, and none is claimed.
