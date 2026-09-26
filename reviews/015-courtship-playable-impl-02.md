# Review 015 — the courtship made playable, implementation, round 02

- **Revision:** `59ed8802ad5012543b4930eab35164a7fd0d9ee4` (pull request
  #15, "The courtship made playable (iteration 8)", `courtship-playable` →
  `main`). The base is `main` at `42b2511`. Round 01 covered `241d178`.
  Three commits have landed since then:
  - `4365230` records round 01's file, unchanged;
  - `c0571d7` answers the findings;
  - `59ed880` updates the records.
- **File list (9):**
  - `CLAUDE.md`
  - `PLAN.md`
  - `README.md`
  - `ROADMAP.md`
  - `reviews/015-courtship-playable-impl-01.md`
  - `scripts/instruction_panel.gd`
  - `scripts/sow.gd`
  - `tools/test_courtship.gd`
  - `tools/test_sow.gd`
- **How obtained:**
  - `gh pr view 15 --json headRefOid,files` gave the head `59ed880…` and
    the 9 files above.
  - `git rev-parse HEAD` in the checkout gave `59ed880…`.
  - The merge base with `main` is `42b2511`.
  - `git diff --stat 241d178..59ed880` gave `CLAUDE.md`, `ROADMAP.md`,
    `reviews/015-courtship-playable-impl-01.md`,
    `scripts/instruction_panel.gd`, `scripts/sow.gd` and
    `tools/test_courtship.gd`.
  - The head was checked again before this file was written. It had not
    moved.

  Target proven. The checkout stayed on `courtship-playable` at `59ed880`,
  clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This round continues
  round 01's reviewer session, as `PRINCIPLES.md` allows for a re-review,
  and re-reads the current revision.
- **Mode:** Claude.

## What I ran

**One Godot at a time.** Before every Godot start I listed the `Godot*`
processes and waited until none ran. No Godot I did not start was ever
running. Every run used its own fresh `git archive` copy in my scratch
directory. Each copy was checked for `project.godot` and
`scenes/main.tscn` before Godot started, and deleted only after its Godot
had exited. The runs were one after another.

| run | result |
|---|---|
| `bash tools/gates.sh`, fresh copy of `59ed880` | `gates: PASS — import clean, scripts parse, 300 frames, the discovery, fox, camera, sow, courtship and piglets tests without errors (0 warning line(s))`, 1 m 57 s |
| courtship test, seeds 42, 31, 64, 88 | `test_courtship: PASS`, 115 `ok` each; the first-time player reached the couple from all 4 starts at 0.3 s and at 0.4 s, in 25–37 s |
| courtship test, seed 13 | **red, 11 failures** (finding 2); red the same way on `241d178` |
| courtship test, windowed, `-- --shots=<scratch>` | `test_courtship: PASS`, the panel at its 1000 px width; I looked at the step-2 frames |
| `probe_tap.gd`: steady tapping in step 2, on `59ed880` and on `241d178` | finding 1 |
| `probe_edge.gd` (127 edge starts, seeds 1 and 2) and `probe_lead.gd` (64 chases, a boar aiming 2 s ahead, seed 3), from round 01 | no chase within 2.5 m; the closest were 3.10 m, 3.09 m and 3.20 m (round 01: 2.76 m at the edge) |
| 2 breaks on `59ed880` | "Made to fail", below |

The seed-64 copy's `--import` exited 139 after `[ DONE ] import`, as in
round 01, and its test ran and passed. That makes 1 crash in 16 imports
this round.

## Round 01, answer by answer

- **Finding 1 (the flash), answered.**
  - GRUNT now lights as the marker enters the window, 0.25 s before the
    beat (`scripts/instruction_panel.gd:408`,
    `offset >= -sow.beat_early`), and stays lit until 0.2 s after it.
    The window brightens while it is lit.
  - A reaction of 0.2–0.5 s from the flash lands in the window. The
    test's flash check now requires the flash 12–18 frames before each
    flick. Its log gives flashes 15 frames before each flick.
  - The first-time player now plays at 18 frames (0.3 s) and at 24 frames
    (0.4 s), from every start (`tools/test_courtship.gd:151`). Both are
    honest human reaction times.
  - It passed from all 8 runs on each seed I ran, except seed 13, which
    fails earlier (finding 2).
  - I broke the flash back to 0.1 s before the beat. The test went red on
    5 checks: the flash timing, and the first-time player at 0.4 s from
    every start. That matches the record.

  The owner's complaint, "not able to understand when to tap", is answered.
  The frames bear this out. In `step2_rhythm_beat.png` GRUNT is lit and the
  window bright, with the marker in it. In `step2_rhythm_mid.png` GRUNT is
  dim and the marker is before the window. Every line fits the panel.
- **Finding 2 (her way on leads at him), answered.**
  - When stepping ahead in step 1, a way that leads towards him is
    dropped and a new one picked (`scripts/sow.gd`, the step-1
    stepping-ahead branch).
  - The new check `_boar_on_her_way` is my round-01 probe, with 14 trials.
    It holds at 3.20–3.24 m on every seed I ran.
  - With the rule removed (the `b_way` break), it went red on 2 checks:
    that check at 0.01 m, and the whole-run floor at 0.0 m. That matches
    the record.
  - My edge probe now gives 3.10 m and 3.09 m on seeds 1 and 2, up from
    2.76 m.
- **Finding 3 (the first-time player ignores step 1's words), answered.**
  - It now walks in step 1 only while the panel says "walk after her" and
    no "stand still". Out of the courtship it walks only on "Walk up to
    her"; otherwise it stands.
  - The exclusion names the wording of my own break. A differently worded
    wrong line would still let the keys line's "walk after her" through.
    This is acceptable: it can no longer walk on a panel that says
    nothing.
- **Finding 4 (the Misses counter meant nothing), answered by owner
  decision 4**, recorded in `ROADMAP.md` with the default, the reason and
  the alternatives. The build of it is finding 1 below.
- **Finding 5 (dead `beat_offset`), answered.** The panel and the grunt
  judgement both use `Sow.beat_offset()` now.
- **Finding 6 (the crashes), answered.** They are recorded in the smoke
  row's failure model. One more is noted above.

## Findings

### 1. blocking (an owner decision required) — with misses forgiven, steady tapping finishes step 2 without looking at the beat

Owner decision 4 forgives a miss: only three in a row reset the good
grunts (`scripts/sow.gd:574`, `_count_miss`). A second grunt on the same
beat is only a miss (`:559`, `nearest != grunted_beat`). So a player who
taps the grunt key at a steady rate, never looking at the bar, gets one hit
a beat and at most two misses in between.

In my probe (`probe_tap.gd`), the boar stands 7 m from her in step 2 and
taps E at a fixed rate for 20 s. It starts from six phases of the beat and
never looks at the beat.

| a tap every | taps a beat | `59ed880`: step 2 done | `241d178`: step 2 done |
|---|---|---|---|
| 0.30 s | 4.0 | 0 of 6 | 0 of 6 |
| 0.40 s | 3.0 | **6 of 6, in 3.6–4.8 s** | 0 of 6 |
| 0.50 s | 2.4 | **6 of 6, in 4.0–5.0 s** | 0 of 6 |
| 0.60 s | 2.0 | **6 of 6, in 3.6–4.8 s** | 0 of 6 |
| 0.70 s | 1.7 | **6 of 6, in 4.9–7.0 s** | 0 of 6 |
| 1.20 s | 1.0 | 3 of 6 | 3 of 6 |

```
probe_tap: a tap every 0.50 s (2.4 a beat): step 2 finished from 6 of 6 phases: 5.0 s, 4.5 s, 4.5 s, 4.0 s, 4.0 s, 4.0 s
```

So tapping twice a beat, or anywhere from about 1.7 to 3 taps a beat,
finishes the rhythm step every time, as fast as a player who hits the
beat. It also defeats the rule that "a second grunt on the same flick
counts as a miss, not a second beat". The test header's claim that
"mashing them … never finish it" (`tools/test_courtship.gd:7`) now holds
only for its own case: twenty a second (`:793`), where four taps land
between hits.

The owner chose forgiveness to make step 2 easier. I do not reject that.
But the decision record gives its reasons and alternatives without this
consequence. Blind tapping makes the rhythm bar, the flash and the ears,
the whole of decision 2, optional. The owner should decide knowing this
(`PRINCIPLES.md`: the reviewer may require that a decision be made and
recorded).

**The owner can:**
- **Accept it.** Record in decision 4 and the courtship row that steady
  tapping finishes step 2, and narrow the test header's mashing claim.
  No code change.
- **Keep forgiveness but close the tap.** For example, a second grunt on
  the same beat cancels that beat's hit, or any miss since the last hit
  cancels the next hit. Then add a check that tapping at 0.4–0.7 s from
  several phases never finishes step 2, made to fail against `59ed880`.

### 2. non-blocking — the courtship test fails on seed 13, where its "inching" boar only turns and never moves

Seed 13 is red with 11 failures, both on `59ed880` and on `241d178`. It is
not in round 01's sample, and it is not caused by this round's commits.
The first failure is:

```
FAIL — holding the key for 3.5 s while inching in towards her does not finish step 4: the bar never reaches 1 s (at most 3.0 s)
```

The rest cascade from there: she bonds during that check, so every later
step-4 check finds a couple.

I added a trace to that loop on a copy. The boar's speed is 0.000 m/s in
every sampled frame. His position moves 0.04 m in 3 s, and his facing
turns from 0.93 to 0.99.
- The one-frame press every 20 frames only turns him towards her middle.
- He stands still, so the rest fills legitimately (`boar_speed <
  STILL_SPEED`).
- The sow is right. The test's driver is what fails.

The courtship row claims seeds 1–10 and 42. The gate's seed passes. Seed
13 shows the check's pass depends on his starting angle.

Make the inching boar really move: hold forward for several frames of
every 20, and assert he covered some distance. Then add a sample of seeds
beyond 1–10 to the recorded evidence.

### 3. non-blocking — the far-grunt check is looser than before

With silent beats now misses, the check that grunts from beyond 12 m are
not heard was loosened from "none counts and the misses are unchanged" to
`far_after.x <= far_before.x` (`_step_two`). A far grunt that is wrongly
heard and counted as a miss would now pass.

The code is right (`_on_boar_grunted` returns early beyond
`follow_far_distance`). But the check could still tell the two apart, for
example by asserting that no verdict "miss" (as against "silent") appears
while he grunts from far away.

## Made to fail, spot-checked

| break | result | the record says |
|---|---|---|
| GRUNT lit 0.1 s before the beat, as in round 01 | red, 5: the flash timing, and the first-time player at 0.4 s from all 4 starts | 5 |
| her way on kept when it leads at him (the new rule off) | red, 2: "the boar set on her way …, nearest 0.01 m" and the floor, 0.0 m | 2 |

## Summary

Round 01's six findings are answered. The flash is now playable at human
reaction times. The first-time player is tested honestly at 0.3 s and
0.4 s. Her way on no longer leads at him, and the floor holds in my
probes.

One blocking finding remains, and it needs an owner decision. As built,
decision 4 lets steady tapping at 1.7–3 taps a beat finish step 2 from any
phase in 4–7 s, without looking at the beat. The owner should accept that
on the record, or close it with a small rule and a check.

Findings 2 and 3 are non-blocking:
- the courtship test's inching driver fails on seed 13, pre-existing;
- the far-grunt check was loosened.

No Godot process of this review is left running: the last check found
none, and every scratch copy is deleted.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
A blocking finding remains.
