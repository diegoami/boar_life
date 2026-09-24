# Review 005 — F-2, Neighbours, implementation, round 01

- **Revision:** `01b384b49cec8bf2149e3afb1020ae4251fb63c1` (pull request #5,
  `iteration-2-neighbours` → `main`).
- **File list (13):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `assets/fox/Fox.gltf`, `assets/fox/Fox.gltf.import`,
  `reviews/003-first-wander-impl-02.md`, `scenes/main.tscn`, `scripts/fox.gd`,
  `scripts/fox.gd.uid`, `tools/gates.sh`, `tools/test_fox.gd`,
  `tools/test_fox.gd.uid`.
- **How obtained:**
  - `gh pr view 5 --json headRefOid,files,body` gave head `01b384b…` and the
    13 files above.
  - `git rev-parse HEAD` gave `01b384b…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` (merge base
    `d2a8878`) gave the same 13 files.

  Target proven. The working tree was clean and was not switched. All breaks
  and probes ran in scratch copies or scratch scripts outside the repository
  (`<scratch>`).
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session selected by the implementer. It had not seen the implementation.
- **Mode:** Claude.
- **Contract:** the F-2 block in `ROADMAP.md`: its scope, done-when and
  out-of-scope, and the owner's five decisions. The artistic-license choices
  (the name and the tuned distances) are not judged as preferences. They are
  judged only for what the test can see.
- `assets/fox/Fox.gltf` was never opened or grepped. It was parsed with a
  script, as `CLAUDE.md` asks.

## What was checked

### Done-when 1: `bash tools/gates.sh` is green, locally and in CI

- Locally, on `01b384b`, the gate printed `gates: PASS — import clean, scripts
  parse, 300 frames, the discovery test and the fox test without errors (0
  warning line(s))` and exited 0.
- `gh pr checks 5` shows `smoke pass` and `GitGuardian Security Checks pass`.
  `gh run view 35968657081` gives `headSha 01b384b…`, `event pull_request`,
  `conclusion success`.

### Done-when 2: the new test, made to fail first, in the gate and the table

- `godot --headless --path . --fixed-fps 60 --script res://tools/test_fox.gd`
  printed 28 `ok` lines and `test_fox: PASS`, exit 0. The numbers match the PR
  body:
  - start 12.0 m from the centre, nearest place Beech Hollow at 23.6 m;
  - with the boar still, it plays `[Idle, Walk, Eating]` and moves up to
    6.3 m;
  - it counts no places;
  - the five chases come no closer than 5.5 / 5.5 / 6.2 / 7.4 / 6.1 m;
  - it settles again after 0.0–0.8 s;
  - it goes no farther than 45.0 m from the centre, at heights −0.00 to
    0.05 m.
- The same run without `--fixed-fps` gives the same five closest distances.
- I reproduced three of the PR's ten breaks. Each was one line in `fox.gd`, in
  a scratch copy, run with `PROJECT=<copy> bash tools/gates.sh`. Each gate
  exited 1 on the check the PR names:

  | break | first failing check | exit |
  |---|---|---|
  | `gallop_speed := 4.0` | `running from (42, 6), the boar never gets within 3.0 m of the fox (closest 0.0 m)`, then 0.4 m and 0.2 m in the other runs | 1 |
  | `settle_distance := 1000.0` | `walking from where it grazed, once the boar stops the fox goes back to its business (not calm after 15 s, playing 'Gallop')`, in every chase | 1 |
  | `edge_radius := 1000.0` | `the fox stays on the wood's floor and never reaches the bank (farthest 50.1 m …)` | 1 |

- The test runs at `tools/gates.sh:86`. The gate needs both PASS lines
  (`tools/gates.sh:95-101`). The `fox` row and the made-to-fail sentence are
  in `CLAUDE.md`.
- **Four breaks of my own passed the gate** (finding 1). Each was one line in
  a scratch copy. Each gate exited 0 with `gates: PASS`. Running the fox test
  directly on each copy shows that the break took effect:

  | break | the test's own numbers on the copy | gate |
  |---|---|---|
  | `comfort_distance := 4.0`: the fox ignores the boar until 4 m | closest 4.0 / 4.0 / 3.6 / 4.0 / 4.0 m, against 5.5 / 5.5 / 6.2 / 7.4 / 6.1 m on the head | exit 0 |
  | `bolt_distance := 3.5`: it walks away until the boar is at 3.5 m | walking chases closest 3.5 / 3.5 m | exit 0 |
  | the place check in `_is_open_ground` removed: calm spots may lie inside places | test unchanged; my 600 s calm probe (seed 1) then puts the fox 43 s inside the Fern Bank and Beech Hollow areas, against 0 s on the head | exit 0 |
  | `roam_radius := 1000.0`: calm spots may lie at the bank | farthest 45.6 m in the test; my 600 s calm probe reaches 49.6 m, 0.4 m short of the test's 50.0 m line | exit 0 |

### Behaviour beyond the test (probes in `<scratch>`, not in the gate)

- **Keeping its distance holds.** In each probe chase the fox starts at rest
  and the boar comes at it for 15 s, then stops. The boar is steered as the
  test steers it: re-aimed every frame, and sidestepping when a tree holds it
  up.
  - **Straight at the fox:** 12 bearings × radii 20, 35 and 44 m, walking and
    running, seed 1. That is 72 chases. The closest was **5.26 m**, walking
    from 44 m. The PR's scratch range stopped at 43 m, where its closest walk
    was 5.5 m.
  - **Intercepting**, aiming where the fox will be, up to 2 s ahead: the same
    72 starts, seed 5. The closest was **3.92 m**, running.
  - **Trying to trap it:** 128 chases per pursuer, straight with seed 3 and
    intercepting with seed 7:
    - the fox starts 3 m from each place's centre, with the boar on 8 sides;
    - the boar starts between the fox and the bank;
    - the boar comes along the bank.

    The closest was **5.02 m** straight and **3.90 m** intercepting. Both came
    at the Fern Bank, by the north bank.
  - In all 400 chases the fox settled within 15 s. It never went farther than
    45.4 m from the centre.
  - **None of the chases was vacuous.** The boar covered 30–33 m in every
    walking chase and 61–66 m in every running one, out of 33 m and 66 m
    possible.
- **Calm behaviour holds.** In 600 s with the boar parked far away, seeds 1–3:
  - it walked 257–271 m in 35–36 walks;
  - no walk ended stuck;
  - it used all four calm clips, `Walk` for about 55% of the time;
  - it visited 13–16 cells of 10 m;
  - it went no farther than 42.2 m from the centre;
  - it never entered a place's area.
- **It faces the way it moves.** In four bolts from rest, the angle between
  its facing and its velocity had a median of 0–3°, a 90th percentile of
  12–38° (while turning), and a worst of 149° (the first frames of a turn from
  standing). The steering heading changed 0.6–2.3 times a second, so it does
  not dither.
- **The asset matches `README.md`:**
  - 1,848 triangles;
  - no images or textures, and one embedded `data:` buffer;
  - the twelve named clips;
  - a rest AABB of 5.88 m long and 2.68 m tall;
  - a scene size of 1.00 m long and 0.455 m tall at scale 0.17.

  The `asset` block reads `Khronos glTF Blender I/O v1.6.16`. I did not check
  the CC0 licence against the pack's `License.txt`, which is not in the
  repository.
- **Foot speeds.** I sampled the IK foot targets in `Fox.gltf`. At a playback
  speed of 1, the gallop moves at 6.3–7.3 units/s during stance, which agrees
  with `GALLOP_FOOT_SPEED := 7.1`. The walk measures 2.2–3.5 units/s.
  `WALK_FOOT_SPEED := 2.3` matches the front feet. See finding 3 for what this
  means at a gallop.

### Done-when 3: the frames gate

I ran `godot --path . --fixed-fps 60 --script res://tools/test_fox.gd -- --shots=<scratch>/shots`,
which gave `test_fox: PASS`, and looked at all four PNGs.

- **`fox_calm`:** a small orange fox in the distance, beyond the boar, clearly
  readable against the grass.
- **`fox_bolting`:** the fox far ahead of the running boar, among the conifers,
  side-on. It is small at that distance, but a player would see it.
- **`fox_settled`:** a close view from 4 m in the `Walk` pose. It shows a
  low-poly fox with a white-tipped tail and dark legs, which fits the boar's
  style (owner decision 1). Its head leads, on the side it walks towards.
- **`fox_beside_boar`:** the fox and the boar in the clearing, both facing the
  camera. The fox reads as fox-sized beside the boar. The framing flatters it,
  though (finding 2).

### Done-when 4: the owner plays it

This is the owner's check, and it is still open.

### Scope and records

- **Nothing from the out-of-scope list crept in.** There is one animal, no
  predator, no sound, no navigation mesh and no journal. The boar, the places
  and `main_world.gd` are untouched.
- **The fox is on layer 3 with mask 1** (`scenes/main.tscn` `collision_layer =
  4`, the default mask). The places' mask is 2 only.
- **`README.md`** has the provenance row and the layout lines.
  **`CLAUDE.md`** has the product line, the ignore rule for `*.gltf`, the
  `fox` and `frames` rows and the made-to-fail sentence. **`PLAN.md`** has the
  iteration row. **`ROADMAP.md`** has the F-2 block and the status `in review`.
  These agree with each other and with the code, apart from finding 5.
- **Style:** GDScript indents with tabs only. Names follow the surrounding
  snake_case, and the section rules match the existing scripts. There is no
  new dependency or addon. The `.uid` and `.import` files are Godot-written.

## Findings

1. **non-blocking** — `tools/test_fox.gd:15` (`DISTANCE_FLOOR := 3.0`),
   `:19` (`BANK_CLEAR := 50.0`) and `:159`: the fox test cannot tell a fox
   that keeps its distance from one that barely does.
   - The fox's real closest approach is 5.0–5.5 m under the test's own
     pursuit (this review's 200 straight chases, and the PR's scratch runs).
     The floor sits 2–2.5 m below that.
   - `turned_wary` (`:159`) passes at whatever distance the fox first reacts.
   - So halving the comfort distance (`scripts/fox.gd:10`, 8 → 4 m) passes the
     gate, closest 3.6 m. So does letting the boar walk to 3.5 m before the
     fox gallops (`:12`, 5.5 → 3.5 m).
   - Both are changes a player would notice at once, and they strike at owner
     decision 5.
   - The bank check has the opposite problem. It caught the PR's
     `edge_radius` break by 0.1 m (50.1 against 50.0). The fox with its
     steering reaches only 45.0–45.6 m, so the line has 4.5 m of slack on one
     side and 0.1 m on the other.
   - A cheap fix, which leaves the distances free to tune: record the
     boar–fox distance at the first `WARY` frame of each chase and assert it
     is at least `fox.comfort_distance - 0.5`. That catches both of my green
     breaks. Also bring `BANK_CLEAR` down to about 47 m, so that removing the
     edge steering fails by metres, not by 0.1 m.
2. **non-blocking** — `tools/test_fox.gd:285-295`: the `fox_beside_boar` shot
   flatters the fox's size.
   - The fox is at (1.8, 0, 1.6) and the boar at (0, 0, 2). The camera looks
   along (−0.5, 0, 1), so the fox stands about 1.2 m nearer the camera. At a
   5 m camera distance that makes it look roughly a quarter larger than it is.
   - Both animals face the camera head-on, so the fox's 1 m length, the
     dimension the scope set ("about 1 m long with its tail"), cannot be seen.
   - Put them at the same depth and show them side-on for a true "for scale"
     frame.
3. **non-blocking** — `ROADMAP.md:134-135` ("the clips play up to 2.5× faster
   to match, so the feet slide a little at a gallop") and
   `scripts/fox.gd:31-33`: the gallop slides by about half, not a little.
   - At the 2.5× cap the feet travel 7.1 × 0.17 × 2.5 ≈ 3.0 m/s against a body
     speed of 5.6 m/s. My own measure of the clip gives 2.7–3.1 m/s.
   - So about 46% of the fox's motion at a gallop is slide.
   - The PR body says the same "a little". The owner should judge it in the
     play-test knowing the number. A higher cap, or a gallop nearer 4.5 m/s
     (still faster than the boar's 4.4 m/s), are the levers.
4. **non-blocking** — `scripts/fox.gd:179-185` and `:19` against
   `ROADMAP.md:87-89` ("staying inside the wood and out of the five places"):
   no check covers how the calm fox chooses its spots.
   - Remove the place check from `_is_open_ground`, or let `roam_radius` reach
     the bank, and the gate stays green.
   - My 600 s probes show the code is right as built: the fox spent 0 s in any
     place's area, and went no farther than 42.2 m from the centre.
   - The done-when did not ask for this check, so this is a blind spot for a
     later change, not a missing item. A 120 s calm run from a spot next to a
     place, asserting the fox never enters a place's area and stays within
     `roam_radius + 1` m, would close it.
5. **non-blocking** — `ROADMAP.md:118-128`: owner decisions 1–4 are not
   recorded in the form `PRINCIPLES.md` sets ("with a recommended default, the
   reason, and an owner-decision mark").
   - Decisions 2 ("free assets only") and 3 ("the repository stays private")
     carry only the mark.
   - Decision 1 has a reason but no default.
   - Decision 4 has a default but no reason beyond the owner's words.
   - The decisions answer the three questions in `docs/assets/sourcing.md:91`
     ("**Owner decisions needed** before the animals request is shaped"),
     which still reads as open. By `PRINCIPLES.md`'s ownership rule, that
     contradiction is fixed in the change that found it. A link to the F-2
     block from there would do.
6. **non-blocking** — small record slips:
   - `ROADMAP.md:135-137` says every tuned value is an export on
     `scripts/fox.gd` except the floor. But "or running" is
     `BOAR_QUICK := 3.0`, a constant (`scripts/fox.gd:35`).
   - `CLAUDE.md:64` is 89 characters after commit `598cfa5` ("Rewrap the
     paths-to-ignore entry").
   - The PR body's "What changes" does not mention the edit to the landed
     completion note in `reviews/003-first-wander-impl-02.md:125`. The edit
     itself is a non-material transcription of what the owner said, and it is
     fine.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
