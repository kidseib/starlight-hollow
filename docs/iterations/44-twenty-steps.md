# Iteration 44 — headroom restored, and counting to twenty

Release: [0.1.5-beta.31](https://github.com/kidseib/starlight-hollow/releases/tag/v0.1.5-beta.31).

## Draw calls, measured

A 16-step yaw sweep on a fresh save at 1280x720 found the hub's `HubGrowth`
group (13 lantern posts, 26 flagstones, six planters, bunting, roof treeline)
was 604 unmerged meshes and ~337 calls in one view. Each item is now merged
inside its own holder with the existing `mergeStatic`, keeping only what moves:
the lantern glass, roof and glow, the planter flowers and the flag cloth.

| frame | before | after |
| --- | --- | --- |
| worst first-person yaw (local, spawn) | 806 | 674 |
| establishing view (local) | 904 | 765 |
| CI graded play frame, 3 runs on 5b7a360 | 897 (beta.28) | 757 / 753 / 757 |
| CI title frame, same 3 runs | not measured | 761 / 757 / 761 |

All three smoke runs were on one commit (`5b7a360`) and all passed; the budget
stayed 900. Margin is at least **139 calls** on the establishing frame and
**143** on the graded frame. The establishing frame is sampled on the title
screen before Play and is report-only; the gate still enforces 900 on the graded
play frame.

## The Twenty Steps

The falls' second crossing: five stones carved 16, 17, 18, 19, 20, plus a 13
stone that is never a step. Counting order is exact and progress only moves
forward. Crossings now get the same spoken demonstration after the instruction
that blending and skip-counting already had — `_demoSounds` previously skipped
`crossing` — and the words sixteen to twenty are baked like every other count.

168 tests pass (one new test for the teens crossing and the twenty word); the
web build is 981.65 kB of JavaScript, 267.87 kB gzipped, inside the 1,050/300
budget; the voice script is 586 lines.

## Proved from clean downloads

Both published assets were re-downloaded into an empty directory and checked
against `SHA256SUMS.txt`:

| | APK | Windows ZIP |
| --- | --- | --- |
| sha256sum -c | OK | OK |
| voice clips | 586 | 586 |
| clip bytes | 7,302,356 | 7,300,650 |
| bundle JavaScript | 1,064,383 B | 1,064,381 B |

Clip families in both bundles: market 125, call 76, puzzle 60, station 58,
phoneme 43, creature 42, secret 26, number 21, travel 18, gift 15.
The APK was unzipped and the Windows executable's asar was extracted and read;
`falls-twenty` and the text "sixteen, seventeen" are in both bundle scripts,
as are `chip-discoveries`, `disc-pips`, `garden-posy-static`,
`market-stall-static`, `hub-lantern-static` and `hub-paver-static` — the last
two only exist after this iteration's hub merge. The same markers are absent
from beta.28's bundles, which is the control.

## The publish failure, and the fix

The first attempt (beta.29, run 46316310063) built every artifact green and then
failed at `Create the prerelease and attach assets`:

```
HTTP 403: Resource not accessible by integration
(https://api.github.com/repos/kidseib/starlight-hollow/releases)
```

It looked like a token problem, so the job was re-run: same 403. Probes in this
repository then isolated it. The workflow token can create releases, and can
create one targeted at the current branch tip. It cannot create a tag ref at an
older commit at all (`POST /git/refs` returns the same 403 for every tag name),
and a release targeted at a non-tip commit fails the same way. The cause was
ours, not GitHub's: docs, DEVLOG and cleanup commits were pushed while the
release was building, so the version commit was no longer the tip when publish
ran.

The fix is process, and it is now written down in `docs/RELEASE.md`: push
nothing to `main` while a release is in flight. The next run (beta.30, run
46323194429) published from the tip with all six jobs green. beta.29 was never
published; no tag, release or asset for it exists, and nothing was retagged or
overwritten.

## Cleanup

Every iteration 43 and 44 helper is gone from `main`: `iter43.yml`, `docs43.yml`,
`patches_docs43.py`, `patches/43*.py`, `docs44.yml`, `ship44b.yml`, `ship44c.yml`,
`smoke44.yml` and `patches/44docs.py`. The release pipeline is the same file it
was before this iteration, apart from the documentation note above.

## Open

Nobody has listened to any clip. Invented-name pronunciation, letter sounds,
number words through twenty, the cat blend, Twin Spouts, Crate Ferry and the new
sixteen-to-twenty lines are unverified by ear. There has been no child playtest
and no Android hardware run. The hub merge was measured by draw calls, not
looked at on a phone.
