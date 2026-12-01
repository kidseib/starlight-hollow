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

The Library's front frame was measured after stopping the animation loop and
rendering one frame: **119 calls / 119,574 triangles at 640×360**, and **120
calls at 800×450**, with the site ready. Both are well under the 900 ceiling.
(The earlier attempts stalled because the software-rendered loop was still
running; they were not a draw-call result.) The CI gate's meadow play frame is
**754** (peak 754), intro **758**, 157,695 triangles at 1280×720.

A **cloud-browser rendering limitation** was found while taking the Library
screenshot: this headless Chromium draws no canvas text at all, even for a
minimal `fillText('A')` page with a system font. `document.fonts` reports the
Fredoka faces as `error`; both WOFF2 files are present and served with 200 and
`font/woff2`. Vector pictures render, but letters, words and numbers do not.
That is why the screenshot shows blank stone faces and an empty speech bubble.
It is not a game defect in the bundle: a device with system fonts rasterises
these same textures, and the font files are in `dist`. **Glyph appearance and
text legibility therefore remain visually unverified in this runner**; the
data-level tests and a real hardware pass must cover it.

## Verification before release

- `npm test`: **262 tests, 262 pass, 0 fail**.
- `npm run build`: pass.
- `npm run check:budget`: JS **1,216,783 B raw / 323,559 B gzip** (1188.3 /
  316.0 KiB) against 1225 / 322 KiB; CSS 35,453 B / 8,962 B; voice 9358.9 KiB
  against 9728. The raw ceiling moved for the authored curriculum and manifest; the
  reasons are in `scripts/check-budget.mjs` and `docs/PERFORMANCE.md`.
- Smoke gate: `state: play`, zone meadow, **754/754** draw calls, 157,695
  triangles, no console errors, PASS locally; the CI **Boot and play smoke
test** job passed on the shipped commit.

## Release and clean-download proof

Run [46568921100](https://github.com/kidseib/starlight-hollow/actions/runs/46568921100)
was dispatched from `main` at `c3db612`; the version commit is
`758add40c41ec43d16e06d5017788e136da49819`. Every job was read individually
and succeeded:

| Job | Started → completed (UTC) | Result |
|---|---|---|
| Decide version | 03:29:47 → 03:30:00 | success |
| Tests and web build | 03:30:03 → 04:36:53 | success |
| Windows package | 03:30:03 → 04:06:39 | success |
| Android APK | 03:30:03 → 04:17:17 | success |
| Boot and play smoke test | 04:36:56 → 04:39:38 | success |
| Publish prerelease | 04:39:41 → 04:40:18 | success |

It created exactly one prerelease,
[v0.1.5-beta.47](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.47),
at `758add4`, published **2026-12-01T04:39:56Z**, not a draft. The tag list has
no second beta.47; beta.46 remains the previous release. The test job's full
suite, sentence-coverage check, production build and bundle check all passed;
its locally recorded count before packaging was **262 tests, 262 pass, 0 fail**.

Fresh downloads from the published release, in a new directory:

```text
e208e1c4df225a67527f6ccfbb4eefeae62c7a1cf0173e0f8ea702dc86858fcf  Starlight-Hollow-Android-0.1.5-beta.47.apk
f59a7e14cd4afe81f3910689b5e1dad206ca79a613c1566e7cca4108cfff846b  Starlight-Hollow-Windows-x64.zip
both OK against SHA256SUMS.txt (208 B)
```

The APK is **14,281,184 B**; the Windows ZIP is **242,159,912 B**; the
checksum file is **208 B**. The APK expands to 1,196 files / 20,574,122 B. The
Windows ZIP holds three files (portable exe, setup exe, START-HERE) / 242,160,668
B; the portable's `app.asar` is 23,340,971 B. Unpacking the APK and that asar:

| Measure | beta.46 APK | beta.47 APK | Delta | beta.46 asar | beta.47 asar | Delta |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| JavaScript | 1,191,359 B | 1,216,779 B | +25,420 B | 1,191,361 B | 1,216,778 B | +25,417 B |
| JavaScript gzip level 9 | 318,702 B | 323,483 B | +4,781 B | 318,676 B | 323,481 B | +4,805 B |
| CSS | 35,453 B | 35,453 B | 0 B | 35,453 B | 35,453 B | 0 B |
| CSS gzip level 9 | 8,962 B | 8,962 B | 0 B | 8,962 B | 8,962 B | 0 B |
| Voice clips | 686 | 749 | +63 | 686 | 749 | +63 |
| Voice bytes | 8,878,478 B | 9,583,883 B | +705,405 B | 8,875,626 B | 9,581,242 B | +705,616 B |

The gzip column is **Node `zlib.gzipSync({level: 9})`**, the method
`scripts/check-budget.mjs` uses. Iteration 56's 317,744 B was measured with the
`gzip -9` command, which produces a 958 B smaller stream on the same beta.46
file; both beta.46 packages were re-downloaded and re-measured here so the
control uses one method. Against the measured **1,254,400 B raw / 329,728 B
gzip** ceilings, the shipped APK has **37,621 B / 6,245 B** of headroom and the
Windows asar **37,622 B / 6,247 B**. CSS has 25,987 B / 11,518 B of headroom
against 61,440 / 20,480. The **9,961,472 B** voice ceiling leaves **377,589 B**
(APK) and **380,230 B** (Windows).

Both packages carry the same family counts: **pip 486, momo 178, creature 45,
narrator 40**. beta.46 was pip 424, momo 178, creature 45, narrator 39, so the
net change is +62 Pip and +1 narrator. The filenames show **70 new clips against
7 removed**: 27 page questions, 32 success lines (the page successes, book
endings and four re-baked bare-letter corrections), the instruction and hint,
two new standalone sight-word clips, the travel invitation, two wrong-answer
lines, a call-site line and the three page-choice prompts renamed from
`phoneme`. That is **63 net new** and one clip per utterance.

Both minified bundles carry `words-library` **1** and
`The Storykeeper's Library` **4**; beta.46 has **0** of each. `story-tree` is
3 (was 2), `story-tree-static` 1 (unchanged), `The Storykeeper's Tree` 4
(unchanged), `words-story` 1 (unchanged). The preserved markers are identical
in both betas: `sky-writer` 1, `words-rhythm` 1, `rhythm-glade` 2,
`The Clapping Glade` 4, `The Sky Writer` 4, `title-screen` 1 and `play-btn` 2.
Both APK HTML shells carry the four chip ids (`chip-sparkles`,
`chip-discoveries`, `chip-tool`, `chip-goal`).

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
- **Canvas text does not render in the cloud browser.** The Library screenshot
  cannot show stone glyphs or bubble text; a minimal system-font canvas also
  draws nothing. Font files are present and served. A hardware or child session
  must confirm the letters, words and numbers look right. Library front draw
  calls are measured at **119/120**.
