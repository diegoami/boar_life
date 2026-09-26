# Review 015 — the courtship made playable, implementation, round 04 (narrow)

- **Revision:** `2ff6b270ef198f4193a50167de3000aa08e00fcf` (pull request
  #15, "The courtship made playable (iteration 8)", `courtship-playable` →
  `main`). The base is `main` at `42b2511`.
- **Scope:** a narrow round, asked for by the coordinator, verifying the
  owner-directed fix after round 03. Round 03 was the last full round. It
  ended with a blocking finding, which went to the owner, and the owner
  decided it (decision 6, and one case accepted on the record). This round
  covers only what changed since round 03's revision, `096fe02`. There are
  three commits:
  - `152215e` records round 03's file, unchanged;
  - `96ea4bb` changes the code and tests;
  - `2ff6b27` updates the records.
- **File list (11):**
  - `CLAUDE.md`
  - `PLAN.md`
  - `README.md`
  - `ROADMAP.md`
  - `reviews/015-courtship-playable-impl-01.md`
  - `reviews/015-courtship-playable-impl-02.md`
  - `reviews/015-courtship-playable-impl-03.md`
  - `scripts/instruction_panel.gd`
  - `scripts/sow.gd`
  - `tools/test_courtship.gd`
  - `tools/test_sow.gd`
- **How obtained:**
  - `gh pr view 15 --json headRefOid,files` gave the head `2ff6b27…` and
    the 11 files above.
  - `git rev-parse HEAD` in the checkout gave `2ff6b27…`.
  - `git diff --stat 096fe02..2ff6b27` gave `CLAUDE.md`, `ROADMAP.md`,
    the round-03 review, `scripts/sow.gd` and `tools/test_courtship.gd`.
  - Round 03's file is as I wrote it: committed once in `152215e`, and
    unchanged since.
  - The head was checked again before this file was written. It had not
    moved.

  Target proven. The checkout stayed on `courtship-playable` at `2ff6b27`,
  clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`). This round continues
  the reviewer session of rounds 01–03.
- **Mode:** Claude.

## What I ran

**One Godot at a time.** Before every Godot start I listed the `Godot*`
processes and waited until none ran. No Godot I did not start was ever
running. Every run used its own fresh `git archive 2ff6b27` copy in my
scratch directory. Each copy was checked for `project.godot` and
`scenes/main.tscn` before Godot started, and deleted only after its Godot
had exited. The runs were one after another. No import crashed.

| run | result |
|---|---|
| `bash tools/gates.sh`, fresh copy | `gates: PASS — import clean, scripts parse, 300 frames, the discovery, fox, camera, sow, courtship and piglets tests without errors (0 warning line(s))`, 2 m 10 s |
| courtship test, the gate's seed, twice on two fresh copies | `test_courtship: PASS` both, 117 `ok` each, and the two outputs identical line for line |
| courtship test, seeds 13, 42, 77 | `test_courtship: PASS`, 117 `ok` each (seed 77 is outside the recorded list) |
| round 03's `probe_tap3.gd` at `2ff6b27` | below |
| 1 break: `misses_allowed := 3` | below |

## The points asked

- **Decision 6 matches what I tried on my copy.** `scripts/sow.gd`
  changed from `misses_allowed := 3` to `misses_allowed := 2`, and nothing
  else in the code changed. The probe's results at `2ff6b27` are the same,
  line for line, as on my round-03 copy with that one change.
- **Blind tapping at `2ff6b27`** (`probe_tap3.gd`, the boar 7 m off in
  step 2, up to 40 s each):

  | tapping | step 2 finished |
  |---|---|
  | every 0.4, 0.5, 0.6, 0.7, 0.8, 0.9 s, 6 phases each | 0 of 6 each |
  | every 1.1 s, 6 phases | 6 of 6, in 4.4–14.3 s (the accepted drift) |
  | every 1.3 s, 6 phases | 6 of 6, in 3.9–15.6 s (the accepted drift) |
  | irregular, 0.5–1.0 s apart, 6 trials | 0 of 6 |
  | **irregular, 0.8–1.6 s apart, 6 trials** | **6 of 6, in 4.8–36.5 s**: finding 1 |
  | bursts of 2 taps 0.1 s apart, or 3 taps 0.15 s apart, every beat | 0 of 6 each |
  | one tap a beat, 0.3 s or 0.5 s after it | no |

  Every probe now fails except tapping at about once a beat. That covers
  the accepted steady drift, and irregular tapping at about the same mean
  pace (finding 1).
- **The new tapping checks are real, and made to fail.** I put
  `misses_allowed := 3` back on a fresh copy of `2ff6b27`. The courtship
  test went red on 10 checks, the count the builder's record gives against
  `096fe02`. Among them:
  - steady tapping, "every 0.8 s from 0.0 s after a …";
  - random tapping, "trial 2: step 3 after 21.7 s; trial 3: step 3 after
    16.8 s; trial 5: …";
  - the one-forgiven and second-miss checks, and the step-2 wording.

  The steady check now covers 0.4–0.9 s × 6 phases, 36 trials. The random
  check runs 6 trials of 30 s, each on its own seed (`gaps.seed = 1000 +
  trial`), each starting from a flick.
- **The random check is deterministic.** Two runs of the gate's seed, on
  two fresh copies, gave identical output, including "tapping the grunt key
  at random 0.5–1.0 s apart … 6 trials of 30 s, never finishes step 2
  (none finished)".
- **The records** match what the test checks, with the gap in finding 1:
  - The test header says tapping "every 0.4–0.9 s, or at random 0.5–1.0 s
    apart" never finishes step 2. It says 1.05–1.35 s was accepted and is
    not claimed.
  - The courtship row says the same, and adds six trials of 30 s on fixed
    seeds.
  - `ROADMAP.md` records decision 6 with its default, reason and
    alternatives, and the case accepted on the record.
- **The first-time player still passes at 0.3 s and 0.4 s.** It reached
  the couple from all 4 starts at each reaction on every seed I ran, in
  25–39 s.

## Findings

### 1. non-blocking — irregular tapping at about once a beat also finishes step 2, and the acceptance names only steady taps

Taps at random 0.8–1.6 s apart finished step 2 in 6 of 6 trials, in
4.8–36.5 s. This is not the steady drift: the random taps land in the
0.5 s window about four times in ten, and four hits sometimes come before
two misses in a row. Like the drift, no miss rule closes it short of a
narrower window. The records claim nothing false, since the test header
claims only what it checks.

But the acceptance (decision 6 in `ROADMAP.md`, the test header, the
courtship row) names only "tapping at about the beat's own pace, every
1.05–1.35 s". The round-03 table the owner decided from did show it: 6 of
6 at 0.8–1.6 s. Widen the accepted case to "tapping about once a beat,
steadily or not", so that the record matches what the owner accepted.

### 2. non-blocking — a broken bold marker in `ROADMAP.md`

`ROADMAP.md:665` reads `  - step 2:** a beat of 1.2 s …`. The opening
`**` of `**step 2:**` was lost when the bullet was rewritten, so the
bullet shows a stray `**`. Restore it.

## Summary

Decision 6 is built exactly as the owner chose and as I tried it in round
03. Blind tapping now fails at 0.4–0.9 s, at random 0.5–1.0 s apart, in
bursts and at a fixed wrong phase. Only tapping at about once a beat still
finishes step 2: steady, which the owner accepted, or irregular, which the
record should also name (finding 1).

The new checks are real, went red on the break, and are deterministic. The
first-time player still passes at both reaction times. The gate is green,
and the seeds I ran pass.

Findings 1 and 2 are record fixes and non-blocking.

No Godot process of this review is left running: the last check found
none, and every scratch copy is deleted.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `83486da` (merge of pull request #15 at `349ffc7`),
merged at the owner's go to the coordinating session, 2026-09-26.

| aim | evidence |
|---|---|
| step 1 is won by walking after her; only running or attacking scares her (owner decision 1) | rounds 01–04; 296 walking chases held the 2.5 m floor (closest 2.97 m), and with the boar set on her way she picks a new one (closest 3.09–3.22 m) |
| step 2 can be read and hit at human reaction times (owner decision 2), and blind tapping does not win it (owner decisions 4–6) | GRUNT lights 0.25 s before the beat; the first-time player, answering in 0.3 s and 0.4 s and reading only the screen, courts her to the couple from four starts on 30 seeds in 24–47 s; tapping every 0.4–0.9 s from six phases, random 0.5–1.0 s tapping, bursts and a fixed wrong phase never finish step 2 (round 04) |
| a scare keeps the step reached (owner decision 3) | the courtship test's rush checks in steps 1–4 |
| the gates are green, locally and in CI | the gate on fresh copies of `2ff6b27` (builder and reviewer); courtship seeds 5105, 1–20, 42, 31, 64, 88, 99, 123, 29, 53, 13 and 77 pass; `smoke` passed on `349ffc7` (run 36255061173) |

Round 04's two findings are answered in this landing commit, text only:
the acceptance on the record now reads tapping about once a beat, steadily
or not, in `ROADMAP.md`, the `CLAUDE.md` courtship row and the test's
header comment; and the step-2 bullet's `**` is restored.

Left open: the owner's play, the done-when item only a player can close
(court her to the couple by following the panel alone); the values invented
under artistic license await the owner's acceptance; the exit-139 crashes
recorded in the smoke row.

— Claude Opus 5.5 (claude-opus-5-5), implementer

**The owner's play** (2026-09-26): after the merge the owner played `main`
and courted her to the couple ("Ok, it worked"). That closes the block's
last done-when item. Still open: the owner's acceptance of the values
invented under artistic license, and the exit-139 flakes.
