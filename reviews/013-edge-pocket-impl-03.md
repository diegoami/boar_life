# Review 013 — the edge pocket in step 1, implementation, round 03

- **Revision:** `f7e343fbe90e5467321703ee394ad0802eec4fbe` (pull request #13,
  `fix-edge-freeze-step-one` → `main`).
- **File list (6):**
  - `CLAUDE.md`
  - `ROADMAP.md`
  - `reviews/013-edge-pocket-impl-01.md`
  - `reviews/013-edge-pocket-impl-02.md`
  - `scripts/sow.gd`
  - `tools/test_courtship.gd`
- **How obtained:**
  - `gh pr view 13 --json headRefOid,files` gave head `f7e343f…` and the 6
    files above.
  - `git rev-parse HEAD` in the worktree gave `f7e343f…`.
  - `git merge-base origin/main HEAD` gave `21f0347`, and
    `git diff --name-only 21f0347..HEAD` gave the same 6 files.
  - Since round 02 (`a96b0ce`) there are three commits:
    - `a387d56`: the sweep;
    - `85454e4`: the test;
    - `f7e343f`: the records, and round 02's file, byte-identical to the
      one this reviewer wrote.

  Target proven. The working tree was clean and was not switched. After the
  review it is clean except for this file.
- **Reviewer:** Claude Opus 5.5 (`claude-opus-5-5`), the fresh-context
  subagent that wrote rounds 01 and 02, continued for the re-review
  (`PRINCIPLES.md`, "Reviewer sessions"). It was selected by the
  implementer's session and has not seen the implementation session.
- **Mode:** Claude.

## How Godot was run

- **The rules.** One Godot at a time, headless, each under `timeout`, after
  the go-ahead file. Every run used a fresh `git archive f7e343f` copy under
  `<scratch>/review013/`, holding `project.godot` and `scenes/main.tscn`,
  and imported headless first.
- **The process count.** Before each start,
  `Get-CimInstance Win32_Process -Filter "Name like 'Godot%'"` counted 0,
  with one exception. A `--check-only` parse of the reviewer's probe was
  started without the count, seconds after the previous Godot had exited
  on a parse error. It ran alone.
- **The copies:**
  - `r3_gate_f7e343f`: the head as it is.
  - `r3_probe_f7e343f`: the head, plus the reviewer's own
    `tools/probe_r3.gd`.
  - `r3_break_pass4cap45`: the head, with pass 4's cap raised from
    `roam_radius` to `edge_radius` (`scripts/sow.gd:610`), checked with
    `diff`.

## What was checked

### The gate and CI

- **The gate.** `TMPDIR=<scratch>/tmp PROJECT=<r3_gate_f7e343f> bash
  tools/gates.sh` ran with the temp directory present, as a copy changed
  only to keep its log. It gave `gates: PASS — import clean, scripts parse,
  300 frames, the discovery, fox, camera, sow, courtship and piglets tests
  without errors (0 warning line(s))`, in 89 s. All six `test_*: PASS`
  lines are in the log.
  - The two pockets: 1 swept walk each. The first ends 44.990 m out. The
    second ends 45.958 m out, beyond the 45.02 m where she stands.
  - The two grain spots: a walk of 1.00 m, and a walk of 4.00 m.
- **CI.** `smoke` passed on run 36158507313, whose `headSha` is `f7e343f…`.

### The cache (`scripts/sow.gd:629-661`)

- **What it does.** Each bearing is cast once, at 8 m, and
  `clearance × 8` is kept as the free distance (`:654-656`). A length is
  refused when the free distance is shorter.
- **Against a cast per length.** `probe_r3.gd` compared the cached test
  with `_blocked(way × length)`: at every 1°, for every length in
  `SWEEP_LENGTHS`, at the 277 census spots not on a trunk. That is 598,320
  comparisons.
  - The cache alone refused 4, all 1 m ways. In each, the free distance
    read 0.9980 m where the 1 m cast read clear. The 8 m cast's safe
    fraction is that coarse.
  - The per-length cast alone refused **none**.
  - So the cache is never looser than a cast per length, and it is
    stricter only by about 2 mm at 1 m (finding 1).
- **Whole picks.** Beside every call of the census below that fell to the
  sweep or found no walk, the probe ran a replica of the sweep with a
  per-length `_blocked` and the same order and caps. Across 4,005 calls,
  **the head and the replica never differed** in whether a walk was found,
  or in where it ended (within 1 mm).
- **Keys.** The keys `side × turn` are distinct over −179…180, and ±180 is
  visited once.

### The census and the spot left

- **Grid.** Round 02's grid on the head: 36 bearings × 41–46.5 m × a boar
  5.7 m off on 8 sides (skipped beyond 46 m) × 3 seeds, which gave 4,005
  calls. The PR's grid gives 4,239, a difference already noted in round 02.
- **Results.**
  - 122 walks were the sweep's.
  - **3 found no walk, all at (−46.0, 0.0) with the boar on side 1.** This
    is exactly the PR's residual.
- **At that spot:**
  - the sweep finds nothing, taking 1.7 ms here (the PR says 2.1 ms);
  - every way at 1–8 m in 0.25 m steps, at every 1°, that keeps her
    comfort distance and is clear ends **46.70 m** or more out;
  - a second round capped at 46.8 m opens one, at 46.71 m.

  So the PR's statement ("meets a trunk or ends 46.7 m or more out … still
  inside the trees") and its option (b) are true. The `ROADMAP.md` and
  `CLAUDE.md` wording is the same. "45° off her inward side" is right: side
  1 is 45° from the inward bearing at bearing 180°.

### The static checks (`tools/test_courtship.gd:149-159,989-1019`)

- **How `_sweep_grain` works.**
  - It places her by `_place_sow` and the boar by `_teleport_boar`, with no
    physics step. Every cast takes its origin from her position and
    excludes her own body, so no step is needed.
  - It sets `rng.seed = 1`, so the random passes' draws are fixed.
  - It requires one pick to be the sweep's, by `swept_walks`.
  - It restores `rng.state` and puts her home before any step. Nothing is
    left behind but the counter.
- **What the replica shows at each spot:**

  | spot | the head | 5° steps | no 1 m walks | no second round |
  |---|---|---|---|---|
  | 45.5 m at 20° | a 1.00 m walk, swept | a walk | **no walk** | **no walk** |
  | 46.5 m at 180° | a 4.00 m walk, swept | **no walk** | a walk | a walk |

  Each check therefore goes red exactly on the break the PR names for it.
  The PR's break table agrees.
- **`_swept_walks()`** reads the counter by `sow.get()`, so the test runs,
  and fails, against a sow that has no counter. That was the PR's red on
  `21f0347`, not re-run here.
- **Round 02, finding 2.** On `r3_break_pass4cap45` the first pocket's
  check now goes red: `her first walk is her last pass's sweep (ending
  44.482 m out, 0 swept)`, and `test_courtship: 1 failure(s)`. On the same
  break in round 02, the old check passed. Resolved.

### The records

- The `CLAUDE.md` courtship row, its failure model and its history
  paragraph match the checks, the census, the break table and the runs
  above.
- So does the `ROADMAP.md` step-1 paragraph (`:494-514`).
- The PR body states the residual correctly and says where round 02
  corrected it. It sets out the options (a)–(c) with a recommended default
  for the owner.

## Round 02's findings

1. **Blocking: the residual case was put to the owner on a wrong premise.**
   Resolved.
   - The 1° steps open the two spots whose ways were narrow or short, and
     both are pinned by checks that go red on the coarser sweeps.
   - The one spot left is stated truly, and the owner is given the real
     options.
2. **Non-blocking: the first-walk check could pass with a random pass.**
   Resolved: the check counts the sweep's walks, and it went red on the
   break that passed it before.

## Findings

1. **non-blocking — the cache is stricter than a cast per length by about
   2 mm at 1 m.**
   - 4 of 598,320 comparisons: `scripts/sow.gd:655-656` against `_blocked`.
   - It is never looser, and no pick in the 4,005-call census changed.
   - Nothing needs to change. It is recorded because the rule "nothing in
     the way" is now judged by one 8 m cast's precision, not per walk.
2. **non-blocking — the grain spots are less of a knife-edge than their
   comment says.**
   - `tools/test_courtship.gd:152-153`: "a few centimetres from being shut
     or open".
   - Moved 2 cm along +x, −x, +z and −z, each spot still gives a swept
     walk.
   - The static placement is still the right choice: the builder's dynamic
     runs were pushed about by the trunk. Only the comment overstates it.
     Optional.

## Verdict

- **Round 02's blocking finding is resolved.**
- **The sweep.** It is now 1° and down to 1 m, with its cast cached. It is
  sound, and it gives the same picks as a cast per length on every census
  call.
- **The checks.** They go red on the breaks they are written for, including
  the one that passed in round 02.
- **The records.** The residual is stated truly and left to the owner with
  options.
- **The gate** is green on the head, and so is CI.
- **This round ends clean:** both findings are non-blocking.

— Claude Opus 5.5 (claude-opus-5-5), reviewer
No blocking finding remains.
