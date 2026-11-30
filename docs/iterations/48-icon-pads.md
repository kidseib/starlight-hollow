# Iteration 48 — every picture painted, and the stair a child can see

Release: [0.1.5-beta.37](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.37)
(run 46359119210, all six jobs read individually as success). The task
`HANDOFF.md` named: the rest of B-09, and the cairn stair's contrast.

## What was built

Iteration 47 gave the animals their own brush. This one finishes the job, so that
**no pad, sign, counting group or answer card in the game is drawn with a
platform emoji font.**

`src/world/iconArt.js` is new: seventeen painters in the same ink-and-wash style
as the animals and the world props — moon, sun, leaf, hat, sock, eyes, star,
twinkle, flower, apple, berry, wave, ball, palette, sparkle, scales and the
digits. Each is a 128 px picture with a dark ink outline and a readable
silhouette at pad distance. `src/world/textures.js` grew a `paintPicture()`
chooser that dispatches to the animal brush or the icon brush, and `drawRow`,
`drawColumn` and `drawGrid` now take a picture name, so the `picture`, `group`,
`sum`, `take` and `seq` glyph kinds all paint. The `icon` branch survives only
for portal markers, which are scenery rather than pads.

`src/content.js` moves every remaining pad, sign, pattern and answer key over to
`picture` (star, flower, moon, sock, hat, apple, wave, bee, twinkle, leaf), and
the counting stations now name a painted picture for their groups, sums and
takes — ladybug, fish, crab, berry, apple — instead of an emoji. The Humming
Lift's pattern and choices in `src/game/worldPuzzles.js` use the same names.
`src/content.js` now contains **zero** `kind: 'icon'` pads and no pad glyph
carries an emoji.

The aim-and-press path, the forgiving retry lock, the spoken prompt and
demonstration, the adaptive hooks and the reward are all unchanged. No new
dialogue was needed: every sentence these pads say already existed, and the
shipped bundles prove it — the clip count and the clip bytes are unchanged
(604 clips, 7,685,367 B in the APK and 7,682,879 B in the Windows asar, the same
bytes as beta.36).

## The cairn stair, rebuilt

Iteration 47 shipped the Counting Cairn without anyone looking at it up close;
iteration 47's own browser session then found its spiral stair read faintly
against the grass. Looking at it properly showed the real fault: the slabs were
buried inside the plinth and sunk into the sloped shelf, so what showed above
the ground was a thin, low-contrast edge.

`buildNumberCairn` in `src/world/puzzleArt.js` now raises five solid stone step
blocks — a dark rim (`0x45504a`), a warm body (`stoneWarm`) and a warm top
(`0xdcc79a`), with the earnt step lit (`0xffe9bd`) — each seated on the terrain
height under it, arranged as a half-turn on the open south-east side of the
cairn, `stepY = 0.62 + i * 0.46`, reach `3.15 - i * 0.05`. The idle spin and bob
are gone, so the steps hold still and a child can aim at them. Seen rendered from
the approach and from the east in this iteration's browser session.

## Played in a browser

A Chromium build was driven through the real input path, not the smoke script:

- the painted star/flower/moon pads solved `peaks-aab`;
- the painted counting groups solved `cove-match` (the fish group, key `5`);
- the sock station solved on the second attempt — the first stood at 5.4 m and
  the station, correctly, did not accept it;
- hat, sun and dog rendered at `words-rhyme`;
- apple, bee, twinkle, wave and the eyes sign rendered at `peaks-memory4`;
- the cairn was replayed for five rounds (16 → 20) and completed; the starberry
  count rose;
- a sheet of all seventeen painted icons was burned into the page and inspected:
  every one is legible at pad size, and none falls back to a missing-glyph box.

Screenshots of each of these were kept outside the repository.

## Measured

| | before (beta.36) | after (beta.37) |
| --- | --- | --- |
| graded play frame | 754 | **757** |
| title frame | 758 | **761** |
| margin under 900 | 146 | **143** |
| tests | 181 | **189** |
| voice script | 604 lines | **604 lines** (no new dialogue) |
| clips per package | 604 | **604** |
| bundle, CI budget | 1,060.8 kB raw / 283.7 kB gzip | **1,071.2 kB raw / 286.0 kB gzip** |
| packaged bundle JS | 1,086,290 B | **1,096,913 B** |

The smoke run measured `drawCalls` 757 (peak 757) in play and 761 (peak 761) on
the title, buffer 1280×720 at pixel ratio 1, 157,701 triangles, settled in
2,232 ms, and `smoke: PASS`. The ceilings did not move: 1,100 kB raw and 300 kB
gzip, the measured waiver recorded in iteration 46. Nothing in
`scripts/check-budget.mjs` or `docs/PERFORMANCE.md` needed changing; the budget
step printed "check-budget: within budget" (CSS 18.8 kB / 5.2 kB, other assets
42.2 kB, 5 files).

## Verified from clean downloads

`dist/` was deleted first. Both assets were then downloaded into an empty
directory, checked against the published `SHA256SUMS.txt` (`sha256sum -c`: both
OK) and unpacked — the APK zip, and the Windows portable's embedded 7z
(7za) plus `resources/app.asar` (`asar extract`).

| | APK | Windows ZIP |
| --- | --- | --- |
| clips | 604 | 604 |
| clip bytes | 7,685,367 | 7,682,879 |
| bundle JavaScript | 1,096,913 B | 1,096,915 B |
| bundle, gzip -9 | 291,755 B | 291,737 B |

Families in both (filename prefix, largest first): market 125, call 76, puzzle
75, station 58, phoneme 43, creature 42, secret 26, number 21, travel 20, gift
15, shard 12, blend 11, pip 9, arbor 8, hang 7, moon 5, hollow 5, curio 5, then
the small families (praise, gate, encourage, tree, meadow, line, greeting,
basket, workshop, retry, pattern, loot, cheer, stone, pause, grotto, goodbye).
604 clips in each package.

Markers in the shipped bundle (APK and Windows identical), counted as the exact
quoted literal, with beta.36 as the control:

| marker | beta.36 | beta.37 |
| --- | --- | --- |
| `"picture"` | 21 | **65** |
| `picture:` | 20 | **74** |
| `"sock"` | 0 | **3** |
| `"hat"` | 0 | **3** |
| `"eyes"` | 0 | **4** |
| `"moon"` | 16 | **34** |
| `"leaf"` | 7 | **10** |
| `"palette"` | 0 | **1** |
| `"scales"` | 0 | **2** |
| `rimMat` | 0 | **3** |
| `14469018` (`0xdcc79a`, the warm stair top) | 0 | **2** |
| `number-cairn` | 1 | 1 |
| `chip-sparkles` | 2 | 2 |
| `chip-discoveries` | 1 | 1 |
| `mergeGeometries` | 8 | 8 |
| `falls-cairn` | 1 | 1 |

The HUD, chip, pad and hub-batching code is present and unchanged; the new
picture code and the rebuilt stair are both in both packages. A looser
substring count of `picture` (iteration 47 reported it that way) is 50 in
beta.36 and 154 in beta.37, so the two notes are not in conflict.

Release assets: APK 12,302,394 B; Windows ZIP 238,415,620 B; `SHA256SUMS.txt`
208 B. Control: beta.36's APK 12,299,170 B and Windows ZIP 238,396,383 B, its
packaged bundles 1,086,290 B and 1,086,292 B.

## Cleanup

Removed from `main` after publishing: `.github/workflows/land48.yml`,
`.github/workflows/land48docs.yml` and `patches/p48_00..07`. Only `release.yml`
and `append-devlog.yml` remain. Local scratch (the downloaded archives, unpacked
asar, patch fragments, `dist/`) was deleted.

## Open

Nobody has listened to any clip. This iteration authored no dialogue — every
prompt these pads speak already existed and is byte-identical in both bundles to
beta.36 — so the newest unheard lines remain iteration 46's cairn lines and its
five round prompts. No child playtest, no Android hardware, no Windows hardware,
no controller and no touch hardware has been tested. The cairn stair was seen
rendered in a browser only: whether it reads well on a small Android screen in
daylight is still unverified.
