# Review 012 — standing still does not fill step 1, implementation, round 02

- **Revision:** `b170e9535a5492b310239cc8bfe9696bf09e0d22`, pull request
  #12, `fix-standing-still-step-one` → `main`.
  - Round 01 covered `326ea90`.
  - Since then there are three commits:
    - `d876c97` records round 01;
    - `c15a8d9` answers it;
    - `b170e95` records the corner guard's red run.
- **File list (6):**
  - `CLAUDE.md`
  - `ROADMAP.md`
  - `reviews/012-standing-still-impl-01.md`
  - `scripts/instruction_panel.gd`
  - `scripts/sow.gd`
  - `tools/test_courtship.gd`
- **How obtained:**
  - `gh pr view 12 --json headRefOid,files` gave head `b170e95…` and the
    6 files above.
  - `git rev-parse HEAD` gave `b170e95…`.
  - After `git fetch origin`,
    `git diff --name-only $(git merge-base origin/main HEAD)..HEAD` gave
    the same 6 files. `origin/main` is still `21f0347`.
  - Changes since round 01 (`git diff 326ea90..b170e95`):
    - `tools/test_courtship.gd`, `CLAUDE.md` and `ROADMAP.md` changed;
    - the round-01 review file was added, and matches my file as written;
    - `scripts/sow.gd` and `scripts/instruction_panel.gd` are unchanged.

  Target proven. The working tree was clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This is a fresh-context
  subagent selected by the implementer's session. It is the same reviewer
  session as round 01, as `PRINCIPLES.md` allows for a re-review, and it
  re-read the current revision.
- **Mode:** Claude.

## How Godot was run

- Every Godot run was headless, in the foreground, one at a time. Before
  each start, a count of Godot processes across the machine
  (`Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"`) had to read
  0. It never had to wait.
- Each run used its own fresh `git archive b170e95` copy under `<scratch>`:
  - `r2-head` is unchanged;
  - `r2-break-open` is the implementer's break, reproduced;
  - `r2-break-nopass3` is a break of my own.

  Each copy held `project.godot` and `scenes/main.tscn`. Each was imported
  headless first, and deleted only after its Godot had exited.
- Every run had a `timeout`. There was no windowed run, no `--write-movie`
  and no frames gate.

## What was checked

### The gate, the tests and CI

- **Default seed.** `test_courtship.gd` on `r2-head` exited 0 with
  `test_courtship: PASS`. The corner stand's panel checks read `0 of 445`
  and `0 of 106` frames without their line, so both saw held frames.
- **Seed 9.** `-- --seed=9` exited 0 with `test_courtship: PASS`. Seed 9 is
  the seed where the corner saw no frames in round 01. Leaving the guard off
  for other seeds keeps those seeds passing.
- **The gate.** `TMPDIR=<scratch>/tmp bash tools/gates.sh` on `r2-head`
  exited 0 and printed `gates: PASS — import clean, scripts parse, 300
  frames, the discovery, fox, camera, sow, courtship and piglets tests
  without errors (0 warning line(s))`.
- **CI.** `gh pr checks 12` showed `smoke pass` (run `36148838072`) and
  `GitGuardian Security Checks pass`.

### Finding 1: empty panel checks

- **The change.** `_stand_still` now takes `must_hold`
  (`tools/test_courtship.gd:450`). The two panel checks now require
  `held > 0` and `back > 0` when it is set (`:489`, `:492`). The corner stand
  sets it on the gate's seed (`run_seed == SEED`). The first stand, where
  the courtship has brought her, stays unguarded, as I recommended.
- **The implementer's break, reproduced.** I moved `CORNER` to (−12, 0, 12)
  and `CORNER_BOAR` to (−4, 0, 12). The run exited 1 with
  `test_courtship: 2 failure(s)`: both corner panel checks failed with
  `(0 of 0 frames without it)`.
- **My break, a change in her behaviour.** Round 01 said the checks could
  quietly stop checking anything after "a later change to
  `_start_lead_walk`". So in `scripts/sow.gd` I made `_start_lead_walk` skip
  pass 3 ("along the edge of the wood, or back past him"). The run exited 1
  with `test_courtship: 1 failure(s)`:
  - the back-past check failed with `(0 of 0 frames without it)`;
  - the standing check still passed with `0 of 87` frames, as it should.

  The guard catches the case round 01 was worried about.
- **Resolved.** One nit is left: a failure caused by the guard reads
  `(0 of 0 frames without it)`, which does not say why it failed. Adding
  "at least one needed" would make it clear. This is not a finding.

### Finding 3: the freeze's setup

- **PR body.** It now gives the follower at (25.8, −28.2), "5.66 m almost
  due west of her (not towards the centre: from there she walks on)". This
  matches both of my round-01 probes.
- **Not checked.** The flagged task is outside the repository, so I did not
  check it.
- **Resolved.**

### Finding 4: the margins in the records

- **`CLAUDE.md` courtship row.** It now gives the test's margins:
  - "the test allows 4.5 s";
  - the back-past line "judged at 0.7 m/s or more";
  - the standing line "judged below 0.3 m/s and past 4.1 s", "each from its
    third frame in a row";
  - the whole-test rise "judged at 0.55 m/s and past 4.1 s in the frame
    before, and for the stand in its own frame too".

  Each matches the code at `tools/test_courtship.gd:466-469` and in
  `_watch`. It also records that on the gate's seed both lines must come at
  least once in the corner, and the corner-in-open-ground red run.
- **`ROADMAP.md:441-443`.** It now reads "stood in that corner, the old rule
  gave 11.1 s on the gate's seed", which states what was run.
- **Resolved.**

### Findings 2 and 5

- Both are left to the owner and listed in the PR body's round-01 section:
  - finding 2: the crowding bound loosened to 1.8 s, and a walk-in can last
    up to 5 s when she walks straight away;
  - finding 5: how the 4 s limit feels near the edge.
- That is where round 01 put them. They stay non-blocking, and neither
  needs a code change.

## Findings

None new. Round 01's findings 1, 3 and 4 are resolved, as shown above.
Findings 2 and 5 are still open as non-blocking, and are for the owner.

## Verdict

The answer to round 01 does what it says:
- The corner stand's panel checks can no longer pass without checking
  anything on the gate's seed. Two breaks show it: the implementer's corner
  moved into open ground, and my own lead walk without its back-past pass.
- The records now state the test's real margins and the freeze's exact
  setup.
- The code under review is unchanged since round 01.
- The gate, the default seed, seed 9 and CI pass on `b170e95`.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `570f440` (merge of pull request #12 at `df8e2cf`), merged
by the owner's instruction to the coordinating session ("do the whole
sequence from here": merge #12, then #13 after a combined check), 2026-09-25.

| done-when item | evidence |
|---|---|
| courtship seed 5 passes | on `570f440`'s code merged with #13 (`d539394`): seed 5 passes with 96 checks |
| `bash tools/gates.sh` is green, locally and in CI | `smoke` passed on `df8e2cf`, and on the merge `570f440` (actions run 36161091123); the gate passed on fresh copies of `d539394`, which holds this change |
| courtship seeds 1–10 pass | the fixing session's runs on `326ea90` and `b170e95`, the reviewer's on `b170e95`, and on the combined `d539394`: seeds 1–10 each pass with 96 checks |
| the review is clean | round 02 of this review |

Left open: round 04 of the edge-pocket review found that courtship seed 42
fails on `main` since this change (the test's boar starts a run against a
trunk and needs 39 frames to make her run, over its check's 20), a test fix;
and this review's findings 2 and 5 are for the owner.

— Claude Opus 5.5 (claude-opus-5-5), implementer
