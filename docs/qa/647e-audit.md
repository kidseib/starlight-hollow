# 647e — independent read-only audit of the 647c/647d third-person shot change

Repo `C:/Users/error/freebuff/projects/StarlightHollow`, branch `godot-development`.
Read from files, `git show`/`git diff` and the committed logs only. No game code, no probe,
no suite run, no export, no VERSION bump, no checkout. The only file written is this record.
Commit under audit: `27e68a3` (on `8c7f8d2`, on `ca65776`). The full suite was started by
another process in this tree at 16:41:05 UTC (`docs/qa/647e/logs/gate-start-utc.txt`); its
result is not part of this audit and was not awaited.

## 1. What changed (code)

`git diff ca65776..27e68a3 -- godot/` touches exactly two files:
`godot/player/explorer.gd` (59 added, 20 removed lines) and
`godot/tools/qa/qa_574_a5_seed_aim_redirect.gd` (11 added, 7 removed). No other game file
changed in the two commits (`git log ca65776..HEAD -- godot/`). The working tree copy of
both files matches `27e68a3` (CRLF converted; `tr -d '\r' | md5sum` = `fd441d76…` for
`explorer.gd`, `77fad932…` for the probe).

### 1.1 First person: untouched — confirmed

- The `else` branch of the view split (`aim.position = 0`, `aim.rotation = 0`,
  `aim.target_position = (0, 0, -AIM_REACH)`) is unchanged.
- Every new statement is gated on `third_person`: the reticle query and shot ray sit inside
  `if third_person:`; `head_blocked` is only set inside `if third_person and aim.is_colliding()
  and aim.get_collider() != cam_col:`; the focus/blocked test is inside
  `if third_person and cam_hit_front and cam_col is not ZapTarget:`.
- The old line `aim_blocked = false` became `aim_blocked = head_blocked`, and `head_blocked`
  is `false` in first person. So first person's `aim_blocked` is always `false` as before,
  and the named-target and near-miss code below is unchanged.
- Verified in logs: `hand-dot-follow.log` 1P sky/beside/on-reticle lines, and
  `third_person-headless.log` / `third_person-windowed.log` first band 0.96.

### 1.2 Third person rule (lines 1231–1275 of `godot/player/explorer.gd`)

1. One physics query: camera centre ray from `camera.global_position` along `-camera.global_basis.z`
   to `reticle_end` (distance camera→head along the ray + `AIM_PAST_HEAD` 0.45 + `AIM_REACH` 16.0),
   mask `aim.collision_mask`, excluding the player. Same mask and reach the 491 camera ray had.
2. If it hits and `(hit - head).dot(_look_dir()) > 0`: the shot ray starts at the head
   (`global_position + (0, 1.45, 0)`), points at the hit point, length = head→hit + 0.15 m.
3. If it hits nothing, or the hit fails that dot test: the shot ray is 0.01 m along `_look_dir()`.
4. After `force_raycast_update()`: if the head ray collides with a body other than the centre-ray
   collider (`cam_col`), the ray is reset to a 0.01 m look ray and `head_blocked = true`.
5. `aim_blocked = head_blocked`; for a non-`ZapTarget` centre-ray hit in front, `aim_blocked`
   is also true when the hit is nearer than the look focus (`aim_focus_point`) minus 0.05 m,
   measured along `_look_dir()` from the head.
6. Near-miss help (`_assist_target`, unchanged) still runs on a press when no target is held.

### 1.3 Does it do what claims 1–2 say? Mostly yes, with four holes to know about

**Confirmed parts**

- Claim 1: a target between camera and child (behind the look plane through her head) is never
  the aim target and is never zapped. The 1.55 m-behind orb is rejected by the dot test and the
  1 cm ray cannot reach it. Hand check logs: `3P lantern ... orb behind her back was left alone
  (0 zaps)`, `orb behind dot -1.55`; `3P lantern: the lantern ahead took the zap (1)`. The orb no
  longer takes `current_target`, so the near-miss cone is not switched off: `qa_third_person`
  bands are back to 0.92 / 0.96.
- Claim 2a: the shot ray can only report the body the centre ray hit (`cam_col`); anything else
  the head ray sweeps through resets it to a 1 cm miss and sets `aim_blocked = true`.
- Claim 2b: centre ray misses, or hits behind the look plane → 1 cm head ray; the hit hand check
  shows `cam_hit=<null> aim_hit=<Object#null> current=<null> zaps=0` for sky and beside.
- Claim 2c: near misses use the same cone along `_look_dir()` that first person uses; `_assist_target`
  is untouched from 491.

**Holes found by reading the code (none seen as a blocker)**

1. **Named "Click" pill still overrides the shot ray and the blocked state.** Lines 1283–1299:
   `if named != null and named != target: … target = named; aim_blocked = false`. This is the
   pre-existing 553/579/581 rule, not new here, and it wins in both views. Consequence: a press
   with the reticle at empty sky 12° above the named Star Seed, or 0.95 m beside the named book
   post, still **plants the seed / opens the book**. The probes show exactly this and pass:
   `P579 seed sky press planted=true`, `BOOK581 BESIDE … opened=true`. So the raw shot ray
   zaps nothing, but the press does not "zap nothing" for a named quest object (see §4, claim 3).
2. **A blocked/missed shot can still zap on the press through the near-miss help.** The assist
   call tests `not target` only, not `not head_blocked`; with `aim_blocked` true it requires
   `_named_line_of_sight` from the camera. So in the case where the dot is on a target but the
   head ray crossed a low box first (reticle reads `blocked`), a press can still land through
   the assist cone if the camera-to-target line is clear. This is the same 579/585 rule
   ("a blocked centre ray with a marked small prop still zaps on one press"), not new, but the
   reticle can read `blocked` and the press still zaps the dot target.
3. **A target peeking over cover from the camera but hidden from her head is now a miss.**
   If the dot is on a target whose lower part is behind a box or ledge as seen from her head,
   the head ray hits the box first (`collider != cam_col`) → reset, `aim_blocked = true`,
   `current_target = null`, reticle `blocked`. The shot comes from the head, so a box between
   head and target stopping it is consistent with the stated intent, and the record names it
   ("a wall before the dot's target"). It is a real behaviour change for peeking over cover:
   the player sees the dot on the target and reads `blocked`. Not tested by any log here.
4. **Grazing silhouette edge.** The two rays start at different points (camera and head). At the
   exact tangent of a curved or angled silhouette the centre ray can hit `cam_col` while the
   head ray, extended only 0.15 m past the hit point, misses by floating-point rounding. Then
   the target under the dot reads `empty`, not `clear`. No probe covers a tangent; the error
   band is sub-millimetre. The opposite disagreement (centre ray misses, dot just off the body)
   is harmless because the 1 cm head ray can hit nothing at range.
5. **"In front of her head" is a half-space, not "not between camera and child".** The test is
   `(hit - head).dot(_look_dir()) > 0`; anything below the head plane counts as in front even if
   it is horizontally behind her. At a steep-down look the camera sits low behind her, the
   centre ray hits the ground just in front of the camera (behind her feet), and that ground
   point passes the dot test. In that case the shot ray points from her head back and down to
   the ground. The ground is not a `ZapTarget`, so nothing is zapped by it, and a `ZapTarget`
   there would be reported as `collider != cam_col` (blocked), not taken. The orb at 1.55 m
   behind is not on that ray. So the practical effect is only that the reticle can read
   `empty`/`blocked` on that ground point; no behind-the-back target is taken.
6. **1 cm ray near the head.** If the 0.01 m look ray at her head touches a body (only possible
   inside/at a collider touching the head), `aim.get_collider() != cam_col` is true, so
   `head_blocked = true`; if that body is a `ZapTarget`, `target` is non-null but `aim_blocked`
   is true and `_zap_target_in_reach()` returns null, so nothing zaps and the reticle reads
   `blocked`. Degenerate case, no practical effect.

Reticle mapping (`godot/ui/hud.gd:1248`): `aim_blocked` → `blocked`, else `current_target` →
`clear`, else `empty`. The new `head_blocked` and the non-target near-hit therefore do reach
the dot, and in the normal cases (in front, clear body) the dot still reads `clear` only when
the body the dot is on is accepted. The two deliberate exceptions are hole 2 (blocked dot can
still zap on a press) and hole 1 (named pill makes the dot `clear` with the ray in the sky).

## 2. Probe logs check

### `docs/qa/647d/logs/` (final code `27e68a3`)

| log | line in log | matches record/reply |
|---|---|---|
| `third_person-headless.log` | `QA qa_third_person: 54 check(s), 0 failure(s)`; `ASSIST band third=0.92 first=0.96`; `AIM283 gap=0.18097 rad` | yes |
| `third_person-windowed.log` | `QA qa_third_person: 56 check(s), 0 failure(s)`; `ASSIST band third=0.92 first=0.96`; `AIM283 gap=0.17243 rad`; `START_WINDOW … got=1920x1044` | yes (windowed) |
| `aim_491.log` | `QA qa_491_3p_aim: 41 check(s), 0 failure(s)`; `AIM491 TOUCH locked=true zaps=1` | yes |
| `audit585_assist.log` | `QA qa_585_assist_line_of_sight: 20 check(s), 0 failure(s)` | yes |
| `audit574_a5.log` | `QA qa_574_a5_seed_aim_redirect: 11 check(s), 0 failure(s)`; all three reworded checks PASS | yes |
| `audit579_aim.log` | `QA qa_579_aim_quest_objects: 21 check(s), 0 failure(s)`; `P579 seed sky … ray=none … reticle=clear`; `P579 seed sky press planted=true` | yes |
| `audit581_book.log` | `QA qa_581_book_named_click: 23 check(s), 0 failure(s)`; `BOOK581 BESIDE … ray=none … opened=true` | yes |
| `hit_miss.log` | `Hit/miss sound guard: 36 check(s), 0 failure(s)` | yes |
| `whisk_clicks.log` | `G534 DONE checks=59 failures=0`; `QA qa_534_whisk_clicks: 59 check(s), 0 failure(s)` | yes |
| `audit574_a2.log` | `QA qa_574_a2_gone_target: 23 check(s), 0 failure(s)` | yes |
| `hand-dot-follow.log` | `QA hand_check_dot_follow: 12 check(s), 0 failure(s)`; 3P sky/beside `zaps=0`; 3P lantern `lantern_zaps=1 orb_zaps=0`; orb `behind_dot=-1.55`; 1P sky/beside 0, 1P on-reticle 1 | yes |

All 11 log files show `PROBE_BIN mode=project … pack=-` (dev tree, not packed). Log times are
08:32–08:39 local, before the 08:40:16 commit. Windowed runs show
`START_WINDOW before=1280x720 ask=(1920, 1044) got=1920x1044` for `aim_491`, `audit574_a2`,
`audit574_a5`, `audit579_aim`, `audit581_book`, `third_person-windowed`; `third_person-headless`,
`audit585_assist`, `hit_miss`, `whisk_clicks` have no `START_WINDOW` line (headless).

### `docs/qa/647c/logs/` (intermediate code `8c7f8d2`, not committed when these ran)

| log | line in log | matches 647c record |
|---|---|---|
| `third_person-headless.log` | 54 / 0; band 0.92 / 0.96 | yes |
| `third_person-windowed.log` | 56 / 0; band 0.92 / 0.96 | yes |
| `aim_491.log` | 41 / 0 | yes |
| `audit585_assist.log` | 20 / 0 | yes |
| `audit574_a2.log` | 23 / 0 | yes |
| `whisk_clicks.log` | 59 / 0 | yes |
| `hit_miss.log` | 36 / 0 | yes |
| `moving_targets.log` | `Moving targets smoke: 0 failure(s)` | yes |
| `audit579_pointer.log` | `qa_579_vines_pointer: 12 check(s), 0 failure(s)` | yes |
| `audit574_a5.log` | 11 / 3, the three old raw-camera-ray checks FAIL | yes |
| `audit579_aim.log` | 21 / 1, `the centre ray does not touch the seed (ray=@StaticBody3D@2495)` | yes |
| `audit581_book.log` | 23 / 1, `beside: the named rules pass while the centre ray misses the post (block='' ray=@StaticBody3D@3230)` | yes |
| `hand-orb-lantern-new.log` | 6 / 0; lantern 1, orb 0; reticle on lantern after 4 steps | yes |
| `logs/lookdir-attempt/*` | 13/41, 4/11, 1/21, 7/20, third_person 54/0 and 56/0 | yes (the rejected first attempt) |

### Opening probe (`docs/qa/647c/logs/qa_opening_loop-*.log`)

Both are dev-tree runs: `PROBE_BIN mode=project … pack=- version=godot-alpha.11.75`,
`probe-runs-*.txt` says `mode=dev-tree`, `head=ca65776` (the 647c edit was uncommitted in the
working tree at the time), `exit=1`, `37 check(s), 1 failure(s)`; the one failure is
`The lit payoff has no frame over budget` in the stderr log.

| size | destinations | Honey hand-off | payoff frame |
|---|---|---|---|
| 1200x690 | `DESTINATION_SPAWN (336,76)`, `ONE-THIRD_GROVE visible=true screen=(343,87)`, `TWO-THIRDS_WORDS (344,88)` | `HANDOFF caption='I wonder who lit the other return lanterns. Let's go find them.' voice=opening-lantern-next.ogg playing=true queue=0`, caption PASS | `PAYOFF_FRAME max=23.32 over_budget=2 over=[23.3, 22.4] samples=631` |
| 1280x720 | `DESTINATION_SPAWN (341,75)`, `ONE-THIRD_GROVE (348,85)`, `TWO-THIRDS_WORDS (348,86)` | same next-want line, `queue=0`, caption PASS | `PAYOFF_FRAME max=23.63 over_budget=2 over=[23.6, 23.3] samples=631` |

Matches the reply and the 647c record §6. `START_WINDOW skipped=qa window=1200x690 vsync=1`
(repeat 1280x720). The 647c record also lists a first 1280x720 run at **127.34 ms, 3 over**
`[23.4, 127.3, 22.9]`: **no log for that run exists in the repo** (the re-run log holds 23.63);
that spike number is stated in the prose only and could not be checked from a log.

## 3. `qa_574_a5_seed_aim_redirect.gd`, line by line against `ca65776`

`diff -u <(git show ca65776:… | tr -d '\r') <(git show 27e68a3:… | tr -d '\r')` shows 18
changed lines and no other change in the file:

- header comment (4 old lines → 8 new lines): describes the new intent and states that three
  checks were reworded with the user's approval; dummy, place and fixture unchanged
  (comment only).
- `A5 stowed: the raw aim ray hits the dummy clickable before the seed` →
  `A5 stowed: the raw aim ray does not hit the dummy clickable between the camera and the child
  (647c)`; the tested expression changes from `ray_hit == dummy` to `ray_hit != dummy`.
- `A5 whisk: the raw aim ray still hits the dummy clickable` →
  `A5 whisk: the raw aim ray still does not hit the dummy clickable between the camera and the
  child (647c)`; `ray_hit == dummy` → `ray_hit != dummy`.
- `A5 whisk: the aim stays on the clickable under the reticle (%s)` →
  `A5 whisk: the aim is empty, neither the seed nor the dummy behind her back (%s)`;
  `explorer.current_target == dummy` → `explorer.current_target == null`.

Everything else — fixture, dummy creation and position, the `print` lines, the other 8 checks,
the pill checks, the stow/stow-again sequences — is byte-identical to `ca65776`. No threshold
exists in this probe and none moved. Coverage: the old third check proved "with the whisk out,
a clickable under the reticle holds the aim"; the new check proves the weaker "aim is empty"
for the dummy that is now behind her back. The guard that the named seed does not pull the aim
with the whisk out is still asserted (`current_target != story.star_target`, unchanged). The
"target under the reticle holds the aim with the whisk out" case now rests on `aim_491`,
`audit579_aim`, `audit581_book` and `qa_third_person`, not on this probe. The check name
`A5 whisk: with the Leafwhisk out the seed does not pull the aim off the dummy (old: the seed
won)` still says "off the dummy" although the dummy can no longer be the aim target — wording
only, the assertion is valid.

## 4. Claims verdict

1. **Confirmed.** Third person: a target between camera and child (behind the look plane at her
   head) is not a target, is not zapped, and no longer turns the near-miss help off (band back
   to 0.92 vs 0.96). Caveat in §1.3 hole 5 (the test is the look-plane half-space, not a
   literal camera-to-child segment).
2. **Confirmed, with the accepted-body rule as coded.** Centre ray decides; head ray runs to
   the centre hit +0.15 m and may report only that body; anything else is a 0.01 m miss and
   `blocked`; no centre hit or a hit behind the look plane gives the 0.01 m head ray; near
   misses use the unchanged first-person cone; first person is untouched. See §1.3 for the
   edge cases (named pill override, assist after block, peeking over cover, grazing edge).
3. **Partly false as worded — the one claim that must be corrected in the record/reply, not in
   code.** For the raw shot ray and for unnamed targets it holds: `hand-dot-follow.log` 3P sky
   12° above the seed and 3P beside the post both give `aim_hit=<null> current=<null>` and
   `zaps=0`. It does **not** hold for the real named quest objects: with the "Click" pill
   showing, the existing 553/579/581 named-target rule wins and the press still acts —
   `audit579_aim.log`: `P579 seed sky … target_is_seed=true … one press with the ray in the sky
   plants the seed`; `audit581_book.log`: `BOOK581 BESIDE … ray=none … one press beside the book
   opens the celebration book`. The 647d record itself reports this correctly in §4/§5 and the
   579/581 probes check it as a PASS; only the short claim "a press at empty sky 12 degrees
   above a seed zaps nothing, and a press 0.95 m beside the book post zaps nothing" is too
   broad. Say instead: the shot ray misses; a press only acts when the pill names the target.
   This is pre-existing behaviour, not introduced by 647c/647d, so it is not a reason to stop
   the build.
4. **Confirmed.** `third_person-headless.log` 54/0 and `third_person-windowed.log` 56/0,
   `ASSIST band third=0.92 first=0.96` in both (647d logs; same in 647c logs).
5. **Confirmed.** Only three checks reworded and the header comment; fixture, dummy, place and
   all other checks unchanged; no threshold moved. Coverage note in §3.

Other numbers checked: all 11 listed 647d probes and the 647c table match the logs exactly
(§2); hand check 12/0 (`hand-dot-follow.log`); opening probe destinations and Honey caption
pass at both sizes, payoff 23.63 ms (1280x720) and 23.32 ms (1200x690), 2 over, dev tree only.

**False or unsupported**

- Claim 3 as written (see above): false for named quest objects; true for the raw ray and
  unnamed targets.
- The 1280x720 first-run `127.34 ms, 3 over` in the 647c record prose has no log in the repo.
- `docs/qa/647c/logs/probe-runs-*.txt` record `head=ca65776` while the 647c code was
  uncommitted in the working tree; the 647c probe logs carry no commit tag and (except the
  opening probe) no launch-mode tag. They are dev-tree logs of the `8c7f8d2` code, not of a
  clean commit, so treat their code identity as asserted by the record only.
- `docs/qa/647d/logs/` logs carry no commit tag either; identity with `27e68a3` is supported
  by the log times (08:32–08:39 local, just before the 08:40 commit) and by the reworded A5
  checks passing, not by a commit stamp in the log.

## 5. What could not be checked

- The full 125-entry suite (running in this tree since 16:41 UTC, separate process; not
  awaited, not run by this audit). Suite-wide effect of the accepted-body rule on probes not
  in the listed set is unmeasured.
- No packed build, no export, no sealed EXE; all numbers are dev tree (`mode=project`,
  `pack=-`).
- No probe was re-run by this audit; every number is read from the committed logs.
- No human play, pad or touch.
- The grazing-edge and peeking-over-cover cases (§1.3 holes 3 and 4) were found by reading the
  code; no log exercises them.
- The 127.34 ms spike run and the 647c launch modes cannot be verified from logs.

## 6. Verdict

**GO** to carry the code of `8c7f8d2` + `27e68a3` into build 11.115, on the condition the
running full suite passes (it is the gate, not this audit). No code fix is required first.
One correction before the record goes into the build notes: claim 3 must be worded as "the
shot ray misses; a press only acts when the Click pill names the target", because the 579 and
581 probes show the named seed and named book still act on one press with the ray off them.
