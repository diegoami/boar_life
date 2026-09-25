# Review 013 — the edge pocket in step 1, implementation, round 01

- **Revision:** `5d528e9788ded6a8862aebf93e3e8fc7eb5bb1c9` (pull request #13,
  `fix-edge-freeze-step-one` → `main`).
- **File list (4):** `CLAUDE.md`, `ROADMAP.md`, `scripts/sow.gd`,
  `tools/test_courtship.gd`.
- **How obtained:**
  - `gh pr view 13 --json headRefOid,files` gave head `5d528e9…`, base
    `main`, and the 4 files above.
  - `git rev-parse HEAD` in the worktree gave `5d528e9…`.
  - `git merge-base main HEAD` gave `21f0347`, and
    `git diff --name-only 21f0347..HEAD` gave the same 4 files. The branch
    holds `7f96524` (the fix and the check) and `5d528e9` (the records).
    `main` has since moved to `ced914e`, which touches only
    `reviews/011-piglets-impl-01.md`; the merge base is unchanged.

  Target proven. The working tree was clean and was not switched. After the
  review it is clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  selected by the implementer's session. It has not seen the implementation
  session.
- **Mode:** Claude.

## How Godot was run

- Godot started only after the go-ahead file existed. Before each start,
  `Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"` counted 0.
  One Godot at a time, headless only, each under `timeout`. No windowed run
  and no `--write-movie`.
- Every run used a fresh `git archive` copy under `<scratch>/review013/`.
  Each copy held `project.godot` and `scenes/main.tscn` and was imported
  headless before its first test. `<scratch>` is the implementer session's
  scratchpad. Temp files went to `<scratch>/review013/tmp`. No copy has been
  deleted yet.
  - `gate_head_5d528e9`: `git archive 5d528e9`.
  - `red_old_sow`: `git archive 5d528e9`, with `scripts/sow.gd` replaced by
    `git show 21f0347:scripts/sow.gd`. Both substitutions were checked with
    `diff`.
  - `probe_head`: `git archive 5d528e9`, with a print and two counters
    wrapped round `_sweep_lead_walk` (the sweep's body unchanged). It also
    holds two probe scripts of the reviewer's own, `tools/probe_pocket.gd`
    and `tools/probe_edge45.gd`.

## What was checked

### The gate and CI

- `TMPDIR=<scratch>/tmp PROJECT=<gate_head_5d528e9> bash tools/gates.sh`,
  from the worktree: `gates: PASS — import clean, scripts parse, 300 frames,
  the discovery, fox, camera, sow, courtship and piglets tests without
  errors (1 warning line(s))`.
- That first run came from a copy that had never been imported. The gate
  deletes its log, so the warning could not be read. The same gate was run
  again on the same copy, changed only to keep its log. It gave the same
  PASS line with `0 warning line(s)` in 101 s. Each of the six
  `test_*: PASS` lines is in the kept log.
  - Kept log, line 286:
    `ok — in the pocket at the edge, at (31.4, -29.2) … step 1 is done
    (after 15.0 s of leading) … (longest 0.0 s, at (31.4, -29.2), 42.9 m
    from the centre)`.
  - Kept log, line 300: the whole-run leading check, `longest 0.0 s`.
- CI: `smoke` passed on run 36151229275, whose `headSha` is `5d528e9…`.

### The diagnosis

`probe_pocket.gd` placed the sow at (31.4, −29.2) and the boar at
(25.8, −28.2), 5.69 m off, in step 1.

- **Census.** It tested pass 4's rules at every 5°, at lengths 2–8 m in 1 m
  steps: 504 samples. The first rule each failed:
  - 258 ended beyond 43 m;
  - 177 failed the comfort rule;
  - 69 met a trunk;
  - **0 were open.**

  With the cap at 45 m, 71 were open. All of them ended between 43.0 and
  45 m, for example −55° to 0° at 2 m. The PR counts on its own grid
  (166 / 147 / 47 of 360). The grid differs but the conclusion is the same.
- **Seeds.** With the head's `_start_lead_walk` at that spot, rng seeds 1–50
  each failed passes 0–4 and reached the sweep, and the sweep found a walk
  every time.
- **Verdict.** The cause is the ground, not the draw, as the PR says: the
  43 m cap, the comfort rule and one trunk together shut every way.

### The fix

- **Placement.** `scripts/sow.gd:606` calls the sweep only after passes 0–4
  fail. It draws no random numbers.
- **Where the sweep ran.** On the instrumented copy, `test_courtship.gd`
  reached the sweep exactly once in the whole run: at the pocket, on the
  first call. It led 8.0 m straight away from him, to (37.5, −24.1),
  44.59 m out. `test_sow.gd` never reached it. Both printed PASS.
- **So in the gate,** every path except the pocket is unchanged, rng draws
  included.
- **In play, it runs more widely** (finding 4).
- **The sweep's rules.**
  - The rules about him are the same as passes 3–4 (`:624-626` against
    `:597`).
  - The trunk rule is the same `_blocked`.
  - Like pass 4, it ignores places and home. It is new in three ways: the
    cap is `max(edge_radius, from.length())` (`:615`), it has lengths down to
    2 m, and it is ordered and deterministic.
  - It ends no farther out than the 45 m where her steering turns from the
    bank. The trees run to 47 m and the bank's foot is at 50.4 m
    (`scripts/main_world.gd:4-8`). So no sweep walk leaves the wood.

### The check

- **Red before the fix.** On `red_old_sow` (the head's test, `21f0347`'s
  sow), `test_courtship.gd` gave `test_courtship: 2 failure(s)`:
  - the pocket: `step 1 is done (not in 90 s) … (longest 90.0 s, at (31.4,
    -29.2), 42.9 m from the centre)`;
  - the whole-run leading check: `longest 90.0 s, at (31, -29), 71 m from
    the Wallow`.

  This is exactly what the PR and the `CLAUDE.md` row record.
- **B1, the sweep capped at 43 m.** The census above shows no way open at the
  pocket under that cap, on a finer grid than the sweep's. So B1's red
  follows. It was not re-run.
- **What the check measures.** `tools/test_courtship.gd:931-951` reuses the
  edge courtships' measure and bookkeeping (`:906-920`), and restores the
  whole-run maximum correctly. It measures what it claims. Its one weakness
  is finding 2.

### The records

- The `CLAUDE.md` courtship row's new clause matches the test.
- The failure-model addition and the history paragraph match the red runs
  reproduced above. The PR's dynamic probe (16 bearings × 2 radii × 8
  sides) was not re-run; the census above is independent evidence for the
  same diagnosis.
- `ROADMAP.md:494-502` describes the sweep correctly, with two gaps (findings
  1 and 4).

### Overlap with #12 (a note, not a finding)

`git merge-tree --write-tree HEAD origin/fix-standing-still-step-one` gives
content conflicts in `CLAUDE.md` and `tools/test_courtship.gd`.
`ROADMAP.md` and `scripts/sow.gd` merge cleanly. This is as the PR body
says. Whichever lands second resolves the conflicts and runs the gate again.

## Findings

1. **non-blocking — a pocket is left at the sweep's own ceiling, 45 m out,
   and the sweep itself can bring her near it.**
   - **The rule.** `scripts/sow.gd:615,622` refuses every way that ends
     farther out than `max(edge_radius, from.length())`. At 45 m or beyond,
     any way along the edge ends farther out, so only ways inward count.
   - **Static census.** `probe_pocket.gd` placed her at 36 bearings × 41,
     42, 43, 44 and 45 m. The boar stood 5.7 m off on 8 sides, and 3 seeds
     were drawn each: 2,799 calls. The sweep found nothing in 8 calls. All 8
     were at 45 m, at (15.4, 42.3), (−15.4, 42.3) and (−39.0, 22.5).
   - **Dynamic probe.** `probe_edge45.gd` began the courtship at
     (−39.0, 22.5) with the boar standing at (−35.0, 18.5), 5.66 m off. She
     moved **0.00 m in 20 s on seeds 1, 2 and 3**, calm and in step 1. The
     sweep ran 39 times each and found nothing. The test's follower stands
     within 6 m, so it would wait there for good, as it did at the old
     pocket.
   - **Other starts.** The other 15 starts in that probe walked 19.7–25.9 m.
   - **Reach.** She gets to 45 m only by moving off, or by the sweep, which
     ends as far out as 45 m. From the pocket it took her to 44.59 m. The
     gate, and the PR's probe, never met this case.
   - **The record.** `ROADMAP.md:502` says "So she never stands still for
     good while any way is open". That is true only if "open" means the
     sweep's own 45 m rule. Ways along the edge at 45 m are clear of trees.
     The same passage (`:501`) gives the cap as 45 m but leaves out "or than
     she stands, beyond it" (`scripts/sow.gd:612-613,615`).
   - **Recommended:** at least record the residual case, 45 m and beyond,
     in `ROADMAP.md` as open work, and add the "or than she stands" clause.
     Whether to open it now is the owner's call. One option: a sweep way
     that ends no farther out than she stands plus a small margin, once
     she is at `edge_radius`. That margin needs its own bound against
     creeping out.
2. **non-blocking — the check can quietly stop testing the sweep.**
   - `tools/test_courtship.gd:136-141` fixes the spot by coordinates. It is
     a pocket only because of the tree layout (`scripts/main_world.gd`,
     seed 20260920), `roam_radius` (43 m), and the rules of passes 0–4.
   - Today the sweep is reached there. It is the one sweep in the whole
     courtship run (see "The fix" above).
   - Change any of those, and the pocket may open to a random pass. The
     check would then stay green without reaching the sweep. The sweep
     would be untested again, as review 009, round 02, found for the old
     last fallback.
   - **Recommended:** make the check show that the sweep ran. Passes 0–3
     cap at 43 m, and pass 4 at `max(43, 42.88)`. The sweep can end beyond
     43 m and did (44.59 m). So checking that her first walk ends beyond
     `roam_radius` is a test-side sign that the last pass took it, with no
     hook in the sow.
3. **non-blocking — pass 4 is now held by no check.**
   - `CLAUDE.md` (the history paragraph added at `:247-253`) records it
     honestly: removing pass 4 leaves the gate green.
   - But the PR body's "Related" answers review 009, round 02, "the last
     fallback walk is untested". That finding has moved rather than closed:
     the new last fallback is held, and the old one (`scripts/sow.gd:599-600`)
     is not.
   - **Recommended:** say so in the PR and in the open items. Or decide
     whether pass 4 still earns its place beside the sweep, which is a
     behaviour change for another change.
4. **non-blocking — the sweep runs beyond the one pocket in play, where the
   PR body says it does not.**
   - The body says "it runs only where she used to freeze. Every path that
     did not freeze is unchanged."
   - That is true of the gate: one sweep, at the pocket.
   - In play it is not. It runs whenever one call of passes 0–4 fails
     (`scripts/sow.gd:606`). Before, she paused 0.5 s and drew again
     (`:850-851`).
   - In the static census above, passes 0–4 failed in 57 of 2,799 calls, at
     30 spots 41–45 m out. At many of those a fresh draw might have found a
     way. Now she takes the sweep's way at once.
   - That is within the defect: she stands less. It is benign.
   - The sow's header comment (`scripts/sow.gd:547`) still says a lead walk
     is "4–8 m", where pass 5 goes down to 2 m.
   - **Recommended:** correct the PR body's sentence, and the header's
     range.

## Verdict

- **The diagnosis is right.** The census found no open way at the pocket
  under the 43 m cap, and every seed of 50 fell through to the sweep.
- **The fix is small and sound.** It acts only when passes 0–4 fail, and it
  draws nothing. In the gate it changes only the pocket.
- **The check is sound.** It goes red without the fix, exactly as recorded,
  and it measures what it claims.
- **The gate is green on the head,** locally and in CI.
- **None of the findings is blocking.** Finding 1 is a narrower pocket of
  the same kind, at the sweep's own ceiling, and was reproduced. It should
  be recorded rather than claimed away. Findings 2–4 are about the check's
  reach and the records.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
