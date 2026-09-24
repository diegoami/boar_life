# Review 005 — F-2, Neighbours, implementation, round 02

- **Revision:** `e8cbdb23c522fec9e90908c9eec744107edfb760` (pull request #5,
  `iteration-2-neighbours` → `main`). It is three commits after round 01's
  `01b384b`:
  - `b778482` records the round-01 file;
  - `6e0f6a3` answers the findings;
  - `e8cbdb2` fails the reaction checks when the fox never reacts.
- **File list (15):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `assets/fox/Fox.gltf`, `assets/fox/Fox.gltf.import`,
  `docs/assets/sourcing.md`, `reviews/003-first-wander-impl-02.md`,
  `reviews/005-neighbours-impl-01.md`, `scenes/main.tscn`, `scripts/fox.gd`,
  `scripts/fox.gd.uid`, `tools/gates.sh`, `tools/test_fox.gd`,
  `tools/test_fox.gd.uid`.
- **How obtained:**
  - `gh pr view 5 --json headRefOid` and `--json files` gave head
    `e8cbdb2…` and the 15 files above.
  - `git rev-parse HEAD` gave `e8cbdb2…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` (merge base
    `d2a8878`) gave the same 15 files.

  Target proven. The working tree was clean apart from this file, and it was
  not switched.
- **What changed since round 01:** `git diff 01b384b..HEAD` touches
  `CLAUDE.md`, `ROADMAP.md`, `docs/assets/sourcing.md`, `scripts/fox.gd`,
  `tools/test_fox.gd` and the round-01 file.
  - The round-01 file on the branch is byte-identical to the one I wrote
    (`git show b778482:reviews/005-neighbours-impl-01.md | diff -`).
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), continuing the round-01
  reviewer session, as `PRINCIPLES.md` allows for a re-review. It has still
  not seen the implementation session.
- **Mode:** Claude.
- **Contract:** the F-2 block in `ROADMAP.md`, as in round 01.
- All breaks and probes ran in scratch copies or scratch scripts outside the
  repository (`<scratch>`). `assets/fox/Fox.gltf` was not opened.

## What was checked

### Gates and CI

- `bash tools/gates.sh` on `e8cbdb2` printed `gates: PASS — import clean,
  scripts parse, 300 frames, the discovery test and the fox test without
  errors (0 warning line(s))` and exited 0.
- `godot --headless --path . --fixed-fps 60 --script res://tools/test_fox.gd`
  printed 31 `ok` lines (28 before) and `test_fox: PASS`. The new numbers:
  - `360 walks from 9 spots` stay out of the places and off the bank;
  - the fox moves off with the boar at 8.0–8.1 m in every chase;
  - it gallops at 5.6 m in the walking chases and at 8.0–8.1 m in the
    running ones;
  - the closest approaches are 5.5 / 5.5 / 6.8 / 7.1 / 6.1 m;
  - it gets no farther than 45.0 m from the centre, against the new 47 m
    line.
- `gh pr checks 5` shows `smoke pass` and `GitGuardian Security Checks pass`.
  `gh run view 35971346545` gives `headSha e8cbdb2…`, `event pull_request`,
  `conclusion success`.

### Breaks on `e8cbdb2`

Each break is one line in `scripts/fox.gd`, in a scratch copy, run with
`PROJECT=<copy> bash tools/gates.sh`.

| break | first failing check, or the gate | exit |
|---|---|---|
| the PR's "reacts at half": `boar_distance < comfort_distance * 0.5` | `walking from where it grazed, the fox moves off when the boar comes within its comfort distance of 8.0 m (at 4.1 m)`, and the bolt check | 1 |
| the PR's "bolts 2 m late": `boar_distance < bolt_distance - 2.0` | `walking from where it grazed, the fox gallops away by 5.5 m (at 3.5 m)` | 1 |
| the PR's "`_crosses_place` removed": it returns `false` | `…walks stay out of the places … (18.6, -12.9) to (22.5, -21.0) goes through The Old Oak` | 1 |
| the PR's `roam_radius := 49.0` | `…(46.4, 7.7) is 47.0 m from the centre` | 1 |
| the PR's "never moves off": `if false and …` | `…moves off … (never)`, `…closest 0.0 m`, `…gallops away by 5.5 m (never)`: the `e8cbdb2` fix holds | 1 |
| my `quick_boar_speed := 5.0`: the new export | `running from (42, 6), the fox gallops away by 8.0 m (at 5.5 m)`, in all three running chases | 1 |
| my round-01 `edge_radius := 1000.0` | `…never reaches the bank (farthest 50.1 m …)`: now 3.1 m over the line, not 0.1 m | 1 |
| my round-01 `comfort_distance := 4.0` | `…the fox gallops away by 5.5 m (at 4.1 m)`: it goes red because comfort now sits below bolt, not because of the value | 1 |
| my round-01 `bolt_distance := 3.5` | gate PASS; the test reads `gallops away by 3.5 m (at 3.5 m)`, closest 3.5 m | 0 |
| my own: `_crosses_place` checks only the walk's end (`closest := _flat(to)`) | gate PASS | 0 |

- **The `bolt_distance := 3.5` green is by design** (finding 1 below).
- **The endpoint-only green is not a false green.** A walk is at most 12 m
  long, and both of its ends are at least 8 m (`clear_radius`) from a place's
  centre. So its closest approach is at least √(8² − 6²) ≈ 5.3 m, which is
  outside the 5 m area. The endpoint check was already enough for walks that
  start outside the clear radius, and the test is right to pass it. What the
  segment check changed is walks that start inside the clear radius
  (finding 7).

### Behaviour beyond the test (probes in `<scratch>`)

I re-ran round 01's four chase probes on `e8cbdb2`, 400 chases in all:
- straight at the fox, 12 bearings × 3 radii, seed 1;
- intercepting, the same 72 starts, seed 5;
- trapping, 128 starts each, straight with seed 3 and intercepting with
  seed 7.

The distances are unchanged: the closest was 5.26 / 3.92 / 5.02 / 3.90 m. In
every chase the fox settled within 15 s, and it never went farther than
45.4 m from the centre.

This time I also recorded where the fox stood when it settled. In **20 of the
400 chases it settled within 8 m of a place's centre**, mostly inside the 5 m
area. For example, it settled 2.1 m from The Old Oak and 2.7 m from The
Wallow. See finding 7 for why that matters now.

### The frames

I ran `godot --path . --fixed-fps 60 --script res://tools/test_fox.gd -- --shots=<scratch>/shots2`
(`test_fox: PASS`) and looked at the regenerated `fox_beside_boar.png`.

- The fox and the boar are side-on, both facing left, at the same depth. The
  camera is at about eye height.
- The fox reads as a little over half the boar's length, with its tail
  visible, which is the true comparison.
- The other three frames are unchanged in kind.

## Round-01 findings

1. **Resolved, and I accept the approach.** The chase checks now measure the
   reaction against the fox's own settings (`tools/test_fox.gd:216-224`,
   slack 0.5 m). A fox that never reacts fails as `never` (`:60-63`, `e8cbdb2`).
   The 3 m floor stays absolute (`:16`).
   - The implementer is right that my suggested `fox.comfort_distance - 0.5`
     would not have caught my own 8 → 4 export break, since the test reads
     the export.
   - The distances are artistic license, "to be tuned by playing"
     (`ROADMAP.md:129-139`). A test that pinned 8 m would turn every tuning
     into a test edit.
   - What the test must hold is that the mechanism honours its settings, and
     it now does: the half-distance, late-bolt, never-reacts and quick-boar
     breaks all go red. The absolute contract (`DISTANCE_FLOOR`) stays
     independent of the settings.
   - What remains is on purpose. The gate lets the settings be tuned down, as
     far as `bolt_distance := 3.5` (closest 3.5 m). Whether a value still
     reads as "keeps its distance" is for the owner's play-test, and the
     values are recorded in `ROADMAP.md`.
   - `BANK_CLEAR` is now 47 m (`:21-23`). The fox reaches 45.0 m in the gate and
     at most 45.4 m in 400 probe chases, and removing the edge steering fails by
     3.1 m.
2. **Resolved.** The shot is side-on, at the same depth
   (`tools/test_fox.gd:351-370`), and the frame shows it.
3. **Resolved.** `ROADMAP.md:134-138` and `scripts/fox.gd:30-34` now say
   "nearly half the motion is slide" and name the levers.
4. **Resolved as a test.** `_calm_walks` (`tools/test_fox.gd:148-187`)
   samples 360 walks and bounds them by the wood (45 m) and by each place's
   area. It does not use the fox's own `roam_radius`, which is the right
   independence. The PR's two breaks go red. But the change in the fox that
   came with it introduced finding 7.
5. **Still open, for the owner; non-blocking.**
   - `docs/assets/sourcing.md:91-93` now points at the answered decisions,
     so the contradiction is gone.
   - The recommended defaults and reasons for F-2's decisions 1–3 (and the
     reason for 4) are still missing (`ROADMAP.md:118-128`). Leaving them for
     the owner rather than inventing them is correct.
   - I do not require them for this change. The owner can add them, or
     record that the questions' own wording in `sourcing.md` stands as the
     recommendation.
6. **Resolved.**
   - "Running" is the export `quick_boar_speed` (`scripts/fox.gd:17-19`), and
     the test exercises it.
   - `CLAUDE.md:64-66` is rewrapped.
   - The PR body lists the `003` edit.

## New findings

7. **blocking** — `scripts/fox.gd:180-188` (`_crosses_place`), called at
   `:165`: a calm fox standing within a place's `clear_radius` (8 m) can
   never walk again.
   - **Why:** `get_closest_point_to_segment(centre, from, to)` can never be
     farther from the centre than `from`. So every walk from inside the clear
     radius "crosses" the place, `_start_walk` rejects all 12 tries, and the
     fox cycles `Idle` / `Idle_2_HeadLow` / `Eating` in the place until the
     boar comes back.
   - **Reproduced** (`<scratch>/probe_inside.gd`): I stood a calm fox on the
     inward side of each place, with the boar still at the start, for 60 s,
     at 3.0, 6.5, 7.9 and 8.5 m from the centre.
     - On `e8cbdb2`: **0 walks and 0.0 m moved at 3.0, 6.5 and 7.9 m, at all
       five places**. At 8.5 m it made 3–5 walks.
     - On `01b384b`, the same probe gives 3–4 walks at every offset, and the
       fox walks out.
   - **It happens in play.** In 20 of my 400 chases the fox settled inside
     that radius, often inside the place's area itself (2.1 m from The Old
     Oak, 2.7 m from The Wallow). After a chase, about one time in twenty,
     the fox then stays parked in a named place.
   - That breaks two things in the scope (`ROADMAP.md:87-89`): it walks "to
     a new spot … now and then", and it stays "out of the five places". It is
     a regression from round 01.
   - **The test cannot see it.** `_calm_walks` starts every sample at
     `clear_radius + 1` (`tools/test_fox.gd:155`). Nothing checks that the
     fox walks after a chase.
   - **Fix:** skip a place whose clear radius already contains `from`, so
     the fox can walk out (or require only that the walk ends outside it).
     Add a start inside a place's area to `_calm_walks`, asserting that walks
     are found and each ends outside the clear radius. That assertion goes
     red on `e8cbdb2` as it stands.
8. **non-blocking** — `tools/test_fox.gd:216-224`: the reaction checks are
   one-sided.
   - A fox that moves off or gallops too early passes. For example, it could
     bolt at the first `WARY` frame for a walking boar.
   - Such a fox still keeps its distance, so the done-when is not at risk.
     It is a note, not a request: the chases start at 10 m, which caps how
     early the test could tell.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
One blocking finding remains: 7.
