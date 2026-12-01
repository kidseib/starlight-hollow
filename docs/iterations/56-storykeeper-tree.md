# Iteration 56 — The Storykeeper's Tree (B-18)

Release: [0.1.5-beta.46](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.46) · run 46543701930 · target `7ebbb716c2ed5f710226e48e63fa71f487e49671`.

## What B-18 asked for

`docs/BACKLOG.md` names the next task as **B-18, curriculum coverage: sets 4–7,
sight words, bonds to 20, place value**, with the acceptance line
“`docs/CURRICULUM.md` fully covered.” The implementation is a first playable
coverage slice, not a claim that every grapheme in sets 4–7 and every sight word
is now taught:

| Page | Curriculum | Answer |
|---|---|---|
| 1 | Set 4, /h/ | h |
| 2 | Set 5, ll | ll |
| 3 | Set 6, x = /ks/ | x |
| 4 | Set 7, sh | sh |
| 5 | Sight word | the |
| 6 | Sight word | and |
| 7 | Bond to 20 | 10 + 10 |
| 8 | Bond to 20 | 12 + 8 |
| 9 | Place value | 1 ten + 4 ones = 14 |

Sets 4–7 are represented by one grapheme each; `lesson.js` says so explicitly.
The full grapheme/sight-word breadth remains a follow-up, and is recorded as
unfinished in `HANDOFF.md` and `docs/BACKLOG.md`.

## What the child does

The Storykeeper's Tree is the fourth puzzle in Storysong Glade
(`words-story`, kind `lesson`, mechanism `story-tree`). Its standing storybook
shows one page: an ear for a sound question or a book for a word question, a
painted bond frame or a ten-and-ones bundle for a number question. Four fixed
stone slots hold the current page's four choices; their painted glyphs and
spoken labels change with the page.

The child aims the reticle and presses the same fire input used everywhere:
keyboard Enter/Space or E, mouse click, controller A/RT, or the touch zap. A
correct page turns, lights one lantern, speaks a whole-sentence success line and
shows the next page. A wrong page speaks its correction, keeps every lit lantern,
never takes a sparkle and can be retried forever. Three misses narrow the
currently wrong choices; the answer is never dimmed.

The final page turns the book to a star, lights all nine lanterns and gives the
whole tree its solved glow. Progress is saved per page, is monotonic, and a
solved tree stays solved. The four-chip HUD, saves, offline mode, no-ads,
no-accounts and privacy rules are unchanged.

## Voice

One baked Kokoro clip per utterance, no runtime TTS and no paid service. The
library is **686 clips / 8,871,678 B** locally, 41,218 B under the unchanged
8.5 MiB ceiling; the shipped packages were measured separately (below). The
net manifest change is **31 clips** from beta.45's 655, including:

- nine page questions: `puzzle-round-182e773e`, `af303873`, `25ceaba0`,
  `3ef1faed`, `974a99b3`, `e94a89cf`, `14848f2d`, `91315a99`, `e07c002b`;
- nine page successes: `puzzle-success-31acadb1`, `2cdbd35c`, `aa75ceb0`,
  `44556cee`, `2e4c7fba`, `c94421d5`, `3c31cb23`, `9ac05b0d`, `99a3917b`;
- the story instruction, hint, success and correction
  (`puzzle-instruction-f9f33b0d`, `puzzle-hint-260ae0a7`,
  `puzzle-success-7ca335f8`, `puzzle-wrong-5b17998a`);
- the travel invitation, `travel-puzzle-ceb97a27`;
- four new first-page choice sounds (`puzzle-choice-706a483d`, `80c3d7b3`,
  `5a9213b1`, `a44b3377`);
- six whole-word sight-word clips (`sight-word-bbccdf2e`, `cffa50a3`,
  `8af56de6`, `3d637fc6`, `3ece1471`, `1ec558a6`).

**Found while reviewing the baked script before release:** the travel template
already adds “Follow Pip to `<title>`.”, and the story's travel field repeated
the whole sentence. The baked line said “Follow Pip to The Storykeeper's Tree.
Follow Pip to the Storykeeper's Tree. Its pages are waiting.” The travel field
is now only “Its pages are waiting.”, a new regression test asserts the assembled
sentence names Pip once and the tree once, and the changed clip was rebaked
(`voice:check`: all 686 current). This was not heard in the browser; it was
caught from the generated text.

**Nobody has listened to any clip.** The 31 net-new B-18 clips, especially the
nine questions and nine successes, need the user's ear for pronunciation,
pacing and the /ks/, ll, sh and sight-word readings. A count proves presence,
not quality.

## Browser playtest

A production build was driven through the real DOM and input handlers at
1280×720 and 390×844. The keyboard session walked from the title through the
meadow and home portal to Storysong Glade on foot, entered the words zone and
walked to the tree; later sessions replayed the full nine pages on the same
resumed session. The tree was completed on all four input paths:

- **Keyboard:** all nine pages with real key events; one deliberate wrong answer
  on page 2 left progress at 1, then the retry completed the page.
- **Mouse:** all nine pages with real `page.mouse.down/up` clicks after aiming;
  device reported `mouse`.
- **Controller:** all nine pages through an injected real `navigator.getGamepads`
  pad and `Input.pollGamepad`; the RT edge was pressed and released for each
  answer; device reported `gamepad`.
- **Touchscreen:** all nine pages through real `pointerdown/pointerup` events on
  `#touch-zap`; device reported `touch`. The thumb pad and drag-look path are
  unchanged from the established touch build; this pass proved the zap path.

After the first completion the tree was replayed from a reset in place three
times (mouse, controller, touch), so the second-consecutive-use path was
exercised. Escape opened the pause panel and Continue resumed with the solved
tree intact, `BODY` focus and the same bubble. During the play session a stale
caption overwrote the next page's hint; the fix bumps `puzzleRetryEpoch` on every
correct page, and the keyboard retest observed the new page's caption instead.

A second re-entry probe found that a half-finished tree showed page one's stones
while the answer logic expected the saved page. The site now tracks its painted
round and `_updatePuzzles` repaints only when the saved page differs. The same
retest answered page one, walked away, returned and found page two's stones
(`ck, ss, ff, ll`) still on progress **1**. The delayed page invitation also
checks progress before it speaks, so an old question cannot replace the current
caption.

At 390×844 the DOM held exactly four HUD chips. Their rows were measured at
y=18/70.8/122, with no overlap; the goal chip wrapped inside the viewport. The
bubble measured 632.3–826.0 px in an 844 px viewport, fully visible, and the
document did not scroll horizontally (`scrollWidth` 390). The console showed
only the browser's WebGL `ReadPixels` performance warnings; no game exception.
The phone screenshot was reviewed during the pass and then removed with the
other scratch captures so the release tree stayed clean; the measurements above
are the durable record.

The three device-path replays used temporarily skipped rendering
(`renderer.render = () => {}`) because this cloud browser is software-rendered
at 2–3 fps; game logic, voice sequencing and the real input handlers still ran.
The keyboard session and the phone layout run were rendered. This is not a
substitute for a physical controller, touchscreen or phone.

## Frame measurements and the beta.45 correction

Iteration 54's method was a fresh save in a production build at **1280×720**:
sample the title for 45 animation frames before Play (median and peak), then
sample the first-person play frame for 150 frames after the camera reaches the
player. On this release tree that measured:

- title **758** draw calls (median; peak 758; all 45 samples 758), **157,703**
  triangles;
- play **754** (median; peak 754; all 150 samples 754), **157,695** triangles;
- the solved Storykeeper's Tree view **842** calls, 58 below the unchanged
  900-call smoke ceiling, after the story site was reduced from 932 calls to 37
  site meshes.

The beta.45 figures of title **467** / play **466** do not reproduce at
1280×720 under that method. A 390×844 sample measured 280 calls, so the old pair
was neither the documented desktop frame nor the portrait frame; the original
sampling point cannot be recovered from the notes. The corrected 758/754 figures
are now carried in `docs/PERFORMANCE.md`; the old pair is explicitly withdrawn
there rather than carried forward.

## Tests and budget

`npm test` on this tree: **251 tests, 251 pass, 0 fail** (beta.45: 241). The
ten B-18 tests cover the nine-page structure, correctness of every numeric page,
monotonic progress, current-page narrowing, the real aim-and-zap wiring, dynamic
story art and glyphs, baked speech for every line, and the travel-sentence
regression.

Local production build with the full 686-clip manifest:
**1,191,001 B raw / 318,637 B gzip**. Raw is **12,199 B** inside the unchanged
1,175 kB (1,203,200 B) ceiling. Gzip moves from 309 kB to **314 kB
(321,536 B)** with **2,899 B** local headroom; the story copy and lesson data
are the cause and are recorded in `scripts/check-budget.mjs` and
`docs/PERFORMANCE.md`. CSS is 35,453 B raw / 8,990 B gzip against 60/20 kB. The
baked voice library is **8,871,678 B**, **41,218 B** inside the unchanged
8.5 MiB ceiling.

## Release and clean-download proof

Run [46543701930](https://github.com/kidseib/starlight-hollow/actions/runs/46543701930)
was dispatched after the source commit was on `main`. Every job was read
individually and succeeded: **Decide version**, **Tests and web build**,
**Android APK**, **Windows package**, **Boot and play smoke test**, and
**Publish prerelease**. It created exactly one prerelease, `v0.1.5-beta.46`, at
`7ebbb716c2ed5f710226e48e63fa71f487e49671`, published 2026-12-01T01:25:53Z.
The web job passed **251 tests, 0 fail**, the production build and the bundle
check; the smoke gate pressed Play and rejected any console error or failed
request. Fresh downloads from the published release, in a new directory:

```text
fdea9edccfab3a31fce53342ec1e82d7c527b2ce892077475ca905e9ff56894b  Starlight-Hollow-Android-0.1.5-beta.46.apk
db3940f2def16985fed47a08a93ca29c80c178cf2ce7dad7bf11084fe34a9bec  Starlight-Hollow-Windows-x64.zip
both OK against SHA256SUMS.txt
```

The APK is 13,553,912 B; the Windows ZIP is 240,739,659 B; the checksum file is
208 B. Unpacking the APK and the Windows portable's `app.asar`:

| Measure | APK | Windows asar | Ceiling | APK headroom | Windows headroom |
| --- | ---: | ---: | ---: | ---: | ---: |
| JavaScript | 1,191,359 B | 1,191,361 B | 1,203,200 B | 11,841 B | 11,839 B |
| JavaScript, gzip -9 | 317,744 B | 317,687 B | 321,536 B | 3,792 B | 3,849 B |
| CSS | 35,453 B | 35,453 B | 61,440 B | 25,987 B | 25,987 B |
| CSS, gzip -9 | 8,950 B | 8,950 B | 20,480 B | 11,530 B | 11,530 B |
| Voice clips | 686 | 686 | — | — | — |
| Voice bytes | 8,878,478 B | 8,875,626 B | 8,912,896 B | 34,418 B | 37,270 B |

The two packages were baked independently: APK pip 424, momo 178, creature 45,
narrator 39; Windows has the same families and counts. beta.45 was pip 394,
momo 178, creature 45, narrator 38, so the 31 net-new B-18 clips are 30 Pip
lines and one narrator line. Both packages carry all 33 B-18-related clip ids,
including the six sight-word clips, the nine page questions, the nine page
successes, the instruction/hint/success/correction set and the repaired travel
clip. Both HTML shells carry the four chip ids (`chip-sparkles`,
`chip-discoveries`, `chip-tool`, `chip-goal`), and both minified JavaScript
bundles carry identical counts for the preserved markers: `sky-writer` 1,
`peaks-trace` 1, `The Sky Writer` 4, `rhythm-glade` 2, `words-rhythm` 1,
`rhythm-flower-head` 1, `The Clapping Glade` 4, `Starberry` 40,
`Starlight Hollow` 5, `peaks-bridge` 1, `measure-bridge` 2, `zapShopJar` 2,
`shop-jar` 11, `pay-bowl` 1, `shop-items` 1, `title-screen` 1, `play-btn` 2,
`goal-pips` 2, `chip-sparkles` 2, `chip-discoveries` 1, `chip-tool` 1,
`buildPads` 2, `"pad"` 3, `getGamepads` 6, `hub-lantern-static` 1,
`hub-flag-static` 1 and `hub-treeline-static` 1. The B-18 markers themselves
are `words-story` 1, `story-tree` 2, `story-tree-static` 1 and
`The Storykeeper's Tree` 4 in both bundles; beta.45 has 0 of each.

Control, downloaded and unpacked the same way:

| Measure | beta.45 APK | beta.46 APK | Delta | beta.45 Windows | beta.46 Windows | Delta |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| JavaScript | 1,167,342 B | 1,191,359 B | +24,017 B | 1,167,347 B | 1,191,361 B | +24,014 B |
| JavaScript gzip -9 | 311,736 B | 317,744 B | +6,008 B | 311,684 B | 317,687 B | +6,003 B |
| CSS | 35,453 B | 35,453 B | 0 B | 35,453 B | 35,453 B | 0 B |
| CSS gzip -9 | 8,950 B | 8,950 B | 0 B | 8,950 B | 8,950 B | 0 B |
| Voice clips | 655 | 686 | +31 | 655 | 686 | +31 |
| Voice bytes | 8,552,118 B | 8,878,478 B | +326,360 B | 8,549,294 B | 8,875,626 B | +326,332 B |

The local build's 1,191,001 B / 318,637 B gzip and the manifest's 8,867,634 B
for 686 entries differ slightly from the packages because CI and the Windows
job bake and hash their own copies. The clean-download figures above are the
authoritative shipped bytes; the local numbers show the budget was checked
before packaging. The smoke run's own frame was 755 calls (peak 755), intro 759,
157,697 triangles at 1280×720; this is one call above the keyboard play
measurement below and still 145 below the 900 gate.

## Standing gaps

- Nobody has listened to any clip; the 31 net-new B-18 clips are the first
  listening priority.
- No child has played B-18, and B-07/B-08 child-comprehension acceptance is
  still unproven.
- No Android phone/tablet or Windows PC hardware run; no physical controller or
  touchscreen.
- B-18 covers one grapheme from each of sets 4–7, two sight words, two bonds and
  one place-value page. Full grapheme and sight-word breadth is not complete;
  it is named as follow-up work rather than claimed.
- The device-path replays skipped rendering; only the keyboard and phone-layout
  runs were rendered in the cloud browser.
