# 656 - docs fixes from the 655 audit and re-seal of build godot-alpha.11.117

Docs and re-seal only. No game file, no re-export, no threshold. Max's 655 audit
(`docs/qa/655-audit.md`, `54e672a`) gave GO with eight record errors.

## Doc fixes (commit `1177a7f`)
- `docs/qa/654-build-11.117.md` and `docs/qa/654/BUILD-NOTES.md`:
  1. `qa_331_perf`: the failure is the completion guard at `qa_331_perf.gd:198`
     (6 PASS + 1 guard); the probe has no `_complete()` and no payoff check.
  2. `qa_opening_loop`: the Words arrival caption FAIL (`No worksheet instruction
     is visible at Words arrival ...`) is the second failure of packed run 2 and
     of the `probes.sh` run (37/2 each); run 1's only failure is the payoff
     check. Added as an open intermittent finding older than this build.
  3. `qa_331_stills`: 23 PASS + 1 guard (24 checks / 1 failure), 15 stills.
  4. `qa_331_perf` measures at its own 1920x1080 window; `qa_331_stills` shoots
     at 1280x720 after launching at 1200x690.
  5. Words rim: the gate entry `rim_wall` walked it at `9f81984`, 22 PASS / 0
     FAIL, 54 s, `RIM_WALL island=words vertices=3673 lip=96 points=96 walls=1`,
     log identical to 11.116. Only the Falls ribbon was not walked.
  6. Final folder: 49 files, 219,474,968 bytes.
  7. Final 654 zip: 52 entries, 141,060,824 bytes, SHA-256
     `fef14d66d4487cd46ce62a74d13f1ff4cbf7baa9a1cbd222c91f15e568a5d67b`; the
     record copy inside the zip cannot hold the zip's own hash.
  8. `docs/qa/652/652-cove-jetty.md` 652c section: `qa_331_stills` and
     `qa_331_perf` named as examples of old probes with no `_complete()`.
- Also added `## 8. 655 audit doc fixes (656)` to the 654 record and a
  `## Sealed-EXE probes` paragraph to the 654 BUILD-NOTES.

## Re-seal (656)
- Corrected `BUILD-NOTES.md` and the record (`logs/build-11.117-record.md`)
  copied into the stamp `C:/Users/error/freebuff/build/StarlightHollow-11.117-2026-12-28`
  and the Desktop copy `C:/Users/error/Desktop/StarlightHollow-11.117-2026-12-28`;
  `SHA256SUMS` remade in both (48 entries each; 49 files each).
- `sha256sum -c SHA256SUMS`: stamp **exit 0, 48 OK**; Desktop copy **exit 0, 48 OK**.
- `diff -rq` stamp vs Desktop: **exit 0, 0 lines**.
- `seal_check.ps1 -Seal` on the stamp: **exit 0**.
- EXE untouched: **208,635,392 bytes, SHA-256
  `6376d91d894949f873a5876edd61273c24832fdbcca873d85daf5d95a62265f8`**.
- Rebuilt ally zip `C:/Users/error/Desktop/StarlightHollow-ally-11.117.zip`:
  **52 entries, 141,062,635 bytes, SHA-256
  `86640eaffdd47d880a825dda14ec00628ae65f062753bb56f0967ae0ca96af9a`**.
  The record copy inside the zip states the 654 zip hash (`fef14d66…`) and
  points here for the 656 zip, because the record is inside the zip and cannot
  hold its own hash.

## What is left open
- The `qa_opening_loop` Words arrival caption FAIL is an intermittent timing
  finding under host load, older than 11.117 (11.116 packed run 2, 11.117 packed
  run 2 and probes.sh run). The probe is not in the gate; the check was not
  changed. Whether a child sees the worksheet caption at Words arrival in
  normal play is not proven.
- `qa_331_stills` and `qa_331_perf` still lack `_complete()` (old non-gate
  probes, named in 652c, not fixed).
- The payoff frame still moves with host load; no same-hour 11.116 control.
- No human play, no pad or touch hardware, no Ally/handheld run; the stills
  were not viewed by eye in 654 or 656.
- The Falls ribbon was not walked; other jetty step-off points, the whole rim
  and the out-of-bounds reset were not walked in the EXE.
