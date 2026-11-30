# Iteration 45 — the Whispering Tide Pool

Release: [0.1.5-beta.33](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.33).
The third blending word is playable at Pebblecount Cove; the run id and the
clean-download clip counts are recorded in `DEVELOPMENT_LOG.md`.

## What was built

Three sounds, three shells, one very sleepy pool. The child hears fff — ih — shh,
zaps the shells in that order, and the water rises with each sound. When *fish*
is whole the pool brims over, a small orange fish rises and swims a slow circle,
and drops fall back into the basin. The reward is the place itself waking up,
plus the usual sparkles and banner.

This is also the first word with a digraph. `sh` is two letters and one sound,
so a child who has already built *sun* and *cat* meets a new idea by listening
rather than reading. The sound pack already had `sh` as one of the 44 phonemes;
the word bank gained a `DIGRAPH_WORDS` list next to the pure CVC words so the
"three letters, three sounds" invariant of the CVC bank stays true and tested.

Same rules as the other two gates: exact phonemes, a decoy (`p`) that can never
advance a step, forward-only progress, a spoken demonstration after the
instruction, a hint that repeats the sounds, and the shared aim-and-press input
path for keyboard, mouse, controller and touch. No reading is needed to start.

## Measured

| | before (beta.31) | after (beta.33) |
| --- | --- | --- |
| graded play frame | 757 / 753 / 757 | **757** |
| title frame | 761 / 757 / 761 | **760** |
| margin under 900 | 143 / 139 | **143** |
| tests | 168 | **171** |
| web bundle | 981.65 kB / 267.87 kB gz | **986.33 kB / 269.11 kB gz** |
| voice script | 586 lines | **593 lines** |
| clips per package | 586 | **593** |

These are the released beta.33 run's own numbers (run 46332334787, smoke job
141565004757). The beta.32 run on the same code measured 755 play and 759 title;
both are under the unchanged 900 budget.

The gate still fails at 900 on the graded play frame; the budget is unchanged.
New lines baked for this station: the instruction, hint, success, wrong and
travel line, plus the word *fish*. The new mechanism adds no measurable cost to
the graded frame because it lives in the cove, but its meshes are counted in the
cove itself: a stone rim, a basin, three shell sockets, a fish and seven splash
drops.

## Verified from clean downloads

Both assets of beta.33 were downloaded into an empty directory and checked
against the published `SHA256SUMS.txt` (`sha256sum -c`: both OK), then unpacked
— the APK zip, and the Windows portable's embedded 7z plus `resources/app.asar`.

| | APK | Windows ZIP |
| --- | --- | --- |
| clips | 593 | 593 |
| clip bytes | 7,465,794 | 7,463,401 |
| bundle JavaScript | 1,070,091 B | 1,070,093 B |

Families in both: market 125, call 76, puzzle 65, station 58, phoneme 43,
creature 42, secret 26, number 21, travel 19, gift 15.

In both bundle scripts: `cove-tide`, `tide-pool`, and the station's spoken lines,
next to `falls-twenty`, `sixteen, seventeen`, `chip-discoveries`, `disc-pips`,
`garden-posy-static`, `market-stall-static`, `hub-lantern-static` and
`hub-paver-static`. The control is beta.31, whose two packages do not contain
`cove-tide` or `tide-pool` at all. (The substring `fish` appears in beta.31 too,
because the word is used elsewhere in the game's copy, so it is not a usable
marker on its own.)

Pipeline run 46332334787, all six jobs read as success.

## The release-notes gap

beta.32 was built and published green from the same source, but its notes said
there was no CHANGELOG section: the entry is written before the version is
chosen, and beta.32's run started before the entry existed. It was not retagged
or edited. beta.33 exists solely to publish the same code with real notes. Both
stay published; this is the second time that ordering bit, so the release
checklist in `docs/RELEASE.md` now says: the CHANGELOG entry for the next
version goes in *before* the release is dispatched.

## Cleanup

The temporary tooling built for this iteration is gone from `main`:
`patches/45a.patch.b64`, `patches/45b.patch.b64`, `patches/45docs.py`,
`.github/workflows/ship45.yml`, `.github/workflows/docs45.yml` and
`.github/workflows/peek45.yml`. `patches/` no longer exists and the only
workflows left are `release.yml` and `append-devlog.yml`.

## Open

Nobody has listened to any clip. The new lines that need your ear are the
instruction ("This tide pool is fast asleep..."), the hint, the success line,
the wrong line, the travel line, and the word clip *fish* — in particular
whether "fff... ih... shh" reads as three sounds rather than one run-on, and
whether Kokoro makes *shh* a single sound instead of "ess-aitch". No child
playtest and no Android hardware run.
