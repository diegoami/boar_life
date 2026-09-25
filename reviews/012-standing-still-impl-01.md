# Review 012 — standing still does not fill step 1, implementation, round 01

- **Revision:** `326ea90418baeb074468de6142da03f87a3a5485` (pull request #12,
  `fix-standing-still-step-one` → `main`). This is a merge of `main` (the
  piglets) into the change; the change itself is commit `afeb12c`, whose
  parent is `81ace0f`.
- **File list (5):** `CLAUDE.md`, `ROADMAP.md`,
  `scripts/instruction_panel.gd`, `scripts/sow.gd`,
  `tools/test_courtship.gd`.
- **How obtained:**
  - `gh pr view 12 --json headRefOid,files,body` gave head `326ea90…` and
    the 5 files above.
  - `git rev-parse HEAD` gave `326ea90…`.
  - After `git fetch origin`,
    `git diff --name-only $(git merge-base origin/main HEAD)..HEAD` gave
    the same 5 files.

  Target proven. The working tree was clean at the start and is clean now,
  except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context
  subagent selected by the implementer's session. It has not seen the
  implementation session.
- **Mode:** Claude.

## How Godot was run

- One Godot at a time, in the foreground, headless only. Before every Godot
  start, a loop ran
  `Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"` and started
  only at a count of 0. It never had to wait.
- Each run used its own fresh `git archive` copy under `<scratch>`. Each
  copy held `project.godot` and `scenes/main.tscn` and was imported
  headless (`--import`) before its first run. I deleted the copies only
  after the last Godot had exited.
- There were no windowed runs, no `--write-movie` runs and no frames gate.
  The gate ran in a copy of `326ea90` with `TMPDIR` set to `<scratch>`.
  Every Godot command had a `timeout`.

## What was checked

### The gate, the tests and CI

- `TMPDIR=<scratch>/tmp bash tools/gates.sh` on a copy of `326ea90` exited
  0 and printed `gates: PASS — import clean, scripts parse, 300 frames, the
  discovery, fox, camera, sow, courtship and piglets tests without errors
  (0 warning line(s))`.
- `test_courtship.gd` on the default seed exited 0 with 90 `ok` lines and
  `test_courtship: PASS`. `-- --seed=N` for N = 1–10 also printed
  `test_courtship: PASS` on every seed, with no `ERROR` line.
- `gh pr checks 12` showed `smoke pass` and
  `GitGuardian Security Checks pass`. Run `36145321747` has `headSha
  326ea90…`, `event pull_request` and `conclusion success`.

### The diagnosis

- **The original failure reproduced.** An unmodified copy of `81ace0f`
  with `-- --seed=5` gave exactly the one failure in the PR:
  `a boar that walks up and then stands still for 40 s never finishes
  step 1 (step 0, the bar at most 9.3 s)`.
- **The fault is the sow's.** On `81ace0f`, the step-1 fill condition
  (`scripts/sow.gd`, `_court`, step 1) counts every frame in which she is
  calm, walking, and 5–9 m from the boar. It never looks at what he does.
  Pass 3 of `_start_lead_walk` (`scripts/sow.gd:572-576`) walks her "back
  past him" whenever passes 0–2 find no way on. That is by design, from
  review 009. So near the edge, a boar who never moves is paid for her
  walks. The test's driver change in `747df91` only moved where the check
  begins.
- Review 009 round 02 finding 2 made the same observation. Moving the
  check back so that it passes again would not have fixed the rule. The PR
  fixes the rule.

### The fix (`scripts/sow.gd`)

- **The fill condition.** `scripts/sow.gd:409-411` now also needs
  `closing < LEAD_CLOSING` and `boar_still_time <= follow_stand_time`. When
  either fails the bar holds; it does not drain. The drain branch
  (`:412-413`) and the lapse logic (`:414`) are unchanged.
- **How the new values are measured.**
  - `boar_still_time` (`:311`) counts every physics frame, with the same
    `STILL_SPEED` of 0.2 m/s as step 4's rest.
  - `closing_on_boar` (`:354`) is her flat velocity towards the boar. It
    uses her velocity from the previous frame's `_move` and his position on
    this frame. It is computed only in a courtship, and the panel reads it
    only in step 1, so a stale value never shows.
- **The numbers.**
  - At `lead_walk_speed` 1.4 m/s, a closing speed of 0.5 m/s means she is
    heading within about 69° of straight at him.
  - A 4 s stand spans several of her lead walks (4–8 m at 1.4 m/s) and
    pauses (0.5 s).
  - Both are exports or constants, and ROADMAP records them under
    artistic license.
- **The fix only takes fill frames away.** It cannot make crowding or
  standing pay more than before; it can only change her trajectories.

### The panel (`scripts/instruction_panel.gd:275-278`)

- The two lines sit after the wary, too-far and close lines, so a
  draining or crowding state still wins. Each line appears exactly when
  its hold applies. "She walks back past you" checks the same
  `activity == Walk` and `closing_on_boar >= Sow.LEAD_CLOSING` as the sow.
  The standing line checks the same `boar_still_time > follow_stand_time`.
- **The wording.** Each line says what is happening and what to do. The
  standing line is `WARN` and the back-past line is `PLAIN`, which fits:
  standing is a player fault, her walking back is not.
- **One case the player may notice.** A boar that stood back as the wary
  panel told him ("Stop, and let her go ahead") has usually passed 4 s by
  the time she settles. The panel then goes straight to "Standing still is
  not following". That line tells him what to do next, so this is not a
  defect. It belongs to the owner's play (see finding 5).

### The test changes (`tools/test_courtship.gd`)

- **The new test against `81ace0f`'s sow and panel reproduced.**
  - The copy was `afeb12c` with `scripts/sow.gd` and
    `scripts/instruction_panel.gd` from `81ace0f`. `diff -r` against an
    `81ace0f` archive showed only `tools/test_courtship.gd`, `CLAUDE.md`
    and `ROADMAP.md` differing.
  - On the default seed it gave `test_courtship: 5 failure(s)`, the same
    as the PR:
    - the corner bar at most 11.1 s;
    - 445 of 445 frames without the standing line;
    - 106 of 106 frames without the back-past line;
    - 610 frames risen while she walked towards him;
    - 1306 frames risen after he had stood 4 s.
- **Break B1, subtler than the PR's `follow_stand_time = 1000`.**
  - `follow_stand_time = 6.0` in `sow.gd` gave exit 1 with one failure:
    `in step 1 the bar never fills once he has stood still longer than 4 s
    (128 frames it rose)`.
  - Both stand checks passed under B1. Only the whole-test counter in
    `_watch` (`tools/test_courtship.gd:226`) holds the 4 s edge.
- **Break B2.** `LEAD_CLOSING := 1.0` in `sow.gd` gave exit 1 with two
  failures:
  - the corner's back-past panel check (106 of 106);
  - `in step 1 the bar never fills while she walks towards him … (177
    frames it rose)`.
- **`_watch`'s counters are free of false greens on the phase question.**
  `_watch` runs on `physics_frame`, before any node's physics. So `stood`
  and `_closing()` see the state after the previous frame, one frame
  behind the sow. The check allows for this: it needs the rise with
  `last_closing >= LEAD_CLOSING + 0.05`, or `stood` above 4.1 s on both
  frames. On the head both counters are 0 on all 11 runs. B1 and B2 show
  they fire on real faults.
- **`_follow_until`'s band count is two-sided.**
  - The count at `:1083` now leaves out the same frames the sow leaves out.
  - If the sow held more than the rule says, step 1 would end after
    `band_time + out_time + 0.5`, and the check would fail.
  - If the sow held less, step 1 would end before `band_time` reached
    14.5 s, and the check would also fail.
  - On the head the default seed reads `15.0 s by the test's count, 0.0 s
    out of it`.
- **Vacuous stands.** See finding 1.
- **The crowding bound.** See finding 2.

### Whether a real follower is harmed by the 4 s limit

- **The probe.** I instrumented a copy of `326ea90`'s test (not a break;
  the sow was untouched) to count, during every `_follow_until`, the step-1
  frames in which she walked calm in the band and the bar was held:
  - by the stand rule;
  - by the closing rule.

  I ran it twice: with the test's follower (`FOLLOW_GO` 7.6 m), and with a
  more patient one who walks only when she is beyond 8.5 m. Each ran on the
  default seed and seeds 4 and 5.
- **What the stand rule cost.**
  - Per edge start, it held 0–4.5 s with the test's follower and 0–4.3 s
    with the patient one.
  - Over all the other follows of a run it held 0–3.9 s.
  - The closing rule held 0–4.6 s per start or group of follows.
- **Every step 1 still finished.** The individual edge starts took
  17.6–27.2 s from beginning to step 2. All 6 runs printed
  `test_courtship: PASS`, the patient follower's too.
- **The cost is real but small.** The panel names it on every held frame.
  A player who follows by walking and stopping keeps resetting the 4 s.

## Findings

1. **non-blocking — the stand checks can pass while checking nothing, and
   the first one does on 9 seeds in 10.**
   - The panel checks in `_stand_still` (`tools/test_courtship.gd:486-491`)
     assert `unsaid == 0` and `unsaid_back == 0`. They never assert that
     any held frame happened (`held > 0`, `back > 0`).
   - On the head, the first stand (where the courtship has brought her)
     reported `0 of 0 frames` for both lines on seeds 1–4 and 6–10, and on
     the default seed. Only seed 5 had frames (316 and 209).
   - The corner stand had frames on the default seed (445 and 106) and on
     every seed from 1 to 10 except seed 9, which had `0 of 0` for both.
     So the PR's "so every seed covers it" and the test comment "The check
     stands him there on every seed" (`:154-157`) hold only as "he stands
     there". The case itself does not happen on seed 9.
   - The bar bound at `:481` never tests the 4 s allowance. Every stand on
     every seed read `the bar at most 0.0 s`: he has stood since the
     courtship began, and she is wary before she leads. Break B1 (a 6 s
     limit) passed both stand checks. Only the whole-test counter
     (`:226`) caught it.
   - The gate's default seed does exercise the corner, and the whole-test
     counters hold the rule. So there is no false green today. But a later
     change to `_start_lead_walk`, or to the test's order before the
     corner, could make the corner's panel checks pass while checking
     nothing, and nothing would say so.
   - **Recommended:** require `held > 0` and `back > 0` for the corner
     stand on the default seed, as the edge checks require `done`. Also
     say in the test comment and the `CLAUDE.md` row that the first stand
     is a regression check of the old case, not of the 4 s edge.
2. **non-blocking — the crowding bound was loosened, and "one walk-in" is
   the case seen, not a bound.**
   - `tools/test_courtship.gd:437-438` moves the bound from 1.0 s to
     `(FOLLOW_FAR - COMFORT) / WALK` = 1.8 s.
   - My trace of seed 4 shows the premise is right for that case. After
     28.6 s of forward held, and after she had already moved off once, she
     walked nearly across his way (closing 0.35 → 0.00 m/s at 1.4 m/s)
     while he closed from 8.9 m to 5.8 m in about 1.4 s. The bar rose
     through all of it, and a follower walking in looks exactly the same.
     Across seeds 1–10, seed 4's 1.4 s is the only non-zero value.
   - "No more than one walk-in across the band" is not an upper bound,
     though. If she walked straight away from him, he would gain only
     2.2 − 1.4 = 0.8 m/s, and the walk-in could last up to 5 s. That would
     be real following, and step 1 would still be far off, but the
     `CLAUDE.md` row states the number as derived.
   - ROADMAP's artistic-license section says the gates are "extendable
     with the reason recorded, never weakened" (`ROADMAP.md:812-813`).
     This is a loosening. The reason is recorded in the PR body and in the
     `CLAUDE.md` history, and the check's purpose (holding forward at her
     does not finish step 1) is intact. Accepting it is the owner's call at
     merge.
   - **Recommended:** say so in the PR, or bound the bar by the test's own
     measure of the time he walked in the band while she led, which does
     not depend on her heading.
3. **non-blocking — the record does not give the edge-freeze setup
   exactly enough to reproduce it.**
   - The `CLAUDE.md` courtship row's failure model (`CLAUDE.md:104`) says
     that from the 64th start "she froze at the edge on a lead-walk rule
     the fix does not touch, as she does there before the fix". The PR
     says she moved 0.0 m in 30 s on seeds 1–5, with "the follower 5.66 m
     inward".
   - **My first probe** (`<scratch>/probe_freeze.gd`, seeds 1–5 on copies
     of `326ea90` and `81ace0f`):
     - the setup: the sow placed calm at (31.4, −29.2), the boar 5.66 m
       inward along the radius, towards the centre, then
       `_begin_courtship()`;
     - on `326ea90`, she moved 24.6–29.7 m in 30 s;
     - on `81ace0f`, she moved 25.0–34.2 m.

     No freeze.
   - **My second probe, with the builder's setup.** The builder's probe
     script was left in the shared scratch directory. It puts the boar at
     (25.8, −28.2), which is about 5.7 m due west of her, not towards the
     centre. With that position the probe gave 0.00 m on every seed 1–5,
     on both `326ea90` and `81ace0f`, with her in step 1, calm, on `Idle`.
   - So the claim holds: the freeze is real, it comes before this change,
     and this change does not touch it. But "5.66 m inward" does not let
     someone else find it.
   - **Recommended:** give the boar's exact position (25.8, −28.2) in the
     separate task the PR flagged, and in the PR or record wherever the
     setup is described.
4. **non-blocking — the records state the thresholds without the test's
   margins, and one number is easy to misread.**
   - The `CLAUDE.md` courtship row (`CLAUDE.md:104`) gives the thresholds
     without the margins the test adds:
     - "fills step 1's bar for no more than 4 s": the test allows 4.5 s
       (`:481`, `TIME_SLACK`);
     - the back-past line "whenever she walks towards him at 0.5 m/s or
       more": the test judges it from 0.7 m/s, from the third frame in a
       row (`:466`, `:469`);
     - the standing line: the test needs closing below 0.3 m/s and a stand
       of more than 4.1 s (`:467`).

     Other rows say "within 0.5 s" or "by the test's own measure" where
     they mean it. This one should too.
   - `ROADMAP.md:442` says "and 11 s on the default seed". That is the new
     corner stand run against the old sow. The old test passed on the
     default seed, so this reads as if it had failed there.
5. **non-blocking — for the owner's play: how the 4 s limit feels.**
   - My probe above shows a follower loses up to about 4.5 s of a 15 s step
     to the stand rule near the edge, and a patient one about the same.
     Every step 1 still finished within 17.6–27.2 s.
   - The case a player will meet is standing back as the wary panel told
     him. When she walks on, his stand is usually past 4 s, so the bar
     holds at once and the panel switches to "Standing still is not
     following". One step forward restarts the 4 s.
   - By reading `scripts/sow.gd:307,311` (the boar's velocity after
     `move_and_slide`): a boar holding forward straight into a trunk also
     counts as standing still. That is rare while following, and it is
     harmless.
   - None of this is a defect. It is the "new feel" the PR hands to the
     owner, and ROADMAP records the numbers as reversible.

## Verdict

The diagnosis is right. The sow's step-1 rule paid a boar who never moved,
and the driver change only exposed it. The fix is small and sound: the fill
condition now needs her to lead and him to follow, it can only remove fill,
and the panel names each hold. The new whole-test counters and the follower's
band count would catch a wrong sow in either direction. I showed this with
the PR's red against `81ace0f` (reproduced exactly) and with two subtler
breaks of my own, both red. The gate passes on the head, as do seeds 1–10
and CI. The findings are about coverage and record precision, plus a loosened
bound that the PR discloses and that is the owner's to accept. The
out-of-scope edge freeze reproduces on both revisions with the builder's
exact setup.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
