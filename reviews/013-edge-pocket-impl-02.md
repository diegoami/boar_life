# Review 013 — the edge pocket in step 1, implementation, round 02

- **Revision:** `a96b0cec0d73a7d2ccff02a5eb7fba1251c54125` (pull request #13,
  `fix-edge-freeze-step-one` → `main`).
- **File list (5):** `CLAUDE.md`, `ROADMAP.md`,
  `reviews/013-edge-pocket-impl-01.md`, `scripts/sow.gd`,
  `tools/test_courtship.gd`.
- **How obtained:**
  - `gh pr view 13 --json headRefOid,files` gave head `a96b0ce…` and the 5
    files above.
  - `git rev-parse HEAD` in the worktree gave `a96b0ce…`.
  - `git merge-base origin/main HEAD` gave `21f0347`, and
    `git diff --name-only 21f0347..HEAD` gave the same 5 files.
  - Since round 01 (`5d528e9`) there are three commits:
    - `1d9fe90`: the sweep and the check;
    - `868210f`: the records;
    - `a96b0ce`: round 01's file, byte-identical to the one this reviewer
      wrote.

  Target proven. The working tree was clean and was not switched. After the
  review it is clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), the fresh-context
  subagent that wrote round 01, continued for the re-review
  (`PRINCIPLES.md`, "Reviewer sessions"). It was selected by the
  implementer's session and has not seen the implementation session.
- **Mode:** Claude.

## How Godot was run

- The rules were the same as round 01: after the go-ahead file, with a
  machine-wide `Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"`
  count of 0 before every start, one Godot at a time, headless, each under
  `timeout`.
- Each run used a fresh `git archive a96b0ce` copy under
  `<scratch>/review013/`, holding `project.godot` and `scenes/main.tscn`, and
  imported headless first.
- Round 01's copies and `<scratch>/review013/tmp` had been deleted between
  rounds. The first gate run below therefore ran with a missing `TMPDIR`
  (see "The gate and CI").
- The copies:
  - `r2_gate_a96b0ce`: the head as it is.
  - `r2_red_sow5d528e9`: the head, with `scripts/sow.gd` from `5d528e9`
    (round 01's sweep). Both files were checked with `diff`.
  - `r2_break_pass4cap45`: the head, with pass 4's cap raised from
    `roam_radius` to `edge_radius` (`scripts/sow.gd:605`), and a print at
    the top of `_sweep_lead_walk`.
  - `r2_probe_a96b0ce`: the head, plus two probe scripts of the reviewer's
    own, `tools/probe_r2.gd` and `tools/probe_r2b.gd`.

## What was checked

### The gate and CI

- **First run.** `TMPDIR=<scratch>/tmp PROJECT=<r2_gate_a96b0ce> bash
  tools/gates.sh`, a copy of the gate changed only to keep its log. It
  printed `gates: PASS` with 0 warnings. But `<scratch>/tmp` had been
  deleted, so `mktemp` failed and the encoding canary compared empty names.
  That run's canary proved nothing.
- **Second run.** With the directory re-made, on the same copy:
  `gates: PASS — import clean, scripts parse, 300 frames, the discovery,
  fox, camera, sow, courtship and piglets tests without errors (1 warning
  line(s))`, in 98 s. All six `test_*: PASS` lines are in the log.
  - The warning is Jolt's `job system exceeded the maximum number of jobs`,
    during the sow test. It is an engine message unrelated to this change,
    and the sow test passed.
  - The four pocket lines:
    - (31.4, −29.2): the first walk ends at 44.594 m; step 1 is done after
      15.0 s of leading; longest still 0.0 s.
    - (−39.0, 22.5): the first walk ends at 45.890 m, beyond 45.025 m; the
      same.
- **CI.** `smoke` passed on run 36154520792, whose `headSha` is `a96b0ce…`.

### The fix (`scripts/sow.gd:174,609-647`)

- **Round 1** (`:623-629`) is round 01's sweep at 5° instead of 10°. Its cap
  is `max(edge_radius, where she stands)`.
- **Round 2** runs only when round 1 finds nothing and she stands inside
  46 m (`slack_out > standing_out`, `:627-628`). It ends no farther out
  than 46 m.
  - Her walks therefore cannot creep outward: from 46 m on, only round 1
    runs, and it ends no farther out than she stands.
  - 46 m, plus her body's 0.425 m, is inside the trees' 47 m.
- **Pocket 2.** `probe_r2.gd` placed her at (−39.0, 22.5), 45.025 m out,
  with the boar at (−35.0, 18.5).
  - Round 1 finds nothing there.
  - `_start_lead_walk` walks her 4.00 m to 45.890 m, which only round 2
    allows.
- **The header** now says 2–8 m for the last pass (round 01, finding 4).

### The new checks

- **Red of the head's test on `5d528e9`'s sow:**
  `test_courtship: 3 failure(s)`, all at (−39.0, 22.5):
  - the first walk (`no walk in 0.5 s`);
  - step 1 (`not in 90 s`, `longest 90.0 s`);
  - the whole-run leading check (`longest 90.0 s, at (-39, 23)`).

  The first pocket passed. This is exactly what the PR and `CLAUDE.md`
  record.
- **The first-walk check** (`tools/test_courtship.gd:945-955`):
  - The spot's own radius raises `beyond` to 45.025 m. The comparison is
    strict. Round 1 and pass 4 both end no farther out than she stands.
  - So at pocket 2, the check does prove that round 2 ran.
  - At pocket 1 it proves less than it says (finding 2).
- `still_leading` is now reset per pocket (`:959`).

### The census claims

`probe_r2.gd` makes one lead-walk pick at each of 36 bearings × 41, 42, 43,
44, 45, 45.5, 46 and 46.5 m × a boar 5.7 m off on 8 sides (skipped beyond
46 m) × 3 seeds, on the head's sow. It skips trunk spots.

- **Calls:** 4,005; 3,639 of them out to 46 m. That is the PR's 3,639
  exactly. The PR's total of 4,239 must come from a different rule at
  46.5 m.
- **No walk:** 18, the PR's number, at the PR's spots: (42.8, 15.6) at
  45.5 m, (43.2, 15.7) at 46.0 m, and bearing 180° at 46.0 and 46.5 m.
- **Farthest walk end:** 46.49 m. **Nearest pass by him:** 5.01 m. Both
  are the PR's figures.
- **Not re-run:** the "31 before round 2 and the 5° steps" and the PR's
  dynamic probe. Round 01's census on round 01's sweep (57 falls to the
  sweep, 8 empty, all at 45 m) is consistent with them.

### The records

- The `CLAUDE.md` courtship row and the history paragraph match the checks
  and the red runs above, except in the residual-case clauses (finding 1).
- The `ROADMAP.md` step-1 paragraph (`:494-510`) matches the code, again
  except in the residual case.
- The PR body answers round 01's findings 3 and 4 correctly:
  - it says pass 4 is now held by no check;
  - it says the sweep runs wherever one call of passes 0–4 fails.

## Round 01's findings

1. **The pocket at 45 m.** Opened, and checked: red without round 2, green
   with it. The residual case is stated, but its reason is wrong (finding 1
   below).
2. **The check could quietly stop testing the sweep.** Answered with the
   first-walk check. It works at pocket 2. At pocket 1 it holds only while
   passes 0–4 keep their 43 m cap (finding 2 below).
3. **Pass 4 is held by no check.** Answered in the PR body; it was already
   in `CLAUDE.md`. Closed.
4. **The sweep runs beyond the pocket in play.** The PR body is corrected
   and the header's range is fixed. Closed.

## Findings

1. **blocking — the residual case is put to the owner on a premise the
   reviewer's probe disproves.**
   - **What the records say.**
     - `CLAUDE.md:104` (the courtship row's failure model): at the three
       spots "every way that keeps her comfort distance of him meets the
       trunk or leaves the wood", "with the boar straight inward".
     - `ROADMAP.md:508-509`: "Where none is — wedged against a trunk
       45.5 m or more out, with the boar straight inward within 6 m — she
       waits".
     - The PR body's owner question: "walking on would mean breaking one of
       two things: going within her comfort distance of him … or leaving
       the wood", with the recommended default "accept it".
   - **What the probe shows.** `probe_r2b.gd` tried every 1°, at 1–8 m in
       0.5 m steps. It used the sweep's own rules about him, `_clearance`
       (the same test as `_blocked`), and the sweep's own cap of 46 m.
     - **At (43.2, 15.7), 46.0 m out,** with the boar at (39.2, 11.7),
       61 ways are open inside the cap:
       - 2.0 m at −86° to −89° from straight away from him, ending
         45.22–45.32 m out and 6.07–6.17 m from him;
       - 2.5 m at −86° to −88°, ending 45.08–45.16 m out;
       - 1.0 m at −66° to −77°.

       Round 2's 5° steps test only −85° and −90° at 2 m, and it never
       tries 1 m. `_sweep_round` and `_start_lead_walk` both return false
       there.
     - **At (42.8, 15.6), 45.5 m out,** five 1.0 m ways are open inside the
       cap (−36° to −40°). The sweep's shortest walk is 2 m.
     - **At bearing 180°,** no way is open inside 46 m. But the open ways
       end 46.70 m and more out from (−46.0, 0.0), and from 46.44 m out
       from (−46.5, 0.0). The trees stand to 47 m (`scripts/sow.gd:171-174`
       says so itself). So "leaves the wood" is not right there either:
       the way is refused by the 46 m cap, not by the wood's edge.
   - **The boar is not straight inward.** In every one of the 18 empty
     calls he stands 25°, 70° or 45° off straight inward (sides 5 and 6 at
     bearing 20°, side 1 at bearing 180°).
   - **Why this blocks.** Nothing here is dangerous in play. The case is
     rare: 18 of 4,005 calls, at 45.5 m or more, with the boar standing
     within 6 m. But the change asks the owner to accept a limit, and gives
     as its reason that no way keeps her comfort distance inside the wood.
     At two of the three spots, a way that does exists, and a finer sweep
     would take it. The owner should decide on the true alternatives.
   - **Required.** Correct the three statements:
     - the residual is where the sweep's grid (5°; 8, 6, 4, 3, 2 m) and its
       46 m cap find no way;
     - give the boar's true bearing.

     Then either:
     - put a finer or shorter sweep to the owner as an option beside
       "accept it", with its cost; or
     - make that change here. For example: 1° steps in round 2 only, or a
       1 m length, recorded, re-censused, and with the reason for leaving
       bearing 180° to the owner.
2. **non-blocking — at pocket 1 the first-walk check holds only while passes
   0–4 keep their 43 m cap, and the PR body claims more.**
   - The PR body says: "If the trees or the other passes change and a random
     pass opens the pocket, this check goes red." The check's own message
     says "her first walk is her last pass's sweep" (`:954`).
   - **Break `r2_break_pass4cap45`:** pass 4 capped at `edge_radius`
     instead of `roam_radius` (`scripts/sow.gd:605`).
     - At pocket 1, pass 4's random pick took her to 44.482 m, and the
       sweep never ran there. The print fired only at pocket 2.
     - The check still printed `ok — … her first walk is her last pass's
       sweep, ending beyond 43.000 m from the centre (44.482 m)`.
     - `test_courtship: PASS`.
   - A change to the trees alone would still turn it red, as claimed.
     Pocket 2's check is strict against where she stands, so it is sound.
   - This is the limit of the sign round 01 suggested. The reviewer shares
     the blind spot and names it here.
   - **Recommended:** pin each pocket's first walk end, within 1 mm, to the
     sweep's deterministic pick (44.594 m and 45.890 m on the head). A
     random pass would have to land within 1 mm of it. Or narrow the PR's
     claim, and the check's message, to "ends beyond where passes 0–4 can
     end one".

## Verdict

- **What holds.**
  - The fix for the second pocket is sound and bounded: round 2 only from
    inside 46 m, and never beyond 46 m.
  - The new checks go red without it, exactly as recorded.
  - The gate is green on the head, and so is CI.
  - The census numbers the PR states, reproduced on this reviewer's own
    grid, match.
  - Round 01's findings 3 and 4 are closed.
- **Finding 1 blocks.** The residual case is left to the owner with a
  reason that is wrong at two of its three spots, and the owner's choice
  rests on it. The fix may be only a correction of the records and the PR
  body, and an honest option beside "accept it".
- **Finding 2** is a smaller over-claim about what the first-walk check
  proves.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
One blocking finding remains (finding 1).
