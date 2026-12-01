# Iteration 57 — B-18 breadth: The Storykeeper's Library

Date: 1 December 2026. Target release: **0.1.5-beta.47** (prerelease).

## The player-facing change

The Storykeeper's Library stands in Storysong Glade beside the first tree. Its
standing book holds **27 pages in three books**. Every page lights one of nine
lanterns on the same bough; finishing a book gives the child a spoken stopping
place. The final page says every book is open.

| Book | Pages |
|---|---|
| One | **e, u, r, b, f, l, ck, ss, ff** |
| Two | **j, v, w, y, z, ch, th, ng**; sight word **I** |
| Three | **to, go, see, my, you**; 9 + 11, 15 + 5; one ten and two/seven ones (12/17) |

This closes the breadth of B-18. Sets 4–7 are now taught once by sound: beta.46
covered **h, ll, x, sh** at the first tree, and the Library covers every other
grapheme. All eight sight words are asked as whole printed words. The number
pages stay at or below twenty and are countable from the painted frame.

The mechanism is the existing lesson-story, not a second quiz: the book shows
one page, the four answer stones re-arm, a wrong stone speaks a gentle
correction and never dims the answer or removes a lantern. Progress is saved per
page. Three books are a content split inside one world site, so the scene keeps
one site and one draw-call budget.

## What changed in code

- `src/game/lesson.js` — 27 `LIBRARY_ROUNDS`, authored in three nine-page books;
  `SIGHT_WORDS` now has all eight words; page-specific success, hint and book
  ending lines; a page-keyed narrowing helper.
- `src/game/worldPuzzles.js` — `words-library` site and its four answer stones;
  the narrowing path now reads the current page's answers instead of the first
  tree's page. This fixes a wrong stone on page 10 dimming the current answer.
- `src/world/puzzleArt.js` — the standing book, page glyphs, three-book stack,
  lantern mapping for 27 pages, and the front block radius. The Library uses
  `3.15` instead of the usual `1.75` so the camera stops at the stone line and
  cannot slide under the open cover.
- `src/content.js` — moved Song Puff and one grump out of the Library's front
  aim cone. They were stealing shots at the front stones.
- `src/voice-lines.js` — the new page questions, successes, book endings,
  instruction, fixed travel invitation and first-page choice sounds.
- `tests/story-library.test.js` — ten new Library tests plus the creature-aim
  regression. `tests/lesson-tree.test.js` holds the front-block-radius marker.
- `scripts/check-budget.mjs` — measured ceilings recorded with the build; see
  `docs/PERFORMANCE.md`.

## Voice

The local bake contains **749 clips / 9,583,463 B** (9,358.9 KiB), **63 net-new**
over beta.46's 686. Families: **pip 486, momo 178, creature 45, narrator 40**
(+62 pip, +1 narrator). The new lines are one clip each. No new line falls
through to a device voice; the voice tests check every authored Library line.

The four earlier phonics success lines that printed bare letters ("H!", "x")
were found while reviewing the script and now name the sound. A regression test
rejects bare letter names in phonics successes.

## Browser playtests

The cloud browser is software-rendered and plays clips at roughly 2–3 fps, so
the repeat runs muted clip playback (`voice.enabled = false`) and stepped the
page turns through the game's own update/advance path. Voice coverage is tested
separately; **no human heard these lines**.

| Input | Result |
|---|---|
| Keyboard | Walked the hub to the Library without a teleport. 27 pages, a deliberate wrong **l** kept its page, then solved. Four-chip HUD only, 0 console errors. A second in-place reopen after the solved state re-armed page 1 and accepted **e**. |
| Mouse | 27 pages, solved, 0 console errors. |
| Controller | 27 pages, solved, 0 console errors. The real `input.pollGamepad` was forced because no controller is attached to the cloud runner. |
| Touch | 27 pages, solved, 0 console errors. |

Layout at 390×844: no horizontal overflow; bubble 359×86; four chips; focus
returned to the body. The keyboard run also read the wrong-answer bubble and
confirmed progress stayed at the same page.

The Library's front draw-call frame could not be measured: a single
software-WebGL frame at the Library stalls headless Chromium, and the attempts
timed out. **No Library draw number is claimed.** The CI gate's play frame is
**754** (peak 754), intro **758**, 157,695 triangles at 1280×720; that is 146
calls under the 900 ceiling.

## Verification before release

- `npm test`: **262 tests, 262 pass, 0 fail**.
- `npm run build`: pass.
- `npm run check:budget`: JS **1,216,765 B raw / 322,655 B gzip** (1188.3 /
  316.0 KiB) against 1225 / 322 KiB; CSS 34.6 / 8.8 KiB; voice 9358.9 KiB against
  9728. The raw ceiling moved for the authored curriculum and manifest; the
  reasons are in `scripts/check-budget.mjs` and `docs/PERFORMANCE.md`.
- CI smoke: `state: play`, zone meadow, **754/754** draw calls, 157,695
  triangles, no console errors, PASS.
- Clean-download of both beta.47 packages, asset hashes and the beta.46 control
  are recorded after the release below.

## Open gaps

- **No human listening pass.** The 63 new clips, especially **ck, ss, ff, ch,
  th, ng**, the sight words and the number phrasing, still need ears.
- **No child playtest.** The acceptance for B-18 is a child completing pages
  with captions off and no reading. Browser automation cannot establish it.
- **No physical Android or Windows hardware.** The APK and portable Windows
  package are built and inspected, not launched on a device.
- **Pause/reopen on Escape is not verified in the cloud browser.** Headless
  Chromium crashes on a real pointer-lock exit; the playtest stubs pointer lock.
  The in-place second use was verified without reloading a save.
- **Library front draw calls are unmeasured** for the software-renderer reason
  above. The smoke play frame is measured at 754.
