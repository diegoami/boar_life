# Review 006 — F-4, Look around, implementation, round 02

- **Revision:** `46155f5d967b75f7a4cc89266637d121b5108d54` (pull request #6,
  `iteration-4-camera` → `main`).
- **File list (12):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `project.godot`, `reviews/006-look-around-impl-01.md`, `scenes/main.tscn`,
  `scripts/boar_controller.gd`, `scripts/main_world.gd`, `tools/gates.sh`,
  `tools/test_camera.gd`, `tools/test_camera.gd.uid`.
- **How obtained:**
  - `gh pr view 6 --json headRefOid,files` gave head `46155f5…` and the 12
    files above.
  - `git rev-parse HEAD` gave `46155f5…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` (merge base
    `ecf4542`) gave the same 12 files.
  - Since round 01 (`5b224ad`) there are two new commits:
    - `5cb61ff` adds `reviews/006-look-around-impl-01.md`, identical to the
      working-tree file round 01 left. It ends on the signature and "One blocking finding
      remains (finding 1)."
    - `46155f5` answers the findings. It changes `CLAUDE.md`, `ROADMAP.md`,
      `scripts/main_world.gd` and `tools/test_camera.gd`.

  Target proven. The working tree was clean and was not switched. All breaks
  and probes ran in scratch copies or scratch scripts outside the repository
  (`<scratch>`).
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This is the round-01
  reviewer session, continued for the re-review as `PRINCIPLES.md` allows. It
  was selected by the implementer's coordinating session and has not seen the
  implementation session. It re-read the current revision.
- **Mode:** Claude.
- **Contract:** the F-4 block in `ROADMAP.md` and the six round-01 findings.

## What was checked

### The gate and CI

- Locally, on `46155f5`, `bash tools/gates.sh` printed `gates: PASS — import
  clean, scripts parse, 300 frames, the discovery, fox and camera tests without
  errors (0 warning line(s))`.
- `gh pr checks 6` shows `smoke pass` and `GitGuardian Security Checks pass`.
  `gh run list` gives run `35994625555`, `headSha 46155f5…`, `event
  pull_request`, `conclusion success`.
- The camera test run on its own, headless, printed 19 `ok` lines, the skip
  line `-- the mouse's tilt is checked only with a window (the frames run);
  headless the mouse cannot be captured`, and `test_camera: PASS`. The new
  lines read:
  - the right mouse button: `the boar walks on: 5.39 m in 2.5 s, never slower
    than 2.20 m/s`;
  - the right stick pressed in, with forward and right held: `strays 0.0°`,
    `3.81 m in 1.7 s, never slower than 2.20 m/s`, and on release `0.0° off,
    facing 0.3° off`;
  - the stick at part tilt: `0.1 → 0.00, 0.3 → 0.30, 0.5 → 0.50`.

### The windowed mouse check (outside the gate)

- I ran `godot --path . --fixed-fps 60 --script res://tools/test_camera.gd -- --shots=<scratch>/shots2`
  twice. Both runs exited 0 with `test_camera: PASS`, and both printed:
  - `with a window, the mouse is captured`;
  - `dragging the mouse up, the camera tilts to 69.9° … (69.9° then 69.9°)`;
  - `dragging the mouse down, … 3.0° … (3.0° then 3.0°)`.
- The six frames match round 01's, including `free_look_towards`. The hint
  panel is unchanged, and its four lines still fit.

### The breaks

Each break was one edit in a scratch copy, run with `PROJECT=<copy> bash
tools/gates.sh`. The mouse break was also run windowed on its copy.

| break | result | the failing lines |
|---|---|---|
| round 01's still boar (`if view_held: direction = Vector3.ZERO` after `scripts/boar_controller.gd:99`) | gate exit 1 | `…keeps its way (strays 180.0°)`; `…the boar walks on: 0.02 m in 2.5 s, never slower than 0.00 m/s`; `…walks towards the camera (180.0° off)`; the stick: `strays 180.0°`, `0.01 m in 1.7 s` |
| round 01's sideways break (`var camera_right := camera.global_basis.x` at `:93`) | gate exit 1 | `with the right stick pressed in and forward and right held, … (strays 180.0°)`; `…walks on: 2.43 m in 1.7 s, never slower than 0.00 m/s` |
| a stick deadzone of 0.9 (`scripts/main_world.gd:31`) | gate exit 1 | `…(0.1 → 0.00, 0.3 → 0.00, 0.5 → 0.00)` |
| the first build's curve (`get_vector(…, controller_deadzone)` at `:73`) | gate exit 1 | `…(0.1 → 0.00, 0.3 → 0.17, 0.5 → 0.40)` |
| the old clamp on the mouse path (at `:70`) | gate exit 0, as the PR says; windowed run exit 1 | `dragging the mouse up, the camera tilts to 47.0° …`; `dragging the mouse down, … 8.0° …` |
| **mine:** a stick deadzone of 0.28 | gate exit 0 | none (finding 1). The probe on the copy shows the camera dead at 0.20 and 0.25 tilt, against 0.20 and 0.25 of full speed on the head |
| **mine:** the stick's vertical axis squared (`return Vector2(value.x, value.y * absf(value.y))` at `:97`) | gate exit 0 | none (finding 1). The probe shows the tilt at 0.25 of full speed at half stick and 0.09 at 0.3, against 0.50 and 0.30 on the head |

All five of the PR's breaks that I redid behave as its table says.

### The restored stick curve

- `_get_controller_look` (`scripts/main_world.gd:90-97`) calls `get_vector`
  with a zero deadzone. That returns the raw values, and above length 1 it
  divides by the length, the same as the old `limit_length(1.0)`. The 0.16
  circular deadzone is then applied to the length, as before.
- My round-01 probe, run again on the head, agrees with the old code at every
  point: 0.10 and 0.15 → 0; 0.17 → 0.17; 0.30 → 0.30; 0.50 → 0.49; 0.75 →
  0.74. The probe reads about 1.7% low because of its own 59-frame window.
  - A small diagonal (0.15, 0.15), with each axis below the actions' 0.2
    deadzone, gives 0.148, against 0.15 in the old code. So the actions'
    deadzone does not cut into the curve.
  - A second pad still turns the camera. The PR body now names that as the one
    difference from before.
- Nothing new was introduced here. The only behaviour change left from the
  move to actions is listening to any pad, which the body records.

### The test's robustness

- The new checks are not vacuous. A standing boar now fails three ways:
  - the stray check, since `_angle` returns 180° for a zero vector
    (`tools/test_camera.gd:350`);
  - the slowest-speed check;
  - the distance check.

  `heading` is taken after 45 frames of walking. So the held checks cannot be
  switched off by a zero heading: the distance check would still catch it.
- The distance check measures the straight line from where the hold began. It
  suits these runs, where the held way is straight.
- **Every frame count assumes `--fixed-fps 60`.** Without that flag the
  headless run fails three checks: the stick shares (`0.3 → 0.12`), the
  lowest tilt and the D-pad zoom. Round 01's tilt and D-pad checks already
  counted frames the same way. The gate, the documented command and the
  `CLAUDE.md` failure model all pass `--fixed-fps 60`, so this is not a
  defect. A future check should still sum `delta`, not count frames.
- The windowed mouse check sends its own motion events into a captured mouse.
  If a person moves the real mouse during the frames run, the camera moves as
  well. The runs here were left alone, and both passed.

### Records

- `CLAUDE.md` now has:
  - the `camera` row, with the new checks, the windowed mouse checks and when
    they run;
  - the `frames` row, which asks the windowed run to print PASS;
  - the made-to-fail sentence, extended with round 01's breaks.

  These match the code, apart from finding 2.
- `ROADMAP.md`:
  - the bank line is added to the out-of-scope entry (round-01 finding 5);
  - the three F-3 mentions are gone: the row, "the courtship to come", and
    decision 3 (round-01 finding 6; see finding 3 below).
- The PR body:
  - the "What a passing check would have caught" overclaim is corrected;
  - "about 20% slower" is corrected in place;
  - the "Not reached headless" paragraph now says that only play covers the
    mouse's horizontal swing, which is true.

## Round-01 findings and the answers

1. **Blocking, a still boar passed: fixed.** While free look is held, the test
   asserts at least 0.8 × `walk_speed` in every physics frame, and the
   distance at that pace (`tools/test_camera.gd:125-129`, `:283`). `_angle`
   counts a zero vector as 180° off (`:350-351`). My round-01 break now fails
   five checks.
2. **The sideways half: fixed.** The stick's free-look run holds forward and
   right (`:72`, `:97-98`). The release check aims at the camera's forward plus
   right (`:139-144`). My round-01 break fails with `strays 180.0°`.
3. **The stick below full tilt: fixed, in part.** The response curve was
   restored exactly, as shown above. `_stick_response` (`:154-170`) pins the
   horizontal axis at 0.1, 0.3 and 0.5. It catches the deadzone at 0.9 and the
   first build's curve. It leaves the gaps in finding 1 below.
4. **The mouse path: fixed.** `_mouse_tilt` (`:197-217`) drags real motion
   events through both bounds in the windowed run, and it failed on the old
   clamp. Headless, it prints that it skips. `CLAUDE.md` now says the frames
   run checks the mouse, and it no longer claims that the frames cover it.
5. **The bank: fixed.** The line is in the out-of-scope entry
   (`ROADMAP.md:196-197`).
6. **Record slips: fixed.** See finding 3 for the rewording of decision 3.

## Findings

1. **non-blocking** — `tools/test_camera.gd:36` (`STICK_TILTS := [0.1, 0.3,
   0.5]`) and `:158-166`: the stick check pins only part of the curve.
   - **The deadzone is only bracketed between 0.1 and 0.3.** A deadzone of
     0.28, nearly twice the 0.16 the owner has played, passes the gate. On the
     copy, the camera is dead at 0.20 and 0.25 tilt, where the head turns it
     at 0.20 and 0.25 of full speed.
   - **Only the horizontal axis is sampled.** Squaring the vertical axis
     halves the tilt speed at half stick (0.25 against 0.50), and the gate
     stays green. The full-tilt tilt checks still reach both bounds within
     their second.
   - The head is right on both. Adding a sample just outside the deadzone
     (0.2 → 0.2), and running the same samples on `JOY_AXIS_RIGHT_Y` with the
     pitch away from its bounds, would close both gaps.
2. **non-blocking** — `CLAUDE.md:92`: the `camera` row says the test is
   "driven by input events — the right mouse button, the right stick's button
   and axes, the mouse wheel, the D-pad — and `move_forward`".
   - The stick run now also holds `move_right` (`tools/test_camera.gd:98`).
   - The windowed run sends mouse motion (`:308-311`).

   Both appear later in the same cell, so this is a one-phrase slip.
3. **non-blocking** — `ROADMAP.md:210-214`: to remove the F-3 id, owner
   decision 3 was reworded.
   - It now reads "F-4 is built before the owner's next animal request, which
     is shaped separately and joins this table when it lands". Its reason
     changed from "watching the sow and the courtship" to "watching the
     animals".
   - The owner's words, "build F-4 first", are kept, and the meaning is the
     same. But this edits the record of an owner decision, so the owner should
     see it before merging. They may prefer the request named.
   - `PLAN.md` still numbers this iteration 4, with no row for 3. That is
     consistent with "shaped separately", and it needs no change.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `6be2919` (merge of pull request #6 at `b2c83b1`), merged
by the owner's instruction, 2026-09-24. Tagged `f4-look-around`, at the
commit that adds this note, so the landed state can be returned to.

| done-when item | evidence |
|---|---|
| `bash tools/gates.sh` green, locally and in CI | on `main` after the merge: `gates: PASS — import clean, scripts parse, 300 frames, the discovery, fox and camera tests without errors (0 warning line(s))`; `smoke` passed on `b2c83b1`: actions run 35995485869 |
| a new headless test, made to fail first, added to the gate and the gates table | `tools/test_camera.gd`, run by `tools/gates.sh`; the `camera` row in `CLAUDE.md`; 18 breaks, each red, in the pull request description |
| free look held and forward held, turning the camera to face the boar keeps it walking the same way, towards the camera and facing it | `the camera swings 181° and the boar keeps its way (strays 0.0°)`; `walks on: 5.39 m in 2.5 s, never slower than 2.20 m/s`; `walks towards the camera (2.6° off) and faces it (2.6° off)`; the stick run with forward and right: `strays 0.0°` |
| after release, forward walks away from the camera again | `holding forward walks relative to the camera again (0.0° off, facing 0.2° off)`, and for forward and right on the stick |
| the tilt stops at its new bounds and goes no further | stick: `69.9° then 69.9°`, `3.0° then 3.0°`; mouse, in the windowed run (review round 02): 69.9° and 3.0° |
| the zoom changes the distance and stays between its bounds | wheel and D-pad: `12.00 m … ten more take it no further`, `3.00 m … ten more take it no further`; `the zoom never leaves 3–12 m` |
| the discovery test and the fox test still pass | both in the gate on `main` |
| the frames gate shows the boar walking towards the camera, a low view along the ground, and the widest zoom | six frames from the windowed run, examined by the builder and in review rounds 01 and 02 |
| the owner plays it and can watch the boar walk towards the camera | **not met: the owner will play it later** ("I'll play later") and merged anyway, 2026-09-24. Recorded as an owner **waiver** of this item (`PRINCIPLES.md`); it is not a pass. The tag `f4-look-around` marks this state. |

Left open, for later changes: round-02 findings 1 (the stick check brackets
the deadzone only between 0.1 and 0.3, and tests only the horizontal axis) and
2 (the `camera` row in `CLAUDE.md` says the test drives only `move_forward`).
Finding 3, the rewording of owner decision 3, was shown to the owner before
the merge.

— Claude Opus 5.5 (claude-opus-5-5), implementer

### Owner's play, after the merge

2026-09-24, the owner played `main` at `ba28410` and reported: "the camer
works right". The owner has played the camera and finds it right; this
records the play-test item above as played after the merge, not waived.
