# Review 015 — the courtship made playable, implementation, round 03

- **Revision:** `096fe02cba74619436035df8266b7876931ef471` (pull request
  #15, "The courtship made playable (iteration 8)", `courtship-playable` →
  `main`). The base is `main` at `42b2511`. Round 02 covered `59ed880`.
  Five commits have landed since then:
  - `4f0fe06` records round 02's file, unchanged;
  - `99e5dac`, `503ce55` and `745d4d6` answer the findings;
  - `096fe02` updates the records.
- **File list (10):**
  - `CLAUDE.md`
  - `PLAN.md`
  - `README.md`
  - `ROADMAP.md`
  - `reviews/015-courtship-playable-impl-01.md`
  - `reviews/015-courtship-playable-impl-02.md`
  - `scripts/instruction_panel.gd`
  - `scripts/sow.gd`
  - `tools/test_courtship.gd`
  - `tools/test_sow.gd`
- **How obtained:**
  - `gh pr view 15 --json headRefOid,files` gave the head `096fe02…` and
    the 10 files above.
  - `git rev-parse HEAD` in the checkout gave `096fe02…`.
  - The merge base with `main` is `42b2511`.
  - `git diff --stat 59ed880..096fe02` gave `CLAUDE.md`, `ROADMAP.md`, the
    round-02 review, `scripts/instruction_panel.gd`, `scripts/sow.gd` and
    `tools/test_courtship.gd`.
  - The round-02 file is as I wrote it. It was committed once
    (`4f0fe06`) and has not changed since.
  - The head was checked again before this file was written. It had not
    moved.

  Target proven. The checkout stayed on `courtship-playable` at `096fe02`,
  clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This round continues
  the reviewer session of rounds 01 and 02, and re-reads the current
  revision.
- **Mode:** Claude.
- **Round:** 03. Per `PRINCIPLES.md`, if this round does not end clean, it
  stops and goes to the owner.

## What I ran

**One Godot at a time.** Before every Godot start I listed the `Godot*`
processes and waited until none ran. No Godot I did not start was ever
running. Every run used its own fresh `git archive` copy in my scratch
directory. Each copy was checked for `project.godot` and
`scenes/main.tscn` before Godot started, and deleted only after its Godot
had exited. The runs were one after another. None of the 11 imports this
round crashed.

| run | result |
|---|---|
| `bash tools/gates.sh`, fresh copy of `096fe02` | `gates: PASS — import clean, scripts parse, 300 frames, the discovery, fox, camera, sow, courtship and piglets tests without errors (0 warning line(s))`, 2 m 38 s |
| courtship test, seeds 13, 16, 17, 42, 29, 53 | `test_courtship: PASS`, 116 `ok` each. The first-time player reached the couple from all 8 runs (4 starts × 0.3 s and 0.4 s) on each seed, in 25–39 s. Seeds 29 and 53 are outside the recorded list. |
| `probe_tap3.gd`: tapping without watching the beat, in Godot | finding 1 |
| `sim.py` and `sim2.py`: a model of step 2's rules, checked against the Godot probe | finding 1 |
| the same probe, and the courtship test, with `misses_allowed := 2` | finding 1 |
| seed 17 with the old ring walk and the old 300 s limit | the driver changes, below |
| 1 break | "Made to fail", below |

## Round 02, answer by answer

- **Finding 1 (steady tapping), answered as owner decision 5 records it.**
  - A second grunt nearest the same beat now makes that beat a miss, and
    takes back its hit (`scripts/sow.gd:565`).
  - The panel says "Two grunts on one beat — that beat is a miss".
  - The new check `_steady_tapping` (`tools/test_courtship.gd:1545`) taps
    every 0.4–0.7 s from 6 phases, 20 s each. None finishes, which my own
    probe confirms.
  - I broke the rule (a second grunt keeps the beat's hit). The test went
    red on 3 checks: the second-grunt check, the silent-beat check, and the
    steady-tapping check ("every 0.6 s from 0.4 s after a flick: step 3
    after 4.2 s").
  - Decision 5 is built as recorded. What it leaves open is finding 1 below.
- **Finding 2 (seed 13), answered, and the driver changes are sound.**
  - **Inching:** the boar now comes to 3.4 m beside her flank. He presses
    forward 4 frames in every 20, and the check asserts he covered at least
    1 m. On every seed I ran he inched 2.0–2.2 m, and the bar peaked at
    0.2 s. Round 02 found the sow right there, and the test's one-frame
    press only turned him. The fix makes the driver move him, so it hides
    nothing.
  - **Far grunts (seed 16):** he now walks out to 13.5 m (12 + 1.5 m) and
    the check requires more than 12.5 m. On every seed I ran, the grunts
    came from 13.5–13.6 m. That is a driver fix.
  - **The ring approach and the 90 s limit (seed 17):**
    - The first-time player now walks to a point 1.5 m out beyond the ring,
      then onto it, as a person walks round to her side. It uses only the
      ring's and her positions, which a player sees.
    - I put back the old walk and the old 300 s limit on a copy and ran
      seed 17. It passes in 25–33 s from all 8 runs. The 153 s the builder
      saw was at `59ed880`, and at this head the new walk hides nothing.
    - The limit drops from 300 s to 90 s, about twice the slowest the
      builder saw (47 s). The slowest I saw was 39 s. The limit is only
      tighter than before, so it is honest.
- **Finding 3 (far grunts), answered.**
  - The check now clears her verdict before each far grunt, and fails on
    any verdict other than "silent".
  - It also requires him beyond 12.5 m.
  - It would catch a far grunt counted as a miss.

## Findings

### 1. blocking (an owner decision required) — tapping about once a beat, or one and a half times, still finishes step 2 without watching it

Decision 5 closed two or three taps a beat, the case the owner named. Its
recorded reason is broader: tapping steadily "without watching the beat,
finished step 2 from any phase, which made the step pointless". That still
holds at other rates.

In `probe_tap3.gd`, in Godot at `096fe02`, the boar stands 7 m off in
step 2 and taps E for up to 40 s. It never reads the beat.

| tapping | step 2 finished |
|---|---|
| every 0.4, 0.5, 0.6, 0.7 s, 6 phases each (the test's cases) | 0 of 6 each |
| **every 0.8 s** (1.5 a beat), 6 phases | **6 of 6, in 7.2–9.6 s** |
| **every 0.9 s**, 6 phases | **6 of 6, in 5.4–15.3 s** |
| **every 1.1 s**, 6 phases | **6 of 6, in 4.4–14.3 s** |
| **every 1.3 s**, 6 phases | **6 of 6, in 3.9–15.6 s** |
| irregular, 0.5–1.0 s apart, 6 trials | 4 of 6, in 9.3–29.7 s |
| **irregular, 0.8–1.6 s apart**, 6 trials | **6 of 6, in 4.8–35.1 s** |
| bursts of 2 taps 0.1 s apart, or 3 taps 0.15 s apart, every beat | 0 of 6 each |
| one tap a beat, 0.3 s or 0.5 s after it | no |

A model of the rules (`sim.py`, frame by frame, as `sow.gd` counts) agrees
with Godot. Over 24 phases in 60 s it finishes:
- every 0.8, 1.1, 1.15, 1.25 and 1.3 s: 24 of 24;
- every 0.9 s: 18 of 24;
- random intervals 0.8–1.6 s: 192 of 200, a median 13 s;
- Poisson tapping at 1 a second: 57 of 200.

**There are two causes:**
- **Near the beat's own rate (1.05–1.35 s):** the taps drift slowly through
  the window, which is 0.5 s of every 1.2 s beat (decision 2). They hit
  several beats in a row, and four in a row finish the step. No miss rule
  can close this: with no misses forgiven at all, the model still finishes
  every phase at 1.1 s and 1.3 s. Only a narrower window closes it, and
  that costs real players.

  In the model with ±0.15 s, a person who answers the flash in 0.40 s,
  give or take 0.08 s, finishes only 4% of the time, against 100% as
  built. This drift is arguably what playing the rhythm roughly looks like.
- **At 1.5 taps a beat (0.8–0.9 s):** in every two beats there is one hit
  and two misses. The two misses are forgiven (decision 4), so the step
  finishes. This one is closable by forgiving one miss instead of two.

  I set `misses_allowed := 2` on a copy:
  - tapping every 0.8 s and every 0.9 s finished 0 of 6;
  - irregular taps 0.5–1.0 s apart finished 0 of 6;
  - near the beat's rate it still finished, as expected.

  In the courtship test on that copy, the first-time player still courted
  her from all 8 runs, at 0.3 s and 0.4 s. The 5 other failures there were
  checks that assume three misses. In the model, a person answering the
  flash at 0.30, 0.40 or 0.45 s finishes 100% of the time with one miss
  forgiven, as with two.

This is not a build defect. Decision 5 is built as recorded, and the rest
follows from decisions 2 and 4. But the owner decided on the reason that
blind tapping "made the step pointless", and blind tapping at these rates
still finishes it in 4–16 s. The test's steady-tapping check covers only
0.4–0.7 s, and its header says tapping steadily without watching never
finishes step 2.

**The owner should decide, knowing this:**
- **(a) Accept it on the record.** Tapping about once a beat finishes
  step 2, as rough rhythm does. Narrow the test header and the courtship
  row to the rates the check covers. No code change.
- **(b) Forgive one miss, not two** (`misses_allowed := 2`, a change to
  decision 4). This closes 0.8–0.9 s and irregular 0.5–1.0 s tapping, and
  leaves the flash-answering player at 100%. Add 0.8 and 0.9 s to
  `TAP_RATES`, made to fail against `096fe02`, and accept the near-beat
  drift as in (a).
- **(c) Narrow the window.** This closes more, but makes the step hard for
  a person at human reaction times. It goes against decision 2 and the
  owner's complaint, and I do not recommend it.

My recommendation is (b), or (a) if the owner wants step 2 as easy as it
is now.

## Made to fail, spot-checked

| break | result | expected |
|---|---|---|
| a second grunt on a beat keeps its hit (decision 5 off) | red, 3: the second-grunt check "(1, 0), then (1, 1)", the silent-beat check, and steady tapping "every 0.6 s from 0.4 s after a flick: step 3 after 4.2 s" | red on the second-grunt and steady-tapping checks |

## Summary

Round 02's three findings are answered:
- Decision 5 is built as recorded, and its check was made to fail.
- The seed 13, 16 and 17 changes fix the test's driver, not a sow defect.
  The sow was right on seed 13, and seed 17 passes at this head with the
  old walk.
- The 90 s limit is honest.
- The far-grunt check is restored and stricter.

The gate is green. The courtship test passes on six seeds I picked, two of
them beyond the recorded list.

One blocking finding remains, and it needs an owner decision. Blind tapping
at 0.8–1.35 s a tap, regular or irregular, still finishes step 2 in 4–16 s.
The near-beat part is inherent to the wide window. The 1.5-a-beat part
closes if one miss is forgiven, not two. This is round 03, so it goes to
the owner, with the options above.

No Godot process of this review is left running: the last check found
none, and every scratch copy is deleted.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
A blocking finding remains.
