# 188 — Words colour, second attempt: the checks

Tree: `godot-development`, from `238f52d`. Probe `qa_185_words_look.gd` for the
three stands, `qa_look_play.gd` for the ranking number, `qa_188_words_warm.gd`
for the over-budget frames. Nothing in the probes or the metric was changed.

## 1. The stands, before and after every lever

| Stand | Before | L1 patches | L1+2 warm/cool | L1+2+3 kerb | L1+4 blooms | L4 alone (final attempt) |
|---|---|---|---|---|---|---|
| A arrival | 0.146 / 77 | 0.149 / 81 | 0.148 / 80 | 0.145 / 79 | 0.149 / 82 | 0.146 / 78 |
| B flank | 0.178 / 71 | 0.174 / 72 | 0.172 / 71 | 0.171 / 72 | 0.174 / 72 | 0.179 / 70 |
| C page stones | 0.211 / 90 | 0.211 / 89 | 0.211 / 91 | 0.211 / 93 | 0.210 / 90 | 0.211 / 88 |

Every lever was reverted, so the final stands are the **before** column. The
ranking probe read **words=0.137 / 83** on this tree before the pass and the tree
is visually identical after it.

## 2. The stills

`docs/qa/188-words/`, 1920 x 1050:

| File | What it shows |
|---|---|
| `188-A-arrival-before.png` | arrival stand: the worn way runs to the lamp and the stand sign; straw, sage field, cream kerb, pink boulders, warm lanterns, pale blooms |
| `188-A-arrival-L1-patch.png` | the same frame with lever 1 in: **a flat grey-blue disc about 9 m across lies on the field left of the way**, and the warm patch at the right edge of the field shows as a paler sand wedge. It reads as a slab laid down, not as a change in the straw |
| `188-B-flank-before.png` | flank stand: the glade's middle, the page-frame stall, the tree, the dark rock band |
| `188-C-stones-before.png` | page-stone stand: 30 palm-sized page stones, the pink page stones, the moon-shaped stone at the right |
| `188-C-stones-L1-patch.png` | the same frame with lever 1 in: **a large pale sand patch fills the bottom-right corner** where the warm patch meets the frame edge; the cool patch sits off-frame |

Nine more checks, from the frames and the logs:

3. **The dress did not grow a draw.** `F185_DRESS draws=9 pieces=696` on every
   run, before and after, so none of the four levers left geometry behind.
4. **Piece count is unchanged** at 696, i.e. 519 clumps, 12 bushes, 30 kerb,
   12 boulders, 96 blooms, 5 posts, 10 hue stones, 6 lanterns.
5. **No ugly object remains**: the patch that made the grey disc is gone; the
   code that built it is replaced by a comment with its numbers.
6. **Brightness never rose with colour.** The best colour run (82 at A) put mean
   at 0.319 against 0.312 before, but the ranking frame's brightness stayed at
   0.138, below the 0.139 the brief asked for.
7. **The spikes are not first-draw.** `qa_188_words_warm.gd` warms the view for
   180 frames, then samples 300: `W188_WARM worst=22.4 over22=1`,
   `W188_SAMPLE ms_mean=16.62 worst=31.4 at_frame=218 over22=5`. The 31.4 ms
   frame holds **533 draws**, the same as its neighbours, so no object can be
   warmed to remove it.
8. **The tree's only change is knowledge.** `git diff` against `238f52d` is the
   comment block recording the four attempts, plus the new warm probe.
9. **Suite**: see `docs/qa/188-suite2.md` — verdict, entries and exit code
   recorded there from `build/qa/188-suite2`.
10. **HEAD = origin** after the push, verified with `git log` and `git status`.
