# Iteration 45 — smoke correction

The iteration-45 entry above quotes 755 play and 759 title as beta.33's smoke
numbers. Those were beta.32's, measured on the same code; the entry was written
from the earlier run before beta.33 finished.

The released beta.33 run (46332334787, smoke job 141565004757) measured:

- graded play frame **757** (peak 757)
- title frame **760**

Both are 143 calls under the unchanged 900 budget, and the gate still fails at
900. Nothing else in the entry changes: 171 tests, 593 clips in both bundles,
7,465,794 bytes of clips in the APK and 7,463,401 in the Windows asar, the
`cove-tide` / `tide-pool` markers in both bundles, and the human-ear gap.
