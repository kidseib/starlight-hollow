# 145 — Loose ends of the look pass

One tree, one commit. No gameplay, no restyle, no light change. The export in
`builds/11.34-look/` is unchanged and predates the bud change below.

## 1. The five first-hit ground sites

Technique, the same one that found the spawn disc: stand the child on the site's
own spot, cast the site's own ray, name the collider it takes, switch that named
collider to layer 0, and ask again. A body lift is a constant of the capsule
(1.50 m); the question is whether the site's own placement met anything but
ground. Before: `/tmp/sites1.log`. After: `/tmp/sites3.log`.

| site | file | first hit today | naive vs ground | prop | verdict |
|---|---|---|---|---|---|
| A | `meadow.gd:_ground_at` | `star_tree_alpha8/@StaticBody3D@279` at (0, 4) | **+10.126 m** | sunbeam root 16.253 → **15.969 m** | **picked** |
| A | same, at the spawn | `Explorer` | **+1.500 m** | lure spawn (x/z only) | body only |
| B | `grove_story.gd:_ground` | ground at arch, guardian, glade | 0.000 | 0.000 | clean |
| B | `ClearingTufts` | ground | — | 420 instances, 0 proud | clean |
| C | `storybook_scenery.gd:_ground` | ground | 0.000 | 13 meshes, 2000+ instances, 0 proud | clean |
| D | `meadow_lantern.gd:_ground` | ground | 0.000 | lantern 0.000 | clean |
| E | `opening_quest.gd:_ground` | ground on 6 of 7 beams; the (0, 4) bud as A | 0.000 / +10.126 | bud as A | **picked** |

The one float: the `meadow-sunbeam-root` bud at (0, 4). The Star Tree's collider
returned 9.895 m instead of the ground at −0.231, so the code's `rise: 6.2` put
the bud at **16.25 m**, 10.1 m above where the code meant it. The guard alone
dropped it to 6.0 m, and that was wrong for the child: the eye-to-bud ray then
met the Star Tree **1.52 m before the bud**, and the frame's bud pixel read as
leaves (`145-bud-6m-hidden.png`). The tree is about 10 m tall, so the rise is now
explicit at 16.2 in `content.json`: the bud stands at **15.969 m**, 0.28 m below
where it has always been drawn, with a clear ray and 825 sampled pixels that
change when it is hidden (`145-bud.png`). No other measured prop moved.

Guard: `GroundProbe` now takes a collider as terrain when it sits on collision
layer 4 (the island terrain mark) or its name contains "Ground", and queries
layers `1 | 4`. All six world scripts call it. `qa_ground_sites` holds 50 checks:
every site's ray returns ground with the child standing on the spot, and no
scatter instance sits more than 0.5 m above its ground.

## 2. The canopy stand

The bridge has no canopy geometry of its own, so the three values come from a
stand under the nearest tree: **(-16.0, -1.0, 22.0)**, eye 1.45 m, looking at
**(-17.0, 2.0, 26.0)**, under `CommonTree_2`, **18.6 m from the bridge centre**.
The nearest stand the scan tried was 15.0 m from the bridge. These are that
stand's numbers, not the bridge deck's.

Leaves have no collider: `storybook_scenery._build_trees()` adds only a trunk
cylinder, so every ray through a leaf read "sky". The mask needed a geometry
test, so the probe intersects each tree instance's canopy box in mesh space and
calls a hit within 6 m a leaf:

| band | mean | rays | share |
|---|---|---|---|
| near leaves (≤ 6 m) | **0.409** | 213 | 37 % |
| middle (6–30 m) | **0.325** | 180 | 31 % |
| sky (nothing within 30 m) | **0.519** | 177 | 31 % |

The pixels are leaves: hide `CommonTree_2` and the frame mean goes
**0.414 → 0.451**. The plan 0.30 / 0.50 / 0.55 does **not** hold in the world as
built: the near canopy is 0.11 brighter than planned and the middle is 0.175
darker, so the ladder is inverted. Closing that gap is a light change and was
not made. The box test still counts air between leaf clusters as leaves; a
per-leaf material or group tag would remove that error. Log:
`/tmp/canopy-check.log`; still `/tmp/canopy/canopy-1.png`.

## 3. The route probe

`qa_meadow_route` stalled in `_capture` at `await RenderingServer.frame_post_draw`.
That signal never fires headless, so the suite killed the entry at 600 s and the
log showed only the lure's own `ROUTE_RUN reset` every 12 s: the game was
running behind a stalled await. The probe now skips stills headless, exits
non-zero at a 420 s watchdog, waits on a deadline for the want light to land,
and measures its idle stand before the 13.5 s wait so it cannot spend that wait
standing on a disc. 39 checks, 0 failures, 47 s inside the suite.

Under the suite (headless) the probe also aims the camera directly and takes no
stills; only a windowed run uses the injected look chain and the nine shots.
That branch was not executed after this change.

## Suite

`tools/qa/run_suite.sh` has **54 entries** and all 54 ran: **54 ok, exit 0**
(`/tmp/suite54.log`). `meadow_route` and `ground_sites` are entries.
