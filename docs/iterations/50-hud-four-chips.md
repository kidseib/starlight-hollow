# Iteration 50 — four chips, growing pips (B-08)

30 November 2026. Release
[0.1.5-beta.39](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.39),
workflow run
[46389442036](https://github.com/kidseib/starlight-hollow/actions/runs/46389442036).
All six jobs were read individually as success: Decide version, Windows package,
Android APK, Tests and web build, Boot and play smoke test, Publish prerelease.

## Outcome

**B-08 is closed.** The play HUD now truly renders at most four chips —
sparkles, discoveries, the current tool, and one goal. The goal chip carries a
row of painted pips that grow as the child progresses, and every `0/13`-style
fraction and emoji prefix is gone from the goal text.

The task in `docs/BACKLOG.md` was:

> HUD reduction: max 4 chips, progress shown as growing objects not `0/13`.
> Done when: a child can name every chip's meaning.

The rendering half is proven below in a real browser. The acceptance half — a
child naming every chip — still needs a child and is recorded as an open gap.

## What was actually wrong

Iteration 43 had added `HUD_CHIP_BUDGET = 4` and a `PERSISTENT_CHIPS` list, but
the play screen still painted six chips. The cause was CSS, not the plan:
`src/style.css` set `.chip { display: inline-flex }`, and the `hidden` class it
toggled had no rule that could override that. The hidden Starberries, zone and
controls chips were therefore still laid out and painted.

The goal was also still a counter (`0 of 13`, `2 of 5`) and several goals began
with an emoji, which a platform font had to supply. A browser session that
counted the visible `.chip` elements caught both problems immediately, which is
why the playtest came before the release.

## What changed

- `src/ui/hud.js` now has `chipPlan(basket)`, which returns the persistent chips
  plus exactly one of the tool or basket. `setBundles` calls it, so carrying the
  Starberry basket swaps the basket into the tool's slot instead of adding a
  fifth chip; putting it down swaps the tool back.
- `goalProgress(kind, done, total)` and `setGoalProgress` drive a new
  `#goal-pips` row. It draws one pip per item — berry, sign or ornament — and
  lights them as the child finishes each one. `setGoal` hides the row when the
  goal has no countable progress.
- `src/game/game.js` `_updateGoal` supplies `progress` and passes it to the HUD;
  all fraction wording and emoji prefixes were removed from goal strings.
- `index.html` gained the `#goal-pips` element. The sparkle chip's `✨` and the
  goal's `🔊` repeat button were replaced by a painted star image and an inline
  SVG speaker, so the HUD no longer depends on an emoji font.
- `src/style.css` gained the goal-pip styles, pipe colouring per kind, the
  painted-icon rules, and — the key fix — `.chip.hidden { display: none }`.
- `tests/hud-pad-art.test.js` grew by five tests: the chip plan swap, pip count
  clamping, goal markup with no fraction or emoji and `setGoalProgress` wired,
  the winning `.chip.hidden` rule, basket-hides-tool, and painted sparkle/SVG.
  The suite is now **204 tests** (was 199).

## Voice and audio

B-08 adds **no new spoken dialogue**. Its goal changes only affect visible HUD
text; the spoken objective is the existing `objectiveSpeech` line, and every
line B-08 can trigger was already in the library. The two goal labels that the
call-site collector picks up were re-cut because their emoji prefixes left the
strings:

| line | clip id | APK bytes | Windows bytes |
| --- | --- | --- | --- |
| Collect your Starberry! | `call-site-51be4d40` | 4,669 | 4,674 |
| Visit the Star Tree! | `call-site-d9215742` | 5,004 | 4,994 |

Both files are present in both beta.39 packages. beta.38 instead carries
`call-site-696ea8c1` and `call-site-77975e50` (the emoji-prefixed labels), so
the delta is exact: two label clips replaced, total still **608**. No sound
effect was added: B-08's written scope is the HUD, and inventing SFX would have
been scope beyond it.

## Tests, budget and frame

- `npm test`: **204 pass, 0 fail**.
- Production build: passes; `check:budget` within budget.
- Local production smoke (`scripts/smoke.mjs`, 1280×720, software rasteriser):
  `state` play, goal "Choose a glowing arch", **drawCalls 756, peak 756,
  title/intro 760, peak 760**, 157,699 triangles, no console errors,
  `smoke: PASS`. That is **144 calls of headroom** under the unchanged 900.
- Browser playtest at 1600×900 measured **757** draw calls in the same build.
- Shipped bundles: APK JavaScript **1,101,724 B raw / 293,296 B gzip**
  (1,075.9 / 286.4 KiB); Windows asar 1,101,726 / 293,280 B. CSS 23,315 B raw /
  6,295 B gzip. The documented ceilings are unchanged at **1,100 / 300 KiB**;
  this is 24 KiB raw and 13.6 KiB gzip of headroom. No budget waiver was added.

## Hands-on browser playtest

A local Chromium (Playwright, viewport 1600×900) loaded the production build and
pressed `#play-btn` with a real mouse click. The game entered `state: play` with
zero console errors. Counting only chips that were actually laid out and painted:

| state | rendered chips | goal | pips |
| --- | --- | --- | --- |
| start | sparkles, discoveries, tool, goal | Choose a glowing arch | berry, 0 / 5 lit |
| signs | sparkles, discoveries, tool, goal | Choose a glowing arch | sign, 2 / 6 lit |
| carrying | sparkles, discoveries, **bundles**, goal | Choose a glowing arch | sign, 2 / 6 lit |
| berries | sparkles, discoveries, tool, goal | Find the Starberries | berry, 2 / 5 lit |
| ornaments | sparkles, discoveries, tool, goal | Hang your ornaments | ornament, 2 / 6 lit |
| no-progress goal | sparkles, discoveries, tool, goal | Hang your ornaments | row hidden |

At no point did five chips render. The basket genuinely replaced the tool. The
goal text contained no fraction and no emoji, and the pips lit in the right
kind and count. Pressing W and R played the baked guidance
(“Follow Pip to a glowing sign. Listen to the question, then zap the picture or
word you choose.”), and R replayed the baked objective rather than a device
voice.

The Linux test browser has no colour-emoji font installed, so two older
non-B-08 glyphs — the speech bubble's face and the repeat badge — appeared as
boxes in the screenshots. The shipped Windows and Android bundles use their
platform emoji fonts; this local rendering artifact is recorded rather than
claimed fixed.

## Release and cleanup

`v0.1.5-beta.39` had no tag or release before the run. Main was frozen from the
version commit through publish. The landing helper workflow and its four patch
chunks removed themselves in the same commit; no `patches/` directory remains.
Only `release.yml` and `append-devlog.yml` are in `.github/workflows/`. Nothing
was deleted, retagged or overwritten.

The publish step initially printed its no-CHANGELOG fallback because the
player-facing entry was written after the build. The release body was then
regenerated from this iteration's real `CHANGELOG.md` section and patched onto
the existing release through the API; the tag, version and all three assets were
untouched.

## Verified from clean downloads

`dist/` and the proof directory were removed before downloading. Both assets
were fetched into an empty directory and passed `sha256sum -c` against the
published checksum file. The APK zip, and the Windows portable's embedded 7z
plus `resources/app.asar`, were unpacked.

| | APK | Windows ZIP |
| --- | --- | --- |
| asset bytes | 12,333,459 | 238,463,042 |
| clips | 608 | 608 |
| clip bytes | 7,711,853 | 7,709,421 |
| JavaScript | 1,101,724 B | 1,101,726 B |
| JavaScript gzip | 293,296 B | 293,280 B |
| CSS | 23,315 B | 23,315 B |

Families in both (filename prefix, largest first): market 125, call 76, puzzle
75, station 58, phoneme 43, creature 42, secret 26, number 21, travel 20, gift
15, shard 12, blend 11, pip 9, arbor 8, hang 7, moon 5, hollow 5, curio 5, title
4, praise 4, gate 4, encourage 4, tree 3, meadow 3, line 3, greeting 3, basket
3, workshop 2, retry 2, pattern 2, loot 2, cheer 2, stone 1, pause 1, grotto 1,
goodbye 1. Both packages carry identical clip filenames.

B-08 markers in the shipped JavaScript, CSS and HTML, with beta.38 as control:

| marker | beta.38 APK | beta.39 APK | beta.39 Windows |
| --- | --- | --- | --- |
| `goal-pips` in JS | 0 | 2 | 2 |
| `goal-pips` in HTML | 0 | 2 | 2 |
| `goal-pips` in CSS | 0 | 5 | 5 |
| `setGoalProgress` | 0 | 2 | 2 |
| `sparkle-icon` | 0 | 1 + HTML 1 + CSS 1 | 1 + HTML 1 + CSS 1 |
| `.chip.hidden` | 0 | 1 | 1 |
| `is-point` (pre-existing) | 3 | 3 | 3 |

The two new label clips and their byte sizes are quoted above; both are absent
from beta.38 and present in both beta.39 packages.

## Standing gaps

- **No child has played B-08.** A child naming all four chips is the task's
  written acceptance and is not proven by a browser.
- **Nobody has listened to any clip**, including the two re-cut goal labels and
  the four title lines.
- **No Android or Windows hardware run.** Controller and touchscreen input paths
  exist in code but remain untested on hardware.
- The cloud preview tunnel was unusable again (`404`/`container_unreachable`), so
  the playtest used local Playwright + Chromium; the screenshots live in the
  chat, not in this repository.
- The release-notes fallback is a pipeline weakness: the version commit does not
  carry a CHANGELOG entry, so notes must be regenerated after the entry lands.

## Lines that need the user's ear

B-08 introduced no new dialogue. The only new audio is the two re-cut goal
labels, `call-site-51be4d40` ("Collect your Starberry!") and
`call-site-d9215742` ("Visit the Star Tree!"). The four guided-title clips remain
the first audio a child hears.

## Next

**B-10, the spoken market**: jars to face and zap, prices and choices spoken by
Momo, pictures that show what a sparkle buys, and a purchase that completes with
captions off — reusing the existing market economy and aim-and-press path.
