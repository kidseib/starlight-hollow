# 282 — the handover veil is not the owner

**Answer: the two stalls stay when the handover veil and its sweep are switched
off. The veil is named and cleared in the same piece. Nothing is fixed, because
nothing was found.**

## 1. The switch

`godot/world/meadow.gd`, at the top of `_warm_hidden_views()` — the function that
builds the `FirstViewWarmupVeil` and runs the sweep behind it:

```gdscript
if OS.get_environment("STARLIGHT_QA_NO_HANDOVER_VEIL") == "1":
    print("VEIL282 off stage=handover")
    return
print("VEIL282 on stage=handover")
```

`STARLIGHT_QA_NO_HANDOVER_VEIL=1` skips the veil **and the sweep it hides**, which
is the whole handover stage. Off in play. Every run prints `VEIL282 on` or
`VEIL282 off`, so the switch is proven in the log and not assumed.

## 2. The ABBA at 1920×1080

A = veil on, B = veil off. One run at a time; a leftover process means wait, not
start; a run with veil over 2,500 ms or control over 7,000 ms is thrown away.

| run | veil | bud frame | ring frame | worst first-60-s frame | veil (handover) | control | route |
|---|---|---|---|---|---|---|---|
| **a1** A | on | 36.45 s / **1,154.8 ms** | 40.65 s / **1,176.7 ms** | 1,176.7 ms | 2,998 ms | 6,781 ms | pass 46 / fail 1 |
| **b1** B | off | 37.17 s / **3,087.2 ms** | 41.19 s / **1,084.1 ms** | 3,087.2 ms | **5 ms** | 3,779 ms | pass 47 / fail 0 |
| **b2** B | off | 36.35 s / **1,020.9 ms** | 40.35 s / **1,000.0 ms** | 1,020.9 ms | **5 ms** | 3,796 ms | pass 47 / fail 0 |
| **a2** A | on | 34.90 s / **1,144.6 ms** | 39.07 s / **1,144.7 ms** | 1,144.7 ms | 2,721 ms | 6,499 ms | pass 46 / fail 1 |
| **a3** A (rerun) | on | 35.28 s / **999.5 ms** | 39.29 s / **986.6 ms** | 999.5 ms | 2,267 ms | 6,046 ms | pass 47 / fail 0 |

a1 and a2 read veils of 2,998 and 2,721 ms, over the 2,500 ms ceiling, so they are
marked disturbed and a3 is the clean A run. **The A/B conclusion holds in all four
runs of the pair, disturbed or not.**

- **With the veil on (a3):** stalls at 999.5 ms and 986.6 ms.
- **With the veil off (b2):** stalls at 1,020.9 ms and 1,000.0 ms. **The stalls did
  not go away.** In b1 the bud frame was **worse** (3,087.2 ms), not better.

**The handover veil does not own the second.** It never did. It costs about
**2.2–3.0 s of handover** and it buys **nothing** on these two frames — the same
two stalls arrive with it and without it, inside 40 ms of each other at b2/a3.

## 3. What the switch did show, honestly

The veil-off runs are **green** (pass 47 / fail 0) and end at **control 3,779 /
3,796 ms** against **6,046 ms** with the veil on. So the handover sweep costs about
**2.3 s of handover** and does not remove the stalls. That is a fact for the next
piece to weigh; this piece does not change the sweep, because the owner asked for
one thing at a time and the veil is not the owner of the stall.

## 4. Job 2 does not apply

The fix was conditional on the veil owning the stall. It does not, so nothing was
changed in the handover path beyond the QA switch.

## 5. Stills

`tools/qa/qa_282_stills.gd` is `qa_280_stills.gd` with the bud-hold shot removed,
because the hold was withdrawn in 281. Three standard stills, 1280×720:

| file | bytes | opened | what it shows |
|---|---|---|---|
| `282-01-meadow-start.png` | 724,155 | **yes** | the meadow at play start: the child on a sunlit path, arbor overhead, trees, HUD legend `Click Q R C Esc` |
| `282-02-reveal-bud.png` | 700,147 | **yes** | the authored reveal stand: the market square in the meadow, pennant lines, lantern posts, awning, the child between them — the same view and size as 274's confirmed stand |
| `282-03-market.png` | 225,506 | **yes — wrong place** | **an empty green field with a path of stones and one lamp; no stalls, no market.** This is the 274 failure again: the zone travel did not arrive (`TRAVEL282` never printed), so the camera was moved while the game was still in the meadow |

**Still 3 is not a market and is not accepted.**

## 6. Suite — the first green suite since 270

`build/qa/282-suite`, run to the end on this tree:

```
entries=71
pass-lines=3252
fail-lines=0
exit=0
verdict=SUITE PASSED
```

That is the baseline count exactly (71 / 3,252 / 0 / exit 0). The summary records
`tree=dirty`, because the switch and this note were uncommitted while it ran; the
committed tree after this piece differs only by that switch, which defaults off.
