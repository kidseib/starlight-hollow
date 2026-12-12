# 208 — the start's margin, measured, and what cannot safely leave it

Piece 183 closed the turn freeze but left control at 7.7–7.9 s against an 8.0 s
bar: about 0.1–0.3 s of margin, on an idle machine. This piece measures the start
step by step on this machine, tries five ways to widen that margin, and reports
what each one did. Four moved cost instead of removing it; the one that saved
time came back as a 562–614 ms stall on the route and was rejected. **The
shipped tree is behaviour-identical to 11.51: the change is eleven comment lines.**

Machine: AMD Ryzen Z1, 12 logical cores, AMD Radeon Graphics (the Ally's chip,
not the handheld). Godot 4.7.2, windowed 1280x720, `--audio-driver Dummy`,
`--qa-no-focus-pause`. Every run below is a fresh save root, so every run is a
first run.

## 1. Bars, commands and probes

| Item | Value | Where it comes from |
| --- | --- | --- |
| idle bar | **8,000 ms** to control | 183 closeout |
| loaded bar | **10,000 ms** to control | `qa_175_story`'s own check (204 used it) |
| start measurement | `qa_180_fill` — time to control, 300 frames forward with a 22-unit turn every 30 frames | 179, 183 |
| frame gates | `qa_route_perf` (45 fps floor, 75+ target) and `qa_180_firsts` (first view change, pad bounce, lantern zap) | 183 |
| load | four and eight PowerShell `while($true){}` processes | see §2 |

The brief quotes a loaded start of 9.5–10.0 s. **Four busy loops do not
reproduce that**: they give 8,068–8,287 ms (§3). Eight loops give 9,871–9,954 ms,
which does. Both loadings are measured here — four loops for six runs, eight
loops for three — so the numbers answer the brief's bar and the lighter load the
earlier pieces used.

## 2. The start, step by step (`PERF warm` lines, ms)

Idle, six runs, before any change (`8c7b979`). Median and range:

| Stage | median | range |
| --- | --- | --- |
| audio (theme synthesis) | 9 | 5–10 |
| unhide (8 hidden props near spawn) | 12 | 10–14 |
| **turn (two warm camera frames)** | **2,574** | 1,841–2,650 |
| ring (0 poses; spawn view only) | 6 | 3–7 |
| labels (Label3D atlases) | 216 | 203–506 |
| **sprites (20 billboards in one frame)** | **977** | 820–1,033 |
| hud (glyph + caption warm) | 183 | 119–197 |
| previews (keepsake, beat, landmark) | 43 | 40–45 |
| **sweep total** | **4,058** | 3,293–4,134 |
| **control** | **7,852** | 7,099–7,910 |

Four busy loops, six runs:

| Stage | median | range |
| --- | --- | --- |
| **turn** | **3,907** | 3,390–4,002 |
| labels | 277 | 243–812 |
| sprites | **skipped** (0 copies, 9–13 ms) | |
| hud | 71 | 66–76 |
| previews | 75 | 68–83 |
| **sweep total** | **4,418** | 4,323–4,485 |
| **control** | **8,213** | 8,068–8,287 |

Eight busy loops, three runs: **turn 4,798–5,566 ms**, labels 330–1,018, hud
76–107, previews 96–118, sprites skipped, **sweep 6,085–6,140**, **control
9,871–9,954**.

Three findings, all from those tables:

1. **The turned warm frame is the blocking step.** It is 2,574 ms of a 4,058 ms
   idle sweep (63%) and 3,907 ms of a 4,418 ms loaded sweep (88%). At eight loops
   it is 5.0 s of a 6.1 s sweep (82%).
2. **The sprite stage is the second step, and the loaded path already skips
   it** (`SPRITE_WARM_BUDGET_MS` is spent by the time the sweep arrives), which is
   why the loaded start does not pay its 977 ms.
3. **The part of the start before the sweep does not grow with load.** Control
   minus sweep is **3,776–3,806 ms idle, 3,680–3,802 ms at four loops and
   3,774–3,814 ms at eight**.
   Whatever that is (scene build, cold open, the fixed beats), the load lands
   entirely on the sweep. That is why this piece measures the sweep.

## 3. Control time, before any change

| Condition | Control (ms) | Sweep (ms) | Worst frame in 300 | Checks |
| --- | --- | --- | --- | --- |
| idle | 7,099 / 7,844 / 7,871 / 7,790 / 7,859 / 7,910 | 3,293–4,134 | 12.8–22.6 ms, 0–0.3% over 22.2 | 3 / 0 each |
| 4 loops | 8,264 / 8,210 / 8,287 / 8,068 / 8,125 / 8,215 | 4,323–4,485 | **845.4 / 786.3 / 788.9 / 827.2 / 829.8 / 779.0**, frame 30 | 3 / 0 each |
| 8 loops | 9,883 / 9,954 / 9,871 | 6,085–6,140 | 32.4 / **1,155.8** / **1,144.6** | 3 / 0 each |

Run 1 of the idle set read 7,099 ms; the next five clustered at 7,790–7,910. The
first run followed ~20 idle minutes, so treat 7,790–7,910 as the honest idle
figure and 7,099 as the quietest sample.

The loaded worst frame is **frame 30, the first camera turn**: 779–845 ms at four
loops and 1,145–1,156 ms at eight, in 3 of 6 and 2 of 3 runs. That is a
pre-existing defect (the sweep skips the sprite stage under load and the first
turn pays for the sprite program), recorded here and **not fixed by this piece**.

## 4. Five attempts, each measured

| # | Change | Idle control | Loaded control | What actually happened |
| --- | --- | --- | --- | --- |
| 1 | skip both warm turn frames (`STARLIGHT_QA_NO_TURN_WARM=1`) | 7,699 / 7,713 / 7,827 | — | turn fell to 1–2 ms, **hud rose 119–197 → 2,533–2,565**, sprites 1,026–1,161. Cost moved; control 7,699–7,827 sits inside the before range. |
| 2 | skip the HUD glyph/caption warm (`STARLIGHT_QA_NO_HUD_WARM=1`) | 7,823 / 7,757 / 7,961 | — | hud 148, labels 486, turn 2,223 on run 2; runs 1 and 3 read hud 140 / 199 and labels 198 / 618. No saving at all. |
| 3 | four sprite copies instead of twenty (`c512fec`) | **7,367 / 7,392 / 7,409** | 8,043–8,247 (4 loops) | sprites stage 977 → **476–508 ms** (484 on run 2), first turn still clean (16.9–20.7 ms, 0 over). **Rejected: §5.** |
| 4 | one sprite copy when the budget is spent (8 loops) | — | **11,094 / 11,115 / 11,307** | the 1,082–1,101 ms frame-30 spike **disappeared** (worst 26.4–32.4 ms), but the start grew ~1.2 s. A trade, not a saving. |
| 5 | twenty copies at a tenth of the size (same compile, less fill) | 7,881 / 7,939 / 8,004 | — | sprite stage still **1,009–1,055 ms**, control no better. The cost is the program compile, not fill. |

Attempt 3 is the only one that saved time on this machine: 484 ms of the idle
start, and the first 300 frames stayed clean. It was committed as `c512fec` and
then measured on the route.

## 5. Why four copies was reverted

Route samples, `qa_route_perf`, 60 s after a 3 s warm-up, window set to
1920x1080 (the probe renders at a 1152x648 viewport), vsync off:

| Tree | Samples | mean fps | low fps | frames < 45 | slow seconds | p95 / p99 ms | max ms | walked | creeps |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| four copies | 3 | 83.7 / 83.3 / 83.2 | 1.6 / 1.6 / 1.8 | 5 / 6 / 4 | **1 of 60** | 16.2–16.3 / 17.7–18.0 | **613.8 / 609.5 / 562.3** | 368.6–368.8 m | 2 |
| twenty copies (final behaviour) | 4 | 76.9 / 78.7 / 76.2 / 75.4 | 6.5 / 6.8 / 7.0 / 6.8 | 36 / 34 / 35 / 35 | 0 of 60 | 15.8–16.5 / 18.3–19.2 | **152.8 / 146.3 / 142.2 / 146.2** | 192 m | 34 |

The twenty-copy samples were taken on the working tree with `SPRITE_WARM_MAX = 20`,
which is the same code path the final tree runs (the final commit differs from it
by comments only), not on the committed tree.

**Every one of the three four-copy samples held a 562–614 ms frame.** In those
four Low samples the twenty-copy tree never exceeds 153 ms. That is exactly the shape 179 and 182
found: work taken out of the cover comes back on a drawn frame, here while the
child walks the meadow. The brief rules that out ("a change that only moves cost
does not count"), so the sprite stage stays at twenty copies.

**What I cannot prove about that comparison.** I did not get a twenty-copy sample
that walks the full route: all four stopped travelling at ~192 m while still
rendering (`creeps=34`), where the four-copy samples walked 368.8 m. A High-quality
twenty-copy sample walked 347.6 m but rendered 741 frames under 45 fps, so it is
not comparable to a Low sample; a second High sample walked 192.9 m at a 48.6 fps
mean with 490 frames under 45 fps, so it is not comparable either. The 562–614 ms spike is therefore **repeatable
but unattributed**: I cannot say which frame in the route produced it, because
the probe records no per-frame context. What is certain is that it appeared in
3 of 3 samples with the change and 0 of 4 without it, and that the change was not
worth that risk to buy 484 ms.

## 6. The final tree: comments only

`789a435` reverts the behaviour of `c512fec` and records the measurements beside
the code it could not shorten. Net diff against `8c7b979` is **eleven comment
lines** in `godot/world/meadow.gd` (`--numstat` reads 11 insertions and 0
deletions, all of them `#` lines); `--check-only --script res://world/meadow.gd`
passes.

Confirmation on that tree, because a comments-only diff still deserves a run:

| Condition | Control (ms) | Sweep (ms) | Worst frame in 300 |
| --- | --- | --- | --- |
| idle | 7,896 / 7,915 / 7,859 | 4,060–4,116 | 23.6 / 22.7 / 20.4, 0.3% / 0.3% / 0.0% over |
| 4 loops | 8,240 / 8,265 / 8,261; a fourth run read **12,095** | 4,455–4,477 | 27.5 / 28.1 / 25.4; the 12,095 ms run read **35.1**, 14% over |

**After = before, as it must be.** Idle 7,859–7,915 against 7,790–7,910; four
loops three runs at 8,240 / 8,265 / 8,261 against 8,068–8,287. The small
differences are the machine, not the tree: there is no code difference to produce
them. One fourth loaded run on the same tree read **12,095 ms** — 2.1 s over the
10,000 ms loaded bar — with every stage slower (audio 30 ms, unhide 22 ms, turn
7,392 ms, labels 523 ms, 14% of frames over 22.2 ms). That run is a busy machine,
not a regression, but it is a real sample of this tree and it is over the bar.

**So the honest answer to the brief is: the start cannot be safely widened on
this tree.** The idle margin on this tree is 0.09–0.14 s under the 8.0 s bar, and
the eight-loop start stays at 9.87–9.95 s under the 10.0 s bar, with the 1.1 s
first-turn spike still in 2 of 3 runs (measured on the pre-change tree; the final
tree differs from it by comments only, so the spike is unchanged).

## 7. Frame gates

**Firsts** (`qa_180_firsts`, final tree, three runs, 22.2 ms budget, 0 over in
every run):

| Run | first view change | first pad bounce | first lantern zap |
| --- | --- | --- | --- |
| 1 | 12.2 ms | 16.0 ms | 11.2 ms |
| 2 | 12.8 ms | 14.6 ms | 10.9 ms |
| 3 | 11.8 ms | 14.4 ms | 10.9 ms |

183 measured 12.4–13.9 / 14.0–21.3 / 10.3–10.6 on the same probe, so this is the
same tree behaving the same way.

**Route** (final tree, four samples, table in §5): mean 75.4–78.7 fps, so the 75+
target holds, thinly; no slow second; no frame over **153 ms**, so there is no
repeatable spike on the camera turn. The 45 fps floor is **not** held on 34–36 of
~4,600 frames (0.7–0.8%, all inside the stretch where the probe's own travel
stalls and `fps_min` is 6.5–7.0). 147 accepted 20 of 6,217 under 45 and 148's Low
accepted 10 of 5,288, both with no slow second — this sample is in that shape but
with three times the under-floor count, and at a mean about 10 fps lower than
148's Low (88.1). I cannot say whether the tree or this machine's state accounts
for that, because 147/148 were not re-run here.

## 8. The full suite

Runner `godot/tools/qa/windows/qa.ps1`, the same entry list CI reads from
`tools/qa/run_suite.sh`. Three runs were made; the first two read `tree=dirty`
and are kept for the record, not as the proof.

| Run | Folder | Commit | Tree line | Entries | `PASS:` lines | `FAIL:` lines | Verdict |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `build/qa/208-suite` | `789a435` | `dirty` — this report was untracked | 68 | 3,094 | 0 | SUITE PASSED, exit 0 |
| 2 | `build/qa/208-suite2` | `0b1500a` | `dirty` — this report was edited while the run was going | 68 | 3,094 | 0 | SUITE PASSED, exit 0 |
| 3 | `build/qa/208-suite3` | `826fe8a` | **`clean`** | 68 | 3,094 | 0 | SUITE PASSED, exit 0 |

**The proof kept is run 3**, which ran with the tree committed and untouched from
end to end. Its `suite-summary.txt`:

```
suite run 2026-12-12 08:36:12 UTC
commit=826fe8a744071b85e43d4d367882126488a959b8
tree=clean
entries=68
pass-lines=3094
fail-lines=0
exit=0
verdict=SUITE PASSED
```

Runs 1 and 2 were red-flagged on the tree line for one reason only: this report
was the single dirty file, untracked in run 1 and mid-edit in run 2. The code was
committed in all three runs, and the entry count, `PASS:` lines and verdict are
identical in all three.

## 9. What is still not proven

- **A safe shortening was not found.** This piece proves where the start's time
  goes and that five attempts to move it either moved the cost or broke the
  route. It does not prove that no shortening exists; it proves that these five
  are the wrong ones.
- **The load is four and eight PowerShell spin loops**, a proxy for a busy
  machine, not a busy desktop. The four-loop load is lighter than the brief's
  9.5–10.0 s figure; eight loops matches it.
- **The route spike in §5 is unattributed.** No twenty-copy sample walked the
  full route, so the four-copy and twenty-copy frames come from different parts
  of the meadow.
- **The child-facing cost is unchanged:** control is still 7.86–7.92 s idle,
  8.24–8.27 s at four loops (one further run 12.10 s) and 9.87–9.95 s at eight,
  and the first camera turn
  under heavy load still costs 0.78–1.16 s. On a real busy machine the child can
  still wait 10 s to play.
- **Nobody has played this tree.** No hands, no child, no pad, no touch screen,
  and no ROG Ally: these numbers are this desktop's Ryzen Z1.
- **The 300-frame probes are editor-side scripts**, not the shipped EXE.

## 10. Corrections from the 209 audit

The independent audit (`docs/qa/209-audit-208.md`) found this report's behaviour
claim true — the tree is 11 comment lines from `8c7b979`, nothing that runs is
different — and eight sentences false or mis-paired. Corrected here, as text
only: the comment count (six → **eleven**), the idle `ring` median (5 → **6**),
the eight-loop `previews` range (96–114 → **96–118**), the third loaded run in
§6 (it read **12,095 ms**, which is 2.1 s over the loaded bar; the 14%-over run
and the 35.1 ms frame are that run's, not the 8,261 ms run's), the unqualified
"twenty-copy tree never exceeds 153 ms" (true of the four Low samples only), the
four-copy walked distance (368.6–368.8 m), the idle margin (0.09–0.14 s, not
0.09–0.30 s), the second High-quality route sample, and the single-run stage
figures in attempts 2, 3 and 5 given as their sets. No bar was moved and no
measurement was re-run.
