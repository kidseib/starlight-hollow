# 190 — build 11.48

## What was done

Cut the first Windows build that carries the Falls apron, the re-stoned ledge, the
Words blooms and hue stones, and the cool fill light from piece 189. The order was
the one the brief set: version, export, hashes, both boots, stills from the shipped
binary, the Ally zip, the notes, an independent audit, then the commit.

- Version copies `godot/VERSION` and `godot/project.godot`
  (`application/config/version`) both read `godot-alpha.11.48`; `CHANGELOG.md`
  carries two player-facing lines under `Unreleased`.
- `godot/world/qa_170_build.gd` gained two still blocks, so the shipped build can
  photograph the Words glade at night and the Meadow arrival stand. It is a QA
  harness, not world art: no gameplay, look or world file was changed in this
  piece.
- Export: `godot/tools/qa/windows/build.ps1 -Out build/windows-11.48-turn`, into
  `godot/build/windows-11.48-turn/`. `windows-11.47-turn/` was not touched and
  still verifies 7 of 7 against its own `SHA256SUMS`.

## What the audit changed

The first export was taken before the version bump was committed, with a dirty
tree; it was thrown away and rebuilt from `8d8c7ef`. An independent audit ran
after the first stamp and named six things, all fixed before this commit:

1. the headless build time was quoted from the discarded run (742 ms); the
   shipped log says **767 ms**,
2. the window build time the same way (956 ms); the shipped log says **959 ms**,
3. "tree clean at the export" was wrong — one untracked docs folder was present,
   and the green suite is from `997d66b`, not from the exported commit,
4. a sentence compared the shipped hash with the discarded one; no file held the
   discarded hash, so the sentence is gone,
5. `STAMP.md` said 23:06 UTC while `BUILD.txt` said 23:04; the stamp now quotes
   `BUILD.txt`,
6. the stamped folder had no notes, logs, stills or before-and-after pair; all
   four are inside it now, and the folder's `SHA256SUMS` covers fourteen files.

The audit also noted that the apron body and the ledge rock band are 184/185
claims that this piece did not re-measure. The notes and the stamp now say so.

## Numbers

See `docs/qa/190-build.md`. In short: EXE **208,384,176 B**, sha256 `6004a55d…`,
zip **137,164,467 B**, sha256 `fa4a5e1e…`, headless **exit 0 / 36 checks / 0
failures**, window **exit 0 / 37 checks / 0 failures**, six stills in
`docs/qa/190-build/`.

## Not proven

Nobody has played this build. One window run on one AMD desktop adapter. No frame
timing on the EXE. The Meadow arrival still is the harness's stand after travel,
not the first frame a child sees.
