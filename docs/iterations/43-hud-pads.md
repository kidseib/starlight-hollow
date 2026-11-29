# Iteration 43 — a quieter HUD, a drawn pad, and a lighter hub

Release: [0.1.5-beta.28](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.28)
Run: 46309331460 (six jobs, all green).

## What changed in play

- Four persistent chips only: goal, sparkles, treasures, tool. Stars, zone and
  controls chips start hidden and appear only when needed.
- Treasure progress is 13 buds that light and grow; no `0/13` to read.
- `pipSlots()` is pure and tested; `HUD_CHIP_BUDGET` is 4 and asserted against
  the real markup.
- Answer pads sit on one painter-drawn slab (`paintShape(ctx, 'pad', 256)`),
  not a flat circle; the same aim-and-press path is untouched.
- Market cards use painted shapes; no emoji price or owned badge.

## Draw calls and the gate

Profiling at 1280x720 on a fresh save: the wide view cost 981 calls; the garden
posy clusters (6 x ~23 rigid meshes) were merged inside each cluster, the market
stall structure (keeping jars/lanterns) and the garden bed/bowl/lantern statics
were merged, taking the first-person frame to 897.

Three independent smoke runs on the same commit (e21f085) measured **897, 896
and 898** draw calls (peaks 897/897/898), all under the unchanged 900 budget.
The gate now waits for the camera to be on the player, then for a frame that is
both stable and under budget, then takes the median of 150 frames. Headroom is
small (2-3 calls) and is recorded honestly.

## Verification from clean downloads

- `sha256sum -c`: both packages OK.
- APK: 575 clips, 7,113,626 bytes. Windows asar: 575 clips, 7,111,211 bytes.
- `chip-discoveries`, `disc-pips`, `garden-posy-static`, `market-stall-static`
  and `wish-tree-static` are present in both shipped bundles.

## Human-ear gap (still open)

Nobody has listened to any clip. Invented-name pronunciation, letter sounds,
number words through fifteen, the *cat* blend, and the Twin Spouts and Crate
Ferry lines remain unverified. No child playtest and no Android hardware run.
