# Review 005 — F-2, Neighbours, implementation, round 03

- **Revision:** `50ceaa2c6d510859607de6e3e4a92bc619ba611a` (pull request #5,
  `iteration-2-neighbours` → `main`). It is two commits after round 02's
  `e8cbdb2`:
  - `cbc7a23` records the round-02 file;
  - `50ceaa2` answers findings 7 and 8.
- **File list (16):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `assets/fox/Fox.gltf`, `assets/fox/Fox.gltf.import`,
  `docs/assets/sourcing.md`, `reviews/003-first-wander-impl-02.md`,
  `reviews/005-neighbours-impl-01.md`, `reviews/005-neighbours-impl-02.md`,
  `scenes/main.tscn`, `scripts/fox.gd`, `scripts/fox.gd.uid`,
  `tools/gates.sh`, `tools/test_fox.gd`, `tools/test_fox.gd.uid`.
- **How obtained:**
  - `gh pr view 5 --json headRefOid` gave `50ceaa2…`.
  - `git rev-parse HEAD` gave `50ceaa2…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` (merge base
    `d2a8878`) gave the 16 files above. `diff` against
    `gh pr view 5 --json files` shows no difference.

  Target proven. The working tree was clean apart from this file, and it was
  not switched.
- **What changed since round 02:** `git diff e8cbdb2..HEAD` touches
  `CLAUDE.md`, `scripts/fox.gd`, `tools/test_fox.gd` and the round-02 file.
  - The round-02 file on the branch is identical to the one I wrote
    (`git show cbc7a23:reviews/005-neighbours-impl-02.md | diff -q -`).
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), continuing the round-01
  and round-02 reviewer session (`PRINCIPLES.md`, reviewer sessions). It has
  still not seen the implementation session.
- **Mode:** Claude. This is round 3 of the implementation stage. If it did
  not end clean, the change would go to the owner (`PRINCIPLES.md`, rounds).
- **Contract:** the F-2 block in `ROADMAP.md`, as before.
- All breaks and probes ran in scratch copies or scratch scripts outside the
  repository (`<scratch>`). For side-by-side runs I exported copies of
  `01b384b` and `e8cbdb2` with `git archive`.

## What was checked

### Gates and CI

- `bash tools/gates.sh` on `50ceaa2` printed `gates: PASS — import clean,
  scripts parse, 300 frames, the discovery test and the fox test without
  errors (0 warning line(s))` and exited 0.
- `godot --headless --path . --fixed-fps 60 --script res://tools/test_fox.gd`
  printed 31 `ok` lines and `test_fox: PASS`. The numbers:
  - `the calm fox finds walks everywhere, out of the places and off the bank
    (754 walks from 19 spots)`;
  - the fox moves off with the boar at 8.0–8.1 m;
  - it gallops at 5.6 m in the walking chases and at 8.1 m in the running
    ones.
- `gh pr checks 5` shows `smoke pass` and `GitGuardian Security Checks pass`.
  `gh run list --branch iteration-2-neighbours` gives run `35973033569` on
  `headSha 50ceaa2…`, `conclusion success`.

### The four new breaks, on `50ceaa2`

Each break is one line in `scripts/fox.gd`, in a scratch copy, run with
`PROJECT=<copy> bash tools/gates.sh`. Every gate exited 1 on the check the PR
names:

| break | first failing check | exit |
|---|---|---|
| reacts at 1.2×: `boar_distance < comfort_distance * 1.2` | `walking from where it grazed, the fox moves off when the boar comes within its comfort distance of 8.0 m (at 9.6 m)` | 1 |
| bolts 1.5 m early: `boar_distance < bolt_distance + 1.5` | `walking from where it grazed, the fox gallops away when the boar comes within 5.5 m (at 7.1 m)` | 1 |
| the round-02 rule back (`if start < place.clear_radius:` → `if false:`) | `the calm fox finds walks everywhere … (359 walks from 19 spots; 0 walks from (26.0, -18.0); 0 walks from (20.6, -14.3); 0 walks from (-28.0, 10.0); …` | 1 |
| walks out without the "never nearer" rule | `… (-18.0, -22.9) to (-16.1, -33.9) goes through Beech Hollow; (0.0, -35.5) to (-8.9, -42.1) goes through The Fern Bank; …` | 1 |

I did not re-run the older 14 breaks on this revision. The PR says all 18 went
red on `50ceaa2`. I re-ran eight of them on `e8cbdb2` in round 02, and nothing
since then touches the checks they hit.

### Finding 7, with my own probe

`<scratch>/probe_inside3.gd` stands a calm fox in each place, with the boar
still at the start, and runs it for 60 s. It extends round 02's probe with
starts on the bank side and to the side.

- **On the inward side, at 3.0, 6.5, 7.9 and 8.5 m, at all five places:** 3–5
  walks. The fox leaves the clear ground (round 02 on `e8cbdb2`: 0 walks at
  3.0–7.9 m).
- **On the bank side, at 2.5 and 3.0 m, and to the side at 6.5 m:** 3–5 walks
  at The Old Oak, The Wallow, Beech Hollow and The Stone Circle. **At The Fern
  Bank, 0 walks and 0.0 m moved from 2.5 and 3.0 m on the bank side**
  (finding 9).

### What the fixes might have broken

- **Walking out of one place into another's clear ground:** no. For every
  place except the one it starts in, the segment check against
  `clear_radius` is unchanged (`scripts/fox.gd:191-192`).
  - The test checks all 754 walks against every place's area, and none
    strays.
  - The nearest two places are 26 m apart, centre to centre, so two clear
    grounds (8 m each) never meet. There is no "between two places" case.
- **Can the fox find a walk everywhere?** `<scratch>/probe_grid.gd` stands the
  fox on every 1 m grid point in each place's clear ground, within 45.5 m of
  the centre and clear of colliders. The boar is far away. At each point the
  probe calls `_start_walk` up to 30 times (12 tries each). Points with no
  walk:
  - The Old Oak: 0 of 189;
  - The Wallow: 0 of 192;
  - Beech Hollow: 1 of 185, (−27, −34), 43.4 m out, 7.8 m from the centre;
  - The Stone Circle: 1 of 182, (27, 34), 43.4 m out, 7.8 m from the centre;
  - The Fern Bank: 3 of 147, (0, −45), (0, −44) and (1, −45), 2.0–3.2 m from
    the centre.

  All five points lie on the bank side of the place.
- **After real chases**, with `<scratch>/r3b_probe_settle*.gd`. The fox is
  chased, settles, the boar is moved to the far side of the wood, and the
  probe asks whether the fox can walk. I ran 200 chases per revision (72
  straight with seed 1, 128 trapping with seed 7):

  | revision | chases after which the fox cannot walk |
  |---|---|
  | `01b384b` (round 01) | 0 of 200 |
  | `e8cbdb2` (round 02) | 9 of 200 |
  | `50ceaa2` (this round) | **1 of 200**, at (−0.2, −44.1), in The Fern Bank against the bank |

- **With the boar left where it stopped**, 13–20 m away, the fox cannot walk
  after more chases:
  - 15 of 400 on `50ceaa2`, against 1 of 144 on `01b384b`;
  - several of them are near The Stone Circle, outside any place.

  This is the boar standing on the only open way: `_start_walk` refuses
  spots within 11 m of it. I re-ran two of the four probes with the boar
  moved away (the table above), which covers five such cases outside places.
  All five cleared, so the fox grazes until the boar leaves. I do not count
  this as a defect.
- **The reaction checks are two-sided without being brittle.** The measured
  8.0–8.1 m and 5.6 m sit 0.4 m or more inside the 0.5 m slack. The run is
  deterministic (fixed seed, `--fixed-fps 60`), and round 02 showed that
  leaving out `--fixed-fps` does not change the distances.

## Earlier findings

- **1–4 and 6:** resolved in round 02. Nothing in `50ceaa2` reopens them.
- **5:** open, and left for the owner as in round 02; non-blocking.
- **7: resolved for the case it described, with a small remainder**
  (finding 9).
  - From the inward side, the middle and the sides of every place, the fox
    now walks out (`scripts/fox.gd:187-190`).
  - The calm-walk test goes red on the round-02 rule, with 0 walks from all
    ten inside spots, and on the rule without "never nearer".
  - The test is independent of the code. It bounds walks by each place's
    area and by the wood, not by the fox's own `clear_radius` or
    `roam_radius`.
- **8: resolved.** `tools/test_fox.gd:227` and `:234` use `absf(…) <=
  REACTION_SLACK`, and the early-reaction and early-bolt breaks go red.

## New findings

9. **non-blocking** — `scripts/fox.gd:187-190`: the "never nearer" rule
   leaves a fox that settles on the bank side of The Fern Bank with no walk.
   - **Why:** from inside a place's clear ground, a walk must head away from
     the middle. The Fern Bank's centre (0, −42) is 8 m from the bank's foot.
     So from (0, −44) to (1, −45), every heading away from the middle ends
     beyond `roam_radius` (43 m), and every other heading is refused. The fox
     cycles `Idle` / `Idle_2_HeadLow` / `Eating` in the ferns until the boar
     comes within 8 m again.
   - **Reproduced:** 0 walks in 60 s from 2.5 and 3.0 m on the bank side
     (`probe_inside3.gd`), and 3 grid points with no walk (`probe_grid.gd`).
   - **It happens after chases:** 1 of 200 in the table above. That is
     against 9 of 200 on `e8cbdb2` and 0 of 200 on `01b384b`. The chases
     drive the fox towards the bank, which is where this patch is.
   - Single points on the bank-side rims of Beech Hollow and The Stone
     Circle (43.4 m out) behave the same way.
   - **Why the test misses it:** `_calm_walks` starts inside each place only
     on the inward side (`tools/test_fox.gd:156-157`, `inward * offset`).
   - **Why it is not blocking:** it is the round-02 defect shrunk to a patch
     of about 2 m² at one place, reached after about one chase in two
     hundred. The fox still idles, sniffs and eats there, still keeps its
     distance, and leaves at the boar's next approach. It is the owner's call
     whether that is acceptable for this slice.
   - **Fix:** if no walk is found while the fox stands inside a place's clear
     ground, fall back to the round-01 rule: the walk only has to end outside
     the clear radius. Crossing the middle does no harm, because the fox is
     already in the place. Add a start on the Fern Bank's bank side, for
     example `centre + outward * 2.5`, to `_calm_walks`. It goes red on
     `50ceaa2` as it stands.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
