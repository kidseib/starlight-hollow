# Iteration 46 — the Counting Cairn

Release: [0.1.5-beta.35](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.35)
(run 46338254202, all six jobs read as success). The last named task in
`HANDOFF.md`: the count-then-choose gate to twenty.

## What was built

The falls already had crossings — zap one, two, three… in order. This one asks
the other question. A cairn of worn stones stands at Tallybrook Falls; Pip says a
number and the child finds the stone carrying the number that **comes next**.
Five rounds walk fifteen to twenty: "Fifteen. Which stone comes next?", then
sixteen, seventeen, eighteen, nineteen. Each right answer lifts one slab into a
spiral stair and paints its numeral on top; at twenty the capstone lantern lights
and the stair is whole to climb.

Nothing is read. The number is spoken as a whole sentence (one baked clip per
round, not a number word stitched to a question), every stone shows a numeral and
says its own number when tapped, and a used stone stays lit as a step instead of
going back to sleep — tapping it again only repeats its number and never costs a
round. A wrong stone repeats the question, then narrows with a hint that counts up
one at a time. The single decoy is 14: close enough to look plausible beside the
teens, impossible to advance, and speakable like every other stone.

Under the hood this is the existing sequence machinery (`kind: 'next'`, a new
`number-cairn` mechanism) so the aim-and-press path, the retry lock, the
narrowing rules and the reward all behave exactly like the other stations. New
engine behaviour is small and specific: a `next` round speaks its next prompt
after a correct step, the demonstration asks the first question once Pip has
finished explaining, and a placed stone is ignored without a penalty.

## Measured

| | before (beta.33) | after (beta.35) |
| --- | --- | --- |
| graded play frame | 757 | **755** |
| title frame | 760 | **759** |
| margin under 900 | 143 | **145** |
| tests | 171 | **175** |
| voice script | 593 lines | **604 lines** |
| clips per package | 593 | **604** |
| packaged web bundle raw / gzip | 1045.0 kB / 279.5 kB | **1052.5 kB / 281.3 kB** |

The smoke gate is unchanged and still fails at 900 on the graded play frame; the
hub did not change, so its cost did not either. The new mechanism lives in the
falls and is not on the graded frame.

## The beta.34 that never existed

The first pipeline run for this iteration (46335496747) built the voice library
with the eleven new lines and then stopped at the bundle-budget gate: the baked
clip manifest (`src/voice-clips.js`, 604 entries, ~89 kB of bundle data) pushed
the shipped JavaScript to 1,053 kB against the 1,050 kB ceiling in
`scripts/check-budget.mjs`. It never published — no tag, no release, no beta.34.

That ceiling had been set at 1,050 kB in iteration 37 and was already full. The
fix is a measured waiver, not a raised limit for its own sake: the ceiling moved
to 1,100 kB with the number that forced it, and `docs/PERFORMANCE.md` carries the
same measurement in the same commit, exactly as the budget script asks. Gzip,
which is what a child's download actually pays, measured 281.3 kB against its
unchanged 300 kB.

The next release run (46338254202) was dispatched from the fix, restored the warm
voice cache, and published as **beta.35**, whose notes carry the CHANGELOG entry.

## Verified from clean downloads

Both assets of beta.35 were downloaded into an empty directory and checked against
the published `SHA256SUMS.txt` (`sha256sum -c`: both OK), then unpacked — the APK
zip, and the Windows portable's embedded 7z plus `resources/app.asar`.

| | APK | Windows ZIP |
| --- | --- | --- |
| clips | 604 | 604 |
| clip bytes | 7,685,367 | 7,681,625 |
| bundle JavaScript | 1,077,787 B | 1,077,793 B |
| bundle gzip | 288,019 B | 287,984 B |

Families in both: market 125, call 76, puzzle 75, station 58, phoneme 43,
creature 42, secret 26, number 21, travel 20, gift 15.

In both bundle scripts: `falls-cairn`, `number-cairn`, "Fifteen. Which stone comes
next", "Sixteen. Which stone comes next", next to `falls-twenty`, `cove-tide`,
`chip-discoveries`, `disc-pips`, `hub-lantern-static` and `hub-paver-static`.

Control: beta.33's own packages hold **593 clips / 7,465,794 B in the APK**,
a 1,070,091 B bundle, and neither `falls-cairn` nor `number-cairn` nor a round
prompt. The eleven new clips are exactly the difference (puzzle 65 → 75,
travel 19 → 20).

Release assets: APK 12,296,206 B; Windows ZIP 238,420,663 B; `SHA256SUMS.txt`.

## Cleanup

Removed from `main` after publishing: `patches/46a.patch.b64`,
`patches/46b.patch.b64`, `patches/46docs.py`, `patches/46wrap.py`,
`.github/workflows/ship46.yml`, `.github/workflows/docs46.yml`,
`.github/workflows/fix46.yml` and `.github/workflows/peek46.yml`. Only
`release.yml` and `append-devlog.yml` remain.

## Open

Nobody has listened to any clip. Lines that need your ear: the cairn's
instruction, hint, success and wrong line, the five round prompts ("Fifteen.
Which stone comes next?" … "Nineteen. Which stone comes next?"), and the number
words themselves — especially whether "fifteen" and "seventeen" are distinct at
speed and whether the question mark lands as a question. No child playtest, no
Android hardware run; the cairn's spiral stair has never been seen on a phone.
