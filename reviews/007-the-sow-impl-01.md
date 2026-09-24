# Review 007 — F-3, The sow at the Wallow, implementation, round 01

- **Revision:** `a1a5cd81b8e9fe069a511a360e8c40903176b513` (pull request #7,
  `iteration-3-the-sow` → `main`).
- **File list (14):** `CLAUDE.md`, `PLAN.md`, `README.md`, `ROADMAP.md`,
  `scenes/main.tscn`, `scripts/boar_controller.gd`, `scripts/fox.gd`,
  `scripts/sow.gd`, `scripts/sow.gd.uid`, `scripts/wary_animal.gd`,
  `scripts/wary_animal.gd.uid`, `tools/gates.sh`, `tools/test_sow.gd`,
  `tools/test_sow.gd.uid`.
- **How obtained:**
  - `gh pr view 7 --json headRefOid,files,body` gave head `a1a5cd8…` and the
    14 files above.
  - `git rev-parse HEAD` gave `a1a5cd8…`.
  - `git diff --name-only $(git merge-base main HEAD)..HEAD` gave the same 14
    files. The merge base is `fea4ed4`, which is also `origin/main` after a
    fetch.
  - The branch holds seven commits: the shaping (`57d0dd5`, `cffc0fc`,
    `8f586d1`), two merges of `main` (`7f3e630`, `fa4a8cc`), the restored
    wording of F-4's owner decision 3 (`764c825`), and the build (`a1a5cd8`).
    All of them are reviewed here.

  Target proven. The working tree was clean and was not switched. All breaks
  and probes ran in scratch copies (`git archive` of `main` and of `HEAD`) or
  in scratch scripts outside the repository (`<scratch>`).
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), a fresh-context subagent
  session selected by the implementer's coordinating session. It had not seen
  the implementation.
- **Mode:** Claude.
- **Contract:** the first slice of the F-3 block in `ROADMAP.md`: its scope,
  done-when and out-of-scope, and owner decisions 1–7. The courtship and the
  piglets are out of scope. The artistic-license values are not judged as
  preferences. They are judged only for what the test can see and what a
  player would notice. As in review 005 round 02, a test that reads her
  settings and holds only the floor as absolute is accepted on purpose.

## What was checked

### Done-when 1: `bash tools/gates.sh` is green, locally and in CI

- Locally, on `a1a5cd8`, the gate printed `gates: PASS — import clean, scripts
  parse, 300 frames, the discovery, fox, camera and sow tests without errors (0
  warning line(s))` and exited 0.
- `gh pr checks 7` shows `smoke pass` and `GitGuardian Security Checks pass`.
  The run is `36015424025`, `headSha a1a5cd8…`, `event pull_request`,
  `conclusion success`. Its log shows the Godot download checked against
  `SHA512-SUMS.txt`, and it ends with the same PASS line, naming the sow test.

### Done-when 2: the new test, made to fail first, in the gate and the table

- `godot --headless --path . --fixed-fps 60 --script res://tools/test_sow.gd`
  printed 61 `ok` lines and `test_sow: PASS`, exit 0. The numbers match the PR
  body:
  - She starts 2.8 m from the Wallow's middle. Her layer is 8 and her mask 1.
    Her size is 0.85, and her width 0.92 of that.
  - Calm, she plays `[Idle, Walk]` and goes at most 10.3 m from the Wallow.
  - There are 958 calm walks from 24 spots.
  - Walking chases: she walks off at 5.0 m each time. The cornering chase runs
    at 3.2 m.
  - Running chases: she runs at 9.1 m. Closest approaches 9.0, 9.1 and 7.3 m.
  - Attacking chases: she runs at 7.0 m.
  - Standing attacks: she runs after 1 frame at 8 m and 6 m, and stays calm at
    10 m and 11 m.
  - She is home in 65 s, with 12 settles. Farthest 45.5 m from the centre,
    heights −0.15 to 0.05 m.
- The test runs at `tools/gates.sh:89`, and the gate needs its PASS line
  (`:98`). The `sow` row and the made-to-fail sentence are in `CLAUDE.md`.
- The test is not vacuous where F-2 was:
  - Every chase must cover 70% of the way the boar could go
    (`tools/test_sow.gd:378-380`).
  - A reaction of `never` fails.
  - The walking chases must react within 0.5 m of her setting, and under the
    fox's own `comfort_distance`.
  - The cornering chase must run.
  - The settle tally uses its own `COMING_ON` threshold (`:50`), not her
    export.
- **My own breaks.** Each was one edit in a scratch copy of `a1a5cd8`, shown
  landed by `diff` against the pristine copy. Each was run with
  `TMPDIR=<scratch>/tmp PROJECT=<copy> bash tools/gates.sh`, and then its test
  was run alone on the copy to show the edit was live:

  | break | gate | what the lone run showed |
  |---|---|---|
  | b1: `comfort_distance := 3.6` (recorded 5 m) | PASS, exit 0 | `…her comfort distance of 3.6 m, closer than the fox's 8.0 m, before she walks off (at 3.6 m, walking)`; closest 3.6 / 3.2 m. This is accepted by design (review 005, round 02): the settings are tuned by play, and the floor is the absolute check. |
  | b2: the coat set to the boar's own colour (`greyness 0.0`, `lightness 1.0`, `tint (1, 1, 1)`) | PASS, exit 0 | `the sow wears her own coat and the boar keeps his`. See finding 2. |
  | b3: the base's default `blocked_weight := 3.0`, which only the fox inherits | PASS, exit 0 | the fox test's output changed on two lines (`closest 6.7 m` → `6.8 m`; `calm after 6.7 s, playing 'Idle'` → `calm after 0.0 s, playing 'Walk'`) and still passed. See finding 4. |

  I did not re-run the PR's 30 breaks. The two it reports as first passing
  (settles while followed, and the narrow probe) are now guarded by
  `COMING_ON` (`tools/test_sow.gd:50`) and by the probe check (`:187-192`),
  which I read.

### The refactor: `scripts/wary_animal.gd`, `scripts/fox.gd`

- The diff moves the fox's shared code into `WaryAnimal` without changing its
  logic:
  - `_calm_direction`, `_start_stationary`, `_crosses_place`, `_away_direction`,
    `_clearance`, `_blocked` and `_flat` are unchanged.
  - The movement block becomes `_move`, and the walk set-up becomes `_walk_to`.
  - The steering's constant 1.5 and the probe height 0.3 become the base's
    defaults.
  - The rng is still seeded before the places are gathered, so the random
    sequence is the same.
- **Fox, side by side.** `tools/test_fox.gd` on a `git archive` of `main` and
  on the head gave 33 lines each. Apart from the engine banner, `diff` of the
  two is empty, and both end `test_fox: PASS`. The head run has the sow in the
  scene. This confirms the PR's "byte-identical" claim.
- The discovery and camera tests pass inside the gate.

### Her coat, her size and `is_attacking()`

- I read the GLB's JSON chunk with a script. Its one material,
  `WildBoarMaterial`, has a base-colour texture only, `doubleSided: true` and
  `metallicFactor: 0`.
  - The shader matches that: `cull_disabled`, `ROUGHNESS = 1.0`, no metallic,
    and the albedo from the same extracted texture
    (`scenes/main.tscn:64-87`).
  - So only the colour changes. The luma weights are the linear Rec. 709 ones,
    which is right after the `source_color` hint.
- `sow.gd:75-77` lays the coat on as a surface override on her own
  `MeshInstance3D`. The boar keeps `WildBoarMaterial`, as the test and the
  frames show.
- Neither the GLB nor its `.import` is in the file list.
- The clips are shared resources. `sow.gd:52,78-79` sets exactly the three
  clips that `boar_controller.gd:10,163-164` sets to loop, so neither animal
  changes the other.
- `is_attacking()` (`scripts/boar_controller.gd:125-127`) is true only while
  `Attack1` or `Attack2` plays as a one-shot. It is minimal and is used only
  by the sow.

### Behaviour beyond the test (probes in `<scratch>`, not in the gate)

- **Chases.** A probe drives the boar by the real controller, as the test
  does, through `move_forward` and the camera's yaw. It chases her for 45 s,
  three times as long as the test's chases.
  - It starts from 33 spots: the Wallow's middle, 12 bearings at 7 m and 14 m
    round it, and 8 spots 42 m from the centre round the west half.
  - For each spot the boar comes from the centre's side and from a random
    side, walking and running, as a straight pursuer and as one aiming up to
    2 s ahead of her. That is 264 chases each for seeds 21 and 22, 528 in all.
  - **None came within the 2.5 m floor. The closest was 3.19 m**, walking
    with the interceptor, where she runs at 3.2 m.
  - She went no farther than 45.6 m from the centre, at heights −0.15 to
    −0.01 m.
  - The longest she stood still while wary with the boar within 6 m was 0.4 s,
    as she turned at the bank.
- **At home.** 20 minutes calm at home, with the boar standing in the
  clearing, for three seeds: about 120 walks each, at most 14.8 m from the
  Wallow, standing at most 9 s. She stays at the Wallow.
- **The fox and the sow** are on layers 3 and 4, and each has mask 1. The
  test holds them side by side for 5 s and neither reacts. The boar's mask is
  1, so it passes through both animals, as it did the fox in F-2. The floor
  keeps that from showing.
- **Away from home** is finding 1. There are two probes:
  - A grid every 6 m over the wood outside her home range, 131 free spots,
    with the boar parked outside the wood.
  - 32 player-like chases from the Wallow's middle, 16 bearings each. They
    are run by the real controller, running for 20 s (seed 31) or walking for
    45 s (seed 32). The boar is then parked outside the wood, and she has
    300 s to get home.

### Done-when 3: the frames gate

- I ran `godot --path . --fixed-fps 60 --script res://tools/test_sow.gd --
  --shots=<scratch>/shots` on `a1a5cd8`. It printed `test_sow: PASS`, exit 0,
  and I looked at all five PNGs.
- **`sow_beside_boar`:**
  - Both animals are side-on, facing left, at the same depth in the clearing.
  - She is visibly smaller.
  - Her coat is a pale grey-beige against his rust brown, and I could tell
    them apart at a glance.
  - The fox is in the background, small, for a third scale.
- **`sow_at_wallow`:** she stands on the mud beside the grey pond, with the
  reeds and the snag. She reads as belonging there. She is small in the frame,
  but clear.
- **`sow_close`:** a three-quarter view with her tusks. The coat is pale and a
  little flat in the sun, but reads as the same animal recoloured, as owner
  decision 1 intends.
- **`sow_walking_off`:** she and the boar are side-on by the Wallow, grey
  against rust. The Wallow's card and `Places found 1 / 5` show, because the
  chasing boar entered the place. That is expected.
- **`sow_running`:**
  - A crop shows her in a stretched stride on the mud's edge, legs apart,
    heading away. It reads as a run.
  - The boar is dark, in shadow, and half behind a trunk, as the PR says.
  - One frame cannot show whether the 1.39× run slides. That is for the
    owner's play-test.

### Done-when 4: the owner plays it

Pending, before merge (the PR says so). Nothing in this review replaces it.

### Scope and records

- **Scope.**
  - One sow, made from the boar's GLB and recoloured in the scene, with no
    new asset.
  - She plays only `Idle`, `Walk` and `Run`.
  - She is on her own layer. The places never see her, and the Wallow may
    hold her (`sow.gd:84-85`).
  - The fox and the sow ignore each other.
  - Nothing from the courtship or the piglets was built.
  - There is no new dependency. The GDScript is tab-indented, and the files
    are UTF-8 with LF line endings.
- **The recorded values agree across `ROADMAP.md:283-303`, the exports in
  `scripts/sow.gd:11-38`, the scene, `CLAUDE.md`'s `sow` row and the PR
  table.** The playback figures check out: 1.2 / (2.2 × 0.85) = 0.64, 2.4 /
  1.87 = 1.28, and 5.2 / 3.74 = 1.39.
- `README.md` gains the sow in its intro, its layout and a note on the asset
  row. The asset row gains no new provenance, which is correct, since there is
  no new asset.
- **`764c825`** restores F-4's owner decision 3 byte for byte to the text the
  owner decided in `63f62af`: "F-4 is built before F-3 ('build F-4 first')".
  The reason again names the sow and the courtship. This closes review 006
  round 01's finding 3. It is a restoration, not a change to the decision.
- `PLAN.md` gains the row for iteration 3, so the numbering now reads 0–4 with
  no gap.

## Findings

1. **blocking** — `scripts/sow.gd:134-173`: away from home, she can be left
   stranded for good, standing where a chase left her and never going back to
   the Wallow.
   - **The mechanism.** Away from home, `_start_walk` tries only walks within
     ±0.7 rad of the straight way home (`:161`) that end at least 3 m nearer
     (`:163`). If every one of them crosses a place (`:165`) or is blocked
     (`:169`), it returns false. `_next_activity` then starts `Idle` (`:137`),
     and the next attempt faces the same geometry.
   - Nothing falls back to a wider cone, a detour or a step aside. This breaks
     the scope, "Her home at the Wallow", and the recorded "away from it they
     lead her back" (`ROADMAP.md:291-292`).
   - **Reproduced, grid.** Of 131 free spots on a 6 m grid, 4 never got her
     within 15 m of the Wallow in 240 s. She stood the whole time at
     (−20, −38), south of Beech Hollow; at (28, 28), in the Stone Circle's
     clear ground; and at (34, −20), just east of the Old Oak. From (−14, −20)
     she stopped at (−13.9, −14.7) and stood there for 231 s.
   - **Reproduced, the way a player gets there.** Of 32 chases from the
     Wallow's middle, 5 left her stranded, not home in 300 s:
     - running, boar from bearings 12 and 13: at (28.4, 33.7) and
       (27.6, 34.5);
     - walking, boar from bearings 12 and 14: at (33.7, 28.4) and
       (34.3, 27.8);
     - running, boar from bearing 8: she started home and stopped at
       (28.8, −3.4).
   - **Why each spot fails.** I replayed the away-from-home branch 2,000 times
     at each spot, and called `_start_walk` itself 200 times at each:

     | spot | candidates that fail, and why | `_start_walk` |
     |---|---|---|
     | (−20, −38) | 2,000 cross Beech Hollow | 0 of 200 |
     | (34, −20) | 2,000 cross the Old Oak | 0 of 200 |
     | (28, 28) and (28.4, 33.7) | all cross the Stone Circle | 0 of 200 |
     | (33.7, 28.4) | 1,693 cross the Stone Circle, 307 are blocked | 0 of 200 |
     | (28.8, −3.4) | 2,000 blocked | 0 of 200 |
     | (−13.9, −14.7) | 2,000 blocked | 0 of 200 |

     - At (28.8, −3.4), a shape cast of her probe shows trunks at
       (27.5, −3.6) and (27.3, −2.2). They block every homeward way within
       0.6–1.3 m.
     - At (−13.9, −14.7), a trunk at (−14.5, −13.9) blocks every homeward way
       within 0.3 m.
     - So a calm walk that is held up against a trunk leaves that trunk across
       the whole cone.
   - **The places where she gets stuck lie behind a place.** On the far side
     of the Stone Circle, the Old Oak or Beech Hollow from the Wallow, the
     straight way home runs through that place's clear ground.
   - **Why the gate is green.**
     - `_goes_home` starts only at (30, −5) (`tools/test_sow.gd:468-480`). I
       ran that start over 20 seeds and she was home in 57–72 s every time.
     - `_calm_walks` checks only that walks are found from the middle of each
       other place and from 12 spots 22–34 m from the Wallow (`:261-270`).
       None of those spots lies behind a place or against a trunk.
   - **What would fix it**, left to the builder:
     - A fallback when no homeward walk is found. For example, widen the cone
       step by step to any way that does not lead farther from home, walk
       round a place's clear ground, or take a short step back from a trunk.
     - A check, made to fail first on this revision, that leaves her at spots
       where this code strands her and asserts she is home within a bound.
       Examples are (34, −20) and (−20, −38), a spot at the Stone Circle, and
       her pressed against a trunk on the homeward side. Better still, a
       coarse grid over the whole wood, as above.
   - This matters for the next slice. The courtship starts with the boar
     finding her. After a player has chased her, as players will, a sow who
     never comes back is what the owner would notice.

2. **non-blocking** — the PR body's "What a passing check would have caught"
   says: "A sow the owner cannot tell from the boar … The size, coat and
   surface checks compare her model and material with his". That overclaims.
   - The coat check (`tools/test_sow.gd:194-196`) asserts only that she has a
     material of her own and that the boar's is not it.
   - My break b2 gave her a coat the boar's own colour (greyness 0,
     lightness 1, tint 1). The gate stayed green.
   - Telling her from the boar at a glance is guarded only by the frames and
     the owner's play. That is fine for this slice, since the frames show it
     clearly. The PR body should list coat colour under "Not caught by the
     gate". The other option is a check the test can see, such as
     her shader parameters staying away from the identity.

3. **non-blocking** — `ROADMAP.md:307` is a single 132-character line inside
   the wrapped "Done-when, extended in building" paragraph ("…attacking, one
   of them walking her into the bank until she must run, each checking…").
   Every other line of the block wraps at about 78 characters. This is
   cosmetic.

4. **non-blocking** — `scripts/wary_animal.gd:44,47` keep the fox's values
   as the base's defaults: `probe_height := 0.3` and `blocked_weight := 1.5`.
   - The sow overrides both in her `_ready` (`scripts/sow.gd:71-73`). The fox
     sets neither (`scripts/fox.gd:35-39`).
   - The fox test does not pin them. My break b3 changed the base default to
     3.0: the fox's output changed on two lines and still passed.
   - The next animal that shares the base (the piglets are next) could change
     a default for itself and silently retune the fox.
   - I suggest the fox set its own two values in its `_ready`, as the sow
     does, so that the base holds no animal's tuning.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
One blocking finding remains (finding 1).
