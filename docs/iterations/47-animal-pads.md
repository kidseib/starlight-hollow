# Iteration 47 — the animals are painted by hand

Release: [0.1.5-beta.36](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.36)
(run 46347600986, every job read individually). The last named task in
`HANDOFF.md`: B-09's remaining animal picture pads.

## What was built

Every animal picture a child zaps was a platform emoji rendered into a canvas
texture. Emoji do not look the same on Windows, Android and the web, and at pad
distance a handful of them read as coloured smudges. This iteration gives the
game its own brush for them.

`src/world/animalArt.js` is new: eleven animals — frog, bird, owl, dog, cat, bee,
butterfly, ladybug, fish, turtle, crab — drawn with the same ink-and-wash shapes
as the world props, each inside a 128 px box with a dark ink outline so the
silhouette survives at arm's length. `src/world/textures.js` gained a `picture`
glyph kind that paints a named animal through that module (and falls back to the
old star when a name is unknown), so the pads keep the exact texture path they
had. `src/content.js` swaps the animal icon pads and station signs to
`{kind:'picture', picture:'frog'|…}` with an explicit `key`, and the memory
pads' answer lists name the animals instead of their emoji.

The same aim-and-press path, the same forgiving retry lock, the same spoken
prompt and demonstration, the same reward — only what the child sees changed.

## Two bugs the browser session found

Iteration 46 shipped the Counting Cairn without anyone looking at it. Playing it
in a real Chromium build exposed two things the tests could not:

- **Nineteen and twenty stood off the cliff.** The six choice stones had been
  laid on a line that ran past the shelf; the last two hovered over the drop and
  the numeral of twenty sat behind nineteen. The cairn moved to `(35, -22)` and
  the six stones now fan around it at
  `(31.4,-16.6) (33,-15.8) (34.8,-15.5) (28.6,-21.1) (28.6,-22.9) (29.1,-24.6)`,
  every one on flat ground, the cairn itself visible in the gap between them from
  the approach.
- **Teen numerals carried counting dots.** "16" was drawn with nine dots beneath
  it, which teaches the wrong number. `numberDots()` in `src/world/textures.js`
  now returns dots only for 1–9; the numerals themselves are unchanged.

Both were then solved for real: the cairn was completed through `_fire()`, the
same function the click handler calls, and the starberry count went 10 → 11.

## Measured

| | before (beta.35) | after (beta.36) |
| --- | --- | --- |
| graded play frame | 755 | **754** |
| title frame | 759 | **758** |
| margin under 900 | 145 | **146** |
| tests | 175 | **181** |
| voice script | 604 lines | **604 lines** (no new dialogue) |
| clips per package | 604 | **604** |
| packaged bundle raw | 1,077,787 B | **1,086,290 B** |
| packaged bundle gzip | 288,019 B | **290,509 B** (283.7 kB) |

The ceiling did not move: 1,100 kB raw and 300 kB gzip, the measured waiver
recorded in iteration 46. This build reports **1,060.8 kB raw / 283.7 kB gzip**,
so it ships with 39.2 kB of raw headroom and 16.3 kB of gzip headroom. Nothing
in `scripts/check-budget.mjs` or `docs/PERFORMANCE.md` needed changing.

## Verified from clean downloads

Both assets were downloaded into an empty directory, checked against the
published `SHA256SUMS.txt` (`sha256sum -c`: both OK) and unpacked — the APK zip,
and the Windows portable's embedded 7z plus `resources/app.asar`.

| | APK | Windows ZIP |
| --- | --- | --- |
| clips | 604 | 604 |
| clip bytes | 7,685,367 | 7,682,879 |
| bundle JavaScript | 1,086,290 B | 1,086,292 B |

Families in both: market 125, call 76, puzzle 75, station 58, phoneme 43,
creature 42, secret 26, number 21, travel 20, gift 15 — 604 clips, identical to
beta.35 in count and family. This iteration authored no dialogue, so no new
clip exists to check; the two packages' clip bytes differ by 2,488 B only
because the Linux and Windows jobs bake independently..

In both bundle scripts: `"picture"` appears **50** times (8 in beta.35),
`turtle` **4** (0 in beta.35), `frog` **15** (10), while `chip-sparkles` 2,
`chip-discoveries` 1, `chip-tool` 1, `mergeGeometries` 8, `falls-cairn` 1 and
`number-cairn` 1 are present in both builds — the HUD, chip, pad and
hub-batching code is unchanged and still shipped.

Control: beta.35's own packages hold 604 clips, 7,685,367 B in the APK and
7,681,625 B in the Windows asar, bundle scripts of 1,077,787 B and 1,077,793 B,
and `turtle` appears 0 times in both.

Release assets: APK 12,299,170 B; Windows ZIP 238,396,383 B;
`SHA256SUMS.txt`.

## Cleanup

Removed from `main` after publishing: `.github/workflows/land47.yml` and
`patches/47part00..03.b64`. Only `release.yml` and `append-devlog.yml` remain.
Local scratch (the downloaded archives, unpacked asar, proof scripts, build
output) was deleted; the four screenshots of the browser session are the only
kept evidence and live outside the repository.

## Open

Nobody has listened to any clip. This iteration added no dialogue — it is an art
and geometry change, and the clip count is identical before and after — so the
newest unheard lines are still iteration 46's: the cairn's instruction, hint,
success and wrong line, and its five round prompts. No child playtest, no
Android hardware run. The cairn's spiral stair was seen rendered for the first
time in this iteration's browser session; its slabs read faint at close range
against the grass, which is a real art gap to fix next. No controller and no
touch hardware has been tested.
