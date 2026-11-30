# Iteration 49 — the title teaches by showing, and Pip says it out loud

Release: [0.1.5-beta.38](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.38)
(run 46382423202, all six jobs read individually as success). The task
`HANDOFF.md` named: **B-07, the guided title demo.**

## What was built

The title used to explain itself with a card of key names. A child who cannot
read could not use it, and the one action that matters — pressing Play — was a
button the same size as everything else.

Now the title **demonstrates** the first minute:

- `src/ui/titleDemo.js` is new. `cueAt()` maps a looping six-second timeline to
  the three poses a first minute needs — **walk** (0–1 s), **look** (1–2 s),
  **zap** (2–3 s) — then rests for three seconds and starts again. The timing is
  pure data; `TitleDemo` only turns it into a CSS class on the stage.
- `index.html` replaces the `.controls-card` with `#demo-stage`: a patch of
  meadow, Pip drawn as an inline SVG chick (cream body, ink outline, gold tuft,
  blush, orange beak and feet), a round movement pad on the left, a big eye on
  the right, and the whisk gadget that appears in the zap pose. Both pictograms
  stay visible at 40% so all three things are on screen; the pose being shown
  brightens and moves. During the rest, a bouncing arrow points at Play.
- `src/style.css` gives the stage its poses: Pip steps and bobs for walk, the
  pad's stick tilts, the eye's pupil sweeps and Pip's head tilts for look, the
  whisk lifts and a star pops for zap. Calm motion still shows every pose with
  the movement removed. The Play button is now the one giant thing on the
  screen: measured **433 × 114 px** at the browser's 1600 px window, a pulsing
  gold slab with a ▶ and the word, kept below the demonstration.
- `src/dialogue.js` gains four Pip lines, all baked by the approved Kokoro
  pipeline: `title-walk` “Look! This is how I walk.”, `title-look` “And this is
  how I look around.”, `title-zap` “This is my whisk. Zap! It tickles.”, and
  `title-play` “When you are ready, press the big glowing button. I will wait
  right here.” The voice script is now **608 lines**.
- `src/main.js` runs the loop on the title, then on the **first gesture** —
  a pointerdown anywhere but Play, any key, or a gamepad A/Start edge — unlocks
  audio and has Pip narrate the same three poses, each pose held while its line
  plays (`voice.say(..., { onEnd })` chained with a 60 ms breath) and a six-second
  floor timer so a dead speech engine can never freeze the demonstration. After
  the invitation, the rest pose holds for four seconds before the silent loop
  resumes.
- **Every input path reaches Play**: mouse click, tap, Enter/Space, W A S D, the
  arrow keys, and a controller's A or Start. `M` (mute), `R` (say it again) and
  `Tab` never start the game. `startKey()` also accepts events that carry a
  `key` but no physical `code` — the cloud browser's real Enter key is one of
  them, and that omission broke the button in this iteration's first playtest.

No aim-and-press, progression, save, reward, adaptive or world-state code was
touched; the title screen is the only surface changed.

## Played in a browser

A Chromium build (Vite dev server, cloud browser) was driven through the real
input path:

- On load the stage cycled `is-walk` → `is-look` → `is-zap` (read from the live
  DOM over ~6 s; the virtualised browser renders at ~2 fps, so the six-second
  loop advances slowly there and is not evidence of frame rate).
- A real keypress (`t`, which is not a start key) created the audio context and
  started the guided narration. Read from the page: the stage showed `is-zap`
  while `voice.lastText` was **“This is my whisk. Zap! It tickles.”**, then the
  invitation **“When you are ready, press the big glowing button. I will wait
  right here.”**, then the loop resumed at `is-walk`.
- A real mouse click on the Play button: `game.state` went `title` → `play`,
  `#title-screen` gained `hidden`, the stage's pose classes were cleared, and
  `voice.lastText` became the first intro line, **“Storysong Glade! The words up
  here sing when you say them. Listen!”** — the game, not the title, was talking.
- A real Enter key did **not** start the game on the first try. The page reported
  `{ code: "", key: "Enter" }`; `startKey()` only looked at `event.code`. Fixed
  to accept `event.key` as well, with a test.
- The playtest also exposed that a start key narrated first and started second,
  so Pip's first word was cut off by the intro. Fixed: a start key now goes
  straight in, and only a non-start gesture greets.
- The gate then caught the next fault. Run 194 stopped at the boot-and-play smoke
  test with `page.click: Timeout 30000ms exceeded`: the new giant Play pulsed
  with a CSS transform, so Playwright's stability check never saw the button hold
  still. Reproduced against the dev build with a plain Playwright
  `page.click('#play-btn')`, which hung, then fixed by pulsing a glow
  (`box-shadow` and `brightness`) instead of moving the box. Re-checked: the same
  `page.click` returns and `game.state` becomes `play`. The same fault would have
  made a wobbly target for a child's finger.
- Because of those two finds this release was built three times: run 192 was
  cancelled before its publish job, run 194 failed at the smoke gate, and each
  time the version-only commit was reverted and the fix landed. No tag or release
  existed until run 46382423202 passed all six jobs. Nothing was deleted or
  retagged.

The screenshot kept outside the repository (`49-title-demo-v2.png`) shows the
final title: Pip between the pad and the eye, the giant Play below, and the
grown-up line beneath it.

## Measured

| | before (beta.37) | after (beta.38) |
| --- | --- | --- |
| graded play frame | 757 | **756** |
| title frame | 761 | **760** |
| margin under 900 | 143 | **144** |
| tests | 189 | **199** (10 new in `tests/title-demo.test.js`) |
| voice script | 604 lines | **608 lines** |
| clips per package | 604 | **608** |
| bundle, CI budget | 1,071.2 kB raw / 286.0 kB gzip | **1074.7 kB raw / 287.2 kB gzip** |

Ceilings did not move: 1,100 kB raw and 300 kB gzip, the measured waiver from
iteration 46. `scripts/check-budget.mjs` and `docs/PERFORMANCE.md` are unchanged.
The smoke run measured `drawCalls` 756 (peak 756) in play and `introCalls` 760
(peak 760) on the title, 157,699 triangles, `state` play, `clickRetried` false,
and `smoke: PASS`; the publish job then re-downloaded both assets and printed
`OK` for each.

## Verified from clean downloads

`dist/` was deleted first. Both assets were downloaded into an empty directory,
checked against the published `SHA256SUMS.txt` (`sha256sum -c`, both OK) and
unpacked — the APK zip, and the Windows portable's embedded 7z plus
`resources/app.asar`.

| | APK | Windows ZIP |
| --- | --- | --- |
| clips | 608 | 608 |
| clip bytes | 7,716,139 | 7,714,874 |
| bundle JavaScript | 1,100,492 B | 1,100,490 B |
| title-demo clips | 4 | 4 |

Families in both (filename prefix, largest first): market 125, call 76, puzzle 75,
station 58, phoneme 43, creature 42, secret 26, number 21, travel 20, gift 15,
shard 12, blend 11, pip 9, arbor 8, hang 7, moon 5, hollow 5, curio 5, title 4,
praise 4, gate 4, encourage 4, tree 3, meadow 3, line 3, greeting 3, basket 3,
workshop 2, retry 2, pattern 2, loot 2, cheer 2, stone 1, pause 1, grotto 1,
goodbye 1. The two packages carry identical clip filenames.
The four new `title-` clips are present in both packages:
`title-walk.ogg` 5,674 B, `title-look.ogg` 6,341 B, `title-zap.ogg` 7,519 B,
`title-play.ogg` 12,521 B in the APK; 5,646 / 6,346 / 7,478 / 12,525 B in the
Windows asar.

Markers in the shipped bundles (APK and Windows), with beta.37 as the control:

| marker | beta.37 | beta.38 |
| --- | --- | --- |
| `title-walk` | 0 | **5** |
| `title-look` | 0 | **5** |
| `title-zap` | 0 | **5** |
| `title-play` | 0 | **5** |
| `demo-stage` | 0 | **1** |
| `is-point` | 0 | **3** |
| `chip-sparkles` | 2 | **2** |
| `mergeGeometries` | 8 | **8** |
| `falls-cairn` | 1 | **1** |

Release assets: APK 12,337,108 B; Windows ZIP 238,465,539 B; `SHA256SUMS.txt`
208 B. Control: beta.37's APK 12,302,394 B and Windows ZIP 238,415,620 B; its
packaged bundles 1,096,913 B and 1,096,915 B. The APK grew 34,714 B and the ZIP
49,919 B; the packaged bundle grew 3,579 B and the clip library 30,772 B (APK).

## Cleanup

Removed from `main` after publishing: `.github/workflows/land49.yml`,
`.github/workflows/land49fix.yml`, `.github/workflows/land49css.yml`,
`.github/workflows/land49css2.yml` and `.github/workflows/land49docs.yml`, plus
`patches/d49_00`…`d49_04` and the stale `patches/p49css`. Only `release.yml`
and `append-devlog.yml` remain. Local scratch (archives, unpacked asar, patch
fragments, `dist/`) was deleted.

## Open

**Nobody has listened to any clip.** The four new title lines are the newest
unheard audio in the game and the first thing a child hears: `title-walk`,
`title-look`, `title-zap`, `title-play`. They need the user's ear for warmth,
pacing and the word “whisk” (which is Pip's name for the zap gadget).

No child has played this. B-07's acceptance criterion — **9 of 10 children press
Play unaided** — is exactly what a browser session cannot show. No Android
hardware, no Windows hardware, no controller and no touchscreen were available;
the gamepad and touch paths are unit-tested and wired through the same start
function, not pressed on a device.
