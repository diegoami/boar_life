# Review 010 — run mode off on any scare, implementation, round 01

- **Revision:** `747df91cbb6143c0bb5824453a0a039ffb52fa3e` (pull request #10,
  "Drop run mode after a rush", `courtship-run-mode` → `main`).
- **File list (8):** `CLAUDE.md`, `README.md`, `ROADMAP.md`,
  `scripts/boar_controller.gd`, `scripts/instruction_panel.gd`,
  `scripts/sow.gd`, `tools/test_courtship.gd`, `tools/test_sow.gd`.
- **How obtained:**
  - `gh pr view 10 --json headRefOid,files,body` gave head `747df91…` and the
    8 files above.
  - `git rev-parse HEAD` gave `747df91…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same 8
    files. The merge base is `bf9b5ea`, the tip of `main`; the change is two
    commits, `dee2ce3` (a rush only) and `747df91` (widened to any scare).

  Target proven. The working tree was clean at the start and is clean now,
  except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session selected by the implementer's coordinating session. It has not seen
  the implementation session.
- **Mode:** Claude.
- **Contract:** owner decision 3 in the "F-3, second slice — The courtship"
  block of `ROADMAP.md` (`ROADMAP.md:413-423`): run mode switches off on any
  scare, when running or attacking near her frightens her, before or during
  a courtship; not cutting short an attack clip; RT held down still runs.

## How Godot was run

- One Godot at a time, in the foreground. Before each run,
  `Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"` found none; no
  Godot of the owner's ran at any point.
- The gate and the two lone test runs used the working tree, which is the
  target. Each probe and break used its own fresh `git archive 747df91` copy
  under `<scratch>`. Each copy held `project.godot` and `scenes/main.tscn`,
  was imported headless before its runs, and was deleted after its last
  Godot had exited.
- No windowed run. At the end the same query found no Godot process.

## What was checked

### The gate, the tests and CI

- `TMPDIR=<scratch>/tmp bash tools/gates.sh`: exit 0, `gates: PASS — import
  clean, scripts parse, 300 frames, the discovery, fox, camera, sow and
  courtship tests without errors (0 warning line(s))`.
- `tools/test_courtship.gd` alone: exit 0, 82 `ok` lines, `test_courtship:
  PASS`. The new checks read, among others: `the scare switches run mode off
  within 2 frames (off 0 frame(s) after she took fright)`; `he walks after
  her, not runs: never faster than his 2.2 m/s walk over 4.3 s (fastest 2.20
  m/s)`; `put back into run mode (key 3) after the rush, he is warned again`.
- `tools/test_sow.gd` alone: exit 0, 79 `ok` lines, `test_sow: PASS`. The
  three running chases cover 63, 65 and 66 m of 66 m.
- `gh pr checks 10`: `smoke pass`, `GitGuardian Security Checks pass`. Run
  `36130145199` has `headSha 747df91…`, `event pull_request`, `conclusion
  success`.

### The behaviour against the decision

- **The owner's case.** `scripts/sow.gd:253-260`: `alarmed` is her old rule
  (within 9 m and coming on faster than 3 m/s, or attacking), widened in a
  courtship by the rush; whenever it holds, `_stop_his_run()` runs, so the
  owner's run at her before any courtship switches run mode off. The
  courtship test's first two new checks prove it, and went red for the
  builder against `dee2ce3`.
- **In a courtship.** A rush sets `alarmed = true` (`scripts/sow.gd:253-255`)
  before the same call, so a rush from any step switches it off as well
  (`a rush from run mode (key 3) in step 1 … off 0 frame(s) after the rush`).
- **An attack clip is not cut.** `stop_running()`
  (`scripts/boar_controller.gd:178-183`) sets only `locomotion_mode`; it does
  not touch `one_shot_active` or the animation queue, unlike Space's
  `_set_locomotion`. My probe (below) tapped 3, then 4 at 7 m: the scare
  switched run mode off and `Attack1` played on with `one_shot_active` true
  over the 30 frames watched. See finding 1: no check holds this.
- **RT held still runs.** `run_held` is recomputed from the trigger at the
  top of every boar frame (`scripts/boar_controller.gd:114-115`), and
  `is_run_mode()` returns `locomotion_mode == &"Run" or run_held`, so
  `stop_running()` cannot stop a held RT, and with RT alone it returns false,
  leaving `stopped_his_run` unset. With key 3 and RT both on, run mode goes
  off but `is_run_mode()` stays true, so the warning stays and "You walk
  again now." does not show (`scripts/instruction_panel.gd:86-88`). This is
  by reading only; see finding 3.
- **As a couple** she returns before the alarm (`scripts/sow.gd:247-250`),
  so run mode stays on when bonded, which is right: she is not frightened
  then.
- **When the flag clears.** `stopped_his_run` is cleared on `_settle()` and
  `_begin_courtship()` (`scripts/sow.gd:309`, `:319`), so "You walk again
  now." lasts only while she is wary.

### The panel wording

- After the owner's scare the panel read: "She is wary of you / Running or
  attacking near her frightened her. You walk again now. / Stop following
  her and stay back, more than 8 m off, …". After a rush: "You rushed her —
  she is wary / Running or attacking near her frightened her. You walk
  again now. The courtship starts again from step 1. / …". Both say why, what
  changed and what to do, in the panel's own voice.
- The warning goes with run mode because `_warn_if_running()` reads
  `is_run_mode()` (`scripts/instruction_panel.gd:197-200`), and comes back if
  3 is pressed again, when "You walk again now." goes (the courtship test's
  `put back into run mode` check, and the builder's breaks 3 and 4).
- `STOP_KEYS` still ends "Space / let go of RT  walk, not run" right under
  "You walk again now." That repeats a little for a keyboard player but
  stays true for one holding RT; not a finding.
- The cause line shows in the wary panel only after a scare that switched
  run mode off; an attack-only scare outside a courtship gives the plain
  wary panel, as on `main`. Unchanged behaviour, not a finding.

### The sow test change

- `tools/test_sow.gd:469-474` puts key 3's run mode back on after each
  `physics_frame`, which the SceneTree emits before the nodes' physics; the
  boar (`scenes/main.tscn:201`) comes before the sow (`:297`), so the boar
  runs on it before she sees him. On this head that holds: the chases cover
  63–66 m of 66 m, as on `dee2ce3`.
- **Could it hide a real failure?** Break C (below) makes the sow switch run
  mode off at 20 m, long before any scare. The sow test stays green, since it
  puts run mode back each frame; the courtship test goes red on four checks,
  among them `not in run mode when she took fright`. So the forcing does mask
  a sow that switches run mode off too early, but the courtship test holds
  that rule, and what the sow test checks — her reactions to a boar that keeps
  running — is still what a player holding RT does.
- **Is it fragile?** The test's comment says the boar "runs every frame of
  the chase", and the `CLAUDE.md` sow row says "the boar kept in run mode all
  the way". Break B (below) puts the sow's physics before the boar's. The sow
  test stays green, with the chases at 50 and 52 m of 66 m. Nothing asserts
  that the running chase ran, so that claim can go false in silence. That is
  finding 2.
- **A cleaner way.** A fake pad is not available to a test: in Godot 4.7
  `Input.joy_connection_changed` is a signal, not a method (my probe's first
  run: `Parse Error: Name "joy_connection_changed" called as a function but
  is a "Signal"`), and `_update_controller_triggers()` returns false with no
  connected pad (`scripts/boar_controller.gd:214-218`). So, short of reading
  RT through an input action (finding 3), re-setting the mode each frame is
  the practical way. It wants a check that makes it safe.

### Whether any check was weakened

- `tools/test_courtship.gd`: two checks from `main` are gone —
  "spooked by the boar in run mode, the panel warns that he is running…" and
  "still in run mode and at her for 10 s more, no courtship begins, and the
  panel warns all the while". Under the decision neither can hold for key 3,
  since the scare ends run mode. What they held is still checked: the warning
  and its keys by the `put back into run mode` check
  (`tools/test_courtship.gd:354-361`); that a boar who keeps running begins
  no courtship by the sow test's three running chases (`no courtship
  begins`), which keep him running. "No longer that he is running" became
  "never that he is running" over the 10 s, which is stricter.
- `tools/test_sow.gd`: only the forcing is added. My run of the sow test on
  this head passes, with the running chases' distances and reactions as
  above; the builder's line-for-line match with `dee2ce3` is consistent with
  that.
- The discovery, fox and camera tests and `tools/gates.sh` are untouched.

### The records

- `ROADMAP.md:413-423`: owner decision 3 with both of the owner's answers
  quoted, the recommended default, the reason, and the rule as built. It
  meets `PRINCIPLES.md`'s owner-decision form. The rushing line (`:355-357`),
  the panel list (`:378`) and the owner's-play notes (`:481-484`) agree with
  the code.
- `CLAUDE.md`: the sow, courtship and frames rows describe the new checks
  as the test makes them, and the made-to-fail record gives both rounds of
  breaks and the sow test's first red. The sow row's "kept in run mode all
  the way" is true on this head but not asserted (finding 2).
- `README.md:3` and the controls table (`:31`) say when key 3's run mode
  ends. They agree with the code.
- **On the pull request, not a file:** its title, "Drop run mode after a
  rush", names the first version's rule; the change now covers any scare.
  The body is correct. Retitling it is the builder's call.

### Probes and breaks

Each ran on its own fresh copy, one Godot at a time.

- **Probe** (`<scratch>/probe_run_mode.gd`, on `747df91`): key 3, forward
  held at her from 12 m: she took fright at frame 40; after it the boar never
  went faster than 2.20 m/s, `locomotion_mode` was `Idle`, the warning never
  showed, and "You walk again" did, with `stopped_his_run` true. Key 3, then
  4 at 7 m, standing: `0:Attack1/true/Run 5:Attack1/true/Idle …
  25:Attack1/true/Idle` (clip / one-shot / mode): the attack played on.
- **Break A: a scare cuts the attack clip.** `stop_running()` calls
  `_set_locomotion(&"Idle")` as Space does. The probe:
  `0:Attack1/true/Run 5:Idle/false/Idle …`, so the attack was cut within five
  frames. `test_courtship.gd`: exit 0, `test_courtship: PASS`, 82 `ok`.
  `test_sow.gd`: exit 0, `test_sow: PASS`. **Green on both**: finding 1.
- **Break B: the sow's physics before the boar's.** `process_physics_priority
  = -1` on the Sow node in `scenes/main.tscn`. `test_sow.gd`: exit 0,
  `test_sow: PASS`; the running chases cover 50 m and 52 m of 66 m (63 m and
  65 m on the head). The forced run mode went off every other frame, and the
  70% "chase happens" bar did not see it: finding 2.
- **Break C: run mode off within 20 m, with no scare.** In `sow.gd`,
  `if alarmed:` became `if boar_distance < 20.0:`. `test_sow.gd`: exit 0,
  `test_sow: PASS` (79 `ok`). `test_courtship.gd`: exit 1, `test_courtship: 4
  failure(s)`, among them `running up to her in run mode (key 3) … (not in
  run mode when she took fright)` and `a boar running up to her makes her
  run, and no courtship begins (she never ran, a step began after 188
  frames)`. The courtship test holds the rule the sow test's forcing hides.

## Findings

1. **non-blocking — "without cutting short an attack clip" is not asserted.**
   The decision records it (`ROADMAP.md:421-422`: "key 3's run mode goes
   off, without cutting short an attack clip"), and `stop_running()` does it
   (`scripts/boar_controller.gd:178-183`), as my probe shows. But break A,
   which cuts the clip as Space does, leaves the gate's courtship and sow
   tests green. No test attacks while in run mode: the courtship test's
   attacks in steps 2 and 4 and the sow test's attack chases are all made
   from walk mode (`tools/test_sow.gd:451`, `_set_locomotion(&"Idle")` for
   the non-running modes). Recommended: a check in `tools/test_courtship.gd`
   that taps 3, then 4 within her alarm distance, and sees run mode off and
   the attack clip still playing a few frames later, made to fail on break A.
2. **non-blocking — the sow test's running chases do not check that they ran,
   and the forcing depends on node order.** `tools/test_sow.gd:469-474` says
   the boar "runs every frame of the chase", and the `CLAUDE.md` sow row
   says "the boar kept in run mode all the way". Both are true on this head
   only because the boar's physics comes before the sow's
   (`scenes/main.tscn:201`, `:297`). Break B reverses that and the test
   stays green, with the chases at 50–52 m of 66 m, above the 70% bar
   (`tools/test_sow.gd:50`). A later reorder, or a priority on either node,
   would turn the running chases half into walks in silence. Recommended:
   assert it — for example, in `Mode.RUN` no physics frame of the chase
   plays `Walk` on the boar, or it covers at least 90% of a run's way — and
   make it fail on break B. This keeps the approach, which is otherwise
   sound and the practical one while RT cannot be faked (finding 3).
3. **non-blocking — "RT held down still runs" rests on reading the code.**
   `ROADMAP.md:422` and the pull request's "Not tested" say so, and the
   reason given holds: with no connected pad `_update_controller_triggers()`
   returns false (`scripts/boar_controller.gd:214-218`), and a test cannot
   fake a pad (`Input.joy_connection_changed` is a signal in 4.7). The code
   read above supports the claim. If RT were read through an input action
   bound to the trigger, a test could hold it with `Input.action_press`: that
   would check this claim, and would give the sow test a way to keep the boar
   running that does not depend on node order. That is a change to the
   controls' plumbing, so it is for a later change or the owner, not this
   pull request.

## Verdict

The change does what owner decision 3 says. A scare switches key 3's run
mode off before a courtship, as in the owner's play, and during one. It
leaves a held RT and a playing attack alone. The panel says what happened
and what to do. No check lost what it held, beyond what the decision itself
changes. The records match the code. The three findings are coverage gaps
in claims that are true today.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `39dde2a` (merge of pull request #10 at `55ece05`),
merged by the owner's instruction ("merge it, then start the piglets"),
2026-09-25.

| aim of the change (owner decision 3 of the courtship slice) | evidence |
|---|---|
| run mode switches off on any scare, before or during a courtship | the courtship test's owner case: key 3, run at her from 12 m with no courtship, run mode off 0 frames after she takes fright, he never goes faster than 2.20 m/s after; the step-1 rush case likewise; the break restoring the rush-only rule goes red on the owner's case |
| the panel stops warning and says he walks again; key 3 again brings the warning back | checked by the courtship test; breaks 2–4 each red |
| a held RT and an attack clip under way are left alone | by reading the code, and the reviewer's probe for the attack; no test yet (open, below) |
| the gates are green | `bash tools/gates.sh` on `main` after the merge: `gates: PASS … (0 warning line(s))`; `smoke` passed on `55ece05`: actions run 36131361643 |
| the owner plays it | **not yet played**: recorded as an owner waiver (`PRINCIPLES.md`), not a pass |

Left open, for later changes: the review's three findings (no check that a
scare leaves an attack under way; the sow test's run-mode workaround relies
on node order and does not check that the boar really ran; a held RT is
testable only through an input action).

— Claude Opus 5.5 (claude-opus-5-5), implementer
