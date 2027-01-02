# 752 audit — the roll stand seat journal

Read-only audit of piece 752. Repo `C:\Users\error\freebuff\projects\StarlightHollow`,
branch `godot-development`, start HEAD = origin = `b495edbd34e78434f9469745fbd19e10e7c4e128`,
tracked tree clean (2027-01-02).

Audited commits:
- `0adcf0f` product: `godot/world/adventure/adventure_save.gd`, `godot/world/roll_stand.gd`
  (+99 / −6). Two files only; `godot/VERSION` and `godot/tools/qa/` are unchanged
  between `af20d8f` and `b495edb`.
- `b495edb` docs: `docs/qa/752-save-durability.md`, `docs/qa/752/scripts/*`,
  `docs/qa/752/logs/*`, `docs/qa/752/suite/*`. Nothing outside `docs/qa/752`.

This audit changed no product file, no test, no bar and no tolerance. It added
only this record. It ran no export, no build, no VERSION bump and no Desktop
action.

Method: read the diff and `adventure_save.gd` / `roll_stand.gd` myself; re-ran
the repo probes on the landed tree (headless); made two fresh temp trees
outside the repo (`git archive af20d8f godot` and `git archive b495edb godot`,
copied the 752 probe scripts into each, headless editor import rc=0 for both)
and ran everything windowed or kill-related there, so the working tree was
never touched. Kill/corrupt roots were fresh (`user://qa752-audit-before`,
`user://qa752-audit-after`, deleted before and after). Temp trees and logs were
deleted after the audit. The exact commands and result lines are in §9; the raw
logs are not in the repo.

## 1. What changed (my reading of the code)

`godot/world/adventure/adventure_save.gd`:

- `_init()` lines 70–183: the old early `if latest.is_empty(): return` (old
  lines 87–88) is removed; line 154 now calls `_merge_story_journal(story_ids)`
  after `story = _known_ids(latest.get("story"), story_ids)`. With an empty
  `latest` every field still gets its default, so a first-ever save behaves as
  before. The slot version test `candidate.get("version") == 1` and the two-slot
  load (highest valid `revision`) are untouched.
- Lines 240–318, new journal block: `_journal_file` (249), `_journal_path()`
  (253, `base + "-seat.jsonl"`), `prepare_story_journal()` (258–276, opens or
  creates the file, seeks to the end, adds a newline first if the last byte is
  not `\n`), `write_story_now(id)` (281–289: `story[id] = true`, then
  `seek_end`, `store_line(JSON.stringify({"version": 1, "story": id}))`,
  `flush()`), `_clear_story_journal()` (294–302: closes the handle, removes the
  file), `_merge_story_journal(allowed)` (305–318: one JSON object per line,
  needs `version == 1`, a String `story`, and an id in `allowed`).
- `write()` lines 321–367: the stored JSON dict (version 1, same keys) is
  unchanged; after a successful `rename_absolute(temp, dest)` line 349 calls
  `_clear_story_journal()`. On an open or rename error it returns before that
  line, so the journal is kept.
- `write_delayed(delay = 1.5)` lines 220–232: not changed by the diff. The 1.5 s
  timer and the serial counter are the same.

`godot/world/roll_stand.gd`:

- `_ready()` lines 227–230: if the stand is not homed and `save` has
  `prepare_story_journal`, it opens the journal now (build time).
- `_seat()` lines 673–700: at line 691–694 `if save.has_method("write_story_now"):
  save.write_story_now(flag)` (else the old `save.story[flag] = true`), then line
  695–696 `save.write_delayed(1.5)`. `write_story_now` is the first thing in
  `_seat()` that touches the save, it runs synchronously on the sit frame, it
  appends and `flush()`es the line before it returns, and `_seat()` returns
  before the frame ends. A kill after that flush keeps the flag (my runs: at
  24 ms and later, §4).

Is the journal line written before the seat can be lost? **Yes, with one small
window.** The line is on disk (in the OS cache) before `write_story_now` returns,
on the same call that seats the child, 1.5 s before the delayed checkpoint. A
kill after the flush always keeps the flag. The window that remains is a kill
inside the append itself (`store_line` + `flush`, 0.02–0.25 ms) or between
`homed = true` and `write_story_now`; the flag was never durable at that
instant, and the record says so.

Old saves and format:

- An old version 1 save without a journal loads as before: `_merge_story_journal`
  reads `""` for a missing file and returns. `old_save_smoke` (11.16-era save
  plus a completed campaign) passes 37/37 on the landed tree (§2).
- The two slot files keep version 1, the same keys, the same load order and the
  same temp-then-rename write. The new companion `<base>-seat.jsonl` is an added
  file, not a slot; the loader never reads it as a slot. So the slot format did
  not change; the save folder gained one companion file.
- Side effects I saw in the code (not defects, noted for the fixer):
  `prepare_story_journal()` creates an empty `<base>-seat.jsonl` whenever a
  not-yet-homed roll stand is built, even if the child never sits. A clean quit
  with nothing pending does not write a slot, so after a kill recovery the
  journal stays on disk until the next full `write()` (it is merged on every
  boot until then, so no flag is lost). `qa_base._cleanup_saves()` (lines
  284–288) removes only `-0.json`/`-1.json`, not `-seat.jsonl`; the record says
  this in §9.

## 2. Existing save and seat probes re-run (on the landed tree, headless)

| Probe | Exit | PASS | FAIL | Last line |
| --- | --- | --- | --- | --- |
| `godot/tests/storage_recovery_smoke.gd` | 0 | 15 | 0 | `Storage recovery smoke: 0 failure(s)` |
| `godot/tests/old_save_smoke.gd` | 0 | 37 | 0 | `Old save smoke: 0 failure(s)` |
| `godot/tests/bridge_lantern_save_smoke.gd` | 0 | 16 | 0 | `Bridge lantern save smoke: 0 failure(s)` |
| `godot/tests/storage_paths_smoke.gd` | 0 | 34 | 0 | `Storage paths smoke: 0 failure(s)` |
| `godot/tests/slice_smoke.gd` | 0 | 20 | 0 | `Slice smoke: 0 failure(s)` |
| `godot/tools/qa/qa_445_look_cuts_3.gd` | 0 | 28 | 0 | `QA qa_445_look_cuts_3: 28 check(s), 0 failure(s), 11 s` |

My numbers match the 752 stop-pass and focused logs (15 / 37 / 16 / 34 / 20 / 28,
0 failures each). `QA445 hollow materials instances=195 keys=173` is in the
committed log as the record says.

## 3. `qa_roll_stand` re-run myself (windowed, alone on the GPU)

Same command line as the suite's windowed entry (`STARLIGHT_QA_GRABBER=0`,
`--audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause`), 3 runs on the
before tree (`af20d8f`) and 3 on the after tree (`b495edb`), one heavy job at a
time. All six: exit 0, **116 checks, 0 failures**, `ROLL688 mesh draws=9
tris=1460 materials=3`, `over_22_2=0`. The 693 close-path checks pass in each
run: `early` child closes with `pending_before_close=true`,
`flag_before_close=false` (not in a slot), `disk_flag=true`, `disk_rev=3`;
`late`, `idle`, `devquit` unchanged.

| Tree / run | `before_mean_ms` | `lit_frame_ms` | `after_mean_ms` | p95 | max | Checks |
| --- | --- | --- | --- | --- | --- | --- |
| before 1 | 16.53 | **16.30** | 16.67 | 17.01 | 17.44 | 116 / 0 |
| before 2 | 16.54 | **16.87** | 16.67 | 17.04 | 17.48 | 116 / 0 |
| before 3 | 16.52 | **17.20** | 16.69 | 17.17 | 17.40 | 116 / 0 |
| after 1 | 16.55 | **18.46** | 16.71 | 17.07 | 18.46 | 116 / 0 |
| after 2 | 16.55 | **17.47** | 16.69 | 17.07 | 17.50 | 116 / 0 |
| after 3 | 16.51 | **17.57** | 16.67 | 17.07 | 17.57 | 116 / 0 |

Means: before `before_mean` 16.53, lit **16.79**, `after_mean` 16.68; after
`before_mean` 16.54, lit **17.83**, `after_mean` 16.69. Against the suite
reference 16.67 / 16.66 / 16.69 ms: my `before_mean` is 16.52–16.55, my lit
frame is 16.30–17.20 before and 17.47–18.46 after, my `after_mean` is
16.67–16.71. The bar (p95 ≤ 22.2 ms, 0 frames over 22.2 ms) passes in all six
runs; max was 18.46 ms.

## 4. My own kill and corrupt-write runs (fresh roots, headless)

Driver: the repo's `docs/qa/752/scripts/drv_752.gd` copied into each temp tree,
run with `--qa-752-drv=kill|corrupt --qa-752-tag=audit-<tree>
--qa-752-root=user://qa752-audit-<tree>` (fresh directory, removed before and
after). Real game boots for the seat and for the next boot; `OS.kill`
(TerminateProcess) from the driver.

### Kill inside the 1.5 s delay (4 points per tree)

| Point (planned) | Before `af20d8f`: killed at / disk / next boot | After `b495edb`: killed at / disk / next boot |
| --- | --- | --- |
| right after sit (0 ms) | 17 ms; slots rev 2/rev 1, no journal, `roll=false`; next boot **flag=false, homed=false, lit=false** | 24 ms; slots rev 2/rev 1; **journal yes, 35 B, 1 line, `["roll-grove"]`**; next boot **flag=true, homed=true, lit=true**, journal removed, slots rev 2/rev 3 |
| mid delay (750 ms) | 750 ms; `roll=false`; next boot **false / false / false** | 750 ms; journal 35 B; next boot **true / true / true**, journal removed |
| before write (1450 ms) | 1451 ms; `roll=false`; next boot **false / false / false** | 1450 ms; journal 35 B; next boot **true / true / true**, journal removed |
| after write (1750 ms, control) | 1752 ms; slot 1 rev 3 `roll=true`; next boot true / true / true | 1751 ms; slot 1 rev 3 `roll=true`, no journal; next boot true / true / true |

After the seat in the after tree: `pending_at_seat=true`, `journal_at_seat=true`,
text `[{"story":"roll-grove","version":1}]` at all four points. Before:
`journal_at_seat=false` at all four. All eight next boots: exit 0, `qa_752`
3 checks 0 failures, 0 script errors. This shows the seat flag is on disk right
after the sit call and survives a kill inside the delay; the record's own table
(`before-kill.log`, `after-kill.log`) shows the same and matches my run.

### Corrupt-write kill (8 runs per tree, kill when `<base>-N.json.tmp` exists)

| Tree | Kills sent with tmp present | tmp left after kill | Invalid slot | Next boot |
| --- | --- | --- | --- | --- |
| before | 8 / 8 | 3 (run 3: `1:812B`; run 4: `1:812B`; run 6: `0:0B`) | 0 | 8 / 8 exit 0, 3 checks 0 failures, 0 script errors |
| after | 8 / 8 | 6 (run 0: `0:796B`; run 1, 3, 4, 6: `1:812B`; run 7: `0:828B`) | 0 | 8 / 8 exit 0, 3 checks 0 failures, 0 script errors |

In all 16 runs every slot file on disk parsed as version 1 JSON with
`story == revision` and `roll=true`; the fresh read took the newest complete
slot; the fresh game boot loaded a complete save and wrote on. No slot was ever
partial. In the runs with `tmp=[]` the kill landed after the rename or between
writes (committed `before-corrupt.log` run 0: slots rev 6 and rev 1 with tmp
`1:875B`); a leftover `.tmp` is ignored by the loader and replaced by the next
write. The temp sizes I
saw: 796 B, 812 B, 828 B and one 0 B.

## 5. Record claims checked line by line

| Claim in `docs/qa/752-save-durability.md` | Evidence in the tree | Status |
| --- | --- | --- |
| `entries=128` | 128 non-empty `*.log` in `docs/qa/752/suite/` + `suite-summary.txt` (129 files) | **backed** |
| `pass-lines=5426` | `grep -h '^PASS' suite/*.log \| wc -l` = 5426; same as the 750 suite | **backed** |
| `fail-lines=0` | `run_suite.sh` counts `^FAIL`; 0 such lines. `guard_fixture.log` has 2 `ERROR: FAIL:` lines, which are the fixture's expected loud crash and are excluded by the script's `guard_fixture` rule; no other log has `ERROR: FAIL`, and no log has a non-zero `failure(s)` line | **backed** |
| `exit=0`, `verdict=SUITE PASSED`, `commit=0adcf0f`, `tree=dirty` | `suite-summary.txt` (written by `run_suite.sh` itself; copy in `logs/` is identical) | **backed** |
| wall 3297 s ("started 09:25:01 UTC (first log mtime), summary 10:19:58 UTC") | `suite-summary.txt` has the end time 10:19:58 UTC. The start time and 3297 s appear only in `logs/suite-start.txt`, which is not written by `run_suite.sh` (no `suite-start` reference in the script) and cites file mtimes that git does not keep | **NOT backed by a script log — must-fix** |
| "tracked dirty before and after: 0" | only in the hand-written `logs/suite-start.txt` | author note, not a script log |
| pins after: bodies 199, occluders 122, lights 9, shadow casters 306 (277/6/6/17), moon solids 6, dress batches 3 | `logs/after-world.log` `QA731 world` line; `before-world.log` identical | **backed** |
| draws before 374/161/216/275/393, after 374/161/214/275.8/393; dress off 371/158/213/273/390 → 371/158/211/273/390 | `before-world.log` / `after-world.log` match | **backed** |
| "tris dress on … after same" (414701/465915/414701/465915/455923) | `after-world.log` wishing view is `tris=466491`, nodes 363, instances 4438, prims 296412 (before: 465915, 361, 4436, 295932) | **wrong — must-fix** |
| kill table §3 (12 / 750 / 1450 / 1752 ms before; 12 / 751 / 1450 / 1752 after; journal 35 B; next-boot values) | `before-kill.log`, `after-kill.log` match; my own run repeats it | **backed** |
| corrupt: 16/16 kills with tmp present; 0 invalid slots; boots 8/8 each; 0 script errors | logs match | **backed** |
| corrupt: "a temp file was still on disk in 12 of 16 (6 of 8 each tree)"; after table "run 0: rev 2 \| rev 1; tmp 812 B" | committed logs show **11 of 16**: before 6 (runs 0,1,3,5,6,7), after **5** (runs 2,4,5,6,7). `after-corrupt.log` run 0 has `tmp=[]`. My own runs: before 3/8, after 6/8 | **wrong — must-fix** |
| `qa_roll_stand` table (before 16.84/16.92/16.91; after 18.07/17.29/18.50; suite 17.41; stop 17.63; all 116/0) | `logs/roll-stand-*.log` match the table | **backed** |
| §5 "six runs" vs a table with 8 rows; §9 "Only one after windowed run was made alone on the GPU (the suite entry); before has three" | §5 lists the stop-pass run as "run alone", §8b says "Only two after windowed runs were made alone" | **contradiction — must-fix** |
| §1 bench: full write 1.86 ms mean (min 1.09, max 2.94, 793 B); no-flush 1.32 ms; rename 0.97 ms; open+RW+append+flush+close 6.0 ms; first fresh-file append 0.12–0.25 ms; open-handle append 0.02 ms | `bench-752*.log`: mean 1.855 (min 1.085, max 2.939); no-flush mean 1.324; rename median 0.971 but **mean 1.084**; open_rw median 6.076 but **mean 6.626**; first fresh-file samples **0.087–0.254**; open-handle later 0.018–0.020 | partly **wrong (median used as mean; range too narrow) — must-fix** |
| §1 "the only caller of `write_delayed` is the seat" | grep: only `roll_stand.gd:696` in product code | **backed** |
| §1 "before tree … import exit 0 (logs/before-import.log, 115 s)" | log exists and ends with `[ DONE ]`; exit code and 115 s are not in the log | author note, not a log |
| §2 line references (`_init` 154, journal 240–319, `write()` 349; roll stand 227–230, 685–694) | current file: `_init` 154; journal 240–318; `write()` 349; `_ready` 227–230; `_seat` 691–696 (flag write 692, delay 696) | backed (±2 lines) |
| §5 stop probes 15/37/16/34, slice 20/0, 445 28/0, `QA445 195/173` | committed logs and my re-runs match | **backed** |
| §8 full suite save entries (storage_recovery, old_save, bridge_lantern, storage_paths, roll_stand 116/0, lit 17.41) | `suite/*.log` match | **backed** |
| §10 "logs include `suite-start*.txt`, `suite-summary.txt`, `suite-exit.txt`, `suite-console.log`" | `docs/qa/752/logs/` has only `suite-start.txt` and `suite-summary.txt`; `suite-exit.txt` and `suite-console.log` are **not in the repo** | **wrong — must-fix** |
| §9 "`qa_base._cleanup_saves()` does not remove it" | `qa_base.gd` 284–288 removes only `-0.json`/`-1.json` | **backed** |

## 6. Sit-frame cost and the "do nothing on the sit frame" promise

Own measurements:

- Headless seat call (`stand._seat()` timed by the probe, 4 samples per tree):
  before `0.214 / 0.106 / 0.209 / 0.220 ms` (mean **0.187**); after
  `0.548 / 0.376 / 0.360 / 0.509 ms` (mean **0.448**). Delta **+0.26 ms mean**;
  before max 0.220 < after min 0.360. This repeats the record's 0.21 → 0.47 ms.
- Windowed lit frame (§3): before 16.30 / 16.87 / 17.20 (mean **16.79**, spread
  0.90); after 18.46 / 17.47 / 17.57 (mean **17.83**, spread 0.99). The
  `before_mean` and `after_mean` windows barely move (16.53 → 16.54 and
  16.68 → 16.69).
- Inside run noise? **No.** In my six runs the after lit frame (17.47 min) is
  above every before lit frame (17.20 max), and the after headless seat call
  (0.360 min) is above every before sample (0.220 max). The delta of the lit
  mean is +1.04 ms with my runs (the author got +0.52 and +0.74 ms on the two
  after runs made alone), and +0.26 ms headless. The before lit frame is noisier
  than the author's 0.08 ms spread suggests (my spread 0.90), but the shift does
  not overlap it.
- **The promise is not met.** The brief's "the write must not cost frame time on
  the sit" / do-nothing-on-the-sit-frame rule is broken: the sit frame now
  appends and flushes one journal line (`write_story_now`, lines 288–289). What
  is met is the smaller promise: no file open, close or rename and no full
  checkpoint write on the sit frame; the full write stays 1.5 s later. The bar
  is not broken (116/0, p95 ≤ 17.17, 0 frames over 22.2 ms, max 18.46 ms). The
  record honestly reports this cost. **Report only, not fixed.**

## 7. What is not proven

- **Power cut.** `flush()` is `fflush` to the OS, not `fsync`; the journal line
  is not on the platter when the flush returns. A power cut inside the delay is
  not covered; the full write at 1.5 s has the same exposure as before.
- **Task Manager, window close, or a real crash.** Every kill in the 752 logs
  and in my runs is a headless `OS.kill` (TerminateProcess) from a driver
  process. No windowed kill, no Task Manager end-task, no real crash.
- **A kill inside the journal append itself** (store_line + flush, ~0.02–0.26 ms)
  or between `homed = true` and `write_story_now`. The earliest kill I have is
  24 ms after the seat (12–24 ms across runs). The flag is not durable in that
  window.
- **A kill split inside the slot `store_string`** (~800 bytes, microseconds) or
  during the rename itself. The kills landed while the temp file existed and
  never left a partial slot, but the exact mid-string instant was not hit.
- **Human play.** No child or adult played it; the seat in the probes is the
  stand's own `_seat()` call and the real walk-in of `qa_roll_stand`.
- **Third-party file locks** (antivirus or backup opening the journal), a full
  disk or a write-protected save folder (an open failure leaves the old
  behavior: flag in memory only).
- **The suite wall time** (3297 s) and the full suite itself were not re-run by
  this audit; the audit checked the committed 128 suite logs and summary.
- **No Windows export or pack boot** was part of 752 or of this audit.

## 8. Verdict

**NO-GO** for the record as written. The product change itself is verified: the
journal line is appended and flushed on the sit frame before the delayed write;
a kill at 24 ms / 750 ms / 1450 ms keeps the seat flag and the next boot loads
it with the stand homed and lit; the before tree loses it at the same points;
no slot was ever partial in 16 of 16 corrupt-write kills; old saves load (37/37);
the slot version, slot keys and the 1.5 s timer are unchanged; `qa_roll_stand`
is 116/0 with the bar held; pins 199 / 122 / 9 / 306 (277/6/6/17) / 6 / 3 and
draws 374 / 161 / 214 / 275 / 393 are backed.

Must-fix (record corrections; no product code change needed):

1. §4 corrupt-write count: change "12 of 16 (6 of 8 each tree)" to **11 of 16
   (before 6, after 5)**, and fix the after-tree run 0 entry in the table
   (`after-corrupt.log` run 0 has `tmp=[]`, not 812 B).
2. §7 tris row: "after same" is wrong; wishing after is `tris=466491` (before
   465915), nodes 363, instances 4438, prims 296412; observatory 214 is also the
   ±2 run-to-run ambient-life variance the record already notes for draws.
3. §8 wall time: the 3297 s claim is backed only by the author-written
   `logs/suite-start.txt`, not by a script log or a preserved mtime. Record a
   machine-written start timestamp, or mark the start time and wall as an author
   note. Also remove or commit the files §10 lists that are not in the repo
   (`suite-exit.txt`, `suite-console.log`, `suite-start*.txt`).
4. §9 / §5 / §8b contradiction: two after windowed runs were made alone on the
   GPU (suite entry 17.41 and stop-pass run 17.63), not one; and §5 says "six
   runs" over a table of eight.
5. §1 bench figures: label rename 0.97 ms and open+RW+append+flush+close 6.0 ms
   as medians (means 1.08 and 6.63 ms), give the first fresh-file append range
   as 0.087–0.254 ms, and either log the 115 s import time / exit code or mark it
   as a note.

Not a record defect, reported as asked: the sit frame now does disk work (one
journal append + flush, +0.26 ms headless seat call, +0.5 to +1.0 ms windowed lit
frame, above run noise). The "do nothing on the sit frame" promise is **not
met**; the bar holds (0 frames over 22.2 ms). Fixing that is a new piece (for
example move the append off the sit frame), not part of this audit.

## 9. Commands and result lines (my runs, 2027-01-02)

```
# temp trees (outside the repo)
git archive af20d8f godot | tar -x -C $TMP/752a/before
git archive b495edb godot | tar -x -C $TMP/752a/after
cp godot/.godot $TMP/752a/{before,after}/godot/.godot
cp docs/qa/752/scripts/{qa_752,drv_752,wri_752}.gd $TMP/752a/{before,after}/godot/tools/qa/
"$G" --headless --path $TMP/752a/before/godot --editor --quit   # rc=0, 67 s
"$G" --headless --path $TMP/752a/after/godot --editor --quit    # rc=0, 61 s

# landed tree, headless
"$G" --headless --audio-driver Dummy --path godot --script res://tests/storage_recovery_smoke.gd
"$G" --headless --audio-driver Dummy --path godot --script res://tests/old_save_smoke.gd
"$G" --headless --audio-driver Dummy --path godot --script res://tests/bridge_lantern_save_smoke.gd
"$G" --headless --audio-driver Dummy --path godot --script res://tests/storage_paths_smoke.gd
"$G" --headless --audio-driver Dummy --data-root=... --qa-out=... --path godot --script res://tests/slice_smoke.gd
"$G" --headless --audio-driver Dummy --data-root=... --qa-out=... --path godot --script res://tools/qa/qa_445_look_cuts_3.gd

# my kill and corrupt runs (each tree, fresh root, removed after)
"$G" --headless --audio-driver Dummy --path $TMP/752a/<tree>/godot \
  --script res://tools/qa/drv_752.gd -- --qa-752-drv=kill --qa-752-tag=audit-<tree> \
  --qa-752-root=user://qa752-audit-<tree>
"$G" --headless --audio-driver Dummy --path $TMP/752a/<tree>/godot \
  --script res://tools/qa/drv_752.gd -- --qa-752-drv=corrupt --qa-752-tag=audit-<tree> \
  --qa-752-root=user://qa752-audit-<tree>

# my windowed qa_roll_stand runs (each tree x3, alone on the GPU)
STARLIGHT_QA_GRABBER=0 "$G" --audio-driver Dummy --resolution 1280x720 --qa-no-focus-pause \
  --path $TMP/752a/<tree>/godot --script res://tools/qa/qa_roll_stand.gd
```

Result lines (kill, after): `point=right_after_sit kill_after_seat_ms=24
journal_at_seat=true journal_at_seat_text=[{"story":"roll-grove","version":1}]`;
`disk_after_kill=... journal=[yes,35B,lines=1,ok=1,bad=0,ids=["roll-grove"]]`;
`next_boot_exit=0 ... boot=[BOOT752 flag=true stand_homed=true stand_lit=true
... journal=false ...]`. Result lines (kill, before): `kill_after_seat_ms=17`
`journal=[none]` `boot=[BOOT752 flag=false stand_homed=false stand_lit=false]`
at 17 / 750 / 1451 ms; true at 1752 ms. Windowed runs: see §3. Headless seat
call samples: see §6.
