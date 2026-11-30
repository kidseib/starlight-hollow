# Iteration 52 — counting coins at Momo's market (B-16)

30 November 2026. Release
[0.1.5-beta.42](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.42),
workflow run
[46427987598](https://github.com/kidseib/starlight-hollow/actions/runs/46427987598).
All six jobs were read individually as success: Decide version, Tests and web
build, Windows package, Android APK, Boot and play smoke test, Publish
prerelease. The tag and release did not exist before the run.

## Outcome

**B-16 is implemented, voiced and played through to a completed purchase.** The
market no longer asks only for a purse big enough: after a jar has been zapped
once and quoted, the second zap opens a wooden coin bowl. The child taps painted
10, 20 and 50 coins into it; the total climbs; the first coin that reaches the
price settles the purchase; Momo keeps only the real price and gives any change
back in coins and words. There is no wrong coin, no timer and no way to lose
sparkles.

The backlog task was one line:

> **B-16.** Market maths: coins and change. Done when: a purchase needs counting.

The implementation satisfies that line and follows the existing B-10 shelf:
same jar, same two-zap entry, same aim-and-press path, no reading.

## What changed

- `src/game/shop.js` gained `payStatus`, `coinBreakdown`, `coinChoices`,
  `payCoinStates`, `payLine`, `coinValueLine` and `changeLine`. The purse is
  charged the item's real price; the bowl is a picture of the transaction, not a
  second wallet. Change is the difference between the first reaching coin and
  the price, and is always a whole ten.
- `src/game/game.js` gained `beginShopPayment`, `payShopCoin`,
  `_finishShopPayment` and `cancelShopPayment`, plus `shopPaying`, `shopPaid`,
  `shopCoins`, `shopSettling` and `shopToken`. A late voice callback cannot
  settle a bowl that has already been cancelled or replaced.
- `src/ui/hud.js` renders the tray (`showShopPayment`, `updateShopPayment`,
  `showShopChange`, `endShopPayment`), moves focus with arrows/stick, restores
  the shelf handlers on close, and re-arms the coins whenever a bowl opens.
  `payCoinStates` is the single source for which coins are enabled.
- `index.html` and `src/style.css` add the `#shop-pay` tray: target jar picture,
  price, bowl, running total, purse, three coin buttons, change row, Back and a
  silent hand demonstration. At phone width the row stays inside the panel.
- `src/engine/audio.js` gained `coin(value)` for each coin and `coins(change)`
  for the change cascade.
- `scripts/voice-script.mjs` adds twelve lines: four payment invitations, three
  coin values and five change states.
- `tests/market-coins.test.js` adds seven tests for coin arithmetic, purses,
  change, spoken lines, the tray wiring and the reopen regression. Suite:
  **216 tests**, up from 209.

## Voice

Twelve new lines, all through the bundled Kokoro pipeline. Momo uses
`af_bella`; the coin and change lines are one clip each, so a slow tap cannot
scramble a sentence.

| line | clip id |
| --- | --- |
| Star Magnet costs forty sparkles. Tap coins into the bowl. | `market-pay-2fc6c173` |
| Pip's Bell costs seventy sparkles. Tap coins into the bowl. | `market-pay-78a87abd` |
| Sky Lantern costs ninety sparkles. Tap coins into the bowl. | `market-pay-7ccb2f9a` |
| Rainbow Blaster costs one hundred and ten sparkles. Tap coins into the bowl. | `market-pay-36a43318` |
| Ten sparkles. | `coin-value-294c442b` |
| Twenty sparkles. | `coin-value-9e601ddd` |
| Fifty sparkles. | `coin-value-d2cb9a07` |
| That is exactly right! | `coin-change-ebec9664` |
| That is enough! Here is your change: ten sparkles. | `coin-change-ed9b9f05` |
| That is enough! Here is your change: twenty sparkles. | `coin-change-fa156f05` |
| That is enough! Here is your change: thirty sparkles. | `coin-change-b4faf92e` |
| That is enough! Here is your change: forty sparkles. | `coin-change-79415713` |

The library goes from **612 to 624 clips**. No old line was re-cut.

## Tests, budget and frame

- `npm test`: **216 pass, 0 fail**.
- Production build passes; `check:budget` within budget on the local pre-bake
  build: JavaScript **1,008.3 kB raw / 273.3 kB gzip**, CSS **34.4 kB / 8.7 kB**.
  The shipped figures below include the baked manifest.
- Fresh-save browser render at 1280×720: **760 draw calls on the title, 758 in
  play**, with **140 calls of headroom** under the unchanged 900. The smoke gate
  still enforces the same budget. The earlier session with three purchased gifts
  in the save measured 781/783; that extra scenery is player state, not a new
  per-frame cost, and it is not the fresh-build figure.
- Shipped bundle, measured from the re-downloaded assets: APK JS
  **1,120,093 B raw / 297,908 B gzip**; Windows JS **1,120,095 / 297,882 B**;
  CSS **35,198 / 8,889 B** in both. Against the unchanged **1,126,400 B raw /
  307,200 B gzip** ceilings: **6,307 B raw and 9,292 B gzip** of headroom in the
  APK, **6,305 / 9,318 B** in Windows. No ceiling moved and no waiver was added.

## Hands-on browser playtest

A real-input run started at the title and finished at a paid-for jar:

1. Reloaded the title and pressed the real **Play** button.
2. Held real **W**, **D** and **A** keys to walk from the spawn to Momo. Mouse
   movement was synthesized through the same input handler because the remote
   debugging pointer did not enter pointer lock; the game's own handler received
   it.
3. Pressed real **Enter**: the first zap quoted, “Star Magnet. forty sparkles.
   Zap it again to buy it.” A second Enter opened the bowl.
4. Real mouse clicks on the 20 coin twice completed the purchase exactly:
   total **40**, bowl **20 + 20**, purse **67 → 27**,
   `upgrades:["magnet"]`, line “That is exactly right!”, payment tray closed.
5. The same sitting then exposed a real defect: after a settled purchase every
   coin stayed disabled when the next jar opened, so a second purchase was
   impossible. The tray now calls `payCoinStates({ purse, paid })` on open. The
   regression is tested and was replayed in the browser.
6. With a test purse of 500 so two more unowned jars could be bought in one
   visit, keyboard arrows plus Enter bought Pip's Bell for **70** (50 + 10 + 10;
   purse **500 → 430**). Sky Lantern then opened with all three coins armed;
   50 + 50 settled **100** for a **90** jar, showed and spoke “Here is your change:
   ten sparkles.”, and charged only **90** (purse **430 → 340**). The tray closed
   and focus returned to the lantern jar.
7. At **390×844** the payment panel measured **335×351** at x=40, y=277 (right
   edge 375). The coin row measured **327×68** (right edge 371); each coin was
   **66×66**. Document scroll stayed **390×844** — no horizontal or vertical
   overflow, no clipped coin.
8. Fresh-save play HUD rendered exactly four chips: goal “Choose a glowing
   arch”, sparkles 0, an empty discoveries pip row, and tool **STARBOLT**; the
   basket chip stayed hidden. No document overflow at 1280×720.
9. Console: only WebGL `ReadPixels` performance warnings from the virtual GPU;
   **no errors**.

The local dev browser has no baked clips, so the speech itself was not heard
here. What is proven locally is the input path, the visual states, the economy,
the reopen fix and the absence of reading. The twelve clips are counted and
named from the shipped packages below.

## Release and cleanup

The first beta.41 release run (`46423830871`) was cancelled before its publish
job when the second-purchase defect was found; **no beta.41 tag or release was
created**. The fix landed as `a4ef0cc` and the release was re-dispatched with
`bump: prerelease`, producing **beta.42** at version commit `b0655f0`. The four
API staging commits and the one-use helper workflow were removed; only
`release.yml` and `append-devlog.yml` remain in `.github/workflows/`. No
`patches/` directory and no screenshots remain in the repository.

The release was published as a prerelease, not a draft, with target commit
`b0655f0`. Its body carries the real player-facing section: the headline “A
purchase now needs counting.”, the coin and change rules, the reopen fix and the
624-clip note. The publish job's own re-download and checksum step passed.

## Verified from clean downloads

`dist/` and the proof directory were removed before downloading. Both assets of
beta.42 were fetched into an empty directory and passed `sha256sum -c` against
the published checksum file. The APK zip, and the Windows portable's embedded
7z plus `resources/app.asar`, were unpacked.

| | APK | Windows ZIP |
| --- | --- | --- |
| asset bytes | 12,516,224 | 238,808,748 |
| clips | 624 | 624 |
| clip bytes | 7,880,689 | 7,877,980 |
| JavaScript | 1,120,093 B | 1,120,095 B |
| JavaScript gzip | 297,908 B | 297,882 B |
| CSS | 35,198 B | 35,198 B |
| CSS gzip | 8,889 B | 8,889 B |

`sha256sum -c SHA256SUMS.txt` returned **OK for both** files. Both packages carry
the same 624 clip filenames; their OGG bytes differ slightly by encoder, as in
every previous release (`7,880,689` APK vs `7,877,980` Windows).

beta.40 control, re-measured from its own clean download with the same script:
**612 clips / 7,764,611 B**, APK JS **1,105,904 / 294,829 B gzip**, CSS **27,707
/ 7,396 B**. Delta: **+12 clips**, **+116,078 clip bytes**, **+14,189 B JS raw /
+3,079 B gzip**, **+7,491 B CSS raw / +1,493 B gzip**, and **+125,689 B** on the
APK asset. The Windows JS delta is the same +14,189 raw / +3,075 gzip; the
Windows clip bytes delta is +115,997. Nothing else grew enough to suggest a
regression.

Families in both (filename prefix, largest first): market 133, call 76, puzzle
75, station 58, phoneme 43, creature 42, secret 26, number 21, travel 20, gift
15, shard 12, blend 11, pip 9, arbor 8, coin 8, hang 7, curio 5, hollow 5, moon
5, encourage 4, gate 4, praise 4, title 4, basket 3, greeting 3, line 3, meadow
3, tree 3, cheer 2, loot 2, pattern 2, retry 2, workshop 2, goodbye 1, grotto 1,
pause 1, stone 1. `market` grew by exactly four (`market-pay-*`); a new `coin`
family of eight holds the three values and five change states.

The twelve new clips are present once each in both bundles:
`market-pay-2fc6c173`, `market-pay-78a87abd`, `market-pay-7ccb2f9a`,
`market-pay-36a43318`, `coin-value-294c442b`, `coin-value-9e601ddd`,
`coin-value-d2cb9a07`, `coin-change-ebec9664`, `coin-change-ed9b9f05`,
`coin-change-fa156f05`, `coin-change-b4faf92e`, `coin-change-79415713`.

B-16 markers in the shipped bundles, with beta.40 as control:

| marker | beta.40 APK | beta.42 APK | beta.42 Windows |
| --- | --- | --- | --- |
| `beginShopPayment` in JS | 0 | 2 | 2 |
| `payShopCoin` in JS | 0 | 2 | 2 |
| `_finishShopPayment` in JS | 0 | 2 | 2 |
| `shop-pay` in JS / HTML | 0 / 0 | 1 / 1 | 1 / 1 |
| `pay-coins` in JS / HTML | 0 / 0 | 1 / 1 | 1 / 1 |
| `pay-change` in JS / HTML | 0 / 0 | 1 / 1 | 1 / 1 |
| `shop-coin` in JS / CSS | 0 / 0 | 14 / 7 | 14 / 7 |
| `.pay-coin-face` in CSS | 0 | 16 | 16 |
| `.pay-bowl` / `.pay-target` in CSS | 0 / 0 | 5 / 4 | 5 / 4 |
| new 12 clip filenames | 0 | 1 each | 1 each |

Minified helper names (`payCoinStates`, `coinBreakdown`, `coinChoices`) do not
survive the bundle; the preserved public method names, DOM ids, class strings and
clip filenames above are the honest measurable B-16 markers.

Preserved B-10 and earlier markers, measured in both beta.42 bundles:
`zapShopJar` **2**, `shop-jar` **11**, `jar-picture` **1**, `openShop` **2**,
`marketItems` **3**; CSS `.shop-jar` **14**, `.jar-picture` **4**. Title/HUD:
HTML `id="title-screen"` **1**, `id="play-btn"` **1**, `id="chip-goal"` **1**,
`id="goal-pips"` **1**, `id="chip-discoveries"` **1**, `id="chip-tool"` **1**,
`id="crosshair"` **1**. Pads and batching: `getGamepads` **6** (same as
beta.40), `market-stall-static` **1**, `hub-lantern-static` **1**,
`hub-flag-static` **1**, `garden-static` **1**, `toDataURL` **3**. One code
marker (`titleDemo`) is minified to zero; the title's HTML ids and `title-play`
clip keys are the surviving evidence.

## Standing gaps

- **No child played B-16.** A browser completed an exact purchase and a second
  purchase without reading, but the written acceptance still needs a child.
- **Nobody has listened to the twelve new lines** or any other clip. The local
  test browser had no voice library.
- **No Android or Windows hardware run**, no controller, no touchscreen. The
  paths exist and are wired; hardware evidence is zero.
- **B-07 and B-08 child-comprehension acceptance remain unproven.**
- The cloud browser is a virtualised desktop GPU; its frame numbers are not
  phone evidence.
- beta.41 was cancelled before publish; it has no tag or release.

## Lines that need the user's ear

The four payment invitations (`market-pay-*`), three coin values
(`coin-value-*`) and five change states (`coin-change-*`) in the table above.
The change lines are the most important: check that “ten / twenty / thirty /
forty sparkles” is natural and that the exact-purchase praise does not sound
mechanical. The four guided-title clips remain the first audio a child hears.

## Next

**B-17, measure bridge**: a crossing needs the right length. It is the next
buildable P1 item that needs no hardware; the physical playtest and a listening
pass still come first for device truth.
