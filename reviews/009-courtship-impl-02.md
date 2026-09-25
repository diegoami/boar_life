# Review 009 — F-3, second slice, The courtship, implementation, round 02

- **Revision:** `eff9dd1a31b11b41a6d0156255f6a4ee6a78ac99` (pull request #9,
  `iteration-5-courtship` → `main`).
- **File list (18):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `project.godot`, `reviews/009-courtship-impl-01.md`, `scenes/main.tscn`,
  `scripts/boar_controller.gd`, `scripts/head_gesture.gd`,
  `scripts/head_gesture.gd.uid`, `scripts/instruction_panel.gd`,
  `scripts/instruction_panel.gd.uid`, `scripts/main_world.gd`,
  `scripts/sow.gd`, `tools/gates.sh`, `tools/test_courtship.gd`,
  `tools/test_courtship.gd.uid`, `tools/test_sow.gd`.
- **How obtained:**
  - `gh pr view 9 --json headRefOid,files,body` gave head `eff9dd1…` and the
    18 files above.
  - `git rev-parse HEAD` gave `eff9dd1…`, the same as
    `origin/iteration-5-courtship` after a fetch.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same 18
    files (`diff` of the sorted lists: identical). The merge base is
    `9234adf`, still `origin/main`.
  - Since round 01 (`028f0fd`) there are two commits. `3e80a49` adds the
    round-01 record. `eff9dd1` answers it, touching `CLAUDE.md`,
    `ROADMAP.md`, `scripts/instruction_panel.gd`, `scripts/sow.gd` and
    `tools/test_courtship.gd`. This round reviews those two commits against
    round 01's findings. It re-reads the rest only where they touch it.

  Target proven. The working tree was clean at the start and is clean now,
  except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), the same subagent
  session as round 01, continued for the re-review
  (`PRINCIPLES.md`, "Reviewer sessions"). It was selected by the
  implementer's coordinating session, and has not seen the implementation
  sessions.
- **Mode:** Claude.
- **Contract:** as in round 01: the "F-3, second slice — The courtship"
  block in `ROADMAP.md`, and round 01's five findings.

## How Godot was run

- One Godot at a time, in the foreground. Each run was checked first with
  `Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"`, and no Godot
  was found before any run. No Godot of the owner's ran at any point.
- Each break and probe had its own fresh `git archive` copy of `eff9dd1`
  under `<scratch>`. Each copy held `project.godot` and `scenes/main.tscn`,
  was imported headless before its run, and was deleted after every Godot
  had exited.
- There was no windowed run this round. The only visible change is a status
  line, whose text the test checks. The builder's windowed run on this head
  passed and holds the step-3 frame that round 01 lacked.
- At the end, the same query found no Godot process.

## What was checked

### The gate and CI

- **The gate.** `TMPDIR=<scratch>/tmp bash tools/gates.sh` on `eff9dd1`
  printed `gates: PASS — … sow and courtship tests without errors (1
  warning line(s))`, exit 0. I ran it twice; the second time, with a copy of
  the script that keeps its log.
- **The one warning** is `WARNING: Jolt Physics job system exceeded the
  maximum number of jobs …`, inside the courtship test's step 2. It is the
  engine warning that review 007 round 02 traced to this machine and not to
  the code. The lone courtship run did not show it. It is not a finding.
- **CI.** `gh pr checks 9` shows `smoke pass` and `GitGuardian Security
  Checks pass`. Run `36120087273` has `headSha eff9dd1…`, `event
  pull_request` and `conclusion success`.
- **The test alone**, headless, printed 78 `ok` lines and
  `test_courtship: PASS`.
- **Other seeds**, one at a time with `-- --seed=N`, all printed
  `test_courtship: PASS` with 78 `ok`:
  - 6 and 9, which were red in round 01;
  - 11, 12 and 13, which the builder did not run.

### Finding 1 (blocking): she froze in step 1 at the edge — resolved

- **The fix** is in `scripts/sow.gd:486-520`. It adds two last passes to
  `_start_lead_walk`:
  - **pass 3:** any way that never comes within her comfort distance of
    him, and ends at least 1 m beyond it (`:511`), with the 6 m home rule;
  - **pass 4:** the same with no home rule and no place rule, ending no
    farther from the centre than she stands (`:513-515`).
- **"No farther out" is sound.** When she is beyond `roam_radius`, the cap
  is her own distance from the centre, so she can walk along the edge but
  never ratchet outward.
- **My round-01 edge probe on `eff9dd1`.** I extended it to two rings, 16
  bearings at 39 m and 16 more at 42 m, with the boar 12 m inward and the
  test's follower. It records his nearest approach, and her time inside
  another place's clear ground. I ran seeds 4 and 5, which the builder did
  not use: 64 starts.
  - All 64 began the courtship and reached step 2, in 17.5–23.9 s.
  - She stood still with him in the band for 0.0 s from 63 starts, and 2.0 s
    from one start, (−15, 36) on seed 5. That is exactly the test's bound,
    made of short pauses, not a freeze.
  - She went no farther than 45.5 m from the centre.
  - His nearest approach while she led was 4.9–5.1 m. Her comfort distance
    is kept.
- **Through places' clear ground.** In 13 of the 64 starts, step 1 took her
  into Beech Hollow, the Stone Circle or the Fern Bank, for at most 10.2 s.
  Places never see her, so no card or count follows. The record says so
  ("through the places' clear ground if need be", `ROADMAP.md:476-477`).
- **Breaks**, each on its own fresh copy with the edit asserted:
  - **b7**, the builder's (`range(5)` → `range(3)`): red, 5 failures. The
    two edge starts froze 86.2 s and 80.0 s, the first follow froze, and the
    leading check failed. This is as the PR body says.
  - **b8**, mine (`range(5)` → `range(4)`, pass 4 alone removed): **green**.
    On a copy with that edit, my edge probe froze her for good from 4 of 32
    starts on each seed, 72–83 s each, with one more at 34.1 s. Pass 4
    matters, but no check sees it. This is finding 1 below.
- **The records.** `ROADMAP.md:468-478` now describes the passes, and ends
  with "So she never stands still for good". That now holds, on the probe's
  evidence.

### Finding 2 (blocking): the test's steering and the frames gate — resolved

- **The head approach.** `_to_her_end` now checks where the snout ended,
  and retries from her other end (`tools/test_courtship.gd:1043-1057`).
- **The step-3 wording.** The check accepts any of the three faults the
  panel names.
- **The builder's three changes to the test, from the earlier session's
  unfinished work.** Could each hide a real failure?
  1. **The sidestep measurement.** The driver now measures the way gained
     along its heading, with the next check measured from where a sidestep
     ends (`:1201-1242`). This only changes how the test's boar gets
     somewhere. Every check that depends on him arriving still fails if he
     does not arrive: the walk-up, the band time, the edge starts, the
     flank's own geometry. A worse driver shows up as a red, as seed 6 did
     in round 01, not as a green. It cannot hide a sow failure.
  2. **The grace for a boar just starting.** The first third of a second of
     a walk, or of a walk after a sidestep, is not judged (`:1232`). So a
     sidestep can come at the earliest a third of a second late. The
     follower's walks are often short, so a boar pinned by a trunk might
     never sidestep. Then she walks out of the band, and the band-time and
     edge checks go red. The failure mode is again a red.
  3. **The crowding check starts near 6 m.** It first follows until the
     boar is within 6.5 m and she is calm (`:371`). The assertion is
     unchanged: a drain of more than 1 s in 2 s, not to zero, with "Too
     close" on the panel. If step 1 finished during that follow, the check
     would go red on the step, not pass. Nothing is weakened.
- **The frames.** The builder reports a passing windowed run with all 15
  PNGs, including `step3_nudge` on step 3. I did not repeat it (see "How
  Godot was run"). The five further seeds above passing headless is the
  robustness round 01 asked for.

### Finding 3: three rules no check could see — resolved

- The new checks are at `tools/test_courtship.gd`:
  - `:462-480`: grunts on her flicks from 9.9 m are not heard;
  - `:537-552`: a walk at her in step 2 stops at 2.5 m, and it is back to
    step 1;
  - `:612-625`: the rest held while inching in never builds 1 s.
- **Reproduced b1** (the rest counts while moving): red, 14 failures,
  starting with `… while inching in … (at most 3.0 s)`. The others follow
  from the couple forming early. On the head, the inching bar reaches at
  most 0.3 s.
- The b2 and b3 lines in the head's output read as the PR body says:
  `(0, 0), then (0, 0)`, and `nearest 2.5 m, step 1`.

### Finding 4: the opening line — resolved, with one wording note

- For the first 4 s of step 1, while she moves off with the bar empty, the
  status reads "The courtship has begun: stop, let her walk ahead, then
  follow 5–9 m behind." (`scripts/instruction_panel.gd:218-219`). The test
  requires it, and requires that "Too close" does not show.
- `step_time` is reset by every `_set_step`, including `_back_to_following`
  (`scripts/sow.gd:427`). So after three misses in step 2, or a boar who
  crowds her while she stands, the same line reads "has begun" when the
  courtship has in fact gone back. This is finding 3 below.

### Finding 5: the pad — resolved

- The second grunt of every four is sent as the pad's B. The last
  courtship's nudge and 3 s rest are sent as the pad's Y. Both are
  `InputEventJoypadButton` events.
- The head's output:
  - `4 grunts … [1, 2, 3, 4]`, which includes the pad's B;
  - `the last courtship, on the pad: a nudge … begins step 4`;
  - `holding the pad's Y 3 s … makes them a couple (after 3.03 s)`.
- I did not re-run b5 and b6. Their red lines in the PR body match the
  checks.

### New with the fix: a standing boar near the edge

- **The probe.** From the same 32 edge starts (seed 5), the boar walked up
  until the courtship began, and then stood still for 60 s.
- **The result.** From (28, 28), step 1 finished after 17.7 s with the boar
  never moving. From four more starts the bar reached 8.5–13.0 s before
  draining.
- **Why.** Passes 3 and 4 let her walk back past him at 5–6 m. Step 1
  counts every second she walks with him 5–9 m off (`scripts/sow.gd:323`),
  whether or not he follows.
- **On `028f0fd`** she froze there instead, so this is new.
- **The records.** `CLAUDE.md:100` states that "walking up and then
  standing still for 40 s never finishes step 1". That holds in the open,
  where the test checks it, but not near the edge.
- **Harm.** The whole courtship still cannot be finished by standing still,
  since steps 2–4 need the keys. A player is not harmed by an easier
  step 1.

This is finding 2 below.

### Records

- **`CLAUDE.md`.** The courtship row gains:
  - the pad events;
  - the opening line;
  - the far grunts;
  - the step-2 floor;
  - the inching rest;
  - the edge starts;
  - seeds 1–10.

  The made-to-fail record gains this round's red run on `028f0fd` and the
  seven breaks.
- **`ROADMAP.md`** records the passes and the opening line under artistic
  license, and the added checks under "Done-when, extended in building".
- **The PR body's round-01 section** says plainly what the second builder
  changed from the first builder's unfinished work.
- **Consistency.** All of this matches the code, except the items in
  findings 1 and 2 below.

## Findings

Round 01's findings 1–5 are answered. Its two blocking findings are resolved
on the evidence above.

1. **non-blocking**: `scripts/sow.gd:513-515`: pass 4 of
   `_start_lead_walk` is load-bearing, but no check sees it.
   - **The break.** Removing it (`range(5)` → `range(4)`) leaves the gate's
     courtship test green.
   - **What it breaks.** My edge probe on that break froze her for good
     from 4 of 32 starts on each of seeds 4 and 5:
     - seed 4: (0, −39), (15, −36), (35, 23) and (−35, −23);
     - seed 5: (−15, −36), (41, 8) and (−8, −41).
   - **Why the test misses it.** The test's four edge starts
     (`tools/test_courtship.gd:132`, `:821-853`) exercise pass 3 only.
   - **Suggestion.** One edge start at seed 5105 that reaches pass 4, made
     to fail first on the b8 edit. Without it, a later change could drop
     pass 4 and bring back round 01's freeze with the gate still green.

2. **non-blocking**: `scripts/sow.gd:323`, with passes 3 and 4 (`:477-485`):
   near the edge, a boar who walks up and then stands still can finish
   step 1.
   - **Reproduced.** From (28, 28) on seed 5, standing for 17.7 s finished
     it. From four other starts the bar reached 8.5–13.0 s.
   - **Against the record.** This is new in `eff9dd1`. It contradicts
     `CLAUDE.md:100`'s "walking up and then standing still for 40 s never
     finishes step 1", which the test checks only in the open.
   - **Why non-blocking.** No done-when item fails: steps 2–4 still need
     the keys, and the player is not harmed.
   - **What would fix it.** Count step 1 only while she walks away from
     him, for example while her velocity has a component away from him.
     Walks back past him would then hold the bar rather than fill it. A
     standing-still start at the edge would be the check.

3. **non-blocking**: `scripts/instruction_panel.gd:218` with
   `scripts/sow.gd:427`: the opening line "The courtship has begun: …" also
   shows when the courtship has gone back to step 1. That happens after
   three misses in step 2, or a walk at her while she stands, if he is then
   within 5 m.
   - The heading "Courtship 1 of 4" is right, but "has begun" is not.
   - **Suggestion.** Show the opening line only when step 1 follows step 0,
     or say "Back to step 1: stop, let her walk ahead …" otherwise. The
     wording is under artistic license.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
