# Review 005 — F-2, Neighbours, implementation, round 04

- **Revision:** `c4a629142708f5d001d8dffa28800edb284e6813` (pull request #5,
  `iteration-2-neighbours` → `main`). It is two commits after round 03's
  `50ceaa2`:
  - `6c76cc2` records the round-03 file;
  - `c4a6291` fixes finding 9.
- **Why there is a fourth round:** round 03 ended clean, with finding 9
  non-blocking. **Owner decision (2026-09-24): fix finding 9 on the F-2
  branch.** The rework after a clean round takes this fourth round, on the
  owner's call. It is not a third round that failed to end clean.
- **File list (17):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `assets/fox/Fox.gltf`, `assets/fox/Fox.gltf.import`,
  `docs/assets/sourcing.md`, `reviews/003-first-wander-impl-02.md`,
  `reviews/005-neighbours-impl-01.md`, `reviews/005-neighbours-impl-02.md`,
  `reviews/005-neighbours-impl-03.md`, `scenes/main.tscn`, `scripts/fox.gd`,
  `scripts/fox.gd.uid`, `tools/gates.sh`, `tools/test_fox.gd`,
  `tools/test_fox.gd.uid`.
- **How obtained:**
  - `gh pr view 5 --json headRefOid` gave `c4a6291…`.
  - `git rev-parse HEAD` gave `c4a6291…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` (merge base
    `d2a8878`) gave the 17 files above. `diff` against
    `gh pr view 5 --json files` shows no difference.

  Target proven. The working tree was clean apart from this file, and it was
  not switched.
- **What changed since round 03:** `git diff 50ceaa2..HEAD` touches
  `CLAUDE.md` (the `fox` row and the made-to-fail sentence), `scripts/fox.gd`
  (`_start_walk`, `_crosses_place`), `tools/test_fox.gd` (`_calm_walks`, the
  settle wait) and the round-03 file.
  - The round-03 file on the branch is identical to the one I wrote
    (`git show 6c76cc2:reviews/005-neighbours-impl-03.md | diff -q -`).
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), continuing the reviewer
  session of rounds 01–03. It has still not seen the implementation session.
- **Mode:** Claude.
- **Contract:** the F-2 block in `ROADMAP.md`, and the owner's decision above.
- All breaks and probes ran in scratch copies or scratch scripts outside the
  repository (`<scratch>`).

## What was checked

### Gates and CI

- `bash tools/gates.sh` on `c4a6291` printed `gates: PASS — import clean,
  scripts parse, 300 frames, the discovery test and the fox test without
  errors (0 warning line(s))` and exited 0.
- `godot --headless --path . --fixed-fps 60 --script res://tools/test_fox.gd`
  printed 31 `ok` lines and `test_fox: PASS`.
  - The calm walks: `the calm fox finds walks everywhere, out of the places
    and off the bank (1088 walks from 28 spots)`.
  - The settles, in order: 0.0, 0.0, 6.7, 0.8 and 0.0 s.
- `gh pr checks 5` shows `smoke pass` and `GitGuardian Security Checks pass`.
  `gh run list --branch iteration-2-neighbours --limit 1` gives run
  `35985253146` on `headSha c4a6291…`, `conclusion success`.

### Breaks on `c4a6291`

Each break is one line in a scratch copy, run with
`PROJECT=<copy> bash tools/gates.sh`, except the last row.

| break | first failing check | exit |
|---|---|---|
| the PR's `no-way-out-fallback`: `for any_way_out in [false]:` (`scripts/fox.gd:163`) | `the calm fox finds walks everywhere … (932 walks from 28 spots; 0 walks from (-26.8, -34.1); 0 walks from (26.8, 34.1); 0 walks from (0.0, -44.0))` | 1 |
| never settles: `settle_distance := 1000.0`, to check that the settle wait did not blunt it | `walking from where it grazed, once the boar stops the fox goes back to its business (not calm after 15 s, playing 'Gallop')`, in every chase | 1 |
| the settle wait removed (`tools/test_fox.gd:248-251`), with the fox test run directly on the copy | `running from (42, 6), once the boar stops the fox goes back to its business (calm after 0.0 s, playing 'Walk')`, `test_fox: 1 failure(s)` | 1 |

The last row reproduces the PR's reason for the wait. Without it, the chase
from (42, 6) fails at this revision because the fox moves off again as the
boar coasts in. I did not re-run the other 17 of the PR's 19 breaks. Rounds 01–03
reproduced 12 of them, and `c4a6291` changes neither the checks they
hit nor the code they break, apart from `_crosses_place`. The round-02 and
round-03 place breaks were re-expressed for that function, and I did not re-run
them.

### Finding 9, with my round-03 probes

- **`probe_grid.gd`** (1 m grid over every place's clear ground, 895
  points): **0 points with no walk at every place**. Round 03 found 5 (3 at
  The Fern Bank, and 1 each at Beech Hollow and The Stone Circle).
- **`probe_inside3.gd`** (60 s calm, the boar still): 3–5 walks from every
  start at every place, including **The Fern Bank from 2.5 and 3.0 m on the
  bank side: 4 and 3 walks**, ending 10.4 and 23.5 m from the middle. Round
  03 got 0 and 0.
- **The 200-chase settle probe** (`r3b_probe_settle*.gd`: the fox chased,
  settled, the boar moved to the far side, and the probe asks whether the fox
  can walk), with 72 more intercepting chases (seed 5):

  | revision | chases after which the fox cannot walk |
  |---|---|
  | `01b384b` (round 01) | 0 of 200 |
  | `e8cbdb2` (round 02) | 9 of 200 |
  | `50ceaa2` (round 03) | 1 of 200 |
  | `c4a6291` (this round) | **0 of 200**, and 0 of the 72 more |

- **With the boar left where it stopped** (all four round-02 probes, 400
  chases), 5 chases end with the fox unable to walk. It was 15 on `50ceaa2`.
  All 5 are outside any place, with the boar on the only open way. Four were
  re-run with the boar moved away, and they cleared. The fifth, (28.7, 33.5),
  is in the seed-5 probe, which found 0 of 72 with the boar moved away. As in
  round 03, I do not count this as a defect.
- **Keeping its distance is unchanged across the 400 chases:** closest
  5.26 / 3.86 / 5.02 / 3.90 m, it settled in every chase, and it never went
  farther than 45.4 m from the centre.

### What the fallback or the settle change might have broken

- **Where the fallback applies.** `<scratch>/probe_fallback.gd` covers every
  0.5 m grid point in every place's clear ground, 3,660 points. At each point
  it samples 1,500 walks the way `_start_walk` does.
  - At 17 points the first pass finds no walk, so the fallback applies:
    - 8 on The Fern Bank's bank side, 1.5–3.5 m from the middle;
    - 4 on Beech Hollow's rim and 3 on The Stone Circle's rim, 7.5–7.9 m
      out, 43.1–43.5 m from the centre;
    - The Stone Circle at (23.5, 32.0), 4.3 m from the middle;
    - Beech Hollow at (−27.0, −29.5), 5.2 m from the middle.
  - At 0 points does neither pass find a walk.
  - At 16 of the 17, every fallback walk either starts inside the area or
    stays out of it.
  - **At one, Beech Hollow (−27.0, −29.5), 5.2 m from the middle, all 18
    fallback walks cross the 5 m area.** The closest passes 3.3 m from the
    middle (finding 10).
- **The fallback outside places.** `any_way_out` changes only the branch
  for a place whose clear radius holds the start (`scripts/fox.gd:193-196`).
  For a fox outside every clear radius, the second pass is just 12 more
  tries of the same rule. The segment check that keeps walks out of other
  places is unchanged. All 1,088 walks in the test pass the area check.
- **The settle wait does not weaken the check.**
  - The wait lasts at most 30 frames, and only while the boar still has
    speed (`tools/test_fox.gd:248-251`). The boar sheds 4.4 m/s at
    35.2 m/s², so it stops within about 8 frames and 0.3 m.
  - The window that follows is unchanged: calm within 15 s, then calm and on
    a calm clip for 3 s.
  - The never-settles break still goes red in every chase.
  - Without the wait, the chase from (42, 6) fails because the fox moves off
    again when the coasting boar reaches 8.0 m, which is correct behaviour.
    The done-when reads "once the boar stops following", and the wait
    implements exactly that.
  - The coasting frames are not in `min_distance`, as before (`chasing` is
    false). At about 0.3 m of coast against a margin of 2.5 m or more over
    the 3 m floor, this does not matter.

## Earlier findings

- **1–4 and 6–8:** resolved in earlier rounds. Nothing in `c4a6291` reopens
  them.
- **5:** open and left for the owner, as before; non-blocking.
- **9: resolved.** The fallback and the bank-side starts
  (`tools/test_fox.gd:161-166`) close it.
  - The test goes red without the fallback, with 0 walks from exactly round
    03's points.
  - My grid, inside and settle probes all show the fox walking out.

## New findings

10. **non-blocking** — `CLAUDE.md:89` (the `fox` row: calm walks "never end
    in or cross a place's area (from inside one, they end outside it)") and
    `scripts/fox.gd:193-196`. At one spot the fox's fallback walk crosses a
    place's area, which the gate row says never happens.
    - The PR body calls the tighter fallback "dead code" because "from the
      clear ground's rim, a walk would need 12.2 m to enter an area and
      leave". That holds from the rim, 7.8 m out. It does not hold nearer
      the area: from 5.2 m the same path is only about 8.5 m
      (√(5.2² − 5²) + √(8² − 5²)).
    - At Beech Hollow (−27.0, −29.5), the first pass finds no walk. All 18
      fallback walks my probe found cross the area, the closest passing 3.3 m
      from the middle.
    - So the tighter fallback was not dead code: it would have left the fox
      stuck at that point. The looser fallback that was kept is the better
      choice, since the fox is already 0.2 m from the area and crossing it is
      harmless (the places never see the fox). The code needs no change.
    - What is wrong is the record:
      - the `CLAUDE.md` row's "never … cross a place's area" is false at
        this point;
      - the test's area check would go red if one of its 28 spots landed
        here;
      - the PR body's explanation is too broad.
    - **Fix:** reword the row, for example "from inside a place's clear
      ground, they end outside it", and correct the PR body's dead-code
      sentence. It is a single 0.5 m grid point at one place, reached only
      when a chase ends there, so this does not block.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.

## Completion

Landed on `main` as `8b76f37` (merge of pull request #5 at `5878378`), merged
by the owner's instruction, 2026-09-24. Tagged `f2-neighbours`, at the
commit that adds this note, so the landed state can be returned to.

| done-when item | evidence |
|---|---|
| `bash tools/gates.sh` green, locally and in CI | on `main` after the merge: `gates: PASS — import clean, scripts parse, 300 frames, the discovery test and the fox test without errors (0 warning line(s))`; `smoke` passed on `5878378`: actions run 35985961255 |
| a new headless test, made to fail first, added to the gate and the gates table | `tools/test_fox.gd`, 31 checks, run by `tools/gates.sh`; the `fox` row in `CLAUDE.md`; 19 breaks, each red, in the pull request description |
| the fox spawns inside the wood and outside every place | `the fox starts inside the wood (12.0 m from the centre)`, and outside each of the five places |
| while calm it plays `Idle`, `Idle_2_HeadLow`, `Eating` or `Walk`, and has moved after a while | `saw [Idle, Walk, Eating]`; `farthest 6.3 m from where it started in 30 s` |
| it never leaves the wood or walks through the bank | `farthest 45.0 m from the centre, heights -0.00 to 0.03 m` |
| the boar walking straight at it never gets within the floor, and the fox goes back to calm once the boar stops | five chases, closest 5.5 / 5.5 / 6.7 / 7.2 / 6.1 m against a 3 m floor; calm again and steady in every chase |
| it never counts as finding a place | `the fox in every place finds none (counter 'Places found 0 / 5', 0 found)` |
| the frames gate shows the fox next to the boar, for scale | `fox_beside_boar` (side-on, same depth), `fox_calm`, `fox_bolting` and `fox_settled`, examined in the implementation and in review rounds 01–02 |
| the owner plays it and sees the fox go about its business and keep its distance | **not met: the owner could not play it before merging** ("I cannot play it now") and merged anyway, 2026-09-24. Recorded as an owner **waiver** of this item (`PRINCIPLES.md`); it is not a pass. The tag `f2-neighbours` marks this state, so the change can be reverted after the owner plays it. |

Left open, for later changes: finding 10 (the `CLAUDE.md` fox row claims more
than the calm-walk check covers) and finding 5 (the recommended defaults and
reasons of F-2's owner decisions 1–4, which only the owner can supply).

— Claude Opus 5.5 (claude-opus-5-5), implementer
