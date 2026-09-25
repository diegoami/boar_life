# Review 011 — F-3, third slice, The piglets, implementation, round 01

- **Revision:** `9532fda6850b68ba148e76882448e34242192378` (pull request #11,
  `iteration-6-piglets` → `main`).
- **File list (18):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `scenes/main.tscn`, `scripts/instruction_panel.gd`, `scripts/litter.gd`,
  `scripts/litter.gd.uid`, `scripts/main_world.gd`, `scripts/nest.gd`,
  `scripts/nest.gd.uid`, `scripts/piglet.gd`, `scripts/piglet.gd.uid`,
  `scripts/sow.gd`, `scripts/wary_animal.gd`, `tools/gates.sh`,
  `tools/test_piglets.gd`, `tools/test_piglets.gd.uid`.
- **How obtained:**
  - `gh pr view 11 --json headRefOid,files,body` gave head `9532fda…`, base
    `main`, and the 18 files above.
  - `git rev-parse HEAD` gave `9532fda…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same 18
    files. The merge base is `81ace0f`, the tip of `main`.
  - The branch holds the shaping commit (`6b40731`), a merge of `main`
    (`d783af4`, the run-mode change), the build (`47128fa`, `a74341e`,
    `c07667b`) and the records (`0331bb8`, `9532fda`). All are reviewed here.
    After the shaping, the block's scope and done-when are unchanged: later
    commits add only its status and the "as built" values.

  Target proven. The working tree was clean, was not switched, and is clean
  after the review except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session selected by the implementer's coordinating session. It has not seen
  the implementation session.
- **Mode:** Claude.
- **Contract:** the "F-3, third slice — The piglets" block in `ROADMAP.md`:
  scope, done-when, out of scope, owner decision 1, and the values invented
  under artistic license, read with the first two F-3 blocks above it. The
  invented values are judged by what a player would notice and what the test
  can see, not by preference.

## How Godot was run

- One Godot at a time, in the foreground. Before each run,
  `Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"` found none.
  No other session's Godot ran at any point.
- **The gate in the working tree failed for a reason outside the change.**
  The parse step's `find` also lists the `.gd` files of the other session's
  worktree under `.claude/worktrees/`, and its `fox.gd` fails with
  `Class "Fox" hides a global script class`. So every gate run and test run
  below used a fresh `git archive 9532fda` copy under `<scratch>` (see
  finding 6).
- Every break and probe had its own fresh copy. Each copy held
  `project.godot` and `scenes/main.tscn`, was imported headless first, and
  was deleted after its last Godot had exited. For side-by-side runs, a copy
  of `main` (`81ace0f`) was made the same way.
- One windowed run, the last, for the frames. At the end the same query
  found no Godot process.

## What was checked

### The gate, the tests and CI

- `TMPDIR=<scratch>/tmp bash tools/gates.sh` on a fresh copy, first run:
  **red**, `gates: FAIL — godot --fixed-fps 60 --script
  res://tools/test_fox.gd exited 1`, with `running from (-30, 30), the fox
  gallops away when the boar comes within 8.0 m (at 5.5 m)`. This is a flake
  that is already on `main`, not caused by this change (finding 1).
- Second run on the same copy: exit 0, `gates: PASS — import clean, scripts
  parse, 300 frames, the discovery, fox, camera, sow, courtship and piglets
  tests without errors (0 warning line(s))`.
- `tools/test_piglets.gd` alone, default seed 6106: exit 0, 68 `ok`,
  `test_piglets: PASS`. The numbers match the PR body. Two differ slightly:
  the fox check reads `as near as 0.1 m` (body: 0.2 m) and the wood check
  reads `farthest 43.2 m` (body: 42.7 m). Both are within their bounds.
- Seeds 5, 21, 22, 23, 24 and 25, one at a time: all `test_piglets: PASS`,
  68 `ok` each. The litters were 6, 5, 4, 6, 4 and 6. Seeds 21–25 are
  beyond the builder's 1–20.
- `gh pr checks 11`: `smoke pass`, `GitGuardian Security Checks pass`. Run
  `36138892483` has `headSha 9532fda…`, `event pull_request`, `conclusion
  success`. Its log checks the Godot download against `SHA512-SUMS.txt` and
  ends with the same PASS line.

### Old and new side by side (`main` against the head)

- `test_sow.gd`: both PASS with 79 `ok`, identical line for line.
- `test_courtship.gd`: both PASS with 82 `ok`. Only two lines differ, and
  only in the panel text they quote: the couple's panel now says to take her
  home. Every couple number, including following, giving way and wandering,
  is the same.
- `test_fox.gd` with the sow's seed fixed (my copy of the test sets it, which
  the real test does not): identical on both for seeds 1–7. It fails on both
  for sow seed 7.
- **`_steer_towards` moved into `scripts/wary_animal.gd`.** The body moved
  from `sow.gd` is identical to the one in `wary_animal.gd`, all 20 lines
  (`diff` of the two); only its doc comment changed ("her body" → "the
  body"). `STEER_DIRECTIONS` and `STEER_INTERVAL` were already the base's.
  `fox.gd` never calls it. The sow resolves the same method as before, and
  the fox gains a method it never calls. The identical sow and courtship
  runs and the seeded fox runs agree: neither animal's behaviour changed.

### The builder's decisions

- **The nest begins only after he stands still 2 s at the Wallow with her**
  (`scripts/sow.gd:698-706`, `:720`). I agree. "Take her home" reads as
  stopping there. A walk through the Wallow should not start a nest, and
  the courtship test's couple must walk on. The rule is recorded as invented
  and reversible (`ROADMAP.md`, "home to the Wallow" as built), and the panel
  says to stand still. Can the nest begin anywhere else? No:
  `at_home()` measures both bodies against `home`, the Wallow place, and the
  test's clearing, just-outside and walk-through checks hold that. One rough
  edge, near the Wallow's rim, is finding 3.
- **Gathering goes on wherever he is; only the wait pauses.** I agree. It is
  what the scope says: the scope pauses the wait, not the gathering. The
  panel during the gathering, though, warns him to go back when nothing
  depends on it (finding 4).
- **The reworked "stuck" measure** (`tools/test_piglets.gd:54-59`,
  `:797-807`). It judges path length, not progress, so on its own it can hide
  a piglet that moves without getting anywhere. The 7 m and in-way checks
  back it up (finding 2).
- **The move of `_steer_towards`:** above; confirmed.

### The piglets' model and coat

- Each piglet is `ExtResource("3_model")`, which is
  `res://assets/wild_boar/wild_boar.glb` (`scenes/main.tscn:5`, `:367`),
  instanced by `scripts/litter.gd:140-148` at 0.3 scale. Its capsule is the
  boar's scaled the same way (`:132-138`).
- Their coat is a second `ShaderMaterial` in the scene over the extracted
  texture (`scenes/main.tscn`, `PigletCoatShader` and `PigletCoat`), set as a
  surface override.
- The diff has no `assets/**` file and no `.import` file.
- The coat check models the shader from its own lines, as the sow's does.
  It checks the skeleton-to-model matrix against every bone's rest × bind. It
  requires the bands to be 1.8 times as light as the dark ones, to change at
  least 8 times round the body, and to agree front to rear. The frames
  confirm what the numbers say (below).

### The panel at every stage

Read in the test's output, in the frames and in my probe:
- **The couple:** "Take her home to the Wallow, and stand still there with
  her", and how far the Wallow is, or "You are home at the Wallow: stand
  still".
- **Nesting:** "She is making a nest — stay near", with the gathering's bar.
- **The wait:** "Wait with her at the nest", with the 60 s bar, and either
  "You are near: the wait goes on." or "You have wandered off, 32 m from the
  nest: go back within 20 m — the wait is paused."
- **The birth:** "The piglets are born!", with the number, for 8 s.
- **The family:** "Your family follows you".

Each says what to do and which keys do it. Two rough spots are findings 3
and 4.

### Whether any existing test was weakened

- No existing test file is in the diff.
- `tools/gates.sh` only adds the piglets run and its PASS line.
- The `CLAUDE.md` word diff has additions only: the product line, the smoke
  row's new test, the piglets row, the frames row's new run, and the
  made-to-fail record. No threshold or claim of another row changed.
- The courtship test's panel checks still pass against the new couple text
  (above).

### The builder's breaks, reproduced

One of the 27, b06, "the wait counts wherever he is": in `sow.gd`,
`boar_near_nest()` always returns true. Red with 8 failures; the first is
`standing 31.6 m from the nest for 15 s, the wait is paused (the bar gains
15.00 s)`. This matches the PR's table.

### My breaks (a fresh copy each, the piglets test alone)

| break | result |
|---|---|
| x1: Piglet1 circles on the spot (0.25 m at 3 m/s) for 3 s of every 10 | **red**, 7 failures: four on the 7 m check (`farthest 10.0 m`, `13.4 m`, `10.0 m`), three on the in-way check. **The stuck check did not fire.** |
| x1b: the same for 2.2 s of every 10 | **red**, 4 failures: one on the 7 m check (`11.1 m`) and three on the in-way check. **The stuck check did not fire.** |
| x2: after the birth the sow stays on the nest instead of following him (`Family.WAITING, Family.FAMILY:` → `_rest_on_nest`) | **red**, 6 failures, all on the trot and run speeds (`0.0 m/s`). No check says outright that she follows him, but this break cannot pass. |
| x3: while she gathers, the panel always says he is near (`or mode == &"nest"` in `_near_status`) | **green**: exit 0, `test_piglets: PASS` (finding 4) |

Each edit was asserted to match exactly once in its copy.

### Probes as a player (fresh copies, `<scratch>/src/probe_run.gd`)

- **Left behind or stranded.** Twelve starts round the wood, 22, 36 and
  42 m out, with the piglets scattered. The boar went to random spots for
  60 s from each, half of the time running (174–242 m each).
  - The farthest a piglet got from the sow was 6.0 m, and she stayed within
    5.2 m of him.
  - The longest a piglet was more than 3 m off its place in the line was
    1.22 s.
  - The longest a piglet stood while she walked and its place was more
    than 1 m off was 0.12 s.
  - The farthest from the centre was 42.5 m, with heights −0.06 to −0.05 m.
  - Set down in each of the five places' middles while the boar walked 26 m
    inward, the piglets were within 3.9 m of her after 10 s, the Stone
    Circle included.
  - None was left behind or stranded.
- **The nest at the rim of the Wallow.** The boar was bonded in the clearing
  and walked to a spot round the Wallow, then stood still. Seeds 6106 and 3.
  - With him 3.6–4.4 m from its middle (16 trials), the nest began after
    1.7–1.9 s every time.
  - With him 6.4–7.2 m out, still inside the 8 m (24 trials), it began after
    1.7 s in 12. The others took 3.5–26.6 s, and once it had not begun after
    30 s. She wandered out to 10–11 m, and the panel read "The Wallow is 7 m
    away. Bring her within 8 m of its middle." That is finding 3.

### The frames

One windowed run on a fresh copy:
`godot --path . --fixed-fps 60 --script res://tools/test_piglets.gd --
--shots=<scratch>/shots`. It exited 0 and printed `test_piglets: PASS`. It
wrote `nest_growing`, `nest_built`, `birth_card`, `piglets_beside_sow`,
`piglet_close` and `family_walking`. I looked at each.

- **`piglets_beside_sow`, `piglet_close`:** four small piglets beside the
  sow, clearly about a third of the boar. Pale cream bands run along the
  flank from shoulder to rump, as on a real wild piglet. They read at once
  as striped piglets.
  - The coat is orange-ginger rather than brown: his colours times
    (1.3, 1.0, 0.7) (`scenes/main.tscn:126`). It is noticeable, but it does
    not hide the stripes or make them read as another animal.
  - The card "Four piglets are born." is still up in both shots, so the card
    and the piglets appear together here.
- **`family_walking`:** the boar leads, the sow follows, and the four
  piglets trail her in a line. At this distance the stripes are faint but
  there.
- **`nest_growing` (13 / 20 s):**
  - The rim is a smooth, bright orange torus, which reads as a ring or a
    rubber tyre, not heaped grass.
  - The sow's legs are sunk into it. Her gathering loop (1.4 m,
    `scripts/sow.gd:116`) runs over the rim (0.88–1.48 m across its stages,
    `scripts/nest.gd:39`, `:43`), and the nest has no collision.
- **`nest_built`:** stalks and twigs lean in over the rim and it reads as a
  nest, though the orange torus still dominates. She stands in the middle,
  and the bar reads 1 / 60 s.
- **`birth_card`:** the card and the panel are right, but the shot is the
  play camera behind the boar. The nest is cut off at the left edge and the
  piglets are out of frame.

**As a player:** none of these blocks. The piglets are the prize, and they
look the part. The nest is a placeholder built from primitives, like the
trees; it is readable, if toy-like. The legs in the rim show only in the 20 s
of gathering. The birth-card shot is a test-camera matter; in play the
player turns the camera. All four are for the owner's play (finding 5).

## Findings

1. **non-blocking — the fox test is flaky on `main` and on this head; the
   gates table says it is deterministic.**
   - **What fails.** `CLAUDE.md:100`, the fox row's failure model: "a fixed
     seed and `--fixed-fps 60` make it deterministic". But `test_fox.gd`
     seeds only the fox (`test_fox.gd:77`). The sow wanders on a random
     seed.
   - **Why.** Since the run-mode change merged from `main`, a running boar
     that scares her has run mode switched off (`scripts/sow.gd:321`,
     `:509`). When she has wandered near the `(-30, 30)` chase, the boar
     walks, and the fox bolts at 5.5 m instead of 8 m. My probe line at the
     failing chase: `run mode now false`.
   - **How often.** On this head, 2 of 5 unseeded runs failed, and 2 of 13
     counting later runs. On `main`, 1 of 14 failed. With the sow seeded 7,
     both fail every time; seeds 1–6 pass on both.
   - **Also stale.** The courtship row's "seeds 1–5 pass as well"
     (`CLAUDE.md:104`) is false on both: seed 5 fails identically on `main`
     and on the head, as the PR body says.
   - **Not caused by this change**, so it does not block this review. But
     `PRINCIPLES.md` says a red gate does not merge, and the gate can go
     red at random on this PR and on `main`. Recommended, as its own
     defect-path change: seed the sow in `test_fox.gd` (or keep her away
     from the chases), record the flake in the fox row, and correct the
     courtship row's seed claim.
2. **non-blocking — the stuck check judges distance walked, not progress,
   so on its own it misses a piglet that moves without getting anywhere.**
   - `tools/test_piglets.gd:805` calls a piglet stuck only if it walks less
     than 0.3 m, or less than half the sow's way, in 2 s (`_walked`,
     `:810`, sums the path).
   - A piglet circling against a trunk, or dithering between two ways,
     walks far and gets nowhere. Breaks x1 and x1b (3 s and 2.2 s of
     circling) never tripped it. Both went red only on the 7 m and in-way
     checks.
   - Could it hide a piglet that is really stuck? Only partly: the 7 m check
     (`:45`) bounds how long a piglet can fall behind while she walks on,
     about 2–2.5 s for the first piglet at the family's walk and less for
     the others. My 12-start probe found no piglet more than 1.22 s off its
     place. So the done-when is met in practice. But the check named "stuck"
     does not measure what its name and the gates-table row say.
   - Recommended: judge net progress. For example, a piglet is stuck when
     its distance to its place in the line grows by more than 1 m over 2 s
     while she walks more than 1.5 m. Make it fail on x1.
3. **non-blocking — at the Wallow's rim the nest can be slow to begin, and
   the panel then gives the boar's distance, not hers.**
   - With him standing 6.4–7.2 m from the middle, inside the 8 m, it took
     3.5–26.6 s in half the trials, and once more than 30 s.
   - Why: `_start_wander_near_boar` sends her to spots 2.5–5 m from him
     (`scripts/sow.gd:682`), often beyond the 8 m. Leaving resets the 2 s
     stand (`:702`).
   - The status then reads "The Wallow is 7 m away. Bring her within 8 m of
     its middle." (`scripts/instruction_panel.gd:323`). The 7 m is his own
     distance, already inside 8 m.
   - A player who reads it as "go nearer" fixes it: from 4 m it always began
     in 1.9 s. But the text does not say that.
   - Recommended: when he is within `home_reach` and she is not, say so,
     e.g. "She is 11 m from the Wallow's middle: stand nearer its middle".
     Or keep her near-him wander inside the Wallow while he is home. Check
     either in the test with the boar at about 7 m.
4. **non-blocking — while she gathers, the panel tells him to stay within
   20 m and go back, though the gathering ignores where he is, and that
   status is not checked.**
   - `scripts/instruction_panel.gd:122-126` and `:327-334`: "Stay near her,
     within 20 m of the nest" and, beyond 20 m, "You are 25 m from the nest:
     go back within 20 m, and stay near."
   - The builder's own decision is that the gathering goes on wherever he is
     (`scripts/sow.gd`, `_gather`). The scope's "stay near" wording carries
     it, and it prepares him for the wait, so it is defensible. But it reads
     as a rule that does nothing.
   - The test checks only the near case of the nesting panel
     (`tools/test_piglets.gd`, `_home_begins_the_nest`, the `_says` at its
     end). Break x3, which always says he is near, stays green.
   - Recommended: word it as advice ("the wait begins when she is done, and
     counts only within 20 m"), and check the far case once.
5. **non-blocking — the look, for the owner's play.**
   - The growing nest's rim is a smooth orange torus
     (`scripts/nest.gd:77-88`), and her legs sink into it while she gathers.
   - The piglets' coat is noticeably orange (`scenes/main.tscn:126`).
   - The `birth_card` frame misses the piglets
     (`tools/test_piglets.gd:413`, the play camera). The card and the piglets
     do show together in `piglets_beside_sow`, so the frames done-when is
     met.
   - The builder noted all four. None misleads a player or hides a
     done-when. The cheap follow-ups are the builder's: a lumpier, duller
     rim with the loop at about 1.8 m, the birth shot aimed at the nest, and
     a less orange coat.
6. **non-blocking — the smoke gate's parse step picks up nested worktrees.**
   - `tools/gates.sh:83` lists scripts with `find . -name '*.gd' -not -path
     './.godot/*'`. It reaches a Claude worktree under `.claude/worktrees/`,
     whose `fox.gd` then fails to parse against the main project's classes.
   - So the gate cannot be run in the owner's checkout while such a worktree
     exists. The line predates this change, and the builder and I both ran
     on fresh copies.
   - Recommended, separately: list the scripts with `git ls-files` in a
     checkout, as the encoding step does, or prune `./.claude`.

## Verdict

The change does what the block asks:
- The nest begins only at the Wallow with both home.
- The nest grows in four stages while she loops round it.
- The wait counts only with him within 20 m, pauses when he leaves and goes
  on when he comes back.
- Four to six piglets are born with a card: the boar's own model at 0.3, in
  a striped shader coat, with no asset change.
- The family follows through the whole wood without strays.
- The panel names each stage.

The builder's decisions are sound, and the move of `_steer_towards` changes
neither the fox nor the sow. No existing test was weakened.

The findings are one flake that is already on `main`, which should be fixed
on its own path; one test measure that relies on its neighbours; two panel
rough edges; the look; and the gate's parse step.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

F-3's third slice, "The piglets", landed on `main` as `6d1ee1e` (merge of
pull request #11 at `2cfe346`), merged by the owner's instruction ("merge it
when the review is clean"), 2026-09-25. Tagged `f3-piglets`, at the commit
that adds this note, so the landed state can be returned to.

| done-when item | evidence |
|---|---|
| `bash tools/gates.sh` green, locally and in CI | CI on the merge commit: `gates: PASS — import clean, scripts parse, 300 frames, the discovery, fox, camera, sow, courtship and piglets tests without errors (0 warning line(s))`, actions run 36142995703; `smoke` passed on `2cfe346`, run 36142571504. The local run on `main` was deferred, because the owner's other session held the machine's one Godot; this review ran the gate on fresh copies of `9532fda` (red once on the fox flake, finding 1, then green) |
| a new headless test, made to fail first, added to the gate and the gates table | `tools/test_piglets.gd`, run by `tools/gates.sh`; the `piglets` row in `CLAUDE.md`; it does not parse against `d783af4`, and 27 breaks each go red (the pull request's table); this review re-ran one |
| no nest until both are at the Wallow; the nest grows in stages; the wait counts only with him near and pauses when he leaves | checked by the test; this review's probe found the nest begins only at the Wallow (finding 3: slow at its rim) |
| four to six piglets, about 0.3 of the boar, smaller than the sow, striped from the shader | checked by the test; litters of four, five and six over seeds 1–20 and 6106; this review saw the stripes in its frames |
| as a family they follow, stay in the wood, are never stuck and never in his way | checked by the test (finding 2: "stuck" measures distance walked); this review's probe from 12 starts, walking and running 60 s, and set down in all five places: no piglet more than 6.0 m from the sow |
| the places never see them, and the fox does not react | checked by the test |
| the panel names each stage | checked by the test (finding 4: one message unchecked) |
| the other tests still pass | in the gate, on CI |
| the frames show the nest, the birth card, the piglets beside the sow, and the family walking | this review's windowed run: `test_piglets: PASS`, six frames looked at (finding 5: the nest's look, the coat's colour, the card frame missing the piglets) |
| the owner plays it | **not yet played**: recorded as an owner waiver (`PRINCIPLES.md`), not a pass. The tag marks this state. |

Left open, for later changes: this review's findings 1–6, of which finding 1
(the fox test's flake, from the unseeded sow) is being looked at alongside
the owner's other session's fix for courtship seed 5, and finding 6 (the gate
picks up scripts under `.claude/worktrees/`) affects any checkout holding a
worktree.

— Claude Opus 5.5 (claude-opus-5-5), implementer

The deferred local run, 2026-09-25, on a fresh copy of `main` at `21f0347` (the
checkout holds other sessions' worktrees, which finding 6 says the gate would
pick up): `gates: PASS — import clean, scripts parse, 300 frames, the
discovery, fox, camera, sow, courtship and piglets tests without errors (1
warning line(s))`, the one line being Jolt's intermittent job-system warning.
