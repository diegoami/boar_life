# Review 013 — the edge pocket in step 1, implementation, round 04: the merge with #12

- **Revision:** `d539394247eb2f3d72fb849fc240984b86457d21` (pull request
  #13, `fix-edge-freeze-step-one` → `main`). This round covers only the
  merge commit `d539394`, on the owner's instruction to merge #12 and then
  #13 after a combined check. Its parents are `41718a0` (#13's head,
  reviewed clean in rounds 01–03) and `570f440` (`main`, which merged #12,
  reviewed clean in `reviews/012-standing-still-impl-01..02.md`). Nobody had
  reviewed the two together.
- **File list (7):**
  - `CLAUDE.md`
  - `ROADMAP.md`
  - `reviews/013-edge-pocket-impl-01.md`
  - `reviews/013-edge-pocket-impl-02.md`
  - `reviews/013-edge-pocket-impl-03.md`
  - `scripts/sow.gd`
  - `tools/test_courtship.gd`
- **How obtained:**
  - `gh pr view 13 --json headRefOid,files` gave head `d539394…` and the 7
    files above.
  - `git log -1 --format='%H %P' d539394` gave the parents `41718a0…` and
    `570f440…`; `git merge-base 41718a0 570f440` gave `21f0347`.
  - `git diff --stat 570f440 d539394` gave the same 7 files.
  - The resolutions were read with `git show --cc d539394`,
    `git diff 570f440 d539394` and `git diff 41718a0 d539394`.

  Target proven. The checkout stayed on the detached `d539394`, clean,
  except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context
  subagent session selected by the coordinating session. It has not seen
  the implementation of either pull request or the merge.
- **Mode:** Claude.

## What I checked

### The resolutions

- **Code.** For `scripts/sow.gd`, `tools/test_courtship.gd`, `ROADMAP.md`
  and `scripts/instruction_panel.gd`:
  - I compared the changed lines of `21f0347..41718a0` with those of
    `570f440..d539394`;
  - I compared the changed lines of `21f0347..570f440` with those of
    `41718a0..d539394`.

  All eight pairs are identical. Each side's change reaches the merge
  whole: nothing is lost, duplicated or changed.
  - `sow.gd:178-188, 212-220`: #13's `EDGE_SLACK`, `SWEEP_LENGTHS` and
    `swept_walks`, and #12's `LEAD_CLOSING`, `boar_still_time` and
    `closing_on_boar`. Each is declared once, with #12's variables first.
  - `test_courtship.gd`: #12's `CORNER`/`CORNER_BOAR` and #13's
    `EDGE_POCKETS`/`SWEEP_SPOTS` are both there. `_run` calls the pocket
    and grain checks after `_edge_courtships`. The whole-run checks
    `filled_closing` and `filled_standing` cover them.
- **`CLAUDE.md`.** I split the courtship row at `; ` and `. ` into 35, 44,
  39 and 48 clauses for the base, #13, #12 and the merge.
  - The merge is exactly #13's clauses plus #12's. #12's four rewritten
    step-1 clauses replace the base's three. #13's five pocket and grain
    clauses follow "step 1 is done within 90 s". The probe notes end the
    row in order: the base's, #12's two, then #13's three.
  - The row still has 7 `|` and one closing `|`.
  - The rest of the file differs from each parent only by the other
    side's made-to-fail sentences: #12's first, then #13's.
  - The file is UTF-8 with no CR.

### The interplay

- **Code.** #12 gates the fill at `sow.gd:418-419`. #13's sweep
  (`sow.gd:645-677`) only chooses where she walks. No sweep walk can make
  the bar fill once `boar_still_time > follow_stand_time`. A sweep walk
  back past him fills the bar only while `closing < LEAD_CLOSING`.
- **Probe.** `<scratch>/probe_m13.gd` is the combined test with `_run`
  replaced. It uses 29 starts:
  - pocket A (31.4, −29.2) and pocket B (−39.0, 22.5), with the test's
    boars;
  - #12's corner (−30.7, −21.0);
  - the third pocket (38.8, −16.1), with the boar 5.7 m inward;
  - the census's one open spot, (−46, 0), with the boar 45° off her
    inward side;
  - 12 bearings 43 m out, each with the boar 5.7 m off at ±45° from
    inward.

  From each start, `Sow._begin_courtship()`. Then the boar stood still for
  40 s, and then, from the same start, the test's follower followed for
  up to 120 s. Seeds 11–14.
  - **Standing still, all 29 starts on every seed:**
    - the bar rose to at most 3.60 s, never over #12's 4 s;
    - step 2 was never reached;
    - from every start except (−46, 0) she walked 25.8–44.6 m and lost
      interest.
  - **With the follower:** every start but (−46, 0) finished step 1 in
    16.7–26.7 s.
    - Longest stand in the band: 0.0 s.
    - Longest hold of the bar: 7.4 s, pocket B, seed 14, finished at
      22.4 s.
    - Farthest from the centre: 45.9 m.
    - Whole-run `filled_closing` and `filled_standing`: 0 on every seed.
  - **Result:** the combination does not freeze step 1 at the edge, and
    standing still does not finish it again.

## Findings

1. **non-blocking — courtship seed 42 fails on `d539394`. The failure comes
   from #12, not from the merge.**
   - **The failure:** `test_courtship: FAIL — in step 1 (it was step 1),
     running at her makes her run after 39 frames` (`tools/test_courtship.gd:971`,
     reached from `:582`). 95 checks pass.
   - **Where it comes from:**
     - `570f440` (main after #12) fails the same way;
     - `41718a0` (#13 alone) and `21f0347` (the base) pass seed 42.
   - **The cause** (`<scratch>/diag_rush.gd`, the test with prints):
     - before the rush the follower is done: bar 4.00, 7.15 m from her,
       as `:581` asks;
     - the boar then stays at 0.00 m/s for frames 0–20, held by a trunk;
     - the test's stuck check sidesteps at frame 20
       (`test_courtship.gd:1486-1494`), and he is at 1.15 m/s by frame 25;
     - she runs at frame 39.

     The 20-frame bound assumes a clear way to her. #12 changed the run's
     course before this point, adding the corner stand and the new fill
     rule, and on seed 42 that course now puts a trunk in the way. Neither
     sow nor panel is at fault.
   - **Why non-blocking:**
     - the gate's seed passes;
     - the row claims only "seeds 1–5 pass as well";
     - the coordinating session's seeds 1–10 pass, and so do my seeds 11,
       17 and 23 (96 checks each).
   - **Recommended, for the owner, as a follow-up on `main`:** start the
     rush from a clear line, or allow the stuck check's sidestep. Until
     then, name seed 42 as a known failing seed wherever seeds are quoted.
2. **non-blocking — the merged row calls a freeze open that #13 closes.**
   - #12's probe note, kept at the end of the courtship row
     (`CLAUDE.md:104`), says "from the 64th she froze at the edge on a
     lead-walk rule the fix does not touch".
   - That 64th start is (31.4, −29.2) with the boar at (25.8, −28.2)
     (`reviews/012-standing-still-impl-01.md`, finding 3). A few clauses
     earlier, the same row gives that start as #13's first pocket, which
     the sweep now takes on.
   - My probe confirms it: pocket A finishes step 1 in 16.8 s on each of
     seeds 11–14, and the gate's pocket check gives 15.0 s of leading on
     every seed I ran.
   - Read as one description, the row does not say they are the same
     start.
   - **Recommended:** add "(the first pocket above, which the sweep now
     takes on)" after "as she does there before the fix".
3. **non-blocking — the import crash was not reproduced, and the gates
   table asks for a flake to be recorded.**
   - **My runs:** 7 fresh-copy imports of `d539394`, one Godot at a time.
     - Two were inside full gate runs. Both passed, with 0 warning lines.
     - Five were `godot --headless --path . --import` alone. Each exited 0
       with no `ERROR:` line.
   - **What cannot be traced:** the exit 139 (a segfault) came before any
     test. The first attempt's log was not kept, so its cause cannot be
     traced. The coordinating session's retry reported "1 warning line(s)",
     but my two gates reported 0. What that warning was is not known.
   - **The rule:** the smoke gate's row says "repeat only if a flake is
     ever seen, and record it". Neither the PR body nor a comment
     mentions the crash.
   - **Recommended:** record it in the PR: the gate, the exit code, that
     it came in `--import` on a fresh copy, and that 1 retry here and 7
     imports in this review passed. Keep the log if it happens again.
4. **non-blocking — at the one spot with no way on, #12's panel line asks
   for something she cannot give.**
   - **The spot:** (−46, 0), with the boar 5.7 m off at 45° from her inward
     side. The census left it open in round 03, for the owner.
   - **What happens:** she waits for him to move. The test's follower
     stands, since she is inside 7.6 m.
     - Step 1 holds for all 120 s on seeds 11–14.
     - Standing still, she never leaves, so the courtship never lapses.
   - **The panel:** after 4 s, #12's line reads "Standing still is not
     following — walk after her when she pulls ahead"
     (`instruction_panel.gd:277-278`). She will not pull ahead until he
     moves.
   - **Not a regression:** before #12 the panel said "Good — 6 m behind
     her. Keep with her." The new line at least tells him to move.
   - **Recommended:** the owner may want to weigh this with round 03's
     residual. No change is needed for this merge.
5. **non-blocking, cosmetic — the made-to-fail join was not re-wrapped.**
   - `CLAUDE.md:263` is 100 characters: "standing-still pull request). The
     pocket and grain checks at the edge went red against `21f0347`'s".
     The paragraph around it wraps under 80.
   - The rendered text is unaffected.

## The rest

- **The gate on fresh copies of `d539394`:** passed twice, 0 warning lines
  each.
- **Courtship seeds beyond 1–10:**
  - 11, 17 and 23 pass with 96 checks each;
  - 42 fails (finding 1).
  - On every one of them:
    - both pockets' first walks are swept and end 44.990 m and 45.958 m
      out;
    - each pocket finishes after 15.0 s of leading;
    - the grain spots give a 1.00 m walk and a 4.00 m walk;
    - both whole-run fill checks count 0 frames;
    - both stand checks fill the bar to 0.0 s.
- **CI:** `gh pr checks 13` shows `smoke` pass (1m1s) and GitGuardian pass.
- **The rules:**
  - I checked for a running Godot before every start, and none was running.
  - All runs were foreground, headless, and on copies made by
    `git archive | tar -x`, each checked for `project.godot` and
    `scenes/main.tscn`. Every copy was deleted after its Godot exited.
  - One exception: the probe ran seeds 11–14 one after another on one
    copy that nothing else wrote to. Every other run had its own copy.
  - No Godot of mine is running.

## Verdict

- **The resolutions are right.** Each is a clean union: every changed line
  from both sides reaches the merge, and the `CLAUDE.md` row is still one
  well-formed row.
- **The two fixes work together** at the edge. They do not freeze step 1
  there, and standing still does not finish it.
- **The gate and CI are green.**
- **The findings.** Seed 42's failure comes from `main` (#12). It is a
  test-geometry issue, left to the owner as a follow-up. The rest are
  records and wording.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `7ee4c8e` (merge of pull request #13 at `bb8b06d`, which
holds `main` with #12 merged in, `d539394`), merged by the owner's instruction
to the coordinating session, 2026-09-25.

| aim | evidence |
|---|---|
| she never stands still for good at the wood's edge in step 1 | rounds 01–03 of this review on `41718a0`; round 04 on the merge: 29 edge starts on seeds 11–14, step 1 done in 16.7–26.7 s with the test's follower from every start but (−46, 0), where no way on is open |
| the fix and #12's leading rule work together | round 04: with a standing boar the bar never rose above 3.6 s; both edge pockets finish step 1 after 15.0 s of leading on seeds 1–10 |
| the gates are green, locally and in CI | the gate on fresh copies of `d539394` (twice by round 04, once here after a flake); courtship seeds 1–10, 11, 17 and 23 pass; `smoke` passed on `bb8b06d` (run 36164382767) and on `main` at `7ee4c8e` (run 36164519740): `gates: PASS … (0 warning line(s))` |

A flake, recorded as the gates table requires: the first gate attempt on
`d539394` crashed in `godot --import` with exit 139, before any test; the
retry passed, and seven further fresh-copy imports were clean. Its log was not
kept, so its cause is unknown.

Left open: round 04's findings — courtship seed 42 fails on `main` since #12
(a test fix); the `CLAUDE.md` courtship row still calls the 64th start's
freeze open, which this change closes; at (−46, 0) the panel's advice cannot
be followed; one unwrapped line at `CLAUDE.md:263`.

— Claude Opus 5.5 (claude-opus-5-5), implementer
