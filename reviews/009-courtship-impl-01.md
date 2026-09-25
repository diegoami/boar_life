# Review 009 — F-3, second slice, The courtship, implementation, round 01

- **Revision:** `028f0fdc63b01718503a00e86fdc81e54484d2f1` (pull request #9,
  `iteration-5-courtship` → `main`).
- **File list (17):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `project.godot`, `scenes/main.tscn`, `scripts/boar_controller.gd`,
  `scripts/head_gesture.gd`, `scripts/head_gesture.gd.uid`,
  `scripts/instruction_panel.gd`, `scripts/instruction_panel.gd.uid`,
  `scripts/main_world.gd`, `scripts/sow.gd`, `tools/gates.sh`,
  `tools/test_courtship.gd`, `tools/test_courtship.gd.uid`,
  `tools/test_sow.gd`.
- **How obtained:**
  - `gh pr view 9 --json headRefOid,files,body` gave head `028f0fd…`, state
    open, and the 17 files above.
  - `git rev-parse HEAD` gave `028f0fd…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same 17
    files (`diff` of the two sorted lists: identical). The merge base is
    `9234adf`, which is also `origin/main` after a fetch.
  - The branch holds eight commits: the shaping (`da02aaf`), the build
    (`c803b63`, `2d248dc`, `615b053`, `971397b`), the records (`cc52626`), and
    the answer to the owner's play (`59f340a`, `028f0fd`). All of them are
    reviewed here.

  Target proven. The working tree was clean, was not switched, and is clean
  after the review. Breaks and probes ran in fresh `git archive` copies of
  `028f0fd` under `<scratch>`, one copy each.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session selected by the implementer's coordinating session. It had not seen
  the implementation.
- **Mode:** Claude.
- **Contract:** the "F-3, second slice — The courtship" block in
  `ROADMAP.md`: scope, done-when, out-of-scope, owner decisions 1–2, and the
  values invented under artistic license, read with the first slice's block
  above it. The invented values are judged for what a player would notice
  and what the test can see, not as preferences. Two behaviour changes are
  pending the owner (hold-to-run, and dropping run mode after a rush); their
  absence is not judged as a defect.

## How Godot was run

One Godot at a time, in the foreground, each run checked first with
`Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"` (none found
before any run; no Godot of the owner's was running at any point). Each
break and probe had its own fresh copy holding `project.godot` and
`scenes/main.tscn`, imported headless before its run; the copies were
deleted after every Godot had exited. The one windowed run was the frames
run, last but for four headless seed runs and the sow test. At the end the
same query found no Godot process.

## What was checked

### The gate and CI

- `TMPDIR=<scratch>/tmp bash tools/gates.sh` on `028f0fd`: `gates: PASS —
  import clean, scripts parse, 300 frames, the discovery, fox, camera, sow
  and courtship tests without errors (0 warning line(s))`, exit 0.
- `gh pr checks 9`: `smoke pass`, `GitGuardian Security Checks pass`. Run
  `36111667568`: `headSha 028f0fd…`, `event pull_request`, `conclusion
  success`; its log checks the Godot download against `SHA512-SUMS.txt` and
  ends with the same PASS line.
- `tools/test_courtship.gd` alone, headless: 70 `ok` lines, `test_courtship:
  PASS`, exit 0. The numbers match the PR body (begins at 5.0 m; step 1 after
  15.0 s by the test's count; flicks every 48–49 frames; the couple within
  4.4 m over 84 s; out of his way at once).
- `tools/test_sow.gd` alone: 79 `ok` lines, `test_sow: PASS`. The diff of the
  sow test removes no line: it adds one check per chase (walking chases begin
  the courtship and never pass step 1; running and attacking chases begin
  none) and resets `courtship_step` when it moves her. No threshold changed,
  so nothing was weakened silently.

### The courtship and its failures (`scripts/sow.gd`)

- The four steps match the scope, with the recorded values:
  - step 1 counts only while she walks on and he is 5–9 m off, drains
    1 s a second while she is wary or he is beyond 9 m, and ends after 5 s
    with nothing left (`:316-328`);
  - step 2's beat, window, one grunt a flick, row and misses
    (`:329-341`, `:357-375`);
  - step 3's nudge is a press, judged by `nudge_fault` (`:378-403`);
  - step 4 needs the key held, still, and in reach (`:345-355`).
- Rushing ends it at any step, and a running or attacking boar never begins
  it (`:247-254`). Grunt and nudge come from `_unhandled_input` with
  `is_action_pressed`, so key repeats do not grunt
  (`scripts/boar_controller.gd:62-67`).
- The test reads only `courtship_step`, `state`, `running`, `bonded` and
  positions from the sow, and holds its own copies of the contract's numbers
  (`tools/test_courtship.gd:21-31`). It does not read her settings.
- **The follow band of 5–9 m instead of the shaped 2.5–6 m.** I agree with
  it. 2.5 m is the first slice's floor, a band inside 3.2 m would make her
  run from a good follower, and with the inner edge at her comfort distance
  "too close and she moves off as before" is the first slice's own rule. It
  is recorded under artistic license (`ROADMAP.md:415-424`) and reversible.
  Its one side effect is finding 4.

### My own breaks (fresh copy each, the courtship test alone)

| break | result |
|---|---|
| b1: step 4 counts while moving (`boar_speed < STILL_SPEED` dropped, `sow.gd:347`) | PASS, exit 0 |
| b2: step 2 hears grunts from any distance (`_boar_distance() > follow_far_distance` dropped, `sow.gd:358`) | PASS, exit 0 |
| b3: no floor in step 2 (`if false and courtship_step == 2 …`, `sow.gd:255`) | PASS, exit 0 |

Each edit was asserted to match once, and the `git diff --no-index` of the
copy against the head showed the one changed line. All three are finding 3.
I did not re-run the PR's 37 breaks. Its table matches the checks I read.

### The owner's case, replayed with the panel

I extended the coordinating session's probe (cases A–D) to print the panel.
I added case E, a player who does what the panel says: Space, stop until it
says she is calm, then walk up. I ran it for seeds 5 and 11.

- **A** (still in run mode, walking at her 60 s): no courtship. The orange
  warning "You are running … Press Space (or let go of RT) to walk." shows
  all the while. With seed 11 she settled 17–28 m off and the panel went to
  "A sow — court her" with the warning over it, then to exploring beyond
  27 m.
- **B, D** (Space, a 3–5 s pause, walk up): the courtship began after
  1.9–3.5 s, at 5.0 m.
- **C** (Space and keep walking after her): wary for 60 s, no courtship.
  The status said "You are following her: stop, or she keeps moving off."
  at every sample.
- **E**: "She is calm: walk up to her slowly." after 1.1 s. The courtship
  began 3.4–3.6 s later, at 5.0 m.

The panel says what to do, how, and what to press in every case the owner
could have met. The settle rule is unchanged, as decided.

**The two pending choices.** Both are the owner's call.
- Dropping run mode by itself after a rush removes case A at its source.
- Hold-to-run on the keyboard would match the pad's RT, and would make the
  running warning mostly unneeded.

I recommend both. Key 3 is a toggle that stays on, and it is the trap the
owner fell into. The warning names the trap but leaves it in place.

### The step-1 fallback walk (`59f340a`)

- **Far spots.** The probe put the sow at the eight far spots of the sow
  test and two more. The boar stood 12 m off, on her homeward side and then
  on her far side, and followed her as the test's follower does. Step 2 was
  reached from all 20 starts, in 17.6–41.5 s. At (28, 28), with the boar on
  the homeward side, she stood still 23.7 s before walking on. Step 1 took
  her at most 11 m farther from the Wallow than where she started.
- **The bank.** The probe put her at 16 bearings, 39 m from the centre,
  with the boar 12 m inward, the side a player comes from. This is finding 1.

### The couple (probe)

- **The probe.** Once bonded, the boar walked for 240 s to random spots up to
  40 m from the centre, through the trees. One leg in four was run in run
  mode, and he stood 4 s after each leg. Four seeds.
- **Results.**
  - She was never more than 5.7 m from him, and never more than 7 m.
  - She was in his way at most 0.12 s at a time.
  - After each stand she was within 4.5 m of him.
  - She went no farther than 38.3 m from the centre, at a steady height.
- She is not left behind, and she does not get stuck, in the thick of the
  wood either.

### The panel (`scripts/instruction_panel.gd`) and the keys

- Every mode names what to do and the keys on keyboard and pad:
  - exploring;
  - F1 held;
  - the sow in sight;
  - wary and rushed, with the status from what the boar is doing;
  - the four steps, with their meters and pips;
  - the couple.
- The running warning (`:188-191`) shows over everything while the boar is
  set to run, with the sow in sight and not yet his.
- Pad Y's `Hit2` is gone, and `Hit2` stays on key 6. `README.md`'s controls
  table and the debug list agree.
- The pad's B and Y are bound in `project.godot`, but no test sends a pad
  event for them (finding 5).

### The frames (one windowed run)

- **The run.** `godot --path . --fixed-fps 60 --script
  res://tools/test_courtship.gd -- --shots=<scratch>/shots` on `028f0fd` gave
  68 `ok`, then `test_courtship: 2 failure(s)`, exit 1 (finding 2). I looked
  at all fifteen PNGs.
- **The panel** fits its box at 1280×720 in every frame.
- **Exploring and F1:** three lines each.
- **"A sow — court her":** "She is calm … She is 19 m away" in green.
- **The wary frames:**
  - the orange running warning over "She is wary of you";
  - "You are following her" in orange;
  - "She is calm" once he stopped.
- **Step 1:** "Good — 7 m behind her" and the bar at 8 / 15 s, with the sow
  clear ahead. "Too far" with the bar at 5 / 15.
- **"You rushed her — she is wary":** she and the fox show on the trail.
- **Step 2:** the `^ ^` mark over her head, the lamp lit, the pips
  `●○○○ / ○○○` and "On the beat!", then `●●○○`.
- **Step 3:** `step3_nudge` shows step 4's panel ("Hold F / pad Y."),
  because the run had already failed into step 4. There is no step-3 frame
  from this run.
- **Step 4:** the rest bar at 1 / 3 s. The boar's head is sunk into her
  flank, since his mask does not see her layer, as in the first slice. It
  reads as a head laid on her. The owner's play is the judge.
- **The card:** "She walks with you now." shows above the boar, clear of the
  panel.
- **The couple:** she walks behind him and to one side, on the trail.

### Records

- `CLAUDE.md`:
  - the product line;
  - the smoke, sow and new courtship rows;
  - the frames row;
  - the made-to-fail sentence.

  All of these match the tests as built, except the step-2 floor (finding 3)
  and the frames run's PASS (finding 2).
- `ROADMAP.md`'s invented values match the exports and constants in
  `scripts/sow.gd`, except the sentence in finding 1.
- `PLAN.md` gains iteration 5. `README.md` gains the controls and the layout.
- **Conventions.**
  - The files are UTF-8, with the gate's check green.
  - The GDScript is tab-indented.
  - There is no new dependency or asset.

## Findings

1. **blocking**: `scripts/sow.gd:472-500`, `_start_lead_walk`. In step 1,
   with the boar on her inward side near the edge of the wood, she can stand
   still for good. Meanwhile the panel says she is doing well
   (`scripts/instruction_panel.gd:220`): "Good — 6 m behind her. Keep with
   her."
   - **Against the record.** This contradicts `ROADMAP.md:468-471` ("so she
     never stands still for good"). It is the defect that `59f340a` fixed,
     in another place: a player who does what the panel says makes no
     progress, and is not told why.
   - **Reproduced.** The sow was put at 16 bearings 39 m from the centre,
     the boar 12 m inward, and the test's follower was used: walk while she
     is beyond 7.6 m, stop within 6 m. From 2 of the 16 starts she stood
     86.5 s, the whole rest of the 90 s window, with the bar frozen and
     step 2 never reached:
     - from (28, 28): she stood at (31.2, 30.8), 43.8 m from the centre;
     - from (−15, −36): she stood at (−24.1, −37.6), 44.7 m from the centre.

     With the boar on her homeward side at (28, 28), she also stood 23.7 s.
   - **The mechanism.** She is pinned between him and the edge of where her
     walks may end:
     - A way that ends no nearer him (`:489-491`), and passes him no nearer
       than she is (`:493-495`), points away from him, which is outward.
     - Beyond about 43 m from the centre, every such way ends past
       `roam_radius` (`:496`). Wariness takes her out to 45 m.
     - A diagnostic run with `roam_radius` at 45.5 freed those two starts.
       It pinned another at (8.3, −43.7), 45.2 m from the centre. So the
       radius is not the whole cause: the rules leave her no way out when he
       stands inward of her at the edge.
   - **Why the gate is green.** The test's check (`tools/test_courtship.gd:182`)
     sees only the test's own follows, and those never reach the bank.
   - **What would fix it**, left to the builder:
     - a last pass that lets her walk along the edge, or back past him at
       her comfort distance or more;
     - or a panel line when she is cornered: "Step aside and let her by";
     - and a check that follows her from the inward side at spots like
       these, made to fail first on this revision.

2. **blocking**: the frames gate is red on `028f0fd`, and the test depends
   on its path. `CLAUDE.md:101` says this run "must print
   `test_courtship: PASS`".
   - **The frames run.** The one windowed run printed
     `test_courtship: 2 failure(s)`:
     - "a nudge at her head, facing her, 0.4 m along her from her middle,
       does nothing (step 4)";
     - then "the nudge key held down … (step 4)".
   - **Why.** `028f0fd` made `_to_her_flank` retry (`:900`), but
     `_to_her_end` (`:914`) still walks straight at her middle with no
     retry. When the approach ends 0.4 m along her, the nudge is rightly in
     reach, and the check (`:521-523`) reads that as the game accepting a
     head nudge. The PR body's account of `59f340a`'s windowed run describes
     this same failure.
   - **Other seeds, headless, on the head** (`-- --seed=N`):
     - Seeds 7 and 8 pass.
     - **Seed 6** fails 11 checks. A diagnostic copy showed the boar held at
       (8.8, −15.1) for the whole 40 s of `_walk_up` (`:752`), 32–45 m from
       her. The driver's sidestep (`:1073`) never frees it, and every later
       step fails from there.
     - **Seed 9** fails one check. The step-3 wording check (`:506`)
       requires "Come closer", but the boar stood in line with her body, and
       the panel rightly said "Move to her side, beside her middle, not her
       head or tail."
   - **What is and is not at fault.** In all three the game is right and the
     test's driver is wrong. The smoke gate is deterministic at seed 5105,
     so it stays green, and that is why this is not a false red in CI. But
     the PR's "Seeds 5105 and 1–5 all pass headless" does not hold for
     6–9. The frames gate, which the table requires, is red.
   - **What would fix it:**
     - make the head approach check where the snout ended, and retry as the
       flank approach does;
     - give `_walk_up` and `_come_to` a way round a boar held up for good;
     - make the step-3 wording check accept whichever fault the panel names.

     Then run the frames gate once more on the fixed head. That also gives
     a step-3 frame.

3. **non-blocking**: three recorded rules that no check can see. Each of my
   breaks b1–b3 left the courtship test green:
   - the rest needs him standing still (`ROADMAP.md:435`; `sow.gd:347`);
   - she hears grunts only within 9 m (`ROADMAP.md:428`; `sow.gd:358`);
   - in step 2 she lets him no nearer than 2.5 m (`sow.gd:255`).

   The third is stated as checked in `CLAUDE.md:100` ("in steps 1 and 2 the
   boar is never within the first slice's 2.5 m floor"), in
   `ROADMAP.md:478-479` and in the PR body. But the check
   (`tools/test_courtship.gd:185-186`) only watches, and the test never walks
   at her in step 2. The sow test never passes step 1.
   - Practical harm is small: moving at 2.2 m/s leaves her 1.2 m middle in
     about half a second, and he cannot stay away 5 s in step 2.
   - Each is a false green on a sentence a reader will trust.
   - I suggest three checks, each made to fail first:
     - a walk at her in step 2: she walks off, it is back to step 1, and
       he is never within 2.5 m;
     - the key held while walking slowly past her flank in step 4;
     - four grunts on the beat from beyond 9 m.

4. **non-blocking**: every courtship opens with a warning.
   - **The mechanism.** It begins at her comfort distance, 5 m (`sow.gd:251-254`).
     In the same frame she goes wary (`:262`). So the first step-1 status a
     player reads is "Too close — she moves off. Stop, and let her go
     ahead: the progress drains." (`instruction_panel.gd:214`). It is in
     the test's own step-1 read, and in every probe start (cases B, D, E).
   - **Why it matters.** The player has just done exactly what the previous
     panel asked. The bar is empty, so nothing is lost, but the first word
     is a reproach.
   - **Suggestion.** A first status such as "The courtship has begun: let
     her walk ahead, then follow 5–9 m behind." Or begin it just outside her
     comfort distance. The wording is under artistic license, so this is the
     builder's or the owner's choice.

5. **non-blocking**: the pad's grunt (B) and nudge (Y) are bound
   (`project.godot`, the `grunt` and `nudge` actions), but no test sends an
   `InputEventJoypadButton` for them. The keyboard path is fully driven.
   `tools/test_camera.gd` already sends pad events, so the pattern exists.
   One pad grunt and one pad nudge-and-hold would cover the contract's
   "keys on keyboard and pad".

— Claude Opus 5.5 (claude-opus-5-5), reviewer
Two blocking findings remain (findings 1 and 2).
