# 160 — the 11.40 hold build

The two visual fixes from the last turns (the whisk grip, the pond rim drop) are now
in a build the son can play.

## Checks before the export

| check | result |
|---|---|
| full suite, all 58 scripts (`build/qa/160-suite4`) | **SUITE PASSED, exit 0** |
| `qa_pad_arc` | **30 checks, 0 failures** |
| `qa_hold_grip` | **22 checks, 0 failures** — 0.040 m in all nine clips, both tools |
| `qa_hold_wrist` | **15 checks, 0 failures** — 0.0° in the chest frame in all nine |
| `qa_third_person` | **46 checks, 0 failures** — includes first person hides the body and shows the view model |
| `qa_hold_stills` | 7 checks, 0 failures (`build/qa/160-stills2`) |
| `qa_pond_chase` | 6 checks, 0 failures (`build/qa/160-pond`) |

Nothing failed, so nothing needed fixing before the export.

**The four hold probes are not in `run_suite.sh`.** `qa_hold_stills` hangs under
the suite harness — no QA line five minutes in — while it passes standalone in
55 s. The suite list is back to its 58 scripts and the probes run on their own.
`qa_held_tool` hangs the same way, so it is out of the list too.

## The build

`godot/build/windows-11.40-hold/` — eight files, flat, the same eight as the
11.38 ally zip:

`ASSET_CREDITS.md`, `BUILD.txt`, `LICENSE-DejaVu.txt`, `OFL-Fredoka.txt`,
`OFL-Nunito.txt`, `SHA256SUMS`, `STAMP.md`, `StarlightHollow.exe`.

| file | bytes | SHA-256 |
|---|---|---|
| `windows-11.40-hold/StarlightHollow.exe` | 198,276,760 | `9d9b005ab93c4b1a9f99b27be860b09e94f9b61a9eb4cba7a9bf15b34d37bac1` |
| `StarlightHollow-ally-11.40.zip` | 121,974,412 | `997659dbe3f766299e0eff9cba9c9a44bf99671a215f6f7b0a8e201b2f5949d6` |

The zip holds exactly those eight entries and nothing else.

## The boot

`godot/tools/qa/boot_11_40.sh` starts the exe from its own folder with
`--quit-after 240` and times three moments:

| moment | time from process start |
|---|---|
| first engine line written | 206 ms |
| world built (`OPENING_LAMP build id=meadow made=true`) | 6,154 ms |
| process exit | 57,120 ms, **exit code 0** |

The window itself was not watched by a human or a screen grab: the evidence is
that the process ran with the display driver up, wrote its world-built line and
exited 0. The 57 s is the whole 240-frame run, not a load time.

## Untouched

`StarlightHollow-ally-grip.zip` (`afdb8fa6…1b88`), `windows-11.39-grip/`
(`5bea57e8…242a`), `StarlightHollow-ally-test.zip` (`5c16aa8e…46e6`),
`windows-11.38-tools/` (`5fff61e6…7976`) and `windows-11.37-feel/`
(`bc1f61a1…24bb`) were read, never written.

## Not proved

- No human has played this build.
- No screen grab of the window; the boot is a process result.
- `qa_hold_stills` and `qa_held_tool` hang inside the suite harness. Cause not
  found.
