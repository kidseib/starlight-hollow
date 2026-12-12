# 205 — build 11.51, packaging only

12 December 2026. Branch `godot-development`, starting at `5131dbc` (tree clean,
suite green in `godot/build/qa/204-suite/`).

## What this piece was

Cut build 11.51 and walk the whole build-verification checklist. Explicit
instruction from the owner: **do not change how the game plays — this is a
packaging job only.** So the only product edits in this piece are the two version
strings and the changelog.

What went into 11.51 since 11.50: two test probe files
(`godot/tools/qa/qa_base.gd`, `godot/tools/qa/qa_ledge_beat.gd`) and corrected
boot lines in `HANDOFF.md`, all from piece 204. No game file changed in 204, so
11.51 carries the same game as 11.50.

## The steps, in order

1. `godot/VERSION` and `project.godot` set to `godot-alpha.11.51`; two changelog
   lines added that say in plain words that no player can see a change.
   Committed as `79b3273` before anything was built, so the export and the suite
   both run on a committed, clean tree.
2. Export to a new folder: `build.ps1 -Out build/windows-11.51-turn` →
   **208,418,504 B**, the same size as 11.50 because the version strings are the
   same length. All 17 summed files in `godot/build/windows-11.50-turn/` and in
   every older pack are unchanged, though nine `*.png.import` sidecars did appear
   in the 11.50 folder at 21:25 (an import scan wrote them; piece 206 measured
   this).
3. Licences copied as 11.50 did: `assets/fonts/OFL-Fredoka.txt`, `OFL-Nunito.txt`,
   `LICENSE-DejaVu.txt`. **The credits copy is wrong:** it is
   `docs/ASSET_CREDITS.md` (the development-skills record, 13,315 B), which does
   not carry the market bell row. It should be `godot/ASSET_CREDITS.md`
   (16,246 B), the file 11.49 and 11.50 shipped. Piece 206 found this; the pack
   still holds the wrong file.
4. Headless boot of the shipped EXE: `ok=true checks=37 failures=0`,
   `falls_build_ms=733`.
5. Window boot at 1920x1050 with the stills: `ok=true checks=38 failures=0`,
   `falls_build_ms=772`, nine stills. The log reports `version=godot-alpha.11.51`,
   `renderer=gl_compatibility`, `adapter=AMD Radeon Graphics`,
   `window=(1920, 1050)`.
6. Full suite on the committed tree, once: `build/qa/205-suite2` → `tree=clean`,
   68 entries, 3,094 pass-lines, 0 fail-lines, `exit=0`, `SUITE PASSED`. The
   runner's own `suite-summary.txt` copies unedited into `logs/`.
7. `SHA256SUMS` over the same 17 files 11.50 covered; `sha256sum -c` 17 of 17 OK.
   `.import` sidecars were deleted before the sums so no imported copy is packed.
8. Ally zip one level up, `godot/build/StarlightHollow-ally-11.51.zip`,
   **142,412,590 B**, 18 entries. Unzipped into a temp folder: 18 files,
   `sha256sum -c SHA256SUMS` 17 of 17 OK. Temp copy deleted.
9. `BUILD.txt` written last, because it records the `SHA256SUMS` hash, the zip
   size and hash, and the suite verdict.

## The one red thing in this piece

The first suite run (`build/qa/205-suite`) wrote `tree=dirty`. The cause was this
piece: a small scratch script sat in the project root while that run was going.
Every entry still passed — 68 entries, 3,094 pass-lines, 0 fail-lines,
`exit=0`, `SUITE PASSED` — but a summary that says `tree=dirty` is not the
evidence the checklist asks for. The script was moved out of the tree
(`/tmp/shrink205.ps1`) and the suite was run again from scratch; that second run
is `205-suite2` and it reads `tree=clean`.

## Numbers, each one taken from a log or a hash

| Item | Value |
|---|---|
| EXE | 208,418,504 B |
| EXE sha256 | `5d6977a60a8c5c4f72d1b2a5edf419399933a352760980f2bdf303f3d44014af` |
| `SHA256SUMS` | 1,540 B, 17 of 17 OK, sha256 `4af9c8a1…e95433f7` |
| Zip | 142,412,590 B, sha256 `d785be9f4eb91bf9f7a472f4844c2b99ac333f1423396e884affdc477b56e7f5`, 18 entries, 17 of 17 OK inside |
| Headless | `ok=true checks=37 failures=0`, `falls_build_ms=733` |
| Window | `ok=true checks=38 failures=0`, `falls_build_ms=772`, 9 stills |
| Suite | `tree=clean`, 68 entries, 3,094 pass-lines, 0 fail-lines, `exit=0`, `SUITE PASSED` on `79b3273` |

## What is not proven

- Nobody has played this build. No frame timing was measured on the EXE.
- One window run on one adapter on this machine.
- The nine stills are the same nine camera stops as 11.50; the grown-up corner
  and the keys screen are not among them, so those two screens are covered only
  by `settings_pad_touch` (21 PASS lines) and `keys_pad_b_cancel_and_close`
  (23 PASS lines) in the suite.
- The zip does not hold `BUILD.txt`, since that file records the zip's hash.
- The checks do not say the game is *good*; they say it starts, builds its zones
  and passes 68 probes.

Record of the checks: `docs/qa/205-build.md`; the three stills that are committed
are in `docs/qa/205-build/`.
