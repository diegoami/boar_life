# Review 014 — the tidy-up of the reviews' open findings, implementation, round 01

- **Revision:** `dbce2dc21c87b922ab4b6cac012bf06e1479889a` (pull request
  #14, "Tidy up the reviews' open findings", `tidy-up-findings` → `main`).
  The base is `main` at `91a0690`.
- **File list (11):**
  - `CLAUDE.md`
  - `PLAN.md`
  - `ROADMAP.md`
  - `scripts/instruction_panel.gd`
  - `scripts/sow.gd`
  - `tools/gates.sh`
  - `tools/test_camera.gd`
  - `tools/test_discovery.gd`
  - `tools/test_fox.gd`
  - `tools/test_piglets.gd`
  - `tools/test_sow.gd`
- **How obtained:**
  - `gh pr view 14 --json headRefOid,files` gave the head `dbce2dc…` and
    the 11 files above.
  - `git rev-parse HEAD` in the checkout gave `dbce2dc…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` (merge base
    `91a0690`) gave the same 11 files.
  - The head was checked again before this file was written. It had not
    moved.

  Target proven. The checkout stayed on `tidy-up-findings` at `dbce2dc`,
  clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context
  subagent session selected by the implementer's coordinating session. It
  has not seen the implementation.
  - An earlier review attempt on `a3d38d6` stopped when the head moved, as
    `PRINCIPLES.md` requires, and left no file.
  - Its notes were handed to me as hypotheses. I confirm or drop each one
    below.
- **Mode:** Claude.

## What I checked

I read `CLAUDE.md`, `PRINCIPLES.md`, `reviews/README.md`, `PLAN.md`
(iteration 7), the pull request body, and the cited findings in reviews
005-04, 006-02, 007-02, 008, 010, 011 and 013-04. Then I read the whole
diff `91a0690..dbce2dc`.

I followed One Godot at a time throughout:
- Before every Godot start, `Get-CimInstance Win32_Process -Filter "Name
  like 'Godot%'"` showed nothing running.
- Every run was in the foreground, on its own fresh `git archive dbce2dc`
  copy, checked for `project.godot` and `scenes/main.tscn`.
- Each copy was deleted after its Godot exited.
- The gate always ran with `PROJECT=<copy>` and `TMPDIR` in my scratch.
- There was one windowed run, the last.

### Reproduced

- **The gate on a fresh copy:** `gates: PASS — import clean, scripts
  parse, 300 frames, the discovery, fox, camera, sow, courtship and piglets
  tests without errors (1 warning line(s))`.
  - The gate deletes its log, so the warning line cannot be named.
  - The only warning in my other logs is the known intermittent Jolt
    job-system warning, in one piglets run.
- **A1, the gate with a broken ignored worktree:**
  - **The copy:** it holds `.claude/worktrees/x/scripts/bad.gd`, which has
    a parse error.
  - **The new gate:** `gates: PASS …` (1 warning line).
  - **Proof the break landed:** `b2c354c`'s `gates.sh` on the same copy
    went red: `gates: FAIL — godot --check-only --script
    res://.claude/worktrees/x/scripts/bad.gd exited 1`.
  - **The parse lists, traced with a stub `GODOT` that only logs its
    arguments:**
    - On an archive copy and on a git-checkout copy with
      `.claude/worktrees/` excluded, the old gate parses 18 scripts,
      `bad.gd` among them.
    - The new gate parses 17, the number of `.gd` files git tracks at
      `dbce2dc`, and not `bad.gd`.
- **A1b, the new guard on its case:**
  - **The case:** a copy inside a folder that an enclosing repository
    ignores. `rev-parse --is-inside-work-tree` says `true`, and
    `ls-files` lists 0 files.
  - **The old gate:** `1640290`'s `gates.sh`, with the stub, printed
    `gates: PASS` with 0 `--check-only` runs. This confirms the stopped
    review's note.
  - **The new gate:** run with `GODOT=false`, it stops before any Godot:
    `gates: FAIL — the project's file list holds 0 file(s), 0 script(s) and
    not tools/gates.sh: is <copy> in a folder git ignores?` (exit 1).
  - The guard answers the note, but only for a whole ignored copy. A
    partial ignore gets past it (finding 3).
- **The fox test twice:**
  - Both runs passed with 31 checks.
  - Both logs are byte-identical (same MD5).
- **The piglets test on seeds 3, 21 and 37** (outside the builder's 1–20
  for 21 and 37):
  - All three pass, with 72 checks each.
  - The rim check had 5, 7 and 7 of 320 picks beyond 7.7 m (1.6–2.2%). The
    PR measured 1–1.3%, and the bar allows 16 (5%).
- **Courtship seed 42:** it still fails, as the PR says and as deferred:
  `in step 1 (it was step 1), running at her makes her run after 39 frames,
  and the courtship is over (step 0)`.
- **Three of the PR's breaks**, each red with the PR's own line:
  - **A7, deadzone 0.28** (`scripts/main_world.gd:37`), camera test:
    `the right stick part way right turns … (0.10 → 0.00, 0.15 → 0.00,
    0.20 → 0.00, 0.30 → 0.30, 0.50 → 0.50)`. The same line came for
    `down tilts`, so both axes were red.
  - **A5a, `stop_running()` calling `_set_locomotion(&"Idle")`,** sow test:
    `the boar standing 8 m off and attacking (Attack1) in run mode, the
    scare switches run mode off without cutting the attack short: … run
    mode is off and 'Idle' plays`.
    - The new A5b check went red too, on all three running chases (8, 11
      and 349 frames not `Run`).
  - **B9, no home rule** (the inside-the-Wallow try replaced by `false`),
    piglets test: `at the Wallow's rim … (147 of 320 picks beyond;
    farthest 11.9 m)`. This matches the PR exactly.
- **My own probe** (finding 2): removing `_coming_home() or` from
  `_next_activity` left the piglets test green.
- **`gh pr checks 14`:** `smoke` passed on `dbce2dc` (run 36191096011,
  `gates: PASS … (0 warning line(s))`), and GitGuardian passed.

### Judged

- **A1 (011 f6):** answered. The gate now parses the same list the
  encoding check reads, and prunes `.claude/` outside a checkout.
- **A2 (011 f1):** answered.
  - The fox test seeds the sow (`tools/test_fox.gd:78-81`).
  - The discovery and camera tests seed both animals.
  - The rows and the flake record are corrected.
  - The seeds change what the tests sample, not what they assert.
- **A4 (011 f2):** answered. The new clause judges progress against the
  litter's own `place_for`. It adds to the two old clauses and removes
  neither. The boar-way exemption applies only to the new clause.
- **A5a (010 f1):** moved into the sow test, as asked.
  - A fifth standing attack is made in run mode (`tools/test_sow.gd:109`).
  - It checks that run mode is off and the attack clip still plays 6
    frames after she takes fright (`:617-622`).
  - The standing attack's existing "runs at once" and "settles" checks
    still apply to it.
- **A5b (010 f2):** answered. The chases now check `Run` in every frame,
  and the sow's physics priority is set explicitly.
- **A6a and A6b (007-02 f1):** answered.
  - `detour_side` is accessed directly.
  - "His" coat is now his own material's texture times its albedo colour.
  - Neither weakens the coat bounds.
- **A7 (006-02 f1):** answered. The samples 0.1–0.5 now run on both axes,
  and the old samples are kept.
- **B9 (011 f3):** answered for the walk ends and the panel.
  - The stopped review's note stands: I found no way to strand her.
  - If no spot inside is open, `_start_wander_near_boar` falls back to
    `_wander_near_boar(12, middle, INF)`, the old rule
    (`scripts/sow.gd:762-768`).
  - If that fails too, she stands `Idle` and tries again at her next
    activity, as before.
  - The rule applies only at `Family.COUPLE`.
  - The "at once" half has no check (finding 2).
- **B10 (011 f4):** answered.
  - The line is now advice, and the far case is checked, including that
    it does not say "go back".
  - The `nest_growing` frame shows the two-line hint inside the panel.
- **No existing check weakened.**
  - The camera keeps its old samples.
  - The stuck check's clauses are only added to.
  - The rim and gathering checks are new.
  - The re-wraps in the made-to-fail record (`CLAUDE.md:220-221`,
    `:268-269`) are whitespace only. Lines 108–320 of the base and the
    head differ only in the added text once whitespace is folded.
- **The courtship deferral:**
  - `git diff b2c354c dbce2dc -- tools/test_courtship.gd` is empty.
  - The `CLAUDE.md` courtship row is byte-identical to `b2c354c`'s (MD5).
  - `git diff a3d38d6 dbce2dc` shows `1640290` removed `fell_back`, the
    "Back to step 1" and waiting lines and their panel branches cleanly.
    `scripts/sow.gd` and `scripts/instruction_panel.gd` hold no courtship
    change against the base.
  - Nothing courtship-related is left half-done in the code.
  - The plan row was not updated (finding 1).
- **C12:**
  - The two re-wraps are made.
  - The fox row narrows its area claim to its spots, with the Beech Hollow
    case (005-04 f10).
  - The camera row names `move_right` and the windowed mouse motion
    (006-02 f2).
  - The sow row carries the drift bound, his coat from his material, the
    running-chase check and the attack in run mode.
  - The sow's made-to-fail record adds round 01's breaks and the two that
    stay green (007-02 f2).
  - The smoke row records the fox flake and 013-04 f3's exit-139 crash.
  - The iteration-7 made-to-fail paragraph matches the breaks I
    reproduced.
- **One Godot at a time** (`CLAUDE.md:316-335`):
  - The owner's decision, its date (2026-09-24), its default ("one at a
    time") and its reason are unchanged. The word diff touches nothing
    before "runs at most one Godot".
  - The clarification answers 008 f1–f3 as that review suggested.
  - It is stricter in wording but true to the decision: "on this machine,
    including agents working in the background" already meant every
    session.
  - This confirms the stopped review's note.
  - Whether the owner's own editor counts is rightly left to the owner.
- **The frames:** my one windowed run was `godot --path <copy> --fixed-fps
  60 --script res://tools/test_piglets.gd -- --shots=<scratch>` on
  `dbce2dc`, 332 s.
  - **Result:** `test_piglets: PASS`, 72 checks, and `at the birth, the
    panel says the piglets are born, and how many (reads 'The piglets are
    born! / Four striped piglets, at the nest. Walk on: …')`.
  - **`birth_card`, read with the Read tool:**
    - It shows the card "Four piglets are born." and the panel with "The
      piglets are born!", "Four striped piglets, at the nest. Walk on: she
      follows you, and they follow her." and "Your family: the sow and
      four piglets."
    - The piglets are not in the shot. That is 011 f5, out of scope.
  - **The builder's red run on `a3d38d6` is not reproduced.**
    - Nothing between `a3d38d6` and `dbce2dc` touches the birth, the card
      or the family panel. Only courtship lines in the panel and
      `fell_back` in the sow changed.
    - So the red was not a defect in the birth. It is consistent with the
      builder's reading, a window that did not draw.
    - The test reads the panel only after it has waited for a drawn frame,
      which makes that check hang on drawing (finding 4).

## Findings

1. **blocking — `PLAN.md:45`, iteration 7's row, still asks for what the
   change defers.**
   - **What the row says.** Its done-when includes "courtship seeds 1–10
     and 42 pass". Its out-of-scope does not list the courtship findings.
   - **What the change does.** It defers them to the courtship redesign:
     `CLAUDE.md:310`, "The courtship's findings wait for its redesign", and
     the pull request's "Deferred to the courtship redesign". Seed 42 still
     fails on this head, as reproduced above.
   - **Why it blocks.** The plan and the project slot now contradict each
     other. `PRINCIPLES.md` says a contradiction between files "is
     recorded as a defect and fixed in the change that found it".
     `PLAN.md` says an iteration's exceptions are "recorded, never
     improvised".
   - **Where the list lives.** The deferred items (A3 seed 42, A8a, A8b,
     B11, the courtship row's stale note) are in this repository's history
     only on the unmerged `courtship-playable` branch (its `ROADMAP.md`,
     "Deferred from the tidy-up, answered here"). Once #14 merges, `main`
     says iteration 7 was done when seed 42 passes, and it does not.
   - **The fix.** Amend row 7:
     - the done-when without the courtship seeds, or with them marked
       deferred;
     - the out-of-scope naming the courtship findings, deferred to the
       courtship redesign (iteration 8), with the owner's decision and its
       date.

     Or record the owner's waiver. The fix is text only and needs no
     Godot run.
2. **non-blocking — "she comes in at once" has no check.**
   - **Where it is claimed.** `scripts/sow.gd:920-922` skips the 40% chance
     of standing while he is home and she is not. `ROADMAP.md:641-643`
     records it as built behaviour: "she comes in at once rather than
     standing a while".
   - **The probe.** Removing `_coming_home() or` left the piglets test
     green: `test_piglets: PASS` on seed 6106, with 72 checks and no
     failure.
   - **Why nothing sees it.** The rim check calls `_start_wander_near_boar()`
     directly (`tools/test_piglets.gd`, `_rim_of_the_wallow`), so it never
     reaches `_next_activity`. The builder's probe measured the effect, but
     no check holds it.
   - **Suggested.** With him standing at the rim and her standing `Idle`
     just outside, check that she sets off within a bound, or that the nest
     begins within a bound. Make it fail on that probe.
3. **non-blocking — the guard in `tools/gates.sh:54-67` catches a copy that
   is ignored whole, not one that is ignored in part.**
   - **The case.** An enclosing repository ignores `inner/scripts/`, and
     the project copy is at `inner/`.
   - **What happens.** The list still holds `tools/gates.sh` and the six
     `tools/*.gd`, so the guard passes. With the stub, the gate printed
     `gates: PASS` after 6 `--check-only` runs. `scripts/` was neither
     parsed nor checked for encoding.
   - **Why non-blocking.** The case is contrived, and the scene-loaded
     scripts would still fail at run time.
   - **A tighter condition.** Use git's list only when the project is its
     own work tree's top, where `git -C "$PROJECT" rev-parse --show-prefix`
     prints nothing, and fall back to `find` otherwise. That holds in the
     owner's checkout, in CI and in a worktree, and it avoids comparing
     Windows paths.
4. **non-blocking — `tools/test_piglets.gd:496-497` reads the panel after
   `await _shot("birth_card")`.**
   - **Why it matters.** In a windowed run `_shot` waits for
     `RenderingServer.frame_post_draw`. If the window does not draw for a
     while, the game plays on and the panel passes its 8 s. That is what
     the builder's red run shows: "Your family follows you".
   - **What it is not.** My run drew at once and passed, so this is not a
     defect in the game.
   - **The cost.** It makes the frames gate's "must print
     `test_piglets: PASS`" depend on the desktop.
   - **Suggested.** Read the panel (`_says`) before taking the shot.
5. **non-blocking — `CLAUDE.md:332-334`, "While the checkout holds other
   sessions' worktrees, under `.claude/worktrees/`, run the gate on such a
   copy, not in the checkout".**
   - **Its reason is gone.** It rests on the parse clash that A1 removes.
     The stub runs above show the new gate no longer reads an ignored
     worktree.
   - **Harmless, but unexplained.** It is cautious and it does not touch
     the owner's decision. But it is now a rule with no stated reason.
   - **Suggested.** Give it another reason, or drop it. Either is the
     builder's call.

## Verdict

The change answers every non-courtship finding it lists, and each new
check I broke went red on the line written for it. It weakens no existing
check, and the gate and CI are green on `dbce2dc`.

The courtship deferral is clean in the code. `tools/test_courtship.gd` and
its row equal `b2c354c`'s, and seed 42 still fails as recorded. But the
iteration's own plan row still asks for the courtship seeds and does not
record the deferral. That record must be fixed before merge (finding 1).
Findings 2–5 are a missing check, a narrow gap in the guard, test timing in
the frames run, and a rule left without its reason.

No Godot process of this review is left running: the last check found
none.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
A blocking finding remains.
