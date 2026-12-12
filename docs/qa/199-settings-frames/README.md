# 199 — the settings screen, 300 frames, every run kept

Eight runs of one sample, all on this machine, all at 1920×1050 windowed, all
with `STARLIGHT_QA_197_DIRECT=1` so the settings screen opens directly (on the old
tree a pad cannot reach it at all). Each run prints one line:

```
SETTINGS197_FRAMES sample=<tag>-screen frames=300 mean=<ms> worst=<ms> over22=<n>
```

The sample is `_sample()` in `godot/tools/qa/qa_197_settings.gd`: 300
`process_frame` deltas on the settings screen, then the mean, the worst, and the
count above 22.2 ms.

## After — this tree, four rows instead of the dropdown

| log | mean | worst | over 22.2 ms |
| --- | --- | --- | --- |
| `after1.log` | 8.67 ms | 12.7 ms | 0 |
| `after2.log` | 8.61 ms | 12.6 ms | 0 |
| `after3.log` | 15.67 ms | 18.1 ms | 0 |
| `after4.log` | 14.18 ms | 16.5 ms | 0 |

## Before — `godot/ui/hud.gd` from `5bb5830` (the `OptionButton` screen)

Four runs, because two of them were made in a separate worktree, which could be
the difference. It is not: the same folder gives the same figures.

| log | mean | worst | over 22.2 ms | where |
| --- | --- | --- | --- | --- |
| `before1-5bb5830.log` | 13.82 ms | 16.2 ms | 0 | worktree at `5bb5830` |
| `before2-5bb5830.log` | 14.31 ms | 17.7 ms | 0 | worktree at `5bb5830` |
| `beforeA-5bb5830-hud.log` | 13.75 ms | 16.3 ms | 0 | this folder, old `hud.gd` swapped in, then restored (`cmp` clean) |
| `beforeB-5bb5830-hud.log` | 14.07 ms | 16.8 ms | 0 | this folder, old `hud.gd` swapped in, then restored (`cmp` clean) |

## What the eight runs say

- 0 frames over 22.2 ms in every run. Nothing here comes near the ceiling.
- Adjacent runs of the same screen differ by 0.06 ms (`after1` / `after2`) and
  1.49 ms (`after3` / `after4`); the before runs differ by 0.32 ms and 0.49 ms.
- Between sessions the same screen moved by 7.06 ms (`after1` 8.67 against
  `after3` 15.67) with no code change between them.
- So the machine's own spread is wider than the before/after difference
  (`beforeA/B` 13.75–14.07 against `after3/4` 14.18–15.67, made minutes apart in
  the same folder). This sample cannot price the menu change on this machine, and
  no claim is made that it is cheaper or dearer.

These are frame times from a synthetic 300-frame sample on the developer machine.
They are not a hardware FPS figure and not a child's experience.
