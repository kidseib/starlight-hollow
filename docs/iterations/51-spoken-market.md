# Iteration 51 — the market speaks, and two zaps buy (B-10)

30 November 2026. Release
[0.1.5-beta.40](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.40),
workflow run
[46403281794](https://github.com/kidseib/starlight-hollow/actions/runs/46403281794).
All six jobs were read individually as success: Decide version, Tests and web
build, Windows package, Android APK, Boot and play smoke test, Publish prerelease.
The tag and release did not exist before this run.

## Outcome

**B-10 is implemented and played through to a completed purchase.** The market
is no longer a grid of name-and-price cards. It is a shelf of four big glass
jars, each holding only the painted gift. Zap a jar once and Momo says its name
and exact price in words, followed by “Zap it again to buy it.” Zap the same jar
a second time and the purchase completes. Zap a different jar and she quotes
that one instead, so a child can never spend sparkles on a jar they have only
just met.

The task in `docs/BACKLOG.md` was:

> Spoken market: jars you zap, prices spoken, no text grid. Done when: purchase
> completed with captions off.

The browser session below completed the purchase without reading a name, price
or instruction from the shelf. The local test browser has no baked clips (the
voice library is built only in the release jobs), so the speech itself was not
heard here; what is proven locally is the input path, the visual states, the
economy and the absence of text. The four new clips are counted and named from
the shipped packages below.

## What changed

- `src/game/shop.js` gained `priceWords(price)` and `priceLine(item)`. Prices are
  spelled out (`forty`, `seventy`, `ninety`, `one hundred and ten`), never read
  as digits, and the compiler and the game use the same sentence.
- `scripts/voice-script.mjs` adds the `market-price` family, four new Momo lines:
  one per jar. The library goes from **608 to 612 clips**. Each line is a single
  clip, so the price and the “zap again” instruction cannot be sequenced out of
  order.
- `src/game/game.js` gained `zapShopJar(id)`. It keeps `shopTargetId`: the first
  zap selects and speaks the price, the second zap on the same jar calls the
  existing `buyItem`. Owned jars answer “already yours” without charging.
- `src/ui/hud.js` replaced `_renderShop`'s text cards with painted jar buttons
  (`shop-jar`, `jar-glass`, `jar-picture`, `jar-owned`, `jar-call`). No names,
  blurbs or prices are drawn. Affordability is a gold halo versus a softened
  jar; ownership pops the lid and adds a painted star. Arrow keys move the aim
  and wrap at both ends; Enter/Space zap; a document-level guard keeps those keys
  working after a purchase rerender drops focus to the page body.
- `src/main.js` gained `pollShopPad`: d-pad/stick left and right move the aim,
  A or RT zaps, Start closes through the existing pause path. The edge detector
  is seeded on the first shop frame so the A press that opened the market cannot
  immediately quote a jar.
- `index.html` and `src/style.css` replace the market panel with an awning,
  painted sign, purse and four jar slots. The old greeting remains an
  `aria-live` caption that is visually hidden; the shelf itself has no text.
  At 390×844 the jars reflow to a 2×2 shelf and fit without clipping.
- `src/engine/audio.js` gained a small glassy `jar()` SFX; purchases keep the
  existing star chime.
- `tests/market-shelf.test.js` adds five tests: every jar's exact spoken price,
  number words, wrapping aim, picture-only markup with no text grid or emoji,
  and the two-zap/input/SFX wiring. Suite: **209 tests**, up from 204.

## Voice

Four new Momo lines, all routed through Kokoro `af_bella` via the existing
pipeline. The clip id is the SHA-1 of the lower-cased, whitespace-normalised
sentence, exactly as the compiler computes it.

| line | clip id | APK bytes | Windows bytes |
| --- | --- | --- | --- |
| Star Magnet. forty sparkles. Zap it again to buy it. | `market-price-b886636c` | 12,228 | 12,240 |
| Pip's Bell. seventy sparkles. Zap it again to buy it. | `market-price-19a0fea6` | 11,299 | 11,272 |
| Sky Lantern. ninety sparkles. Zap it again to buy it. | `market-price-d183cabe` | 12,702 | 12,660 |
| Rainbow Blaster. one hundred and ten sparkles. Zap it again to buy it. | `market-price-ee880537` | 15,299 | 15,314 |

The library is **612 clips** in both bundles. No other dialogue was changed, so
the old greeting and the existing “already yours” lines still play. Nobody has
listened to these four; they are the lines that need the user's ear.

## Tests, budget and frame

- `npm test`: **209 pass, 0 fail**.
- Production build: passes; `check:budget` within budget (local pre-bake build:
  JavaScript 996.1 kB raw / 270.7 kB gzip; CSS 27.1 kB / 7.2 kB). The shipped
  numbers below include the baked voice manifest and are the ones measured
  against the unchanged **1,100 / 300 KiB** ceilings.
- Local production smoke (`scripts/smoke.mjs`, 1280×720, software rasteriser):
  `state` play, goal “Choose a glowing arch”, **drawCalls 758, peak 758,
  title/intro 762, peak 762**, 157,703 triangles, no console errors,
  `smoke: PASS`. That is **142 calls of headroom** under the unchanged 900.
  The previous build measured 756/760; the difference is frame-to-frame scenery
  variation, not a new cost. Both are reported rather than replacing the old
  measurement. The release pipeline's own Boot and play smoke test job passed
  with the same gate.
- Shipped bundle measured with `gzip -9` (the method used in iteration 50):
  - APK JavaScript **1,105,904 B raw / 294,829 B gzip** (1,079.98 / 287.92 KiB).
  - Windows asar JavaScript **1,105,906 B / 294,807 B gzip**.
  - CSS **27,707 B raw / 7,396 B gzip** in both.
  - Headroom under **1,126,400 B raw / 307,200 B gzip**: **20,496 B raw and
    12,371 B gzip** in the APK. No ceiling was raised and no waiver was added.
  - beta.39 control: APK JS **1,101,724 B / 293,296 B gzip**; Windows
    **1,101,726 B / 293,280 B gzip**; CSS **23,315 B / 6,295 B gzip**. The
    delta is +4,180 B raw / +1,533 B gzip of JavaScript and +4,392 B / +1,101 B
    of CSS.

## Hands-on browser playtest

Local Chromium (Playwright, 1280×720) loaded the production build and pressed
`#play-btn` with a real click. The test then placed the child in front of Momo
and granted 40 sparkles; ten nearby sparkles were picked up during the walk, so
the purse read **50**. From there:

1. A real **Enter** zap on Momo opened the market (`state: shop`, `aimShop:
   true`). The shelf rendered four jars with empty `innerText`; each jar was
   212×213 px at this viewport, the scene had no scroll overflow
   (`scrollH=clientH=387`, `scrollW=clientW=972`), and the purse read 50.
2. First mouse click on the Star Magnet: `shopTargetId=magnet`, upgrades empty,
   sparkles still 50, exactly one jar aimed and the jar carried `zapped`.
3. Second click on the same jar: `upgrades=[\"magnet\"]`, sparkles 10, purse 10,
   HUD sparkle chip 10, the magnet jar became `shop-jar owned`, its lid popped
   and its star appeared. The banner read “Star Magnet”.
4. Keyboard path: after the purchase rerender, ArrowRight and Enter selected and
   zapped the magnet again (`shopTargetId=magnet`), proving the document-level
   keyboard guard. Before that fix, the same test found the arrow key doing
   nothing after purchase because focus had fallen to the page body.
5. A 390×844 resize produced two columns of 155×211 px jars, `gridTemplateColumns`
   of two columns, and no scene overflow. Escape closed the market and returned
   `state: play`, with the market hidden and 10 sparkles retained.

Console errors: **none** in the session. The screenshots are chat artifacts, not
repository files. The local Linux browser has no colour-emoji font; no new emoji
are used by the shelf. No Android or Windows hardware ran, no controller was
connected, and no touchscreen hardware was used; the touch path is the same
button click and was not separately device-tested. The clips were not heard.

## Release and cleanup

`v0.1.5-beta.40` had no tag or release before the run. The code landed as
`b292913` through a one-use helper workflow that applied the chunked patch,
tested, built and pushed; the helper was then deleted through the API as
`4b9c613`. Main was frozen from the version commit (`caf2d0f`) through publish.
No `patches/` directory remains and only `release.yml` and
`append-devlog.yml` are in `.github/workflows/`. The publish job used the
`Unreleased` CHANGELOG section, which already held the real player-facing notes,
so the body needed no fallback repair. Nothing was deleted, retagged or
overwritten.

## Verified from clean downloads

`dist/` and the proof directory were removed before downloading. Both assets
were fetched into an empty directory and passed `sha256sum -c` against the
published checksum file. The APK zip, and the Windows portable's embedded 7z
plus `resources/app.asar`, were unpacked.

| | APK | Windows ZIP |
| --- | --- | --- |
| asset bytes | 12,390,535 | 238,589,070 |
| clips | 612 | 612 |
| clip bytes | 7,764,611 | 7,761,983 |
| JavaScript | 1,105,904 B | 1,105,906 B |
| JavaScript gzip | 294,829 B | 294,807 B |
| CSS | 27,707 B | 27,707 B |
| CSS gzip | 7,396 B | 7,396 B |

Families in both (filename prefix, largest first): market 129, call 76, puzzle
75, station 58, phoneme 43, creature 42, secret 26, number 21, travel 20, gift
15, shard 12, blend 11, pip 9, arbor 8, hang 7, curio 5, hollow 5, moon 5,
encourage 4, gate 4, praise 4, title 4, basket 3, greeting 3, line 3, meadow 3,
tree 3, cheer 2, loot 2, pattern 2, retry 2, workshop 2, goodbye 1, grotto 1,
pause 1, stone 1. Both packages carry identical clip filenames. The market
family grew from 125 to 129 with exactly the four price lines.

B-10 markers in the shipped bundles, with beta.39 as control:

| marker | beta.39 APK | beta.40 APK | beta.40 Windows |
| --- | --- | --- | --- |
| `shop-jar` in JS | 0 | 11 | 11 |
| `zapShopJar` in JS | 0 | 2 | 2 |
| `jar-picture` in JS | 0 | 1 | 1 |
| `shop-jar` in CSS | 0 | 14 | 14 |
| `jar-picture` in CSS | 0 | 4 | 4 |
| `market-price` clip family | 0 | 4 | 4 |

Preserved markers, measured in both beta.40 packages: `openShop` 2 in APK JS / 2
in Windows JS; `marketItems` 3 / 3; HTML `id="title-screen"` 1 / 1; HTML
`id="chip-goal"` 1 / 1; HTML `id="goal-pips"` 1 / 1; HTML `id="play-btn"` 1 / 1;
HTML `id="crosshair"` 1 / 1. Pad and hub-batching markers from the same
extraction: `getGamepads` **4** in beta.39 / **6** in beta.40 in both bundles
(the two market d-pad pollers); `market-stall-static` 1 / 1;
`hub-lantern-static` 1 / 1; `hub-flag-static` 1 / 1; `garden-static` 1 / 1;
`toDataURL` 3 / 3 for the painted HUD and jar art. Minified function names such
as `shapeDataUrl` and `mergeStatic` do not survive the bundle, so the literal
tag strings and property accesses above are the honest measurable markers.

## Standing gaps

- **No child played B-10.** The written acceptance is “purchase completed with
  captions off”; a browser completed the interaction without reading, but that
  is not a child session.
- **Nobody has listened to the four new price lines**, the re-cut market lines or
  any other clip. The test browser had no voice library.
- **No Android or Windows hardware run**, no controller, no touchscreen. The
  paths exist and are wired, but hardware evidence is zero.
- **B-07 and B-08 child-comprehension acceptance remain unproven.**
- The cloud preview tunnel was unusable again; playtesting used local Playwright
  and Chromium. Screenshots are chat artifacts, not committed.
- The market still uses the existing shop economy; B-16 (coins and change) is
  the next maths extension, not part of B-10.

## Lines that need the user's ear

The four new `market-price` clips listed above. Each is one sentence, so a
listening pass can play them back to back and check the numbers:
`market-price-b886636c` (forty), `market-price-19a0fea6` (seventy),
`market-price-d183cabe` (ninety), `market-price-ee880537` (one hundred and ten).
The four guided-title clips remain the first audio a child hears.

## Next

**B-16, market maths**: make a purchase need counting, with coins and change
spoken and shown, building directly on this shelf. It depends on B-10 and is the
next buildable P1 item once the child-facing acceptance of B-10 is reviewed.
