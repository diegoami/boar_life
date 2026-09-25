# Review 014 — the tidy-up of the reviews' open findings, implementation, round 02

- **Revision:** `b3e266526ec4b98ce8e69d6923f5b6ecb54548ca` (pull request
  #14, "Tidy up the reviews' open findings", `tidy-up-findings` → `main`).
  The base is `main` at `91a0690`. Round 01 covered `dbce2dc`. Since then:
  - `76d8349` records round 01's file;
  - `b3e2665` answers its five findings.
- **File list (12):**
  - `CLAUDE.md`
  - `PLAN.md`
  - `ROADMAP.md`
  - `reviews/014-tidy-up-impl-01.md`
  - `scripts/instruction_panel.gd`
  - `scripts/sow.gd`
  - `tools/gates.sh`
  - `tools/test_camera.gd`
  - `tools/test_discovery.gd`
  - `tools/test_fox.gd`
  - `tools/test_piglets.gd`
  - `tools/test_sow.gd`
- **How obtained:**
  - `gh pr view 14 --json headRefOid,files` gave the head `b3e2665…` and
    12 files.
  - `git rev-parse HEAD` in the checkout gave `b3e2665…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same
    12 files.
  - `git diff --stat dbce2dc b3e2665` gave five files: `CLAUDE.md`,
    `PLAN.md`, `reviews/014-tidy-up-impl-01.md`, `tools/gates.sh` and
    `tools/test_piglets.gd`.
  - The recorded round-01 file is the file I wrote, with 315 lines and the
    same signature and final line. `76d8349..b3e2665` does not touch it.
  - The head was checked again before this file was written. It had not
    moved.

  Target proven. The checkout stayed on `tidy-up-findings` at `b3e2665`,
  clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This is the same
  fresh-context subagent session as round 01, selected by the implementer's
  coordinating session. `PRINCIPLES.md` allows the same session to re-review.
  It re-read the current revision and has not seen the implementation.
- **Mode:** Claude.

## What I checked

I followed One Godot at a time as in round 01:
- Before every Godot start, `Get-CimInstance Win32_Process -Filter "Name
  like 'Godot%'"` showed nothing running.
- Every run was in the foreground, one at a time.
- Each run had its own fresh `git archive b3e2665` copy, checked for
  `project.godot` and `scenes/main.tscn`.
- Each copy was deleted after its Godot exited.
- `TMPDIR` was in my scratch.
- There was no windowed run.

### Reproduced

- **The gate on a fresh copy of `b3e2665`:** `gates: PASS — import clean,
  scripts parse, 300 frames, the discovery, fox, camera, sow, courtship and
  piglets tests without errors (1 warning line(s))`.
- **Finding 3's break, old and new side by side, with a real Godot.**
  - **The layout:** an enclosing repository ignores `inner/scripts/`, and
    the copy at `inner/` holds an unloaded `scripts/orphan.gd` with a parse
    error. `ls-files` lists none of `scripts/`.
  - **The new gate:** `gates: FAIL — godot --check-only --script
    res://scripts/orphan.gd exited 1`.
  - **`dbce2dc`'s gate, on a second fresh copy in the same layout:**
    `gates: PASS … (0 warning line(s))`.
- **Finding 2's break:** with `_coming_home() or` removed, the piglets test
  goes red on the new check, and on that check only: `… she sets off inward
  within 1 s of her pause, from all 8 bearings (5; stood on at 90°, 180°,
  225°)`. This matches the PR.
- **Piglets on seeds 3, 21 and 37:**
  - All three pass, with 73 checks each (72 before, plus the new one).
  - The new check passes from all 8 bearings on each seed.
  - The rim picks are unchanged from round 01 (5, 7 and 7 beyond). The new
    loop runs after those picks, with the random state saved before them
    and put back after.
  - The birth panel check passes, now read before the shot.
- **The file list in other layouts, traced with a stub `GODOT` that only
  logs its arguments.** The table counts `--check-only` runs.

  | layout | `dbce2dc` | `b3e2665` |
  |---|---|---|
  | enclosing repository ignores `inner/scripts/` | 6, none under `scripts/` | 17 |
  | enclosing repository ignores the whole copy | the guard fires | 17 |
  | a clone at the top, with an excluded `.claude/worktrees/` and a project-ignored `android/`, each holding a broken `.gd` | — | 17; neither is parsed |
  | a linked `git worktree` of that clone, nested under its `.claude/worktrees/` | — | 17: it is its own work tree's top, so git's list is used |
  | the clone again, with the linked worktree present | — | 17: the worktree is not listed |
  | enclosing repository, copy not ignored, holding `.claude/worktrees/w/scripts/bad.gd` and `android/x/bad.gd` | 18, with the `.claude/` script | 18, with the `android/` script (finding 2) |
  | a plain archive copy with a stray `other/scripts/bad.gd` | — | 18, with it (as `dbce2dc` does for any non-checkout copy) |
- **CI:** `gh pr checks 14` shows `smoke` passed on `b3e2665` (run
  36194752037, `gates: PASS …`), and GitGuardian passed.

### Judged

- **Round 01, finding 1 (blocking): answered.**
  - `PLAN.md:45` now asks for "courtship seeds 1–10 pass".
  - Its out-of-scope names each deferred item with its review and finding:
    seed 42, 009-02 f1 and f3, the (−46, 0) advice, and the courtship
    row's records.
  - It names where they go (iteration 8), who deferred them and when (the
    coordinating session, 2026-09-25), and why.
  - The contradiction with `CLAUDE.md:310` is gone, and the attribution is
    honest. One residue remains (finding 1 below).
- **Round 01, finding 2: answered.**
  - The new check (`tools/test_piglets.gd`, in `_rim_of_the_wallow`)
    stands her `Idle` 9.5 m out beyond him and gives her a 0.6 s pause.
    She must pick an inward walk within 60 frames.
  - It sets `sow.boar_still_for = 2.0` directly, so she skips the 1.2 s
    `wander_after` wait. That is a white-box shortcut to the one decision
    under test, and acceptable.
  - Without the rule, all 8 bearings would pass on only about 0.6⁸ ≈ 2%
    of seeds. The gate's seed goes red.
  - It cannot begin a nest by accident: her walk is caught at 9.5 m, beyond
    the 8 m, and the next bearing moves her.
  - The piglets row and the made-to-fail record carry it
    (`CLAUDE.md:105`, `:309-310`).
- **Round 01, finding 3: answered.**
  - `tools/gates.sh:48-56` trusts git's list only when `rev-parse
    --show-prefix` is empty. The guard stays.
  - The owner's checkout, CI's checkout and a linked worktree are each
    their own top, so they keep git's list.
  - A copy nested in any other work tree falls to `find`, as a non-checkout
    copy always did.
- **On the `find` fallback,** as the coordinator asked: could it pick up
  worktrees or ignored files?
  - **Worktrees.**
    - The fallback prunes `./.claude` at the project's top, and a linked
      worktree lists itself by git.
    - In no layout I tried does a `.claude/worktrees/` script reach the
      parse. In one layout `dbce2dc` did parse one: a copy inside an
      enclosing repository that ignores neither the copy nor its
      `.claude/`. So on that point the fix is an improvement.
    - A nested checkout elsewhere inside a copy, such as `other/`, is
      parsed. So it was on `dbce2dc` for every non-checkout copy, and no
      tool puts one there.
  - **Ignored files.** Yes, one new case (finding 2).
  - Neither case can turn a broken project green.
- **Round 01, finding 4: answered.**
  - `_says` now comes before `await _shot("birth_card")`, so the check no
    longer waits on a drawn frame. Headless, it passes on four seeds.
  - The PR body says round 01 "found the cause" of the builder's windowed
    red. Round 01 found a fragility consistent with it; it did not
    reproduce the red. That is the PR body's wording, not a file of this
    change.
- **Round 01, finding 5: answered.**
  - The sentence is gone (`CLAUDE.md:316-335`).
  - The One-Godot text keeps the owner's decision, date (2026-09-24),
    default and reason word for word.
  - The fresh-copy rule for every run on a copy still covers what the
    dropped sentence did.
- **Nothing else changed.** Between `dbce2dc` and `b3e2665` only these
  five files moved. The game's scripts, the other tests and
  `tools/test_courtship.gd` are as round 01 judged them.

## Findings

1. **non-blocking — `PLAN.md:45` points at a record that is not on this
   branch.**
   - Row 7's out-of-scope cites "the owner's redesign decisions recorded in
     that iteration's `ROADMAP.md` block".
   - That block exists only on the unmerged `courtship-playable` branch.
     Until iteration 8 lands, `main` holds a pointer to nothing.
   - The deferral itself was made by the coordinating session, not the
     owner. The row says so honestly.
   - The owner, who merges, should see that row 7's done-when was narrowed
     and confirm it, or say otherwise. No change is required if the owner
     accepts it.
2. **non-blocking — the `find` fallback does not honour the project's own
   `.gitignore`.**
   - **Where.** `tools/gates.sh:48-56`.
   - **What changed.** A copy nested in another work tree used to get git's
     list, which honours the copy's `.gitignore` (`.godot/`, `/android/`).
     It now gets `find`, which prunes only `.godot/`, `.git/` and
     `.claude/`.
   - **The stub run.** An `android/x/bad.gd` is parsed there now, and was
     not on `dbce2dc`.
   - **Why it does not block.** This can only turn the gate falsely red,
     never falsely green. No `android/` exists today, and archive copies
     never hold one.
   - **Suggested, optional.** Prune `./android` alongside `./.godot`, or
     leave it and note it if an Android build template is ever added.
3. **non-blocking, cosmetic — `CLAUDE.md:296` is left unwrapped at about
   100 characters.**
   - The line is "the fox test with the sow seeded 7 went red on the
     running chase from (−30, 30), the fox bolting at".
   - It is the join made when round 01's addition was inserted at
     `:294-296`. The paragraph around it wraps under 80.
   - The rendered text is unaffected.

## Verdict

All five round-01 findings are answered. The blocking one is closed by an
honest record of the deferral in `PLAN.md`.

The two new behaviours go red on their breaks:
- the "comes in at once" check, on the rule removed;
- the gate's list, on a partly ignored copy.

In both, `dbce2dc` stayed green where the new revision goes red. The gate
passes on a fresh copy and in CI.

The `find` fallback picks up no `.claude/` worktree in any layout I tried.
Its one new exposure, project-ignored files in a nested copy, can only
cause a false red.

The three findings are a pointer the owner should confirm, an optional
prune and a line wrap.

No Godot process of this review is left running: the last check found
none.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `e30ef1b` (merge of pull request #14 at `4f72510`),
merged at the owner's instruction to the coordinating session, 2026-09-26.

| aim | evidence |
|---|---|
| the open findings of reviews 005–013 are answered, or deferred with a reason | round 01 on `dbce2dc`, round 02 on `b3e2665`: no blocking finding remains; each new or changed check was made to fail first (the `CLAUDE.md` made-to-fail record, iteration 7) |
| the gate checks only this project's own files, and fails when that list is wrong | round 02: the new gate fails on a broken, unloaded script in a copy whose `scripts/` an enclosing repository ignores, where `dbce2dc`'s passed; no `.claude/worktrees/` script is parsed in seven layouts |
| the gates are green, locally and in CI | the gate on a fresh copy of `b3e2665`; piglets seeds 3, 21 and 37 pass; `smoke` passed on `4f72510` (run 36196877198) and on `main` at `e30ef1b` (run 36198557685) |

Left open: round 02's three findings, none blocking. The owner has not
confirmed iteration 7's narrowed done-when (courtship seeds 1–10), and
`PLAN.md:45` cites a `ROADMAP.md` block that lands with iteration 8. The
`find` fallback ignores the project's own `.gitignore`, which can only give a
false red. `CLAUDE.md:296` is an unwrapped line. Deferred to iteration 8, the
courtship made playable: courtship seed 42, the panel at (−46, 0), and the
stale lines in the `CLAUDE.md` courtship row.

— Claude Opus 5.5 (claude-opus-5-5), implementer
