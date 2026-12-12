# 200 — the suite run, and the counts behind every claim

## The run

One run, `build/qa/200-suite`, on the committed tree `9e4aaef`, started by
`powershell -NoProfile -ExecutionPolicy Bypass -File godot/tools/qa/windows/qa.ps1 -Out build/qa/200-suite`.
The run wrote its own `suite-summary.txt`:

```
suite run 2026-12-12 04:09:20 UTC
commit=9e4aaef183491ac0e8715c59ee843be7889d2189
tree=clean
entries=68
pass-lines=3093
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Command exit code **0**. **68 entries**, **68 `ok`**, **0 `FAIL`**, **3,093
pass-lines**, **0 fail-lines**. No entry was deleted, skipped or marked
tolerated.

## The three entries that were red

| entry | `199-suite` | three runs on `cc91883` | three runs after the fix | in `200-suite` |
| --- | --- | --- | --- | --- |
| `wind_lift` | 25 checks, 3 fail | 12 checks, 2 fail, 3/3 | 25 checks, **0 fail**, 3/3 | 25 checks, **0 fail**, 12 s |
| `third_person` | 45 checks, 6 fail | 45 checks, 6 fail, 3/3 | 45 checks, **0 fail**, 3/3 | 45 checks, **0 fail**, 56 s |
| `character_beats` | 4 fail | 12 fail, 3/3 | **0 fail**, 3/3 (232 moves) | **0 fail**, 232 moves |

The two grown-ups entries are still green in the same run:
`settings_pad_touch` **21 checks, 0 failures, 9 s**;
`keys_pad_b_cancel_and_close` **23 checks, 0 failures, 4 s**.

Every one of those runs printed the gain it measured:

```
LOOK_GAIN per_px=0.004512 sensitivity=1.20
```

## The measurement the fix rests on

On this machine the saved `starlight-hollow-adventure-dev-settings.cfg` holds
`sensitivity=1.2`, so one injected pixel turns the child **0.004512 rad**, not
the **0.0027** the three probes used to divide by. Control: the same tree and
the same command with `sensitivity=1.0` gave `wind_lift` 25/0, `third_person`
45/0 and `character_beats` 0 failures with **208** mouse look moves — the exact
number in the green `197-suite` log.

`wind_lift`'s exit leg, in the suite run: released at `(11.0, 6.754, 23.99)`
with the perch 3.00 m away, and the ride ended `on_perch=true` at 6.65 against
a perch top of 6.62, **one** release.

## Not proven

- No person played the wind column, the Falls ledge or the Puff beats after the
  change. The proof is the probe.
- The saved settings file is left as it was found (`sensitivity=1.2`). Both
  fixes hold whatever it says, but a grown-up who wants 1.0 must move the
  slider in the comfort screen.
- `godot/world/qa_first_five.gd` and `godot/tools/qa/qa_182_mats.gd` still carry
  the `0.0027` constant. Neither has a suite entry, so neither is covered here.
