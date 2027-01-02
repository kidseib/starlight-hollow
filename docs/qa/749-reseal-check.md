# Piece 749 - read-only check of the 11.130 reseal (commit `e4f636b`)

- Date: 2027-01-02 (UTC).
- Repo: `C:\Users\error\freebuff\projects\StarlightHollow`, branch `godot-development`.
- Start HEAD: `e4f636b945c20fd139a136e9eba1ae7d35329f45` = `origin/godot-development` after `git fetch` + `git pull --ff-only` ("Already up to date"). Tracked tree clean.
- Scope: read-only. No build, Desktop, zip or product file was edited. The tool `seal_check.ps1` was read from the existing clone `C:\Users\error\freebuff\build\starlight-build-11.130\godot\tools\qa\windows\seal_check.ps1`. Only this report was added.
- Subject: the 11.130 build (`ab1d88c`), audited NO-GO by piece 747 (`123cdd5`) for three false "no collider" lines in the record, then corrected and resealed in piece 748 (`e4f636b`) with no product line changed.

## Verdict: GO

All sums verify, both seals exit 0, the two folders match, the EXE hash and size are unchanged, the ally zip verifies, and all three record copies (plus BUILD-NOTES) are corrected. Nothing failed.

## 1. Desktop folder and stamp

| Check | Stamp `C:\Users\error\freebuff\build\StarlightHollow-11.130-2027-01-01` | Desktop `C:\Users\error\Desktop\StarlightHollow-11.130-2027-01-01` |
|---|---|---|
| Files | 34 | 34 |
| Bytes (all files) | 211,332,373 | 211,332,373 |
| `SHA256SUMS` lines | 33 | 33 |
| `sha256sum -c SHA256SUMS` | exit 0, 33 OK, 0 FAIL | exit 0, 33 OK, 0 FAIL |
| `seal_check.ps1 -Seal` | exit 0 (last line `SEAL LOGS OK`) | exit 0 (last line `SEAL LOGS OK`) |

- `diff -rq` stamp vs Desktop: exit 0, 0 lines. The two folders are identical.

## 2. EXE

- Size: 208,711,088 bytes in both folders; SHA-256 `eb84dde42a4669c46a5643e17e9e7f4452389ae66690cbefc81fdae6ed891a61` in both folders.
- Matches the required `eb84dde42a4669c46a5643e17e9e7f4452389ae66690cbefc81fdae6ed891a61`, 208,711,088 bytes.

## 3. Ally zip

Path: `C:\Users\error\freebuff\build\old-builds\StarlightHollow-ally-11.130.zip`.

| Check | Measured | Claimed | Result |
|---|---|---|---|
| Size | 133,117,877 bytes | 133,117,877 bytes | match |
| SHA-256 | `331b38d87444168e5e02157f489f23bacc4da0e4606d64cd2d409460b228786e` | same | match |
| Entries (`unzip -l`) | 37 | 37 | match |
| `unzip -t` | exit 0, `No errors detected in compressed data` | - | pass |
| EXE inside zip | 208,711,088 bytes, SHA-256 `eb84dde4...ed891a61` | same as folder | match |
| 11.130 ally zips in `old-builds` | 1 | only one | pass |

## 4. Corrected "Open items carried" text

Read in three copies of the record: repo `docs/qa/746-build-11.130.md`, stamp copy `logs/build-11.130-record.md`, Desktop copy `logs/build-11.130-record.md`; and in `docs/qa/746/BUILD-NOTES.md` (repo, stamp, Desktop).

- All three record copies contain: "the raised hoop **is solid** since 742", "the Wishing court orb seats and stems **are solid** since 742", "`PerchRailBody` is solid (4 posts, north / south / east bars, vane pole)", and "only the **west top bar** and the **vane head above the pole** have no collider". The line is headed "Open items carried (collider lines corrected after audit `123cdd5`)".
- No record copy still says the raised hoop, the orb seats/stems or the perch rail/vane have no collider. The remaining `no collider` mentions are: the corrected limit (west top bar, vane head above the pole), the section 9 audit history that quotes the old false text (`ab1d88c`), and the summary of the 742 changes that names the same single limit.
- `BUILD-NOTES.md` in the repo, the stamp and the Desktop is identical (`diff` exit 0 for both). It contains the same three solid statements and the same single limit, under "Carried open items (colliders corrected after audit `123cdd5`...)".
- The two sealed record copies are identical to each other (`diff` exit 0). They differ from the repo copy only at line 153 (the piece 748 reseal paragraph): the repo copy adds the ally zip byte size and SHA-256, the sealed copies state that the archive numbers are in the repository copy and carry the filled folder total 211,332,373 bytes. This is the declared difference: an archive cannot hold its own hash, and the record inside the folder cannot hold its own byte total.

## 5. Diff `ab1d88c..e4f636b`

Two commits: `123cdd5` (747 audit) and `e4f636b` (748 corrections and reseal). Ten changed paths, all docs:

```
M docs/qa/746-build-11.130.md
M docs/qa/746/BUILD-NOTES.md
M docs/qa/746/logs/SHA256SUMS.txt
A docs/qa/746/logs/reseal-748-console.log
M docs/qa/746/logs/zip-console.log
M docs/qa/746/logs/zip-manifest-check.log
M docs/qa/746/logs/zip-sha.txt
A docs/qa/746/scripts/reseal-748.sh
A docs/qa/747-audit.md
A docs/qa/747/scripts/run-747.sh
```

- Paths changed under `godot/`: 0. No product code, test, version or config file is in the list.
- `godot/VERSION`: `godot-alpha.11.130` at `ab1d88c` and at `e4f636b` (unchanged).
- EXE: size and SHA-256 unchanged from `ab1d88c` (208,711,088 bytes, `eb84dde4...ed891a61`), as section 2 shows.

## 6. Desktop contents

- `C:\Users\error\Desktop` holds one Starlight item: the folder `StarlightHollow-11.130-2027-01-01`.
- No Starlight zip on the Desktop, and no older Starlight build folder. Nothing else on the Desktop was changed.

## Passed / not passed

- Passed: folder files, bytes and all 33 sums on both copies; both `seal_check` exits 0; folder diff 0 lines; EXE hash and size; zip size, entries, hash, `unzip -t`, one zip only and inner EXE hash; the three record copies and BUILD-NOTES corrected; changed file list docs-only; `godot/VERSION` unchanged; Desktop holds one folder.
- Not passed: none.

## Not checked

- No boot, suite run or new capture was done: this piece is a read-only check and no product line changed. The 747 audit already re-ran the probes and boots; they were not repeated here.
- The ally zip contents beyond the EXE hash, entry count and `unzip -t` (for example an extracted sums check) were not re-run here; piece 748's `zip-manifest-check.log` holds that evidence.
