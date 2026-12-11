# 175 — the first pass of the story, measured

Piece 175, 11 December 2026, branch `godot-development`, started at HEAD
`6a7d358` (tree clean, suite 64/64 green). Spine: the attached
`starlight-story.md`. No movement, jump, glide, pad or camera number changed.
No folder or zip under `godot/build/` was touched.

## What the child gets

1. **A 45-second opening.** Black, wind, one star, Moss speaks, then the child
   stands at the Meadow edge with the controls. The schedule:
   `story-open-one` at 0.6 s and `story-open-two` at 4.0 s play over a black
   cover (a `CanvasLayer` with a full-screen `ColorRect` and one `✦`), the cover
   lifts from 4.9 s to 6.4 s, and the pre-control beat ends at 7.0 s. Then
   `story-open-three`, `-four` and `-five` and the first-lantern line play on
   the same one channel while the child can already move. The cover is lifted
   by the clock, not by a voice, and any input skips the beat.
2. **One dark lantern per zone**, beside the way out, built by
   `godot/world/adventure/zone_lantern.gd` from the same pieces as the Meadow's
   chapter-2 lantern. Aim and hold the zap for 1.1 s and it catches. Lighting it
   writes `lantern-<zone>` and `lantern_ways[<next zone>]`, and
   `AdventureSave.island_unlocked` honours that key beside the star order, so the
   next zone's arch in the Meadow loses its thicket and opens.
3. **One line per zone on relight and one on leaving**, from Moss, Tally or the
   Paper Boat. The Eater is only a low hum under the wind (-26 dB), never seen.

## The lines, where each one plays

| id | voice | words | plays |
| --- | --- | --- | --- |
| `story-open-one` | af_heart (Moss) | 10 | Black cover, 0.6 s: "You came. Good. We did not think anyone would come." |
| `story-open-two` | af_heart (Moss) | 8 | Black cover, 4.0 s: "The lanterns are going out. One by one." |
| `story-open-three` | af_heart (Moss) | 12 | 7.0 s, first frame of control: "The way north is shut. The first lantern is past the market." |
| `story-open-four` | af_heart (Moss) | 9 | Queued behind it: "Light it and the path opens. That is all." |
| `story-open-five` | af_heart (Moss) | 9 | Queued behind it: "Take what the light leaves. You will need it." |
| `story-first-wick` | af_heart (Moss) | 12 | The opening's own ask, after the four above: "The first lantern is dark. Its wick hides in the Grove storybook." |
| `moss-light-meadow` | af_heart (Moss) | 9 | Meadow lantern catches: "One lantern back. The Grove way is open now." |
| `moss-light-grove` | af_heart (Moss) | 11 | Grove lantern catches |
| `tally-light-falls` | af_bella (Tally) | 9 | Falls lantern catches: "You lit it. Hm. The mill can turn tonight." |
| `tally-light-peaks` | af_bella (Tally) | 10 | Peaks lantern catches |
| `boat-light-words` | bm_lewis (Paper Boat) | 10 | Words lantern catches |
| `boat-light-cove` | bm_lewis (Paper Boat) | 10 | Cove lantern catches |
| `moss-light-hollow` | af_heart (Moss) | 12 | Hollow lantern catches: "The Hollow is lit. Listen. The wind has a hum in it." |
| `moss-leave-meadow` | af_heart (Moss) | 6 | First time the child leaves the lit Meadow |
| `moss-leave-grove` | af_heart (Moss) | 9 | First time the child leaves the lit Grove |
| `tally-leave-falls` | af_bella (Tally) | 10 | First time the child leaves the lit Falls |
| `tally-leave-peaks` | af_bella (Tally) | 10 | First time the child leaves the lit Peaks |
| `boat-leave-words` | bm_lewis (Paper Boat) | 9 | First time the child leaves the lit Words |
| `boat-leave-cove` | bm_lewis (Paper Boat) | 8 | First time the child leaves the lit Cove |

Every line is 12 words or fewer. The leaving line runs once per zone, on the
first departure after that zone's lantern is lit, and replaces the arrival's
guide line on that one travel.

## What the light does, measured

Probe `godot/tools/qa/qa_175_story.gd`, one run on the Meadow lantern:

```
STORY before lit=0 fog=0.000350 ambient=0.550 hum=-26.0 unlocked_grove=false
STORY_NIGHT zone=meadow hour=dawn lit=1 fog=0.000329 ambient=0.572
STORY after  lit=1 fog=0.000329 ambient=0.572 hum=-68.6 unlocked_grove=true line=["moss-light-meadow"]
```

- Fog density **0.000350 → 0.000329** (-6.0%); ambient light energy
  **0.550 → 0.572** (+4.0%). The arithmetic lives in `island_hour.apply_hour`
  and is recomputed from the save each time (`1 - 0.06 × lit`, `1 + 0.04 × lit`),
  so it never stacks and survives an hour change. Seven lanterns give -42% fog
  and +28% ambient at most (`fog_far` is floored at 0.55).
- The Eater hum **-26.0 → -68.6 dB** in 2.2 s, then to its floor of -80.
- `lantern_ways["grove"]` is written, `island_unlocked("grove")` flips from
  false to true, and a reloaded save keeps both.

## Voice bake

19 new clips, `scripts/bake-godot-voice.mjs` (Kokoro-82M, CPU, Vorbis 48 kHz
mono `-q:a 4`), ids listed in `godot/tools/voice/extra_lines.json` and
`godot/tools/voice/manifest.json`, ids added to
`godot/assets/adventure_voice/preload.txt`.

- Baked level was **-24.16 to -20.85 LUFS**; one fixed gain pass
  (`normalise_voice.mjs`, +4.85 to +8.16 dB) and a second small pass
  (+0.09 to +1.67 dB, ceiling -2.5 dBFS) brought every clip to the target.
- Final (`build/qa/175/voice-final.txt`): **19 of 19 in band -17..-15 LUFS**,
  quietest `boat-leave-cove` **-16.86**, loudest `story-open-one` **-15.99**;
  highest true peak **-2.28 dBTP** (`boat-leave-cove`); all 19 at or under the
  **-2.0 dBTP** ceiling.
- `story-open-three` needed one extra limiter-only pass (true peak -1.90).
- Whole library re-measured in the same run: 852 files, 831 in band before this
  piece's gains; the only two left out are the same two 161 named
  (`loot-line-0f555435` -17.07, `number-word-bec9703f` -17.23). They are not
  touched here.

## Replaced lines

The old cold open contradicted the spine, so it was replaced, not kept:

| removed | why |
| --- | --- |
| `opening-cold-open-ahem` ("Ahem. ... Tree? Did you just snore at me?") | A joke about a snoring tree, not the lanterns going out; it also put Honey, who is not in the spine's cast, in the opening. |
| `opening-cold-open-sunbeams` ("Right. Sunbeams first. Manners later.") | Told the child to do sunbeams, not to light the first lantern. |
| `opening-cinematic-one/-two/-three` (the old three-line history) | A lore dump at 13.4 s before control, and it said the tree's glow faded, not that lanterns are going out one by one. |
| `opening-lantern-ask` (23 words, "See the dark lantern over the Words glade? ...") | Over the 12-word limit; replaced by `story-first-wick`. |

Their `.ogg` files are still in the pack (nothing else loads them); removing
them is a later cleanup.

## Probe result

`qa_175_story`: **20 checks, 1 failure**.

- Held: one lantern per zone (7); every story line 12 words or fewer; all 19
  clips load from the pack; the Meadow lantern starts dark; the hum runs at
  -26 dB; lighting writes `lantern-meadow` and `lantern_ways[grove]`; the Grove
  way opens; fog thins; ambient lifts; the hum drops; the owner speaks; the
  leaving line exists and runs once; a save round trip keeps the flag, the way
  and the key.
- **Failed: "Control arrives within 10 s of play (17,509 ms)".** The cinematic
  is now 7.0 s (it was 22.4 s of schedule); the other **11,300 ms** is the
  pre-existing first-view warm sweep (`PERF control total=17509 veil=11300`).
  Three runs read 17,780 / 17,531 / 17,509 ms with `veil` 11,565 / 11,330 /
  11,300 ms, so the warm-up, not the story, is what misses the target. The
  10-second target is **not met**; the fix belongs to the warm-up, which this
  piece did not touch.

## Suite

Both runs were started from `godot/` with
`powershell -NoProfile -ExecutionPolicy Bypass -File tools/qa/windows/qa.ps1
-Out build/qa/175-suiteN`. **This section is corrected by piece 176**: both runs
went on after the turn ended and wrote **all 64 entries**, and **both were red**
on one script. The PowerShell summary line was lost with the killed turn, so the
verdict is read from the logs themselves:

- `build/qa/175-suite1`: 64 log files, **3,012 PASS lines, 0 `ERROR: FAIL`**
  lines, and `Opening smoke: 4 failure(s)` — **SUITE FAILED on `opening_smoke`**.
- `build/qa/175-suite2`: 64 log files, **3,012 PASS lines, 0 `ERROR: FAIL`**
  lines, and the same `Opening smoke: 4 failure(s)` — **SUITE FAILED on
  `opening_smoke`**.

The four red checks were the old cold open: the test still asserted the snoring
tree, the two removed jokes and the three-line history. Piece 176 updated the
test to the new opening and the same test now reports **0 failures** (headless,
`Opening smoke: 0 failure(s)`). Earlier text here claimed "12 summaries, 265
checks, 0 failures" for a first fifth of each run; that was read mid-run and is
wrong, and this correction replaces it.

## Not proven

- Nobody has played the lantern verb by hand: the probe calls `_pay()` directly.
  The hold itself is the Meadow chapter-2 verb, unchanged, but a hand, a pad and
  a touch screen have not lit a zone lantern.
- No child has read or heard the lines. The loudness numbers are measured; the
  words being understood by a 7-year-old is not.
- The Eater hum was measured at its bus, not by ear, and its spectrum was not
  analysed in the mix.
- The black cover, the star and the fade were not photographed; no still of the
  opening exists.
- The Hollow lantern and the six later zones after the first were not walked in
  this piece: the loop was proven once, on the Meadow lantern, plus the save
  round trip. The other six lanterns share the same class and the same save
  path, but no probe lit them.
- The 45-second opening is a schedule, not a watched clip: what it sounds and
  looks like on a real launch is not measured beyond time-to-control.
